package app.angelamihomo.plugins

import android.Manifest
import android.app.Activity
import android.app.ActivityManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.ComponentInfo
import android.content.pm.PackageManager
import android.net.VpnService
import android.os.Build
import android.provider.Settings
import android.util.Base64
import android.widget.Toast
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import androidx.core.content.getSystemService
import androidx.core.content.pm.ShortcutInfoCompat
import androidx.core.content.pm.ShortcutManagerCompat
import androidx.core.graphics.drawable.IconCompat
import app.angelamihomo.AngelaMihomoApplication
import app.angelamihomo.GlobalState
import app.angelamihomo.R
import app.angelamihomo.extensions.awaitResult
import app.angelamihomo.extensions.getActionIntent
import app.angelamihomo.models.Package
import app.angelamihomo.widget.HomeWidgets
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.Result
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.async
import kotlinx.coroutines.awaitAll
import kotlinx.coroutines.cancel
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import java.io.File
import java.lang.ref.WeakReference
import java.security.cert.CertificateFactory
import java.security.cert.X509Certificate
import java.util.concurrent.ConcurrentHashMap
import android.content.res.Configuration
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.wifi.WifiManager
import android.net.Uri
import java.net.InetAddress
import java.net.InetSocketAddress
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.Drawable

class AppPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware {

    private var activityRef: WeakReference<Activity>? = null
    private var cachedTaskId: Int? = null
    private lateinit var channel: MethodChannel
    private lateinit var scope: CoroutineScope
    private var vpnCallBack: ((Boolean) -> Unit)? = null
    private var scenePermissionResult: Result? = null
    @Volatile
    private var packages: List<Package> = emptyList()
    private val packagesMutex = Mutex()
    private val chinaPackageCache = ConcurrentHashMap<String, Boolean>()

    private val iconCacheDir by lazy {
        File(AngelaMihomoApplication.getAppContext().cacheDir, "app_icons").apply {
            if (!exists()) mkdirs()
        }
    }

    companion object {
        private const val ICON_SIZE_DP = 48
        private const val VPN_PERMISSION_REQUEST_CODE = 1001
        private const val NOTIFICATION_PERMISSION_REQUEST_CODE = 1002
        private const val SCENE_PERMISSION_REQUEST_CODE = 1003
        private const val CACHE_MAX_FILES = 500
        private const val PNG_MAGIC_SIZE = 8

        private val SKIP_PREFIX_LIST = listOf(
            "com.google", "com.android.chrome", "com.android.vending", "com.facebook",
            "com.instagram", "com.whatsapp", "com.twitter", "com.linkedin", "com.snapchat",
            "com.amazon", "com.microsoft", "com.apple", "com.dropbox", "com.mozilla",
            "com.brave", "com.duckduckgo", "com.vivaldi", "com.kiwibrowser",
            "org.torproject.torbrowser", "com.opera.browser", "com.lemon.browser",
            "net.waterfox", "ch.protonmail", "org.thoughtcrime.securesms", "org.telegram",
            "com.surfshark", "com.netflix", "com.spotify", "tv.twitch", "com.hulu",
            "com.disney", "com.hbo", "com.primevideo", "com.zhiliaoapp.musically",
            "com.nytimes", "bbc.mobile", "com.wsj", "com.bloomberg", "com.medium",
            "com.quora", "com.github", "io.github", "com.slack", "com.notion", "us.zoom",
            "com.discord", "com.reddit", "com.pinterest", "com.tumblr", "jp.naver.line",
            "com.skype", "com.box", "org.wikipedia", "com.gitlab", "com.openai",
            "com.valvesoftware", "com.roblox", "com.ea.gp", "com.ubisoft",
            "com.sogou.activity.src", "com.qihoo.browser", "com.qihoo.haosou",
            "com.liebao", "com.mx.browser", "com.browser2345", "com.ijinshan.browser",
            "com.quark.browser", "com.ylmf.androidclient", "mark.via", "com.xbrowser.play",
            "com.mycompany.app.soulbrowser", "com.hshentong.alook", "info.bmmk.mbrowser",
            "com.rainsee.browser", "com.liuzh.browser", "com.yuzhe.browser",
            "org.easyweb.browser", "any.browser", "us.spotco.fennec_dos",
            "app.grapheneos.vanadium", "org.ironfoxoss", "com.samsung.android.app.sbrowser",
            "com.mi.global.browser", "com.android.browser", "com.huawei.browser",
            "com.hihonor.browser", "com.heytap.browser", "com.coloros.browser",
            "com.oppo.browser", "com.vivo.browser", "com.bbk.browser", "com.meizu.browser",
            "com.meizu.mbrowser", "com.lenovo.browser", "com.zte.browser", "com.gionee.browser"
        )

        private val CHINA_APP_PREFIX_LIST = listOf(
            "com.tencent", "com.alibaba", "com.ali", "com.alipay", "com.taobao", "com.baidu",
            "com.iqiyi", "com.bytedance", "com.ss.android", "com.kuaishou", "com.smile.gifmaker",
            "com.xunmeng", "com.pinduoduo", "com.sankuai", "com.meituan", "com.jingdong",
            "com.jd", "tv.danmaku", "com.sina", "com.weibo", "com.sohu", "com.netease",
            "com.zhihu", "com.xingin", "com.huawei", "com.xiaomi", "com.miui", "com.oppo",
            "com.coloros", "com.oplus", "andes.oplus", "com.vivo", "com.bbk", "com.iqoo",
            "com.meizu", "com.flyme", "com.gionee", "cn.nubia", "com.zte", "com.lenovo",
            "com.oneplus", "com.qihoo", "com.360", "com.ijiami", "com.bangcle", "com.secneo",
            "com.kiwisec", "com.stub", "com.wrapper", "cn.securitystack", "com.mogosec",
            "com.secoen", "com.secshell", "com.umeng", "com.igexin", "cn.jpush", "cn.jiguang",
            "com.bugly", "com.mob", "cn.wps", "com.kingsoft", "com.xunlei", "com.unionpay",
            "com.cainiao", "com.sf", "com.sdu", "com.xiaojukeji", "com.autonavi", "com.amap",
            "com.chinamobile", "com.chinaunicom", "com.chinatelecom", "com.icbc", "com.ccb",
            "com.cmbchina", "com.mx", "com.qq", "app.eleven.com.fastfiletransfer",
            "org.localsend.localsend_app"
        )

        private val CHINA_APP_REGEX by lazy {
            ("(" + CHINA_APP_PREFIX_LIST.joinToString("|").replace(".", "\\.") + ").*").toRegex()
        }
    }

