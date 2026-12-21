package com.dalin.nutrition

import android.app.Activity
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.view.Gravity
import android.view.ViewGroup
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

/**
 * Displays Dalin's Health Connect privacy rationale when users tap the privacy
 * policy link from the Android Health Connect permissions screen.
 */
class PermissionsRationaleActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val density = resources.displayMetrics.density
        fun dp(value: Int): Int = (value * density).toInt()

        val root = ScrollView(this).apply {
            setBackgroundColor(Color.parseColor("#0D0F0E"))
            isFillViewport = true
        }

        val container = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(24), dp(48), dp(24), dp(32))
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT,
            )
        }

        val title = TextView(this).apply {
            text = "خصوصية بيانات الخطوات في دالين"
            setTextColor(Color.parseColor("#F3F5F4"))
            textSize = 22f
            setTypeface(typeface, Typeface.BOLD)
            gravity = Gravity.START
        }

        val bodyAr = TextView(this).apply {
            text =
                "يقرأ تطبيق دالين فقط عدد الخطوات، المسافة بالكيلومتر، السعرات النشطة، ساعات النوم، وآخر وزن مسجّل " +
                "من Health Connect (المربوط مع Samsung Health أو Google Fit) لعرض نفس الأرقام بدقة داخل يومك.\n\n" +
                "• جميع بياناتك تُحفظ محلياً على جهازك فقط.\n" +
                "• لا يتم إرسال أو بيع أو مشاركة بياناتك الصحية مع أي طرف ثالث.\n" +
                "• يمكنك إلغاء الصلاحية في أي وقت من إعدادات Health Connect."
            setTextColor(Color.parseColor("#A5B0AA"))
            textSize = 15f
            setLineSpacing(dp(4).toFloat(), 1.0f)
            setPadding(0, dp(16), 0, dp(20))
        }

        val bodyEn = TextView(this).apply {
            text =
                "Dalin reads only daily steps, distance, active calories burned, sleep duration, and latest body weight " +
                "from Health Connect (synced from Samsung Health or Google Fit) so your numbers stay 100% consistent.\n\n" +
                "• All data stays stored locally on your device.\n" +
                "• Your health data is never sold or shared with third parties.\n" +
                "• You can revoke permissions anytime in Health Connect settings."
            setTextColor(Color.parseColor("#78837E"))
            textSize = 13f
            setLineSpacing(dp(3).toFloat(), 1.0f)
            setPadding(0, 0, 0, dp(28))
        }

        val closeBg = GradientDrawable().apply {
            setColor(Color.parseColor("#C4F553"))
            cornerRadius = dp(14).toFloat()
        }

        val closeButton = Button(this).apply {
            text = "حسناً · OK"
            setTextColor(Color.parseColor("#0D0F0E"))
            textSize = 15f
            setTypeface(typeface, Typeface.BOLD)
            background = closeBg
            setPadding(dp(20), dp(14), dp(20), dp(14))
            setOnClickListener { finish() }
        }

        container.addView(title)
        container.addView(bodyAr)
        container.addView(bodyEn)
        container.addView(closeButton)
        root.addView(container)

        setContentView(root)
    }
}
