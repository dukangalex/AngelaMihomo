package app.angelamihomo.plugins

import android.content.Context
import android.content.Intent
import app.angelamihomo.GlobalState

/**
 * T438: broadcast control trial — the native half.
 *
 * The receiver (BroadcastControlReceiver, exported so adb and
 * other apps can address it explicitly) accepts four actions
 * in the app's own namespace. Nothing reaches Dart unless
 * the persisted gate is on: the gate is the settings switch,
 * mirrored here by the Dart side through the app channel
 * (AppPlugin's setBroadcastControlEnabled), default off. The
 * receiver checks it before anything else, so a disabled
 * install ignores broadcasts even when the process is not
 * running.
 *
 * Delivery mirrors the home-widget mechanism: engine up →
 * straight to Dart over the app channel; engine down → the
 * action is stashed and the activity launched, whose intent
 * handling re-enters through [handleIntent]; Dart consumes
 * any stash after init (consumeBroadcastControlAction).
 */
object BroadcastControl {
    private const val PREFS = "broadcast_control"
    private const val KEY_ENABLED = "enabled"
    const val EXTRA_ACTION = "app.angelamihomo.broadcast_control.action"

    const val ACTION_PROXY_START = "app.angelamihomo.action.PROXY_START"
    const val ACTION_PROXY_STOP = "app.angelamihomo.action.PROXY_STOP"
    const val ACTION_PROXY_TOGGLE = "app.angelamihomo.action.PROXY_TOGGLE"
    const val ACTION_SUBSCRIPTION_UPDATE = "app.angelamihomo.action.SUBSCRIPTION_UPDATE"

    private val SHORT_NAMES = mapOf(
        ACTION_PROXY_START to "PROXY_START",
        ACTION_PROXY_STOP to "PROXY_STOP",
        ACTION_PROXY_TOGGLE to "PROXY_TOGGLE",
        ACTION_SUBSCRIPTION_UPDATE to "SUBSCRIPTION_UPDATE",
    )

    @Volatile
    private var pendingAction: String? = null

    fun shortName(action: String?): String? = SHORT_NAMES[action]

    fun isEnabled(context: Context): Boolean =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getBoolean(KEY_ENABLED, false)

    fun setEnabled(context: Context, value: Boolean) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putBoolean(KEY_ENABLED, value)
            .apply()
    }

    private fun notifyDart(action: String): Boolean {
        val plugin = GlobalState.flutterEngine?.plugins?.get(AppPlugin::class.java)
            as? AppPlugin ?: return false
        return plugin.invokeBroadcastControl(action)
    }

    fun dispatch(context: Context, action: String) {
        if (notifyDart(action)) return
        pendingAction = action
        val intent = context.packageManager
            .getLaunchIntentForPackage(context.packageName)?.apply {
                addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_CLEAR_TOP or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP,
                )
                putExtra(EXTRA_ACTION, action)
            }
        if (intent != null) context.startActivity(intent)
    }

    fun handleIntent(intent: Intent?) {
        val action = intent?.getStringExtra(EXTRA_ACTION) ?: return
        intent.removeExtra(EXTRA_ACTION)
        if (notifyDart(action)) {
            if (pendingAction == action) pendingAction = null
            return
        }
        pendingAction = action
    }

    fun consumePendingAction(): String? {
        val action = pendingAction
        pendingAction = null
        return action
    }
}
