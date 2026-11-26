package rs.raf.p08.host

import android.app.Activity
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView
import io.flutter.embedding.android.FlutterTextureView
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.FlutterEngineCache

/** Nativni ekran (Kotlin, Android View) koji u donjem delu prikazuje Flutter sadržaj (FlutterView). */
class EmbeddedActivity : Activity() {
    private lateinit var flutterView: FlutterView
    private val engine get() = FlutterEngineCache.getInstance().get("termini")!!

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val dp = resources.displayMetrics.density
        val green = Color.parseColor("#3DDC84")
        val ink = Color.parseColor("#073042")
        val badge = TextView(this).apply {
            text = "NATIVNI EKRAN  ·  Kotlin  ·  Android View"
            setTextColor(ink); textSize = 15f; typeface = Typeface.DEFAULT_BOLD; letterSpacing = 0.04f
            setBackgroundColor(green)
            setPadding((16 * dp).toInt(), (10 * dp).toInt(), (16 * dp).toInt(), (10 * dp).toInt())
        }
        val title = TextView(this).apply {
            text = "Restoran"; setTextColor(ink); textSize = 26f; typeface = Typeface.DEFAULT_BOLD
            setPadding((20 * dp).toInt(), (16 * dp).toInt(), (20 * dp).toInt(), (4 * dp).toInt())
        }
        val body = TextView(this).apply {
            text = "Zaglavlje je u Kotlinu. Ispod je FlutterView: deo ovog ekrana koji crta Flutter."
            setTextColor(Color.DKGRAY); textSize = 16f
            setPadding((20 * dp).toInt(), 0, (20 * dp).toInt(), (12 * dp).toInt())
        }
        flutterView = FlutterView(this, FlutterTextureView(this))
        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            background = GradientDrawable().apply {
                setColor(Color.WHITE); setStroke((5 * dp).toInt(), green); cornerRadius = 14 * dp
            }
            clipToOutline = true
            val pad = (5 * dp).toInt()
            setPadding(pad, 0, pad, pad)
            addView(badge)
            addView(title)
            addView(body)
            addView(flutterView, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f))
        }
        setContentView(FrameLayout(this).apply {
            setBackgroundColor(Color.parseColor("#EEF5F0"))
            setPadding((16 * dp).toInt(), (56 * dp).toInt(), (16 * dp).toInt(), (40 * dp).toInt())
            addView(card)
        })
        flutterView.attachToFlutterEngine(engine)
    }

    override fun onResume() {
        super.onResume()
        engine.lifecycleChannel.appIsResumed()
    }

    override fun onPause() {
        super.onPause()
        engine.lifecycleChannel.appIsInactive()
    }

    override fun onDestroy() {
        flutterView.detachFromFlutterEngine()
        super.onDestroy()
    }
}
