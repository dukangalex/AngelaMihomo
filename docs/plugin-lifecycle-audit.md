# Third-party ActivityAware plugin lifecycle audit (T603 / F5-5)

Date: 2026-12-09. Scope: the five ActivityAware / activity-result-dependent
third-party plugins that remain after the removal of open_filex 5.0.0
(removed by a parallel batch; its defect — handler set only in
`onAttachedToEngine`, cleared in `onDetachedFromActivity`, never restored —
is the reference failure pattern, see
`hidden_files/t598-diagnosis-2026-12-09.md` in the goal workspace).

Why this matters here: `MainActivity` caches the Flutter engine
(`FlutterEngineCache`, `shouldDestroyEngineWithHost() = false`),
`GeneratedPluginRegistrant.registerWith` runs once at engine creation, and
the app's own plugins get guarded re-registration in
`configureFlutterEngine` while third-party plugins do not. A third-party
plugin therefore survives an Activity rebuild on a warm process **only** if
its own `ActivityAware` implementation restores, on re-attach, everything
its detach path tears down.

Method: read the Android native source of each plugin **at the exact
version locked in `pubspec.lock`** from the local pub cache
(`~/workspace/.pub-cache/hosted/pub.dev/<pkg>-<version>/`). Every locked
version below was present in the cache; no version substitution was made.
Line numbers refer to those cached sources.

## Verdict summary

| Plugin (locked) | Android impl (locked) | Verdict |
|---|---|---|
| file_picker 13.3.0 | android_file_picker 2.1.2 | SAFE |
| image_picker 1.2.4 | image_picker_android 0.8.13+25 | SAFE |
| mobile_scanner 7.4.2 | (in-package) | RISKY-BUT-TOLERABLE (channel fully restored; in-flight scan session not auto-resumed, §3) |
| app_links 7.2.2 | (in-package) | SAFE |
| url_launcher 6.3.3 | url_launcher_android 6.3.33 | SAFE |

No plugin in this set is DEFECTIVE, and none needs an our-side guard, a
fork, or a replacement. No code was changed by this audit.

---

## 1. file_picker 13.3.0 → android_file_picker 2.1.2 — SAFE

`file_picker` 13.3.0 has no Android code of its own; its pubspec declares
`android: default_package: android_file_picker`, locked at **2.1.2**.
Audited file:
`android_file_picker-2.1.2/android/src/main/kotlin/com/mr/flutter/plugin/filepicker/FilePickerPlugin.kt`.

1. **Handler placement / detach clearing.** The handler is *not* set at
   engine attach: `onAttachedToEngine` (L253–255) only stores the binding.
   `setup()` (L205–234) creates the `MethodChannel`
   (`miguelruivo.flutter.plugins.filepicker`, L214) and calls
   `channel?.setMethodCallHandler(this)` (L215), and `setup()` is called
   from `onAttachedToActivity` (L261–271). `tearDown()` (L236–251) does
   clear it: `channel?.setMethodCallHandler(null); channel = null`
   (L248–249), and also removes the activity-result listener (L238) and
   the lifecycle observer (L241–244). Both detach entry points route to
   `tearDown()`: `onDetachedFromActivity` (L281–283) and
   `onDetachedFromActivityForConfigChanges` → `onDetachedFromActivity`
   (L273–275).
2. **Re-attach restoration — complete.**
   `onReattachedToActivityForConfigChanges` delegates to
   `onAttachedToActivity` (L277–279), which re-runs `setup()` in full: new
   activity reference (L211), new `FilePickerDelegate` (L213), new channel
   + handler (L214–215), new event channel stream handler (L217–226), and
   `activityBinding.addActivityResultListener(delegate)` (L230). A plain
   (non-config-change) Activity rebuild also lands in
   `onAttachedToActivity`, so both rebuild flavours restore everything.
   Minor blemish, not a defect: `tearDown()` never nulls the `activity`
   field itself, so between detach and re-attach it points at the dead
   Activity — but the channel handler is null in that window, so no call
   can reach `onMethodCall`'s activity check (L111), and `setup()`
   overwrites the field on re-attach.
3. **If it had the open_filex pattern:** every file import/export in the
   app would die with `MissingPluginException` until process restart —
   `lib/common/picker.dart:23,30` (`FilePicker.pickFiles/pickFile`, used
   for profile/config import) and `lib/common/picker.dart:62`
   (`FilePicker.saveFile`, config export). Highly visible. It does not
   have the pattern.

## 2. image_picker 1.2.4 → image_picker_android 0.8.13+25 — SAFE

