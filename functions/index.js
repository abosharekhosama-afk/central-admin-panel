const { onCall, HttpsError } = require("firebase-functions/v2/https");
const admin = require("firebase-admin");

// تهيئة التطبيق مرة واحدة فقط في بداية الملف
if (admin.apps.length === 0) {
    admin.initializeApp();
}

exports.sendSmartNotification = onCall(async (request) => {
    // 1. التحقق من تسجيل الدخول (في v2 نستخدم request.auth)
    if (!request.auth) {
        throw new HttpsError(
            'unauthenticated', 
            'يجب تسجيل الدخول أولاً لإرسال الإشعارات.'
        );
    }

    // 2. التحقق من صلاحية الأدمن
    // ملاحظة: تأكد أنك قمت بإضافة الـ Claim "admin" للمستخدم مسبقاً
    if (request.auth.token.admin !== true) {
        throw new HttpsError(
            'permission-denied', 
            'عذراً، هذه العملية مخصصة للمسؤولين فقط.'
        );
    }

    // استخراج البيانات من request.data
    const { title, body, topic, storeId = "" } = request.data;

    // 3. التحقق من البيانات المرسلة
    if (!topic || !title || !body) {
        throw new HttpsError(
            'invalid-argument', 
            'البيانات الناقصة: يجب تحديد العنوان والمحتوى والوجهة (topic).'
        );
    }

    const message = {
        notification: { title, body },
        data: {
            click_action: "FLUTTER_NOTIFICATION_CLICK",
            id: String(storeId), // التأكد أنها نصية
            type: "promotion"
        },
        topic: topic,
    };

    try {
        const response = await admin.messaging().send(message);
        console.log('Successfully sent message:', response);
        return { success: true, messageId: response };
    } catch (error) {
        console.error("Error sending FCM message:", error);
        throw new HttpsError('internal', `فشل إرسال الإشعار: ${error.message}`);
    }
});





