import 'package:admin_store_app/utils/constants/image_strings.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:get/get.dart';
import '../../utils/popups/loaders.dart';
import '../../utils/popups/full_screen_loader.dart';

class FinanceService extends GetxController {
  static FinanceService get instance => Get.find();

  // مراجع Cloud Functions
  final _functions = FirebaseFunctions.instance;

  /// 1. دالة معالجة سحب أموال التاجر (للمسؤولين فقط)
  Future<void> processStoreWithdrawal({
    required String storeId,
    required double amount,
    required Map<String, dynamic> bankDetails,
    String? note,
  }) async {
    try {
      // إظهار واجهة التحميل
      TFullScreenLoader.openLoadingDialog(
        'جاري تحويل الأموال...',
        TImages.docerAnimation,
      );

      // استدعاء دالة الكلاود
      final HttpsCallable callable = _functions.httpsCallable(
        'processStoreWithdrawal',
      );

      final result = await callable.call({
        'storeId': storeId,
        'amountToWithdraw': amount,
        'bankDetails': bankDetails,
        'note': note ?? "تحويل بنكي دوري",
      });

      TFullScreenLoader.stopLoading();

      if (result.data['success'] == true) {
        TLoaders.successSnackBar(
          title: "تمت العملية",
          message: "تم خصم المبلغ من محفظة المتجر وتسجيل العملية.",
        );
      }
    } on FirebaseFunctionsException catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(
        title: "فشل في العملية",
        message: e.message ?? "حدث خطأ في السيرفر",
      );
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(title: "خطأ غير متوقع", message: e.toString());
    }
  }

  /// 2. دالة شحن محفظة المستخدم (للمسؤولين فقط)
  Future<void> topUpUserWallet({
    required String userId,
    required double amount,
    String? reason,
  }) async {
    try {
      TFullScreenLoader.openLoadingDialog(
        "جاري شحن محفظة المستخدم...",
        "assets/images/animations/loader.json",
      );

      final HttpsCallable callable = _functions.httpsCallable(
        'topUpUserWallet',
      );

      final result = await callable.call({
        'userId': userId,
        'amount': amount,
        'reason': reason ?? "شحن رصيد يدوي من الإدارة",
      });

      TFullScreenLoader.stopLoading();

      if (result.data['success'] == true) {
        TLoaders.successSnackBar(
          title: "نجاح الشحن",
          message: "تم إضافة $amount شيكل لمحفظة المستخدم.",
        );
      }
    } on FirebaseFunctionsException catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(
        title: "خطأ في الشحن",
        message: e.message ?? "تأكد من صلاحياتك كمسؤول",
      );
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(title: "خطأ", message: e.toString());
    }
  }

  Future<void> grantAdminPrivilege() async {
    try {
      // إظهار لودر
      TFullScreenLoader.openLoadingDialog(
        "جاري منح صلاحية الأدمن...",
        TImages.docerAnimation,
      );

      // استدعاء الدالة
      final HttpsCallable callable = FirebaseFunctions.instance.httpsCallable(
        'makeMeAdmin',
      );
      final result = await callable.call();

      TFullScreenLoader.stopLoading();

      if (result.data['success'] == true) {
        TLoaders.successSnackBar(
          title: "نجاح",
          message:
              "أصبحت أدمن الآن. يرجى تسجيل الخروج والدخول مجدداً لتفعيل الصلاحية.",
        );
      }
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(title: "خطأ", message: e.toString());
    }
  }
}




/*
/*if (validDocs.length === 0) {
            transactionType = "unmatched_amount";
        } else if (querySnapshot.size === 1) {
            finalOrder = querySnapshot.docs[0];
            matchReason = "تطابق فريد بالمبلغ";
            transactionType = "auto_confirmed_unique";
        } else {
            for (const doc of querySnapshot.docs) {
                if (isFuzzyMatch(doc.data().SenderName, extractedName)) {
                    finalOrder = doc;
                    matchReason = "تطابق ذكي بالاسم";
                    transactionType = "auto_confirmed_fuzzy";
                    break;
                }
            }
            if (!finalOrder) transactionType = "ambiguous_multiple_amounts";
        }*/
