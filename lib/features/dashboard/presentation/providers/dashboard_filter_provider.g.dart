// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_filter_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$dashboardSummaryHash() => r'e595a68a766b07f868bc384adfe7e0b758fa5f49';

/// See also [dashboardSummary].
@ProviderFor(dashboardSummary)
final dashboardSummaryProvider =
    AutoDisposeFutureProvider<DashboardSummary>.internal(
  dashboardSummary,
  name: r'dashboardSummaryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$dashboardSummaryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DashboardSummaryRef = AutoDisposeFutureProviderRef<DashboardSummary>;
String _$dashboardFilterHash() => r'0b1731e7e4b14d86a77261f30cac4380bc33e51f';

/// See also [DashboardFilter].
@ProviderFor(DashboardFilter)
final dashboardFilterProvider =
    AutoDisposeNotifierProvider<DashboardFilter, DashboardFilterState>.internal(
  DashboardFilter.new,
  name: r'dashboardFilterProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$dashboardFilterHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$DashboardFilter = AutoDisposeNotifier<DashboardFilterState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
