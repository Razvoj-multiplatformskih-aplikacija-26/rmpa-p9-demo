package rs.raf.p08.host

import android.app.Activity
import android.os.Bundle
import android.util.Log
import android.view.ViewTreeObserver
import android.widget.TextView

/** Nativni ekran za poređenje: vreme od startActivity do prvog iscrtavanja. */
class NativeTimedActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val view = TextView(this).apply { text = "Termini (nativno)"; textSize = 24f }
        setContentView(view)
        view.viewTreeObserver.addOnDrawListener(object : ViewTreeObserver.OnDrawListener {
            var done = false
            override fun onDraw() {
                if (done) return
                done = true
                Log.i("P8DEMO3", "nativni | prvi frejm posle %.1f ms".format(TimedFlutterActivity.since()))
            }
        })
    }
}
