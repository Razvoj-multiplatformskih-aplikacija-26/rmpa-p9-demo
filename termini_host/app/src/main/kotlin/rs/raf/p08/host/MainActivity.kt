package rs.raf.p08.host

import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.Gravity
import android.widget.Button
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.FlutterEngineGroup
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel

/**
 * Nativna aplikacija koja otvara Flutter ekran (add-to-app).
 * Režim dolazi iz `adb shell am start ... --es mode <režim>`: nativni, nov, kesiran i grupa mere
 * vreme do prvog frejma, ugradjen otvara FlutterView, poruka šalje poruku Dartu. Bez režima ekran čeka dodir.
 */
class MainActivity : Activity() {
    private val androidGreen = Color.parseColor("#3DDC84")
    private val ink = Color.parseColor("#073042")

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(nativeScreen())
        val mode = intent.getStringExtra("mode")
        TimedFlutterActivity.mode = mode ?: "dugme"
        when (mode) {
            null -> warm()
            "ugradjen" -> {
                warm()
                later { open { Intent(this, EmbeddedActivity::class.java) } }
            }
            "poruka" -> {
                warm()
                later {
                    val engine = FlutterEngineCache.getInstance().get("termini")!!
                    MethodChannel(engine.dartExecutor.binaryMessenger, "termini").invokeMethod("izaberi", "Petak 20:00")
                }
            }
            "nativni" -> later { open { Intent(this, NativeTimedActivity::class.java) } }
            "nov" -> later { open { TimedFlutterActivity.withNewEngine().build(this) } }
            "kesiran" -> {
                warm()
                later { open { TimedFlutterActivity.withCachedEngine("termini").build(this) } }
            }
            "grupa" -> {
                val group = FlutterEngineGroup(this)
                FlutterEngineCache.getInstance().put("prvi", group.createAndRunDefaultEngine(this))
                later {
                    open {
                        FlutterEngineCache.getInstance().put("drugi", group.createAndRunDefaultEngine(this))
                        TimedFlutterActivity.withCachedEngine("drugi").build(this)
                    }
                }
            }
        }
    }

    /** Ceo ekran je Android View: okvir u boji Androida i oznaka jezika na vrhu. */
    private fun nativeScreen(): FrameLayout {
        val dp = resources.displayMetrics.density
        val badge = TextView(this).apply {
            text = "NATIVNI EKRAN  ·  Kotlin  ·  Android View"
            setTextColor(ink)
            textSize = 15f
            typeface = Typeface.DEFAULT_BOLD
            letterSpacing = 0.04f
            setBackgroundColor(androidGreen)
            setPadding((16 * dp).toInt(), (10 * dp).toInt(), (16 * dp).toInt(), (10 * dp).toInt())
        }
        val title = TextView(this).apply {
            text = "Restoran"
            setTextColor(ink)
            textSize = 30f
            typeface = Typeface.create("sans-serif", Typeface.BOLD)
            setPadding(0, (28 * dp).toInt(), 0, (8 * dp).toInt())
        }
        val body = TextView(this).apply {
            text = "Ovaj ekran je napisan u Kotlinu, od Android komponenti (TextView, Button). " +
                "Dugme otvara ekran napisan u Flutteru."
            setTextColor(Color.DKGRAY)
            textSize = 17f
            setLineSpacing(0f, 1.2f)
        }
        val button = Button(this).apply {
            text = "Slobodni termini  →  Flutter"
            isAllCaps = false
            textSize = 17f
            setOnClickListener {
                open { TimedFlutterActivity.withCachedEngine("termini").build(this@MainActivity) }
            }
        }
        val embedded = Button(this).apply {
            text = "Termini u ovom ekranu  →  FlutterView"
            isAllCaps = false
            textSize = 17f
            setOnClickListener { open { Intent(this@MainActivity, EmbeddedActivity::class.java) } }
        }
        val content = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding((20 * dp).toInt(), 0, (20 * dp).toInt(), (20 * dp).toInt())
            addView(title)
            addView(body)
            addView(button, LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT,
            ).apply { topMargin = (28 * dp).toInt() })
            addView(embedded, LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT,
            ).apply { topMargin = (8 * dp).toInt() })
        }
        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            background = GradientDrawable().apply {
                setColor(Color.WHITE)
                setStroke((5 * dp).toInt(), androidGreen)
                cornerRadius = 14 * dp
            }
            clipToOutline = true
            addView(badge)
            addView(content)
        }
        return FrameLayout(this).apply {
            setBackgroundColor(Color.parseColor("#EEF5F0"))
            setPadding((16 * dp).toInt(), (56 * dp).toInt(), (16 * dp).toInt(), (16 * dp).toInt())
            addView(card, FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.WRAP_CONTENT, Gravity.TOP,
            ))
        }
    }

    private fun warm() {
        if (FlutterEngineCache.getInstance().contains("termini")) return
        val engine = FlutterEngine(this)
        engine.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint.createDefault())
        FlutterEngineCache.getInstance().put("termini", engine)
    }

    private fun later(block: () -> Unit) = Handler(Looper.getMainLooper()).postDelayed(block, 3000)

    private fun open(intent: () -> Intent) {
        TimedFlutterActivity.startedAt = SystemClock.elapsedRealtimeNanos()
        startActivity(intent())
    }
}