*/



/*

exports.processBankNotification = onCall({ enforceAppCheck: false }, async (request) => {
    const text = request.data.text || "";
    const db = admin.firestore();

    console.log("📥 نص الإشعار المستلم:", text);

    // --- 1. استخراج البيانات الخام من النص ---
    // نمط مرن لاستخراج المبلغ: يبحث عن أي رقم عشري
    const amountMatch = text.match(/([\d.]+)/);
    const amountFromBank = amountMatch ? parseFloat(amountMatch[1]) : null;

    // نمط مرن لاستخراج الاسم: يأخذ ما بين (لصديق/من) و (بمبلغ/BOP/فاصلة)
    const namePattern = /(?:لصديق:|من)\s*(.*?)\s*(?:,|بمبلغ|-|BOP)/i;
    const nameMatch = text.match(namePattern);
    const extractedName = nameMatch ? nameMatch[1].trim() : "";

    if (!amountFromBank) {
        console.error("❌ لم يتم العثور على مبلغ في النص");
        return { success: false, message: "No amount found in notification" };
    }

    // --- 2. دالة التنظيف والمطابقة الذكية (Normalization & Fuzzy Logic) ---
    // تعالج: اختلاف الهمزات، التاء المربوطة، حالة الأحرف، وتقريب النطق الإنجليزي
    const normalize = (str) => {
        if (!str) return "";
        return str.toLowerCase()
            .replace(/[أإآ]/g, 'ا')
            .replace(/ة/g, 'ه')
            .replace(/ى/g, 'ي')
            .replace(/u/g, 'o') // معالجة اختلاف الكتابة الإنجليزية (u vs o)
            .replace(/e/g, 'a') // معالجة اختلاف (e vs a) مثل Ahmed/Ahmad
            .replace(/\s+/g, '') // إزالة المسافات للمقارنة المتصلة
            .trim();
    };

    // دالة لحساب "تقارب" الكلمات (Levenshtein Distance) لتعويض نقص الحروف
    const isFuzzyMatch = (s1, s2) => {
        const n1 = normalize(s1);
        const n2 = normalize(s2);
        if (n1 === n2 || n1.includes(n2) || n2.includes(n1)) return true;
        
        // إذا كان الفرق حرفاً واحداً أو اثنين (حسب طول الكلمة) نعتبرها متطابقة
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
        return distance(n1, n2) <= 2; // السماح بخطأ في حرفين كحد أقصى
    };

    try {
        // --- 3. البحث في قاعدة البيانات (المرحلة الأولى: المبلغ) ---
        const querySnapshot = await db.collection('Orders')
            .where('TotalAmount', '==', amountFromBank)
            .where('Status', '==', 'pendingPayment')
            .get();

        // الحالة 1: لا يوجد أي طلب بهذا المبلغ (فشل وجود مستند)
        if (querySnapshot.empty) {
            console.log("⚠️ المبلغ غير موجود في الطلبات المعلقة");
            await db.collection('UnmatchedPayments').add({
                rawText: text,
                amount: amountFromBank,
                senderFromBank: extractedName,
                reason: "Amount not found in pending orders",
                createdAt: admin.firestore.FieldValue.serverTimestamp()
            });
            return { success: false, message: "No matching order amount" };
        }

        let finalOrder = null;
        let matchReason = "";
        // الحالة 2: يوجد طلب واحد فقط (تطابق فريد)
        if (querySnapshot.size === 1) {
            // حتى لو الاسم مختلف (عربي/إنجليزي)، المبلغ الفريد كافٍ للتفعيل
            finalOrder = querySnapshot.docs[0];
            matchReason = "تطابق فريد بالمبلغ";
            console.log("✅ تم التطابق بناءً على المبلغ الفريد");
        } 
        // الحالة 3: يوجد أكثر من طلب بنفس المبلغ (نحتاج تمييز بالاسم)
        else {
            for (const doc of querySnapshot.docs) {
                const dbName = doc.data().SenderName;
                if (isFuzzyMatch(dbName, extractedName)) {
                    finalOrder = doc;
                    matchReason = "تطابق ذكي بالاسم والمبلغ";
                    console.log("✅ تم التطابق الذكي بالاسم والمبلغ");
                    break;
                }
            }
        }

        // --- 4. تنفيذ النتيجة النهائية ---
        if (finalOrder) {
            const orderData = finalOrder.data();
            const orderId = orderDoc.id;
            // تحديث الطلب
            await finalOrder.ref.update({
                Status: 'pending',
                automated: true,
                verifiedAt: admin.firestore.FieldValue.serverTimestamp(),
                matchReason: matchReason,
                bankRawText: text
            });

            // تحديث سجل المعاملات للمستخدم
            const transactionRef = db.collection('User').doc(orderData.UserId).collection('Transactions').doc(finalOrder.id);
            await transactionRef.update({
                status: 'completed',
                completedAt: admin.firestore.FieldValue.serverTimestamp(),
                note: "تأكيد آلي"
            });

             // ج) جلب Token الزبون وإرسال إشعار FCM
            const userId = orderData.UserId;
            const userDoc = await db.collection('User').doc(userId).get();
            const fcmToken = userDoc.data()?.fcmToken;

            if (fcmToken) {
                const message = {
                    token: fcmToken,
                    notification: {
                        title: "تم تأكيد الدفع بنجاح ✅",
                        body: `شكراً لك! استلمنا مبلغ ${amountFromBank} شيكل، وطلبك رقم #${orderId} قيد التنفيذ الآن.`
                    },
                    data: { 
                        type: "order_update", 
                        orderId: orderId,
                        status: "processing"
                    },
                    android: {
                        priority: "high",
                        notification: {
                            channelId: "high_importance_channel",
                            defaultSound: true,
                            defaultVibrateTimings: true,
                        }
                    },
                    apns: {
                        payload: {
                            aps: {
                                alert: {
                                    title: "تم تأكيد الدفع بنجاح ✅",
                                    body: `طلبك رقم #${orderId} قيد المراجعة الآن.`
                                },
                                sound: "default",
                                badge: 1
                            }
                        }
                    }
                };

                await admin.messaging().send(message)
                    .then((res) => console.log('✅ FCM Sent:', res))
                    .catch((err) => console.error('❌ FCM Error:', err));
            }

            return { success: true, message: "Order processed successfully" };
        } else {
            // الحالة 4: تكرار المبالغ وفشل مطابقة الأسماء تماماً
            await db.collection('UnmatchedPayments').add({
                rawText: text,
                amount: amountFromBank,
                senderFromBank: extractedName,
                reason: "تعدد الطلبات مع اختلاف كبير في الأسماء",
                createdAt: admin.firestore.FieldValue.serverTimestamp()
            });
            return { success: false, message: "Ambiguous match - logged for review" };
        }

    } catch (error) {
        console.error("❌ خطأ داخلي:", error);
        return { success: false, error: error.message };
    }
});



exports.processBankNotification = onCall(async (request) => {
    // في الإصدار الحديث v2، البيانات موجودة داخل request.data
    const text = request.data.text || "";
    const db = admin.firestore();

    // 1. تحليل النص لاستخراج الاسم والمبلغ
    const nameMatch = text.match(/لصديق:\s*(.*?)\s*-/);
    const amountMatch = text.match(/بمبلغ\s*([\d.]+)/);

    if (!nameMatch || !amountMatch) {
        return { success: false, error: "Invalid format" };
    }

    const senderNameFromBank = nameMatch[1].trim();
    const amountFromBank = parseFloat(amountMatch[1]);

    try {
        // 2. البحث عن الطلب المطابق (يجب أن يكون الاسم والمبلغ متطابقين والحالة pending)
        const querySnapshot = await db.collection('Orders')
            .where('SenderName', '==', senderNameFromBank)
            .where('TotalAmount', '==', amountFromBank)
            .where('Status', '==', 'pendingPayment')
            .limit(1)
            .get();

        if (!querySnapshot.empty) {
            const orderDoc = querySnapshot.docs[0];
            const orderData = orderDoc.data();
            const orderId = orderDoc.id;
            const userId = orderData.UserId; // تأكد من مطابقة اسم الحقل في Firestore

            // أ) تحديث حالة الطلب
            await orderDoc.ref.update({
                Status: 'pending',
                PaymentMethod: 'PalPay_Auto',
                verifiedAt: admin.firestore.FieldValue.serverTimestamp(),
                automated: true
            });

            // 2. تحديث المعاملة المالية الموجودة مسبقاً (التي أنشأتها الدالة الأولى)
           const userRef = admin.firestore().collection('User').doc(userId);
           const transactionRef = userRef.collection('Transactions').doc(orderId);
           await transactionRef.update({
            status: 'completed',
            completedAt: admin.firestore.FieldValue.serverTimestamp(),
            description: `تم التأكيد آلياً - طلب #${orderId}`
            });


            // ج) جلب Token الزبون وإرسال إشعار FCM
            const userDoc = await db.collection('User').doc(userId).get();
            const fcmToken = userDoc.data()?.fcmToken;

            if (fcmToken) {
                const message = {
                    token: fcmToken,
                    notification: {
                        title: "تم تأكيد الدفع بنجاح ✅",
                        body: `شكراً لك! استلمنا مبلغ ${amountFromBank} شيكل، وطلبك رقم #${orderId} قيد التنفيذ الآن.`
                    },
                    data: { 
                        type: "order_update", 
                        orderId: orderId,
                        status: "processing"
                    },
                    android: {
                        priority: "high",
                        notification: {
                            channelId: "high_importance_channel",
                            defaultSound: true,
                            defaultVibrateTimings: true,
                        }
                    },
                    apns: {
                        payload: {
                            aps: {
                                alert: {
                                    title: "تم تأكيد الدفع بنجاح ✅",
                                    body: `طلبك رقم #${orderId} قيد المراجعة الآن.`
                                },
                                sound: "default",
                                badge: 1
                            }
                        }
                    }
                };

                await admin.messaging().send(message)
                    .then((res) => console.log('✅ FCM Sent:', res))
                    .catch((err) => console.error('❌ FCM Error:', err));
            }

            return { success: true, message: "Order activated and notification sent" };

        } else {
            // د) في حال تعذر العثور على طلب: تسجيل العملية للمراجعة اليدوية
            const unmatchedRef = db.collection('UnmatchedPayments').doc();
            await unmatchedRef.set({
                id: unmatchedRef.id,
                amount: amountFromBank,
                senderName: senderNameFromBank,
                status: 'manual_check_required',
                date: admin.firestore.FieldValue.serverTimestamp(),
                rawText: text,
                description: "وصلت حوالة ولكن لم يتم العثور على طلب مطابق (pending_payment) بنفس الاسم والمبلغ"
            });

            return { success: false, message: "Logged as unmatched for manual review" };
        }

    } catch (error) {
        console.error("Critical Error:", error);
        return { success: false, error: error.message };
    }
});

*/



