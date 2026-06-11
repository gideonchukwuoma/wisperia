// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_quote_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DailyQuoteViewmodel)
const dailyQuoteViewmodelProvider = DailyQuoteViewmodelProvider._();

final class DailyQuoteViewmodelProvider
    extends $AsyncNotifierProvider<DailyQuoteViewmodel, Quote> {
  const DailyQuoteViewmodelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dailyQuoteViewmodelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dailyQuoteViewmodelHash();

  @$internal
  @override
  DailyQuoteViewmodel create() => DailyQuoteViewmodel();
}

String _$dailyQuoteViewmodelHash() =>
    r'e484ae7b4d38a281e6b6fa448586790f177a4bc0';

abstract class _$DailyQuoteViewmodel extends $AsyncNotifier<Quote> {
  FutureOr<Quote> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<AsyncValue<Quote>, Quote>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Quote>, Quote>,
              AsyncValue<Quote>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
