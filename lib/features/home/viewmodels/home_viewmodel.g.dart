// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Title shown above the daily quote: a time-of-day greeting that flips to
/// "Today's Quote" after a short display window.

@ProviderFor(GreetingTitle)
const greetingTitleProvider = GreetingTitleProvider._();

/// Title shown above the daily quote: a time-of-day greeting that flips to
/// "Today's Quote" after a short display window.
final class GreetingTitleProvider
    extends $NotifierProvider<GreetingTitle, String> {
  /// Title shown above the daily quote: a time-of-day greeting that flips to
  /// "Today's Quote" after a short display window.
  const GreetingTitleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'greetingTitleProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$greetingTitleHash();

  @$internal
  @override
  GreetingTitle create() => GreetingTitle();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$greetingTitleHash() => r'7fcaf3d11de0b1638582766b2101c9159b7c9f7d';

/// Title shown above the daily quote: a time-of-day greeting that flips to
/// "Today's Quote" after a short display window.

abstract class _$GreetingTitle extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