Audited file:
`image_picker_android-0.8.13+25/android/src/main/java/io/flutter/plugins/imagepicker/ImagePickerPlugin.java`.

1. **Handler placement / detach clearing.** All activity-bound state lives
   in the inner `ActivityState` class. Its constructor (L108–128) calls
   `ImagePickerApi.Companion.setUp(messenger, handler)` (L120) — the
   Pigeon equivalent of `setMethodCallHandler` — and registers the result
   and permission listeners (L124–125). `ActivityState.release()`
   (L136–158) removes both listeners (L138–139) and clears the handler
   with `ImagePickerApi.Companion.setUp(messenger, null)` (L148).
   `onAttachedToEngine` (L191–193) only stores the binding; detach paths
   `onDetachedFromActivity` (L210–212) and
   `onDetachedFromActivityForConfigChanges` → same (L215–217) call
   `tearDown()` → `release()`.
2. **Re-attach restoration — complete.**
   `onReattachedToActivityForConfigChanges` delegates to
   `onAttachedToActivity` (L220–222), whose `setup()` (L224–230) builds a
   brand-new `ActivityState`: handler re-registered (L120), new delegate
   bound to the new Activity (L119), `addActivityResultListener` and
   `addRequestPermissionsResultListener` re-added (L124–125), lifecycle
   observer re-registered (L127).
3. **If it had the open_filex pattern:** "pick image from gallery" would
   fail permanently per warm process — used at
   `lib/common/picker.dart:79` (`pickerConfigQRCode`: choose a QR-code
   image to import a subscription) and
   `lib/views/dashboard/widgets/home_layout_settings.dart:197` (custom
   home/background image). Visible but feature-local. It does not have
   the pattern.

## 3. mobile_scanner 7.4.2 — RISKY-BUT-TOLERABLE (lifecycle contract SAFE; in-flight session caveat)

Audited files:
`mobile_scanner-7.4.2/android/src/main/kotlin/dev/steenbakker/mobile_scanner/MobileScannerPlugin.kt`
and `…/MobileScannerHandler.kt`.

1. **Handler placement / detach clearing.** The handler object is created
   per activity attach: `onAttachedToActivity` (Plugin L21–34) constructs
   a new `MobileScannerHandler`, whose `init` block creates the
   `MethodChannel` (`dev.steenbakker.mobile_scanner/scanner/method`) and
   calls `setMethodCallHandler(this)` (Handler L100–103), plus the
   device-orientation `EventChannel` stream handler (L107–109).
   `onDetachedFromActivity` (Plugin L36–40) calls
   `methodCallHandler?.dispose(...)`, and `dispose()` (Handler L115–128)
   clears the method handler (L116), the stream handler (L118), disposes
   the barcode handler and camera (L120–122), and removes the
   request-permissions result listener (L124–128). Config-change detach
   routes to the same method (Plugin L46–48).
2. **Re-attach restoration — complete for the channel/listeners.**
   `onReattachedToActivityForConfigChanges` delegates to
   `onAttachedToActivity` (Plugin L42–44), which builds a fresh handler
   (new channel handler, new orientation stream handler, new
   `MobileScanner` camera object bound to the new Activity, Handler
   L100–113). The permission listener is not registered at attach time by
   design: a fresh `MobileScannerPermissions()` is created per attach
   (Plugin L28) and its listener is created and added on demand when a
   permission request is made (`MobileScannerPermissions.kt:73`,
   `addPermissionListener(listener)`), so the first request after a
   rebuild registers it on the new binding.
3. **Caveat (tolerable, not the open_filex pattern):** detach disposes the
   camera session. If an Activity rebuild happens *while the scan page is
   open*, the channel is restored but the previously started camera
   session is not auto-resumed — the Dart `MobileScannerController`
   (`lib/pages/scan.dart:21,121`) would talk to a fresh, unstarted native
   scanner, so the preview can sit dead until the user leaves and
   re-enters the scan page. No permanent failure: re-entering the page
   (or any new `analyzeImage` call, `lib/common/picker.dart:102`, which
   constructs a fresh controller per call) works normally. Worst-case
   user-visible effect: one frozen QR-scan screen after a mid-scan
   Activity rebuild, recovered by back-and-reopen. Classified
   RISKY-BUT-TOLERABLE for that in-flight case only; the lifecycle
   contract itself is SAFE.

## 4. app_links 7.2.2 — SAFE

Audited file:
`app_links-7.2.2/android/src/main/java/com/llfbandit/app_links/AppLinksPlugin.java`.