/////////////////


/*


/*
class NotificationReceiver : NotificationListenerService() {

    private lateinit var functions: FirebaseFunctions

    override fun onCreate() {
        super.onCreate()
        functions = Firebase.functions("us-central1") // تأكد من مطابقة المنطقة التي رفعت عليها الدالة
    }

override fun onNotificationPosted(sbn: StatusBarNotification) {
    val packageName = sbn.packageName
    
    // إضافة تطبيق بنك فلسطين (PalPay) للقائمة
    val targetPackages = listOf(
        "com.pcnc.wallet", // محفظة PalPay
        "com.pcnc.bop",    // تطبيق بنك فلسطين (PalPay الجديد)
        "ps.Jawwal.JawwalPayNewPlus", // Jawwal Pay الجديد    )

    if (targetPackages.contains(packageName)) {
        val extras = sbn.notification.extras
        val title = extras.getString("android.title") ?: ""
        val text = extras.getString("android.text") ?: ""
        
        // بعض تطبيقات البنوك تضع التفاصيل في الـ BigText (النص الموسع)
        val bigText = extras.getCharSequence("android.bigText")?.toString() ?: ""
        
        // دمج كل النصوص لضمان عدم ضياع أي معلومة (اسم المرسل أو المبلغ)
        val fullInfo = "$title $text $bigText".trim()

        if (fullInfo.isNotEmpty()) {
            Log.d("SCANNER", "تم التقاط إشعار من $packageName: $fullInfo")
            callFirebaseFunction(fullInfo)
        }
    }
}


    private fun callFirebaseFunction(notificationText: String) {
        // تجهيز البيانات لإرسالها للدالة
        val data = hashMapOf(
            "text" to notificationText
        )

        functions
            .getHttpsCallable("processBankNotification")
            .call(data)
            .addOnSuccessListener { result ->
                // الدالة ترجع success: true أو false
                val response = result.data as? Map<*, *>
                Log.d("SCANNER", "✅ استجابة السيرفر: ${response?.get("message")}")
            }
            .addOnFailureListener { e ->
                Log.e("SCANNER", "❌ فشل الاتصال بالدالة: ${e.message}")
            }
    }
}*/

