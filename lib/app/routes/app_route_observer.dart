import 'package:flutter/widgets.dart';
import 'package:logger/logger.dart';

/// Logs navigator transitions (push/pop/replace/remove) for debugging.
class AppRouteObserver extends NavigatorObserver {
  AppRouteObserver({Logger? logger})
    : _logger = logger ?? Logger(printer: PrettyPrinter(methodCount: 0));

  final Logger _logger;
  static String currentRouteName = '';

  @override
  void didPush(Route route, Route? previousRoute) {
    currentRouteName = route.settings.name ?? '';
    _logger.d(
      'PUSHED: To ${route.settings.name ?? 'unknown_route'} '
      'FROM ${previousRoute?.settings.name ?? 'no_previous_route'}',
    );
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    currentRouteName = previousRoute?.settings.name ?? '';
    _logger.d(
      'POPPED: From ${route.settings.name ?? 'unknown_route'} '
      'TO ${previousRoute?.settings.name ?? 'no_previous_route'}',
    );
    super.didPop(route, previousRoute);
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    currentRouteName = newRoute?.settings.name ?? '';
    _logger.d(
      'REPLACED: From ${oldRoute?.settings.name ?? 'unknown_route'} '
      'WITH ${newRoute?.settings.name ?? 'unknown_route'}',
    );
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }
}