1. **Handler placement / detach clearing.** Both channels are set at
   engine attach and cleared *only* at engine detach:
   `onAttachedToEngine` (L73–79) creates the method channel
   (`com.llfbandit.app_links/messages`, `setMethodCallHandler(this)`,
   L74–75) and the event channel (`setStreamHandler(this)`, L77–78);
   `onDetachedFromEngine` (L82–85) is the only place either is nulled.
   `onDetachedFromActivity` (L131–139) does **not** touch the channels —
   it only flushes the pending launch intent (L132) and removes the
   new-intent and save-state listeners (L135–136). This is the exact
   inverse of the open_filex pattern: nothing the Activity detach tears
   down includes the channel handlers.
2. **Re-attach restoration — complete.**
   `onReattachedToActivityForConfigChanges` (L124–128) re-stores the
   binding and re-adds both listeners (`addOnNewIntentListener`,
   `addOnSaveStateListener`). `onAttachedToActivity` (L113–121) does the
   same and additionally captures the new Activity's launch intent into
   `pendingLaunchIntent` and posts a flush (L119–120), so a deep link
   that relaunched the app into a rebuilt Activity is still delivered.
   Links received while no Dart listener is attached are buffered in
   `pendingLinks` and replayed on `onListen` (L60–61, L174–185).
3. **If it had the open_filex pattern:** deep-link subscription import
   would silently stop working on a warm process —
   `lib/common/link.dart:24` (`uriLinkStream` listen) feeding
   `lib/controller.dart:2796` (`install-config` links → profile import).
   Silent and high-value, which is why this one mattered to check. It
   does not have the pattern.

## 5. url_launcher 6.3.3 → url_launcher_android 6.3.33 — SAFE

Audited files:
`url_launcher_android-6.3.33/android/src/main/java/io/flutter/plugins/urllauncher/UrlLauncherPlugin.java`
and `…/UrlLauncher.java`.

1. **Handler placement / detach clearing.** The Pigeon API handler is set
   once at engine attach: `onAttachedToEngine` (Plugin L24–27) creates
   `UrlLauncher` and calls `UrlLauncherApi.Companion.setUp(messenger,
   urlLauncher)` (L26); it is cleared only in `onDetachedFromEngine`
   (L36). Activity detach touches nothing but the activity reference:
   `onDetachedFromActivity` (L50–56) calls `urlLauncher.setActivity(null)`.
2. **Re-attach restoration — complete.**
   `onReattachedToActivityForConfigChanges` delegates to
   `onAttachedToActivity` (L64–66), which restores the reference with
   `urlLauncher.setActivity(binding.getActivity())` (L46). While no
   activity is attached, calls fail cleanly rather than crashing:
   `UrlLauncher.ensureActivity()` throws a `NO_ACTIVITY` FlutterError
   (`UrlLauncher.java:193–196`), and that window closes on re-attach.
3. **If it had the open_filex pattern:** every "open in browser" action
   would throw `MissingPluginException` until process restart —
   `lib/state.dart:770`, `lib/views/config/general.dart:550`,
   `lib/views/toolbox.dart:178,184` (external links, toolbox entries).
   Broad and visible. It does not have the pattern.

---

## Cross-cutting notes

- **open_filex (removed, out of scope):** the only plugin of the F5-5 set
  with the defective pattern; its removal by the parallel batch closes
  the class for the update-installer path. No other audited plugin
  shares its "set at engine attach, clear at activity detach, never
  restore" shape. The two plugins that *do* clear a handler on activity
  detach (file_picker's `android_file_picker`, image_picker_android) and
  the one that disposes its whole handler object (mobile_scanner) all
  re-run their full setup from `onAttachedToActivity`, and route
  `onReattachedToActivityForConfigChanges` through it.
- **No our-side guard is needed or added.** Because every remaining
  plugin self-restores, the guarded re-registration pattern used for the
  app's own plugins in `configureFlutterEngine` does not need extending
  to third-party plugins, and re-running `GeneratedPluginRegistrant`
  on Activity re-attach is neither necessary nor advisable.
- **Residual recommendation (only one, low priority):** for
  mobile_scanner, if mid-scan Activity rebuilds ever show up in field
  reports as a frozen scan page, the fix belongs on the Dart side
  (restart the controller when the scan page regains focus after an
  Activity rebuild), not in a plugin fork. No action taken in this batch.
- **Verification boundary:** this is a static source audit at the locked
  versions. It proves the restore paths exist and are wired; it does not
  include a runtime "destroy activity, keep process" device test per
  plugin. The existing true-device update-path acceptance (per the T598
  verification method) remains the runtime backstop for the class as a
  whole.
