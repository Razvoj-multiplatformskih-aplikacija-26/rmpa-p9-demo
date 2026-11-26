package rs.raf.p08.host

import android.os.Bundle
import android.os.SystemClock
import android.util.Log
import io.flutter.embedding.android.FlutterActivity

/** Flutter ekran koji beleži vreme od startActivity u nativnoj aplikaciji do prvog Flutter frejma. */
class TimedFlutterActivity : FlutterActivity() {
    companion object {
        var startedAt = 0L
        var mode = ""

        fun since() = (SystemClock.elapsedRealtimeNanos() - startedAt) / 1_000_000.0
        fun withNewEngine() = NewEngineIntentBuilder(TimedFlutterActivity::class.java)
        fun withCachedEngine(id: String) = CachedEngineIntentBuilder(TimedFlutterActivity::class.java, id)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        Log.i("P8DEMO3", "$mode | onCreate posle %.1f ms".format(since()))
        super.onCreate(savedInstanceState)
    }

    override fun onResume() {
        super.onResume()
        Log.i("P8DEMO3", "$mode | onResume posle %.1f ms".format(since()))
    }

    override fun onFlutterUiDisplayed() {
        super.onFlutterUiDisplayed()
        Log.i("P8DEMO3", "$mode | prvi Flutter frejm posle %.1f ms".format(since()))
    }
}
