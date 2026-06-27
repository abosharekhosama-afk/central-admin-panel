
package com.example.admin_store_app


import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.util.Log
import android.widget.Toast
import android.os.Handler
import android.os.Looper
import com.google.firebase.functions.FirebaseFunctions
import com.google.firebase.functions.ktx.functions
import com.google.firebase.ktx.Firebase

class NotificationReceiver : NotificationListenerService() {

    private lateinit var functions: FirebaseFunctions

    override fun onCreate() {
        super.onCreate()
        functions = Firebase.functions("us-central1")
    }

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        val packageName = sbn.packageName
        
        val targetPackages = listOf(
            "com.pcnc.wallet", 
            "com.pcnc.bop",    
            "ps.Jawwal.JawwalPayNewPlus",
            "com.example.stors_admin_panel"
        )

        if (targetPackages.contains(packageName)) {
            val extras = sbn.notification.extras
            val title = extras.getString("android.title") ?: "بدون عنوان"
            val text = extras.getString("android.text") ?: "بدون نص"
            val bigText = extras.getCharSequence("android.bigText")?.toString() ?: ""
            
            val fullInfo = "📦 App: $packageName\n📌 Title: $title\n📝 Text: $text\n🔍 BigText: $bigText"
             Log.d("SCANNER", "========== بداية تحليل إشعار جديد ==========")
            Log.d("SCANNER", "اسم الحزمة (Package): $packageName")

            
            // 1. طباعة البيانات الأساسية الظاهرة
            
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
            // إظهار التنبيه على الشاشة فوراً (Toast)
            showToastOnUIThread(fullInfo)

            Log.d("SCANNER", "Captured: $fullInfo")
            
            // إرسال النص الصافي للدالة للتحليل
            callFirebaseFunction("$title $text $bigText")
        }
    }

    // دالة لعرض التوست من خيط الواجهة الرئيسي
    private fun showToastOnUIThread(message: String) {
        Handler(Looper.getMainLooper()).post {
            // تكرار التوست مرتين ليظل ظاهراً لفترة أطول لتتمكن من قراءته أو تصويره
            Toast.makeText(applicationContext, message, Toast.LENGTH_LONG).show()
        }
    }

    private fun callFirebaseFunction(notificationText: String) {
        val data = hashMapOf("text" to notificationText)
        functions
            .getHttpsCallable("processBankNotification")
            .call(data)
            .addOnSuccessListener { result ->
                val response = result.data as? Map<*, *>
                Log.d("SCANNER", "✅ Server Response: ${response?.get("message")}")
            }
            .addOnFailureListener { e ->
                Log.e("SCANNER", "❌ Connection Failed: ${e.message}")
            }
    }
}