exports.processBankNotification = onCall({ enforceAppCheck: false }, async (request) => {
    const text = request.data.text || "";
    const db = admin.firestore();
    const now = new Date(); // حل مشكلة المتغير غير المعرف في الدالة القديمة

    console.log("📥 نص الإشعار المستلم من البنك:", text);

    // --- 1. استخراج البيانات الخام عبر الـ RegEx ---
    const amountMatch = text.match(/([\d.]+)/);
    const amountFromBank = amountMatch ? parseFloat(amountMatch[1]) : null;

    const namePattern = /(?:لصديق:|من)\s*(.*?)\s*(?:,|بمبلغ|-|BOP)/i;
    const nameMatch = text.match(namePattern);
    const extractedName = nameMatch ? nameMatch[1].trim() : "";

    // معالجة الفشل الكلي في استخراج القيمة المالية من الرسالة
    if (!amountFromBank) {
        console.error("❌ فشل استخراج المبلغ - سيتم التخزين في FailedNotifications");
        
        await db.collection('FailedNotifications').add({
            rawText: text,
            errorType: "MISSING_AMOUNT",
            errorMessage: "فشل استخراج المبلغ المالي من نص الرسالة البنكية",
            extractedName: extractedName || "Unknown",
            receivedAt: admin.firestore.FieldValue.serverTimestamp(),
            status: "unresolved"
        });

        return { success: false, message: "Critical failure: No amount found" };
    }

    // --- 2. محرك المطابقة والذكاء اللغوي (الأقرب للأسماء العربية والإنجليزية) ---
    const normalize = (str) => {
        if (!str) return "";
        return str.toLowerCase()
            .replace(/[أإآ]/g, 'ا').replace(/ة/g, 'ه').replace(/ى/g, 'ي')
            .replace(/u/g, 'o').replace(/e/g, 'a')
            .replace(/\s+/g, '').trim();
    };

    const isFuzzyMatch = (s1, s2) => {
        const n1 = normalize(s1);
        const n2 = normalize(s2);
        if (n1 === n2 || n1.includes(n2) || n2.includes(n1)) return true;
        
        const distance = (a, b) => {
            const res = Array(b.length + 1).fill(null).map(() => Array(a.length + 1).fill(null));
            for (let i = 0; i <= a.length; i++) res[0][i] = i;
            for (let j = 0; j <= b.length; j++) res[j][0] = j;
            for (let j = 1; j <= b.length; j++) {
                for (let i = 1; i <= a.length; i++) {
                    const sub = a[i - 1] === b[j - 1] ? 0 : 1;
                    res[j][i] = Math.min(res[j][i - 1] + 1, res[j - 1][i] + 1, res[j - 1][i - 1] + sub);
                }
            }
            return res[b.length][a.length];
        };
        return distance(n1, n2) <= 2;
    };

    try {
        // --- 3. البحث والفلترة الذكية بناءً على الشق البنكي المطلوب ---
        // التعديل الجوهري: نبحث بمطابقة المبلغ المستلم مع الحقل البنكي المطلوب BankRequiredAmount وليس الكلي
        const querySnapshot = await db.collection('Orders')
            .where('BankRequiredAmount', '==', amountFromBank)
            .where('Status', '==', 'pendingPayment')
            .get();

        let finalOrder = null;
        let matchReason = "";
        let transactionType = "manual_review"; 

        const validDocs = [];

        // معالجة وفحص الطلبات المسترجعة والتخلص من الطلبات منتهية الصلاحية (ساعة واحدة)
        for (const doc of querySnapshot.docs) {
            const orderData = doc.data();
            
            // قراءة تاريخ انتهاء الصلاحية الآمن (التسمية الحرفية في دالتك السابقة كانت expiresAt)
            const expiresAt = orderData.expiresAt ? orderData.expiresAt.toDate() : null;

            if (expiresAt && now > expiresAt) {
                console.log(`⚠️ الطلب القديم #${doc.id} منتهي الصلاحية، يتم إلغاؤه الآن تلقائياً...`);
                
                // تحويل حالة الطلب الرئيسي إلى ملغي لعدم السداد في الوقت المحدد
                await doc.ref.update({
                    Status: 'cancelled',
                    CancellationReason: 'انتهت مهلة الدفع (ساعة واحدة) ولم يتم السداد البنكي.'
                });
                
                // تحديث جدول حركات العميل لتوضيح سبب الإلغاء الشفاف للعميل
                await db.collection('User').doc(orderData.UserId)
                    .collection('Transactions').doc(doc.id)
                    .update({ status: 'cancelled', note: "ملغي لانتهاء مهلة تحويل الشق البنكي" })
                    .catch(() => console.log(`Transaction update skipped for expired order ${doc.id}`));
                    
            } else {
                // الطلب لا يزال في فترة الصلاحية الحية، نقبله في مصفوفة المطابقة اللغوية
                validDocs.push(doc);
            }
        }

        // --- 4. محرك المطابقة الصارم (شرط اسم المحول المتوقع) ---
        if (validDocs.length === 0) {
            transactionType = "unmatched_amount";
        } else {
            // فحص الأسماء بواسطة الفازي ماتش الذكي
            for (const doc of validDocs) {
                if (isFuzzyMatch(doc.data().SenderName, extractedName)) {
                    finalOrder = doc;
                    break;
                }
            }

            if (finalOrder) {
                if (validDocs.length === 1) {
                    matchReason = "تطابق فريد بالمبلغ المطلوب وتطابق ذكي بالاسم البنكي المرسل";
                    transactionType = "auto_confirmed_unique_with_name";
                } else {
                    matchReason = "تطابق ذكي بالاسم البنكي من بين عدة طلبات تمتلك مبالغ متبقية متشابهة";
                    transactionType = "auto_confirmed_fuzzy";
                }
            } else {
                transactionType = "unmatched_sender_name";
            }
        }

        // --- 5. حسم النتيجة وتفعيل المعاملات الحسابية والطلبات ---
        if (finalOrder) {
            const orderId = finalOrder.id;
            const orderData = finalOrder.data();

            // تحديث الطلب الرئيسي ليكون مفعّلاً ماليًا وجاهزًا للمتاجر
            await finalOrder.ref.update({
                Status: 'pending', // هكذا سيظهر في لوحة المتاجر أو يلتقطه محرك التقسيم الخاص بك
                Automated: true,
                VerifiedAt: admin.firestore.FieldValue.serverTimestamp(),
                MatchReason: matchReason,
                TransactionType: transactionType,
                BankRawText: text
            });

            // تحديث سجل المعاملات الفرعي للعميل ليصبح مكتمل الإيداع والسحب
            await db.collection('User').doc(orderData.UserId)
                .collection('Transactions').doc(orderId)
                .update({
                    status: 'completed',
                    completedAt: admin.firestore.FieldValue.serverTimestamp(),
                    transactionType: transactionType,
                    note: "تأكيد وتفعيل آلي متكامل عبر الإشعار البنكي"
                }).catch(() => console.log("Transaction sub-collection update skipped"));

            // إرسال إشعار فوري لهاتف المستخدم يبشره بنجاح المعاملة وتحرك الطلب للتحضير
            const userDoc = await db.collection('User').doc(orderData.UserId).get();
            const fcmToken = userDoc.data()?.fcmToken;
            if (fcmToken) {
                await admin.messaging().send({
                    token: fcmToken,
                    notification: {
                        title: "تم تأكيد الدفع وتفعيل طلبك بنجاح! ✅",
                        body: `استلمنا حوالتك البنكية بمبلغ \$${amountFromBank} لطلبك رقم #${orderId.substring(0,6)}`
                    }
                });
            }

            return { success: true, type: transactionType, orderId: orderId };
        } else {
            // توثيق الحوالة المستلمة التي لم يعثر لها على صاحب في جدول الحوالات المعلقة للمراجعة اليدوية
            await db.collection('UnmatchedPayments').add({
                rawText: text,
                amount: amountFromBank,
                senderFromBank: extractedName,
                transactionType: transactionType, // توضح للإدارة هل الخلل بسبب الاسم أم المبلغ خطأ
                createdAt: admin.firestore.FieldValue.serverTimestamp()
            });
            return { success: false, type: transactionType };
        }

    } catch (error) {
        // إدارة الحماية الشاملة ضد الأخطاء غير المتوقعة في بيئة التشغيل
        await db.collection('FailedNotifications').add({
            rawText: text,
            errorType: "SYSTEM_ERROR",
            errorMessage: error.message,
            receivedAt: admin.firestore.FieldValue.serverTimestamp()
        });
        console.error("❌ Error Processing Bank Notification:", error);
        return { success: false, error: error.message };
    }
});