    private var isBlockNotification = false
    private var isActivityAttached = false

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "app")
        channel.setMethodCallHandler(this)
        scope.launch(Dispatchers.IO) { cleanIconCache() }
    }

    private fun createBitmapIcon(context: Context, resId: Int): IconCompat {
        val drawable = androidx.core.content.ContextCompat.getDrawable(context, resId)
            ?: return IconCompat.createWithResource(context, resId)
        val bitmap = android.graphics.Bitmap.createBitmap(
            if (drawable.intrinsicWidth <= 0) 108 else drawable.intrinsicWidth,
            if (drawable.intrinsicHeight <= 0) 108 else drawable.intrinsicHeight,
            android.graphics.Bitmap.Config.ARGB_8888
        )
        val canvas = android.graphics.Canvas(bitmap)
        drawable.setBounds(0, 0, canvas.width, canvas.height)
        drawable.draw(canvas)
        return IconCompat.createWithBitmap(bitmap)
    }

    private fun initShortcuts(labels: Map<*, *>) {
        val toggleShortcut = ShortcutInfoCompat.Builder(AngelaMihomoApplication.getAppContext(), "toggle")
            .setShortLabel(labels["toggle"]?.toString() ?: "Toggle")
            .setIcon(createBitmapIcon(AngelaMihomoApplication.getAppContext(), R.drawable.ic_shortcut_toggle))
            .setIntent(AngelaMihomoApplication.getAppContext().getActionIntent("CHANGE"))
            .build()

        val startShortcut = ShortcutInfoCompat.Builder(AngelaMihomoApplication.getAppContext(), "start")
            .setShortLabel(labels["start"]?.toString() ?: "Start")
            .setIcon(createBitmapIcon(AngelaMihomoApplication.getAppContext(), R.drawable.ic_shortcut_start))
            .setIntent(AngelaMihomoApplication.getAppContext().getActionIntent("START"))
            .build()

        val stopShortcut = ShortcutInfoCompat.Builder(AngelaMihomoApplication.getAppContext(), "stop")
            .setShortLabel(labels["stop"]?.toString() ?: "Stop")
            .setIcon(createBitmapIcon(AngelaMihomoApplication.getAppContext(), R.drawable.ic_shortcut_stop))
            .setIntent(AngelaMihomoApplication.getAppContext().getActionIntent("STOP"))
            .build()

        ShortcutManagerCompat.setDynamicShortcuts(
            AngelaMihomoApplication.getAppContext(), 
            listOf(startShortcut, stopShortcut, toggleShortcut)
        )
    }

    private fun isSystemInDarkMode(): Boolean {
        val nightModeFlags = AngelaMihomoApplication.getAppContext().resources.configuration.uiMode and
            Configuration.UI_MODE_NIGHT_MASK
        return nightModeFlags == Configuration.UI_MODE_NIGHT_YES
    }

    private fun isAndroidTV(): Boolean {
        val uiMode = AngelaMihomoApplication.getAppContext().resources.configuration.uiMode
        return (uiMode and Configuration.UI_MODE_TYPE_MASK) == Configuration.UI_MODE_TYPE_TELEVISION
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        scope.cancel()
    }

    private fun tip(message: String?) {
        if (GlobalState.flutterEngine == null) {
            Toast.makeText(AngelaMihomoApplication.getAppContext(), message, Toast.LENGTH_LONG).show()
        }
    }

    fun invokeHomeWidget(method: String, argument: Any): Boolean {
        if (!::channel.isInitialized) return false
        android.os.Handler(android.os.Looper.getMainLooper()).post {
            runCatching { channel.invokeMethod(method, argument) }
        }
        return true
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "updateHomeWidget" -> {
                val data = call.arguments as? String
                if (data != null) HomeWidgets.save(AngelaMihomoApplication.getAppContext(), data)
                result.success(null)
            }

            "hasHomeWidgets" -> {
                result.success(HomeWidgets.hasWidgets(AngelaMihomoApplication.getAppContext()))
            }

            "consumeHomeWidgetAction" -> {
                result.success(HomeWidgets.consumePendingAction())
            }

            "moveTaskToBack" -> {
                activityRef?.get()?.moveTaskToBack(true)
                result.success(true)
            }
            "notifyLowMemory" -> {
                GlobalState.notifyLowMemory()
                result.success(true)
            }
            "updateExcludeFromRecents" -> {
                updateExcludeFromRecents(call.argument<Boolean>("value"))
                result.success(true)
            }
            "initShortcuts" -> {
                val labels = call.arguments as? Map<String, String> ?: emptyMap()
                initShortcuts(labels)
                result.success(true)
            }
            "getPackages" -> scope.launch {
                val forceRefresh = call.argument<Boolean>("forceRefresh") ?: false
                runCatching { result.success(getPackagesToList(forceRefresh)) }
                    .onFailure { result.error("GET_PACKAGES_FAILED", it.message, null) }
            }
            "getChinaPackageNames" -> scope.launch {
                runCatching { result.success(getChinaPackageNamesList()) }
                    .onFailure { result.error("GET_CHINA_PACKAGES_FAILED", it.message, null) }
            }
            "getPackageIcon" -> scope.launch {
                val packageName = call.argument<String>("packageName")
                val forceRefresh = call.argument<Boolean>("forceRefresh") ?: false
                val icon = runCatching {
                    packageName?.let { 
                        getPackageIconBytes(it, forceRefresh) 
                    } ?: getDefaultIconBytes()
                }.getOrNull() ?: getDefaultIconBytes()
                result.success(icon)
            }
            "getConnectionOwnerPackage" -> {
                result.success(
                    getConnectionOwnerPackage(
                        protocol = call.argument<Int>("protocol") ?: -1,
                        sourceIp = call.argument<String>("sourceIp") ?: "",
                        sourcePort = call.argument<Int>("sourcePort") ?: 0,
                        destinationIp = call.argument<String>("destinationIp") ?: "",
                        destinationPort = call.argument<Int>("destinationPort") ?: 0,
                    ),
                )
            }
            "tip" -> {
                tip(call.argument<String>("message"))
                result.success(true)
            }
            "getSelfLastUpdateTime" -> {
                result.success(getSelfLastUpdateTime())
            }
            "isIgnoringBatteryOptimizations" -> {
                result.success(isIgnoringBatteryOptimizations())
            }
            "requestIgnoreBatteryOptimizations" -> {
                requestIgnoreBatteryOptimizations()
                result.success(true)
            }
            "setLauncherIcon" -> {
                setLauncherIcon(call.argument<Boolean>("useDarkIcon") ?: false)
                result.success(true)
            }
            "hasPackageListPermission" -> {
                result.success(hasPackageListPermission())
            }
            "requestPackageListPermission" -> {
                requestPackageListPermission()
                result.success(true)
            }
            "hasCameraPermission" -> {
                result.success(hasCameraPermission())
            }
            "openAppSettings" -> {
                openAppSettings()
                result.success(true)
            }
            "getSceneNetwork" -> {
                result.success(getSceneNetwork())
            }
            "requestScenePermission" -> {
                requestScenePermission(result)
            }
            "isAndroidTV" -> {
                result.success(isAndroidTV())
            }
            "openFcmDiagnostics" -> {
                result.success(openFcmDiagnostics())
            }
            "launchInstaller" -> {
                val path = call.argument<String>("path")
                if (path == null) {
                    result.error("INVALID_ARGUMENT", "launchInstaller: path is null", null)
                } else {
                    launchInstaller(path, result)
                }
            }
            else -> result.notImplemented()
        }
    }

    /**
     * T598: launches the system package installer for a downloaded
     * update APK. This lives on the app's own plugin on purpose: the
     * "app" MethodChannel is engine-scoped and MainActivity re-adds
     * this plugin (guarded) in configureFlutterEngine on every
     * Activity attach, so the handler survives Activity rebuilds for
     * the whole process lifetime. The third-party open_filex channel
     * did not — it cleared its handler on Activity detach and never
     * restored it, which is exactly the MissingPluginException the
     * in-app update flow hit in aged processes.
     *
     * ACTION_VIEW with the APK MIME type is used rather than
     * ACTION_INSTALL_PACKAGE: ACTION_VIEW is the documented,
     * OEM-supported route to the package installer (and the
     * unknown-sources consent flow on Android 8+), while
     * ACTION_INSTALL_PACKAGE is deprecated and ignored by several
     * OEM installers. The APK is exposed through the app's own
     * FileProvider (authority `${applicationId}.fileprovider`, see
     * AndroidManifest + res/xml/update_file_paths.xml) — NOT through
     * the `${applicationId}.files` DocumentsProvider, which serves
     * the documents UI and must not be reused for this.
     */
    private fun launchInstaller(path: String, result: Result) {
        try {
            val context = AngelaMihomoApplication.getAppContext()
            val file = File(path)
            if (!file.isFile) {
                result.error("FILE_NOT_FOUND", "Update package not found: $path", null)
                return
            }
            val uri = FileProvider.getUriForFile(
                context,
                "${context.packageName}.fileprovider",
                file,
            )
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                // Required when starting from the application context
                // (aged process, no live Activity); harmless otherwise.
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            val activity = activityRef?.get()
            if (activity != null) {
                activity.startActivity(intent)
            } else {
                context.startActivity(intent)
            }
            result.success(null)
        } catch (e: Exception) {
            result.error("INSTALLER_LAUNCH_FAILED", e.message ?: e.toString(), null)
        }
    }

    private fun openFcmDiagnostics(): Boolean {
        val context = AngelaMihomoApplication.getAppContext()
        val intent = Intent().apply {
            component = ComponentName("com.google.android.gms", "com.google.android.gms.gcm.GcmDiagnostics")
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        return runCatching {
            context.startActivity(intent)
            true
        }.getOrElse { false }
    }

    private fun updateExcludeFromRecents(value: Boolean?) {
        val am = AngelaMihomoApplication.getAppContext().getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
        val task = am?.appTasks?.firstOrNull { task ->
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                task.taskInfo.taskId == activityRef?.get()?.taskId
            } else {
                @Suppress("DEPRECATION")
                task.taskInfo.id == activityRef?.get()?.taskId
            }
        }

        when (value) {
            true -> task?.setExcludeFromRecents(value)
            false -> task?.setExcludeFromRecents(value)
            null -> task?.setExcludeFromRecents(false)
        }
    }

    private fun getIconSizePx(): Int {
        val density = AngelaMihomoApplication.getAppContext().resources.displayMetrics.density
        return (ICON_SIZE_DP * density).toInt().coerceAtLeast(1)
    }

    private fun drawableToPngBytes(drawable: Drawable, sizePx: Int): ByteArray {
        val bitmap = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, sizePx, sizePx)
        drawable.draw(canvas)
        return java.io.ByteArrayOutputStream().use { outputStream ->
            bitmap.compress(Bitmap.CompressFormat.PNG, 80, outputStream)
            bitmap.recycle()
            outputStream.toByteArray()
        }
    }

    private fun getDefaultIconBytes(): ByteArray? = runCatching {
        drawableToPngBytes(AngelaMihomoApplication.getAppContext().packageManager.defaultActivityIcon, getIconSizePx())
    }.getOrNull()

    private fun isPngBytes(bytes: ByteArray): Boolean {
        if (bytes.size < PNG_MAGIC_SIZE) return false
        val magic = byteArrayOf(0x89.toByte(), 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A)
        return bytes.take(PNG_MAGIC_SIZE).toByteArray().contentEquals(magic)
    }

    private suspend fun getPackageIconBytes(packageName: String, forceRefresh: Boolean = false): ByteArray? =
        withContext(Dispatchers.IO) {
            val pm = AngelaMihomoApplication.getAppContext().packageManager ?: return@withContext null
            runCatching {
                val packageInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    pm.getPackageInfo(packageName, PackageManager.PackageInfoFlags.of(0))
                } else {
                    pm.getPackageInfo(packageName, 0)
                }
                val lastUpdateTime = packageInfo?.lastUpdateTime ?: 0L
                val cacheKey = "${packageName}_${lastUpdateTime}"
                val cacheFile = File(iconCacheDir, cacheKey)

                if (forceRefresh && cacheFile.exists() && (System.currentTimeMillis() - lastUpdateTime) < 24 * 60 * 60 * 1000) {
                    cacheFile.delete()
                }

                if (cacheFile.exists() && cacheFile.length() > 0) {
                    val cachedBytes = cacheFile.readBytes()
                    if (isPngBytes(cachedBytes)) return@withContext cachedBytes
                    cacheFile.delete()
                }

                iconCacheDir.listFiles()?.forEach { if (it.name.startsWith("${packageName}_") && it.name != cacheKey) it.delete() }

                pm.getApplicationIcon(packageName)?.let { drawable ->
                    val bytes = drawableToPngBytes(drawable, getIconSizePx())
                    runCatching { cacheFile.writeBytes(bytes) }
                    return@withContext bytes
                }
            }
            null
        }

    private suspend fun getPackages(forceRefresh: Boolean = false): List<Package> = packagesMutex.withLock {
        if (!forceRefresh && packages.isNotEmpty()) return@withLock packages
        packages = withContext(Dispatchers.IO) { loadPackages() }
        packages
    }

    private suspend fun loadPackages(): List<Package> = coroutineScope {
        val pm = AngelaMihomoApplication.getAppContext().packageManager ?: return@coroutineScope emptyList()
        val selfPackageName = AngelaMihomoApplication.getAppContext().packageName
        val packageInfos = pm.getInstalledPackages(0)
        val chunkSize = packageInfos.size / Runtime.getRuntime().availableProcessors() + 1

        packageInfos.chunked(chunkSize).map { chunk ->
            async {
                chunk.mapNotNull { packageInfo ->
                    val packageName = packageInfo.packageName ?: return@mapNotNull null
                    if (packageName == selfPackageName) return@mapNotNull null
                    val appInfo = packageInfo.applicationInfo ?: return@mapNotNull null

                    val label = runCatching { appInfo.loadLabel(pm).toString() }.getOrDefault(packageName)
                    val system = (appInfo.flags and ApplicationInfo.FLAG_SYSTEM) != 0
                    val internet = runCatching {
                        pm.checkPermission(Manifest.permission.INTERNET, packageName) == PackageManager.PERMISSION_GRANTED
                    }.getOrDefault(false)
                    val firstInstallTime = packageInfo.firstInstallTime
                    val lastUpdateTime = packageInfo.lastUpdateTime.takeIf { it > 0 } ?: firstInstallTime

                    Package(packageName, label, system, internet, firstInstallTime, lastUpdateTime)
                }
            }
        }.awaitAll().flatten()
    }

    private suspend fun getPackagesToList(forceRefresh: Boolean = false): List<Map<String, Any>> =
        getPackages(forceRefresh).map {
            mapOf(
                "packageName" to it.packageName,
                "label" to it.label,
                "system" to it.system,
                "internet" to it.internet,
                "firstInstallTime" to it.firstInstallTime,
                "lastUpdateTime" to it.lastUpdateTime
            )
        }

    private suspend fun getChinaPackageNamesList(): List<String> =
        getPackages().map { it.packageName }.filter { isChinaPackage(it) }

    /**
     * T309: under find-process-mode=strict the kernel fills a
     * connection's process only when a rule actually asked, so the
     * connections page backfills the rest on demand through the
     * platform's per-connection owner query (API 29+; answered only
     * for flows through this app's own VPN tunnel). The local address
     * is the application's side of the flow. Returns the first package
     * name of the owning uid, or null when the platform cannot
     * attribute the flow.
     */
    private fun getConnectionOwnerPackage(
        protocol: Int,
        sourceIp: String,
        sourcePort: Int,
        destinationIp: String,
        destinationPort: Int,
    ): String? = runCatching {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return null
        if (protocol != 6 && protocol != 17) return null
        if (sourceIp.isEmpty() || destinationIp.isEmpty()) return null
        val context = AngelaMihomoApplication.getAppContext()
        val connectivity = context.getSystemService<ConnectivityManager>() ?: return null
        val local = InetSocketAddress(InetAddress.getByName(sourceIp), sourcePort)
        val remote = InetSocketAddress(InetAddress.getByName(destinationIp), destinationPort)
        val uid = connectivity.getConnectionOwnerUid(protocol, local, remote)
        if (uid == android.os.Process.INVALID_UID) return null
        context.packageManager.getPackagesForUid(uid)?.firstOrNull()
    }.getOrNull()

    private fun cleanIconCache() {
        runCatching {
            iconCacheDir.listFiles()?.takeIf { it.size > CACHE_MAX_FILES }?.let { files ->
                files.sortedBy { it.lastModified() }.take(files.size - CACHE_MAX_FILES).forEach { it.delete() }
            }
        }
    }

    private var vpnPermissionTimeout: Runnable? = null

    private fun completeVpnPermission(granted: Boolean) {
        vpnPermissionTimeout?.let {
            android.os.Handler(android.os.Looper.getMainLooper()).removeCallbacks(it)
        }
        vpnPermissionTimeout = null
        val callback = vpnCallBack
        vpnCallBack = null
        callback?.invoke(granted)
    }

    fun requestVpnPermission(callBack: (Boolean) -> Unit) {
        // Never let a new request inherit an older prompt's eventual result.
        if (vpnCallBack != null) { callBack(false); return }
        vpnCallBack = callBack
        try {
            val intent = VpnService.prepare(AngelaMihomoApplication.getAppContext())
            if (intent == null) { completeVpnPermission(true); return }
            val activity = activityRef?.get()
            if (activity == null) { completeVpnPermission(false); return }
            activity.startActivityForResult(intent, VPN_PERMISSION_REQUEST_CODE)
            // T647 M20: if the activity result is lost, release
            // the callback instead of wedging every later request
            // behind a prompt that will never answer. 60s is well
            // past a human decision on the system dialog.
            val timeout = Runnable {
                android.util.Log.w("AppPlugin", "VPN permission request timed out")
                completeVpnPermission(false)
            }
            vpnPermissionTimeout = timeout
            android.os.Handler(android.os.Looper.getMainLooper())
                .postDelayed(timeout, 60_000L)
        } catch (e: Exception) {
            android.util.Log.e("AppPlugin", "VPN permission request failed", e)
            completeVpnPermission(false)
        }
    }

    fun requestNotificationsPermission() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return
        if (isBlockNotification || activityRef?.get() == null) return
        if (ContextCompat.checkSelfPermission(AngelaMihomoApplication.getAppContext(), Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) return
        activityRef?.get()?.let {
            ActivityCompat.requestPermissions(it, arrayOf(Manifest.permission.POST_NOTIFICATIONS), NOTIFICATION_PERMISSION_REQUEST_CODE)
        }
    }

    suspend fun getText(text: String): String? = withContext(Dispatchers.Default) {
        channel.awaitResult<String>("getText", text)
    }

    private fun isChinaPackage(packageName: String): Boolean =
        chinaPackageCache.getOrPut(packageName) { isChinaPackageInternal(packageName) }

    private fun isChinaPackageInternal(packageName: String): Boolean {
        val context = AngelaMihomoApplication.getAppContext()
        val pm = context.packageManager ?: return false
        if (SKIP_PREFIX_LIST.any { packageName == it || packageName.startsWith("$it.") }) return false
        if (packageName.matches(CHINA_APP_REGEX)) return true
        if (isChinaCertificate(packageName, pm)) return true

        val flags = PackageManager.GET_ACTIVITIES or PackageManager.GET_SERVICES or PackageManager.GET_RECEIVERS or PackageManager.GET_PROVIDERS
        runCatching {
            val packageInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                pm.getPackageInfo(packageName, PackageManager.PackageInfoFlags.of(flags.toLong()))
            } else {
                pm.getPackageInfo(packageName, flags)
            }
            val components = mutableListOf<ComponentInfo>().apply {
                packageInfo.services?.let { addAll(it) }
                packageInfo.activities?.let { addAll(it) }
                packageInfo.receivers?.let { addAll(it) }
                packageInfo.providers?.let { addAll(it) }
            }
            if (components.any { it.name.matches(CHINA_APP_REGEX) }) return true
        }
        return false
    }

    private fun isChinaCertificate(packageName: String, pm: PackageManager): Boolean = runCatching {
        val packageInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            pm.getPackageInfo(packageName, PackageManager.GET_SIGNING_CERTIFICATES)
        } else {
            @Suppress("DEPRECATION")
            pm.getPackageInfo(packageName, PackageManager.GET_SIGNATURES)
        }
        val signatures = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            packageInfo.signingInfo?.apkContentsSigners
        } else {
            @Suppress("DEPRECATION")
            packageInfo.signatures
        }
        signatures?.any { signature ->
            val cert = CertificateFactory.getInstance("X.509")
                .generateCertificate(java.io.ByteArrayInputStream(signature.toByteArray()))
            cert is X509Certificate && (cert.subjectDN.name.contains("C=CN", ignoreCase = true) ||
                cert.subjectDN.name.contains("C=86", ignoreCase = true))
        } == true
    }.getOrDefault(false)

    private fun registerActivityListeners(binding: ActivityPluginBinding) {
        if (isActivityAttached) return
        isActivityAttached = true
        binding.addActivityResultListener(::onActivityResult)
        binding.addRequestPermissionsResultListener(::onRequestPermissionsResultListener)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityRef = WeakReference(binding.activity)
        registerActivityListeners(binding)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activityRef = null
        // F5-4: the listeners were registered on the binding that is now
        // going away, and that binding takes them with it. The attached
        // flag must therefore reset here — mirroring the full detach —
        // otherwise onReattachedToActivityForConfigChanges would see the
        // flag still set, skip re-registering on the NEW binding, and the
        // VPN permission result would keep arriving on a dead binding
        // (silently dropped) for the rest of the process lifetime.
        isActivityAttached = false
    }
    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activityRef = WeakReference(binding.activity)
        registerActivityListeners(binding)
    }
    override fun onDetachedFromActivity() {
        channel.invokeMethod("exit", null)
        activityRef = null
        cachedTaskId = null
        isActivityAttached = false
        completeVpnPermission(false)
    }

    private fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (!isActivityAttached || requestCode != VPN_PERMISSION_REQUEST_CODE) return false
        val granted = resultCode == FlutterActivity.RESULT_OK &&
            runCatching { VpnService.prepare(AngelaMihomoApplication.getAppContext()) == null }.getOrDefault(false)
        if (granted) GlobalState.initServiceEngine()
        completeVpnPermission(granted)
        return true
    }

    private fun onRequestPermissionsResultListener(requestCode: Int, permissions: Array<String>, grantResults: IntArray): Boolean {
        if (!isActivityAttached) return false
        if (requestCode == NOTIFICATION_PERMISSION_REQUEST_CODE) isBlockNotification = true
        if (requestCode == SCENE_PERMISSION_REQUEST_CODE) {
            val granted = grantResults.isNotEmpty() &&
                grantResults.all { it == PackageManager.PERMISSION_GRANTED }
            scenePermissionResult?.success(granted)
            scenePermissionResult = null
        }
        return true
    }

    /// SSID scenes: the permission that gates reading the
    /// current Wi-Fi name. Android 13+ accepts the
    /// nearby-Wi-Fi permission (declared neverForLocation);
    /// older versions require fine location.
    private fun scenePermissionName(): String =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            Manifest.permission.NEARBY_WIFI_DEVICES
        } else {
            Manifest.permission.ACCESS_FINE_LOCATION
        }

    private fun hasScenePermission(): Boolean {
        val context = AngelaMihomoApplication.getAppContext()
        if (ContextCompat.checkSelfPermission(
                context, Manifest.permission.ACCESS_FINE_LOCATION
            ) == PackageManager.PERMISSION_GRANTED
        ) return true
        return Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            ContextCompat.checkSelfPermission(
                context, Manifest.permission.NEARBY_WIFI_DEVICES
            ) == PackageManager.PERMISSION_GRANTED
    }

    private fun requestScenePermission(result: Result) {
        if (hasScenePermission()) {
            result.success(true)
            return
        }
        val activity = activityRef?.get()
        if (activity == null) {
            result.success(false)
            return
        }
        scenePermissionResult?.success(false)
        scenePermissionResult = result
        ActivityCompat.requestPermissions(
            activity,
            arrayOf(scenePermissionName()),
            SCENE_PERMISSION_REQUEST_CODE
        )
    }

    /// Current network for SSID scenes. The SSID is returned
    /// only to the Dart scene judge on this device; it is
    /// never logged here. Without permission Android reports
    /// "<unknown ssid>", which reads as unreadable so Wi-Fi
    /// scenes degrade instead of pretending.
    private fun getSceneNetwork(): Map<String, Any> {
        val context = AngelaMihomoApplication.getAppContext()
        val granted = hasScenePermission()
        var ssid = ""
        var readable = false
        runCatching {
            val wifiManager = context.applicationContext
                .getSystemService(Context.WIFI_SERVICE) as? WifiManager
            @Suppress("DEPRECATION")
            val raw = wifiManager?.connectionInfo?.ssid?.trim().orEmpty()
            val unquoted = raw.removeSurrounding("\"")
            if (unquoted.isNotEmpty() && unquoted != "<unknown ssid>") {
                ssid = unquoted
                readable = true
            }
        }
        var transport = "other"
        runCatching {
            val connectivity = context
                .getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager
            // Scan every network, not just the active one: an
            // unvalidated Wi-Fi (no internet capability) or a
            // VPN default network hides the Wi-Fi transport
            // from activeNetwork, seen on the Android 9 spare.
            val all = connectivity?.allNetworks.orEmpty().mapNotNull {
                connectivity?.getNetworkCapabilities(it)
            }
            val active = connectivity?.activeNetwork?.let {
                connectivity.getNetworkCapabilities(it)
            }
            transport = when {
                all.any { it.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) } ->
                    "wifi"
                active?.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) == true ->
                    "cellular"
                all.any { it.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) } ->
                    "cellular"
                all.isEmpty() -> "offline"
                else -> "other"
            }
        }
        if (transport != "wifi" && readable) transport = "wifi"
        return mapOf(
            "ssid" to ssid,
            "ssidReadable" to readable,
            "permissionGranted" to granted,
            "transport" to transport
        )
    }

    private fun isIgnoringBatteryOptimizations(): Boolean =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val powerManager = AngelaMihomoApplication.getAppContext().getSystemService(android.content.Context.POWER_SERVICE) as? android.os.PowerManager
            powerManager?.isIgnoringBatteryOptimizations(AngelaMihomoApplication.getAppContext().packageName) ?: false
        } else true

    private fun requestIgnoreBatteryOptimizations() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return
        val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
            data = Uri.parse("package:${AngelaMihomoApplication.getAppContext().packageName}")
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        runCatching { AngelaMihomoApplication.getAppContext().startActivity(intent) }
            .onFailure {
                runCatching {
                    AngelaMihomoApplication.getAppContext().startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS).apply {
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    })
                }
            }
    }

    private fun setLauncherIcon(useDarkIcon: Boolean) {
        val context = AngelaMihomoApplication.getAppContext()
        val pm = context.packageManager
        val packageName = context.packageName
        val defaultComponent = android.content.ComponentName(packageName, "app.angelamihomo.MainActivity")
        val lightComponent = android.content.ComponentName(packageName, "app.angelamihomo.MainActivityLight")
        val darkComponent = android.content.ComponentName(packageName, "app.angelamihomo.MainActivityDark")

        if (useDarkIcon) {
            pm.setComponentEnabledSetting(darkComponent, PackageManager.COMPONENT_ENABLED_STATE_ENABLED, PackageManager.DONT_KILL_APP)
            pm.setComponentEnabledSetting(defaultComponent, PackageManager.COMPONENT_ENABLED_STATE_DISABLED, PackageManager.DONT_KILL_APP)
            pm.setComponentEnabledSetting(lightComponent, PackageManager.COMPONENT_ENABLED_STATE_DISABLED, PackageManager.DONT_KILL_APP)
        } else {
            pm.setComponentEnabledSetting(defaultComponent, PackageManager.COMPONENT_ENABLED_STATE_ENABLED, PackageManager.DONT_KILL_APP)
            pm.setComponentEnabledSetting(darkComponent, PackageManager.COMPONENT_ENABLED_STATE_DISABLED, PackageManager.DONT_KILL_APP)
            pm.setComponentEnabledSetting(lightComponent, PackageManager.COMPONENT_ENABLED_STATE_DISABLED, PackageManager.DONT_KILL_APP)
        }
        app.angelamihomo.services.NotificationComponentCache.invalidate()
        VpnPlugin.updateNotificationIcon()
    }

    private fun hasPackageListPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return true
        val context = AngelaMihomoApplication.getAppContext()
        val pm = context.packageManager
        return arrayOf("com.android.settings", "com.android.systemui").any { pkg ->
            runCatching {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    pm.getPackageInfo(pkg, PackageManager.PackageInfoFlags.of(0))
                } else {
                    pm.getPackageInfo(pkg, 0)
                }
                true
            }.getOrDefault(false)
        }
    }

    private fun requestPackageListPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) openAppSettings()
    }

    private fun hasCameraPermission(): Boolean =
        ContextCompat.checkSelfPermission(AngelaMihomoApplication.getAppContext(), Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED

    private fun openAppSettings() {
        val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
            data = Uri.parse("package:${AngelaMihomoApplication.getAppContext().packageName}")
        }
        activityRef?.get()?.startActivity(intent) ?: run {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            AngelaMihomoApplication.getAppContext().startActivity(intent)
        }
    }

    private fun getSelfLastUpdateTime(): Long {
        val context = AngelaMihomoApplication.getAppContext()
        val pm = context.packageManager
        return runCatching {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                pm?.getPackageInfo(context.packageName, PackageManager.PackageInfoFlags.of(0))
            } else {
                pm?.getPackageInfo(context.packageName, 0)
            }?.lastUpdateTime
        }.getOrDefault(0L) ?: 0L
    }
}
