import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:launch_at_startup/launch_at_startup.dart';

import 'constant.dart';
import 'path.dart';
import 'print.dart';
import 'system.dart';

class AutoLaunch {
  static AutoLaunch? _instance;

  AutoLaunch._internal() {
    launchAtStartup.setup(
      appName: appName,
      appPath: Platform.resolvedExecutable,
    );
  }

  String get _taskName => appPath.isPortable ? '$appName Portable' : appName;

  factory AutoLaunch() {
    _instance ??= AutoLaunch._internal();
    return _instance!;
  }

  Future<bool> get isEnable async {
    if (system.isWindows) {
      // Windows 上改为通过任务计划实现开机自启动，状态以任务计划的
      // 实际回查为准（与注册/删除后的验证共用同一实现）。
      return await windows?.isTaskRegistered(_taskName) ?? false;
    }
    return await launchAtStartup.isEnabled();
  }

  Future<bool> enable({bool allowElevation = true}) async {
    if (system.isWindows) {
      // 使用任务计划实现 Windows 开机自启动（管理员模式）
      return await windows?.registerTask(
            _taskName,
            allowElevation: allowElevation,
          ) ??
          false;
    }
    return await launchAtStartup.enable();
  }

  Future<bool> disable({bool allowElevation = true}) async {
    if (system.isWindows) {
      return await windows?.unregisterTask(
            _taskName,
            allowElevation: allowElevation,
          ) ??
          false;
    }
    return await launchAtStartup.disable();
  }

  /// T647 M9: returns whether the actual OS state matches the
  /// desired one after the attempt, so the caller can roll the
  /// setting back and tell the user instead of the switch
  /// showing the opposite of reality until the next reconcile.
  /// [reconcile] marks the startup reconciliation of the stored
  /// preference, as opposed to an explicit user toggle. Reconcile
  /// heals unelevated only: it must not pop a UAC prompt at
  /// startup (fix6 item 7 — the prompt timed out on the secure
  /// desktop, the stale D: definition survived, and the switch
  /// still showed on). A failed heal returns false so the caller
  /// can say so honestly while keeping the stored preference;
  /// the elevated installer and an explicit toggle repair it.
  Future<bool> updateStatus(bool isAutoLaunch, {bool reconcile = false}) async {
    if (kDebugMode) {
      return true;
    }
    if (system.isLinux && isAutoLaunch && await isEnable) {
      // Same stale-definition check as Windows below: the
      // desktop file can outlive the install location it
      // points at, and existence alone calls that healthy.
      if (!await launchAtStartup.isCurrent()) {
        final succeeded = await enable();
        if (!succeeded || !await launchAtStartup.isCurrent()) {
          commonPrint.warn(
            'autoLaunch updateStatus: stale autostart entry '
            'could not be rewritten for the current executable',
          );
          return false;
        }
      }
      return true;
    }
    if (system.isWindows && isAutoLaunch && await isEnable) {
      // The task exists, but a definition registered by an older build
      // never upgrades itself (no run level, no working directory), and
      // existence-only checks call that healthy. Re-register in place
      // when the definition has drifted; the overwrite keeps the same
      // task name, so this is invisible to the user.
      final current = await windows?.taskDefinitionIsCurrent(_taskName);
      if (current == false) {
        final succeeded = await enable(allowElevation: !reconcile);
        if (!succeeded) {
          commonPrint.warn(
            'autoLaunch updateStatus: stale task definition for '
            '"$_taskName" could not be re-registered',
          );
          return false;
        }
      }
      return true;
    }
    if (await isEnable == isAutoLaunch) return true;

    final succeeded = isAutoLaunch
        ? await enable(allowElevation: !reconcile)
        : await disable(allowElevation: !reconcile);
    // 以回查的实际状态为准绳：操作未生效必须留下可诊断日志，不许
    // 无声失败。T647 M9: 调用方据返回值回滚设置项并提示用户，
    // 界面不再长期显示与实际相反的状态。
    final actual = await isEnable;
    if (!succeeded || actual != isAutoLaunch) {
      commonPrint.warn(
        'autoLaunch updateStatus: desired=$isAutoLaunch, actual=$actual, '
        'operation reported ${succeeded ? 'success' : 'failure'}',
      );
      return false;
    }
    return true;
  }
}

final autoLaunch = system.isDesktop ? AutoLaunch() : null;