/*override fun onNotificationPosted(sbn: StatusBarNotification) {
        val packageName = sbn.packageName
        
        // تطبيقات PalPay وبنك فلسطين
        if (packageName == "com.pcnc.wallet" || packageName == "com.bop.mobile") {
            
            val extras = sbn.notification.extras
            val title = extras.getString("android.title") ?: ""
            val text = extras.getString("android.text") ?: ""
            
            // دمج العنوان والنص لضمان التقاط كافة البيانات
            val fullNotificationText = "$title $text"

            Log.d("SCANNER", "محاولة إرسال الإشعار للتحليل: $fullNotificationText")
            
            callFirebaseFunction(fullNotificationText)
        }
    }*/



/*import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.util.Log
import android.os.Bundle

class NotificationReceiver : NotificationListenerService() {

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        val packageName = sbn.packageName
        
        // سنركز فقط على تطبيقات البنك لتقليل الضجيج في الـ Log
        if (packageName == "com.pcnc.wallet" || packageName == "com.bop.mobile") {
            
            Log.d("SCANNER", "========== بداية تحليل إشعار جديد ==========")
            Log.d("SCANNER", "اسم الحزمة (Package): $packageName")

            val extras = sbn.notification.extras
            
            // 1. طباعة البيانات الأساسية الظاهرة
            val title = extras.getString("android.title")
            val text = extras.getString("android.text")
            val bigText = extras.getCharSequence("android.bigText")
            
            Log.d("SCANNER", "العنوان (Title): $title")
            Log.d("SCANNER", "النص (Text): $text")
            Log.d("SCANNER", "النص الموسع (BigText): $bigText")

            // 2. تفتيش جميع البيانات المخفية (Bundle Keys)
            Log.d("SCANNER", "--- فحص البيانات المخفية (Extras) ---")
            val keys = extras.keySet()
            for (key in keys) {
                val value = extras.get(key)
                Log.d("SCANNER", "المفتاح: [$key] | القيمة: [$value]")
            }
            
            
            Log.d("SCANNER", "========== نهاية التحليل ==========")
        }
    }
}*/
*/
