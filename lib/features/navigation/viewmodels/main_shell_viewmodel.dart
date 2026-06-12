import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'main_shell_viewmodel.g.dart';

/// Holds the selected bottom-navigation tab index.
@riverpod
class MainShellViewmodel extends _$MainShellViewmodel {
  @override
  int build() => 0;

  void setTab(int value) {
    state = value;
  }
}
