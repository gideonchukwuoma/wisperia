import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_viewmodel.g.dart';

/// Title shown above the daily quote: a time-of-day greeting that flips to
/// "Today's Quote" after a short display window.
@riverpod
class GreetingTitle extends _$GreetingTitle {
  static const _displayDuration = Duration(seconds: 3);

  Timer? _timer;

  @override
  String build() {
    ref.onDispose(() => _timer?.cancel());
    _timer = Timer(_displayDuration, () => state = "Today's Quote");
    return _greetingForHour(DateTime.now().hour);
  }

  String _greetingForHour(int hour) {
    if (hour >= 5 && hour < 12) return 'Good Morning 🌞';
    if (hour >= 12 && hour < 17) return 'Good Afternoon 🌤️';
    if (hour >= 17 && hour < 21) return 'Good Evening 🌝';
    return 'Good Night 🌙';
  }
}
