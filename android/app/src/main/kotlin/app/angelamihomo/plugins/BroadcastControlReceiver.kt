package app.angelamihomo.plugins

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * T438: the broadcast control trial's entry point. Exported
 * (see the manifest) so explicit broadcasts — in practice
 * `adb shell am broadcast` — can address it; the settings
 * gate inside BroadcastControl is what keeps a default
 * install inert: off means the broadcast is logged and
 * dropped here, before any app code runs.
 */
class BroadcastControlReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val action = BroadcastControl.shortName(intent?.action) ?: return
        if (!BroadcastControl.isEnabled(context)) {
            Log.i(TAG, "broadcast control is off, ignoring $action")
            return
        }
        BroadcastControl.dispatch(context, action)
    }

    companion object {
        private const val TAG = "BroadcastControlReceiver"
    }
}
