import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_update_flutter/in_app_update_flutter.dart';
import 'package:logger/logger.dart';

import 'preferences_provider.dart';

const _snoozedVersionKey = 'update_snoozed_version';
const _snoozedAtKey = 'update_snoozed_at';

/// Update prompts the UI still has to show.
class AppUpdateState {
  const AppUpdateState({
    this.iosUpdate,
    this.isAndroidUpdateDownloaded = false,
  });

  /// Newer App Store version waiting for the user's go-ahead (iOS).
  final AppUpdateInfoIos? iosUpdate;

  /// A flexible update finished downloading and needs a restart (Android).
  final bool isAndroidUpdateDownloaded;
}

final appUpdateControllerProvider =
    NotifierProvider<AppUpdateController, AppUpdateState>(
      AppUpdateController.new,
    );

/// Checks the stores for a newer version once per launch.
///
/// Android uses Google Play In-App Updates: high-priority releases run the
/// blocking immediate flow, others download in the background (flexible)
/// and surface [AppUpdateState.isAndroidUpdateDownloaded] for a restart
/// prompt. iOS has no system prompt, so a newer App Store version surfaces
/// [AppUpdateState.iosUpdate] for an in-app dialog that opens the StoreKit
/// sheet. Choosing "Later" snoozes that version for [_snoozeDuration].
class AppUpdateController extends Notifier<AppUpdateState> {
  /// Play Console in-app update priority (0–5) that forces the immediate
  /// flow.
  static const _immediatePriority = 4;
  static const _snoozeDuration = Duration(days: 3);

  final _plugin = InAppUpdateFlutter();
  final _logger = Logger(printer: PrettyPrinter(methodCount: 0));

  bool _checkStarted = false;
  StreamSubscription<InstallStateAndroid>? _installSubscription;

  @override
  AppUpdateState build() {
    ref.onDispose(() => _installSubscription?.cancel());
    return const AppUpdateState();
  }

  /// Runs once per launch. Never throws: store lookups fail routinely on
  /// simulators, sideloaded/debug builds and offline devices.
  Future<void> checkForUpdate() async {
    if (_checkStarted) return;
    _checkStarted = true;

    try {
      switch (defaultTargetPlatform) {
        case TargetPlatform.iOS:
          await _checkIos();
        case TargetPlatform.android:
          await _checkAndroid();
        default:
          break;
      }
    } on PlatformException catch (error) {
      _logger.w('Update check failed: ${error.code} ${error.message ?? ''}');
    } catch (error) {
      _logger.w('Update check failed: $error');
    }
  }

  /// Presents the App Store sheet for the pending iOS update.
  Future<void> openIosUpdate() async {
    final update = state.iosUpdate;
    state = const AppUpdateState();
    if (update == null) return;

    try {
      await _plugin.showUpdateForIos(appStoreId: update.appStoreId);
    } on PlatformException catch (error) {
      _logger.w('App Store sheet failed: ${error.code}');
    }
  }

  /// Installs the downloaded Android update; the app restarts.
  Future<void> completeAndroidUpdate() async {
    state = const AppUpdateState();
    try {
      await _plugin.completeUpdateAndroid();
    } on PlatformException catch (error) {
      _logger.w('Completing update failed: ${error.code}');
    }
  }

  /// "Later" on the iOS prompt: stay quiet about this version for a while.
  void snoozeIosUpdate() {
    final update = state.iosUpdate;
    state = const AppUpdateState();
    if (update != null) _snooze(update.storeVersion);
  }

  /// "Later" on the restart prompt. Play keeps the download, so the next
  /// launch prompts again.
  void dismissAndroidRestart() {
    state = const AppUpdateState();
  }

  //=============== Platform checks ==============\\

  Future<void> _checkIos() async {
    final info = await _plugin.checkUpdateIos();
    if (info.updateAvailability != UpdateAvailabilityIos.updateAvailable ||
        _isSnoozed(info.storeVersion)) {
      return;
    }
    state = AppUpdateState(iosUpdate: info);
  }

  Future<void> _checkAndroid() async {
    final info = await _plugin.checkUpdateAndroid();

    // Downloaded on a previous launch but never installed.
    if (info.installStatus == InstallStatusAndroid.downloaded) {
      state = const AppUpdateState(isAndroidUpdateDownloaded: true);
      return;
    }
    if (info.updateAvailability != UpdateAvailabilityAndroid.updateAvailable) {
      return;
    }

    if (info.updatePriority >= _immediatePriority &&
        info.isImmediateUpdateAllowed) {
      await _plugin.startImmediateUpdateAndroid();
      return;
    }

    final versionKey = '${info.availableVersionCode}';
    if (!info.isFlexibleUpdateAllowed || _isSnoozed(versionKey)) return;

    _installSubscription ??= _plugin.installStateStreamAndroid.listen((
      installState,
    ) {
      if (installState.status == InstallStatusAndroid.downloaded) {
        state = const AppUpdateState(isAndroidUpdateDownloaded: true);
      }
    });
    final result = await _plugin.startFlexibleUpdateAndroid();
    if (result == UpdateResultAndroid.userCanceled) _snooze(versionKey);
  }

  //=============== Snooze ==============\\

  bool _isSnoozed(String version) {
    final prefs = ref.read(sharedPreferencesProvider);
    final snoozedAt = prefs.getInt(_snoozedAtKey);
    if (prefs.getString(_snoozedVersionKey) != version || snoozedAt == null) {
      return false;
    }
    final elapsed = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(snoozedAt),
    );
    return elapsed < _snoozeDuration;
  }

  void _snooze(String version) {
    ref.read(sharedPreferencesProvider)
      ..setString(_snoozedVersionKey, version)
      ..setInt(_snoozedAtKey, DateTime.now().millisecondsSinceEpoch);
  }
}
