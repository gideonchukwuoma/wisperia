import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'main_shell_viewmodel.g.dart';

/// Holds the selected bottom-navigation tab index.
@riverpod
class MainShellViewmodel extends _$MainShellViewmodel {
  @override
  int build() => _initialIndex;

  DateTime? _lastBackPressTime;

  //=============== Integers ==============\\
  final int _initialIndex = 0;

  void setTab(int value) {
    state = value;
  }

  void handleBackNavigation() {
    final now = DateTime.now();
    const exitThreshold = Duration(seconds: 2);

    if (state == 0) {
      if (_lastBackPressTime == null ||
          now.difference(_lastBackPressTime!) > exitThreshold) {
        _lastBackPressTime = now;
        // AppNotifier.show(
        //   title: context.texts.pressAgainToLockApp,
        //   type: AlertType.info,
        // );
      } else {
        SystemNavigator.pop();
      }
    } else {
      state = 0;
      // rebuildUi();
    }
  }
}