/*
exports.processBankNotification = onCall({ enforceAppCheck: false }, async (request) => {
    const text = request.data.text || "";
    const db = admin.firestore();

    console.log("📥 نص الإشعار المستلم:", text);

    // --- 1. استخراج البيانات الخام ---
    const amountMatch = text.match(/([\d.]+)/);
    const amountFromBank = amountMatch ? parseFloat(amountMatch[1]) : null;

    const namePattern = /(?:لصديق:|من)\s*(.*?)\s*(?:,|بمبلغ|-|BOP)/i;
    const nameMatch = text.match(namePattern);
    const extractedName = nameMatch ? nameMatch[1].trim() : "";

    // --- [تطوير] معالجة الفشل الكلي في استخراج البيانات ---
    if (!amountFromBank) {
        console.error("❌ فشل استخراج المبلغ - سيتم التخزين في FailedNotifications");
        
        await db.collection('FailedNotifications').add({
            rawText: text,
            errorType: "MISSING_AMOUNT",
            errorMessage: " فشل استخراج المبلغ ",
            extractedName: extractedName || "Unknown",
            receivedAt: admin.firestore.FieldValue.serverTimestamp(),
            status: "unresolved"
        });

        return { success: false, message: "Critical failure: No amount found" };
    }

    // --- 2. محرك المطابقة والذكاء اللغوي ---
    const normalize = (str) => {
        if (!str) return "";
        return str.toLowerCase()
            .replace(/[أإآ]/g, 'ا').replace(/ة/g, 'ه').replace(/ى/g, 'ي')
            .replace(/u/g, 'o').replace(/e/g, 'a')
            .replace(/\s+/g, '').trim();
    };

    const isFuzzyMatch = (s1, s2) => {
        const n1 = normalize(s1);
        const n2 = normalize(s2);
        if (n1 === n2 || n1.includes(n2) || n2.includes(n1)) return true;
        
        const distance = (a, b) => {
            const res = Array(b.length + 1).fill(null).map(() => Array(a.length + 1).fill(null));
            for (let i = 0; i <= a.length; i++) res[0][i] = i;
            for (let j = 0; j <= b.length; j++) res[j][0] = j;
            for (let j = 1; j <= b.length; j++) {
                for (let i = 1; i <= a.length; i++) {
                    const sub = a[i - 1] === b[j - 1] ? 0 : 1;
                    res[j][i] = Math.min(res[j][i - 1] + 1, res[j - 1][i] + 1, res[j - 1][i - 1] + sub);
                }
            }
            return res[b.length][a.length];
        };
        return distance(n1, n2) <= 2;
    };

    try {
        // --- 3. البحث والفلترة ---
        const querySnapshot = await db.collection('Orders')
            .where('TotalAmount', '==', amountFromBank)
            .where('Status', '==', 'pendingPayment')
            .get();

        let finalOrder = null;
        let matchReason = "";
        let transactionType = "manual_review"; // القيمة الافتراضية

        // مصفوفة للاحتفاظ بالطلبات الصالحة (التي لم تنتهِ صلاحيتها بعد)
        const validDocs = [];

        // نمر على نتائج البحث لفحص حقل انتهاء الصلاحية
        for (const doc of querySnapshot.docs) {
            const orderData = doc.data();
            
            // تحقق مما إذا كان الطلب قد انتهت صلاحيته (تجاوز الـ expiresAt المحفوظ في المستند)
            // ملاحظة: تأكد من تسمية الحقل بالحروف الكبيرة المستقرة لديك مثل ExpiresAt أو expiresAt
            const expiresAt = orderData.expiresAt ? orderData.expiresAt.toDate() : null;

            if (expiresAt && now > expiresAt) {
                console.log(`⚠️ الطلب القديم #${doc.id} منتهي الصلاحية، يتم إلغاؤه الآن تلقائياً...`);
                
                // إلغاء كسلّي فوري للطلب منتهي الصلاحية في قاعدة البيانات لكي لا يظهر مجدداً
                await doc.ref.update({
                    Status: 'cancelled',
                    CancellationReason: 'انتهت مهلة الدفع (ساعة واحدة) ولم يتم السداد'
                });
                
                // تحديث جدول المعاملات الفرعي للطلب الملغي
                await db.collection('User').doc(orderData.UserId)
                    .collection('Transactions').doc(doc.id)
                    .update({ status: 'cancelled', note: "ملغي لانتهاء المهلة" })
                    .catch(() => console.log(`Transaction update skipped for expired order ${doc.id}`));
                    
            } else {
                // إذا كان الطلب ما زال حياً وداخل مهلة الساعة، نضعه في القائمة الصالحة للمطابقة
                validDocs.push(doc);
            }
        }


        // --- 3. محرك المطابقة الصارم (شرط الاسم والمبلغ معاً) ---
        if (validDocs.length === 0) {
            // لم نجد أي طلب حي وصالح يمتلك هذا المبلغ
            transactionType = "unmatched_amount";
        } else {
            // نبحث في جميع الطلبات الحية والصالحة عن تطابق الاسم
            for (const doc of validDocs) {
                if (isFuzzyMatch(doc.data().SenderName, extractedName)) {
                    finalOrder = doc;
                    break;
                }
            }

            if (finalOrder) {
                // تم العثور على طلب متطابق في المبلغ والاسم معاً
                if (validDocs.length === 1) {
                    matchReason = "تطابق فريد بالمبلغ وتطابق ذكي بالاسم";
                    transactionType = "auto_confirmed_unique_with_name";
                } else {
                    matchReason = "تطابق ذكي بالاسم من بين عدة مبالغ متشابهة";
                    transactionType = "auto_confirmed_fuzzy";
                }
            } else {
                // المبلغ موجود، لكن لم يتطابق الاسم مع أي من أصحاب هذه الطلبات
                transactionType = "unmatched_sender_name";
            }
        }



        // --- 4. معالجة النتائج ---
        if (finalOrder) {
            const orderId = finalOrder.id;
            const orderData = finalOrder.data();

            await finalOrder.ref.update({
                Status: 'pending',
                Automated: true,
                VerifiedAt: admin.firestore.FieldValue.serverTimestamp(),
                MatchReason: matchReason,
                TransactionType: transactionType, // الحقل الجديد للفلترة
                BankRawText: text
            });

            // تحديث سجل المعاملات
            await db.collection('User').doc(orderData.UserId)
                .collection('Transactions').doc(orderId)
                .update({
                    status: 'completed',
                    completedAt: admin.firestore.FieldValue.serverTimestamp(),
                    transactionType: transactionType,
                    note: "تأكيد آلي ذكي"
                }).catch(() => console.log("Transaction sub-collection update skipped"));

            // إرسال إشعار FCM (اختياري حسب وجود Token)
            const userDoc = await db.collection('User').doc(orderData.UserId).get();
            const fcmToken = userDoc.data()?.fcmToken;
            if (fcmToken) {
                await admin.messaging().send({
                    token: fcmToken,
                    notification: {
                        title: "تم تأكيد الدفع بنجاح ✅",
                        body: `استلمنا ${amountFromBank} شيكل لطلبك #${orderId}`
                    }
                });
            }

            return { success: true, type: transactionType };
        } else {
            // إضافة الحوالة المفقودة مع نوع العملية للفلترة لاحقاً
            await db.collection('UnmatchedPayments').add({
                rawText: text,
                amount: amountFromBank,
                senderFromBank: extractedName,
                transactionType: transactionType, // يساعدك في معرفة سبب الفشل (مبلغ خطأ أم اسم متكرر)
                createdAt: admin.firestore.FieldValue.serverTimestamp()
            });
            return { success: false, type: transactionType };
        }

    } catch (error) {
        // في حالة حدوث خطأ برمي غير متوقع (مثل سقوط السيرفر أو قاعدة البيانات)
        await db.collection('FailedNotifications').add({
            rawText: text,
            errorType: "SYSTEM_ERROR",
            errorMessage: error.message,
            receivedAt: admin.firestore.FieldValue.serverTimestamp()
        });
        console.error("❌ Error:", error);
        return { success: false, error: error.message };
    }
});
*/



exports.manualConfirmOrder = onCall({ enforceAppCheck: false }, async (request) => {
    // التأكد من تسجيل دخول المسؤول
    if (!request.auth) {
        throw new HttpsError("unauthenticated", "يجب تسجيل الدخول أولاً لتنفيذ هذه العملية.");
    }

    if (request.auth.token.admin !== true) {
        throw new HttpsError(
            'permission-denied', 
            'عذراً، هذه العملية مخصصة للمسؤولين فقط.'
        );
    }

    const db = admin.firestore();
    
    // استلام البيانات المرسلة من تطبيق المشرف
    const { orderId, userId, unmatchedDocId, amountFromBank, bankTextRow } = request.data;

    // التحقق من وصول البيانات المطلوبة
    if (!orderId || !userId || !unmatchedDocId) {
        throw new HttpsError("invalid-argument", "البيانات المرسلة غير مكتملة (orderId, userId, unmatchedDocId مطلوبين).");
    }

    console.log(`🚀 بدء التأكيد اليدوي للطلب #${orderId} بواسطة المسؤول: ${request.auth.token.email}`);

    try {
        // تحديد مراجع المستندات داخل الـ Firestore
        const orderRef = db.collection('Orders').doc(orderId);
        const userRef = db.collection('User').doc(userId);
        const transactionRef = userRef.collection('Transactions').doc(orderId);
        const unmatchedRef = db.collection('UnmatchedPayments').doc(unmatchedDocId);

        let fcmToken = null;

        // تنفيذ الـ Transaction داخل السيرفر
        await db.runTransaction(async (transaction) => {
            // 1. جلب البيانات أولاً للتحقق
            const orderSnap = await transaction.get(orderRef);
            const userSnap = await transaction.get(userRef);

            if (!orderSnap.exists) {
                throw new Error("الطلب المحدد غير موجود في قاعدة البيانات.");
            }

            // قراءة الـ FCM Token لإرسال الإشعار لاحقاً
            if (userSnap.exists) {
                fcmToken = userSnap.data()?.fcmToken || null;
            }

            // 2. تحديث مستند الطلب الرئيسي (Orders)
            transaction.update(orderRef, {
                Status: 'pending',
                Automated: false, // تعني أن التأكيد تم يدوياً من لوحة الإدارة
                VerifiedAt: admin.firestore.FieldValue.serverTimestamp(),
                MatchReason: "تتطابق وإعتماد يدوي مباشر من خلال واجهة المشرف.",
                TransactionType: "manual_confirmed",
                BankRawText: bankTextRow || ""
            });

            // 3. تحديث أو إنشاء سجل المعاملات الفرعي للمستخدم (Transactions)
            transaction.set(transactionRef, {
                status: 'completed',
                completedAt: admin.firestore.FieldValue.serverTimestamp(),
                transactionType: 'manual_confirmed',
                note: "تأكيد يدوي من الإدارة"
            }, { merge: true });

            // 4. حذف مستند الحوالة غير المطابقة بعد اعتمادها
            transaction.delete(unmatchedRef);
        });

        // 5. إرسال إشعار FCM للمستخدم بعد نجاح العملية بالكامل (خارج الـ Transaction)
        if (fcmToken) {
            try {
                await admin.messaging().send({
                    token: fcmToken,
                    notification: {
                        title: "تم تأكيد الدفع بنجاح ✅",
                        body: `قام المشرف باعتماد دفعتك بقيمة ${amountFromBank || ''} شيكل للطلب #${orderId}`
                    }
                });
                console.log(`🔔 تم إرسال إشعار الدفع بنجاح للمستخدم: ${userId}`);
            } catch (fcmError) {
                console.error("⚠️ فشل إرسال إشعار الـ FCM ولكنه لم يؤثر على نجاح العملية:", fcmError);
            }
        }

        return { success: true, message: "تم تأكيد المعاملة وحذف الحوالة المعلقة بنجاح." };

    } catch (error) {
        console.error("❌ خطأ أثناء تنفيذ عملية التأكيد اليدوي:", error);
        throw new HttpsError("internal", error.message || "حدث خطأ داخلي في السيرفر.");
    }
});




