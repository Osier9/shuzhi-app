import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../data/models/custom_site.dart';
import '../../../data/repositories/custom_site_repository.dart';
import '../../../data/sync/sync_controller.dart';

/// 自定义快捷入口状态。
class CustomSitesState {
  const CustomSitesState({this.sites = const <CustomSite>[], this.loading = true});

  final List<CustomSite> sites;
  final bool loading;

  CustomSitesState copyWith({List<CustomSite>? sites, bool? loading}) {
    return CustomSitesState(
      sites: sites ?? this.sites,
      loading: loading ?? this.loading,
    );
  }
}

/// 自定义入口控制器：加载、新增、删除（软删除）。
class CustomSitesController extends Notifier<CustomSitesState> {
  @override
  CustomSitesState build() {
    Future<void>.microtask(_load);
    return const CustomSitesState();
  }

  Future<void> _load() async {
    try {
      final List<CustomSite> sites =
          await ref.read(customSiteRepositoryProvider).listActive();
      state = state.copyWith(sites: sites, loading: false);
    } on Object {
      state = state.copyWith(sites: <CustomSite>[], loading: false);
    }
  }

  /// 新增自定义入口；名称 1–6 字、URL 自动补全协议。
  Future<bool> add(String name, String rawUrl) async {
    final String trimmedName = name.trim();
    final String url = normalizeUrl(rawUrl);
    if (trimmedName.isEmpty ||
        trimmedName.length > 6 ||
        url.isEmpty ||
        !isValidUrl(url)) {
      return false;
    }
    final CustomSite site = CustomSite(
      clientUuid: const Uuid().v4(),
      name: trimmedName,
      url: url,
      sort: state.sites.length,
      updatedAt: DateTime.now(),
      dirty: true,
    );
    try {
      await ref.read(customSiteRepositoryProvider).upsert(site);
      ref.read(syncControllerProvider.notifier).markDirty();
      state = state.copyWith(sites: <CustomSite>[...state.sites, site]);
      return true;
    } on Object {
      return false;
    }
  }

  Future<void> remove(String clientUuid) async {
    try {
      await ref.read(customSiteRepositoryProvider).softDelete(clientUuid);
      ref.read(syncControllerProvider.notifier).markDirty();
      state = state.copyWith(
        sites: state.sites
            .where((CustomSite site) => site.clientUuid != clientUuid)
            .toList(growable: false),
      );
    } on Object {
      // 删除失败保留条目。
    }
  }

  /// 无协议时补 https://。
  static String normalizeUrl(String raw) {
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return trimmed;
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return 'https://$trimmed';
  }

  /// URL 合法性：主机至少含一个点且无空格。
  static bool isValidUrl(String url) {
    try {
      final Uri uri = Uri.parse(url);
      return (uri.scheme == 'http' || uri.scheme == 'https') &&
          uri.host.contains('.') &&
          !url.contains(' ');
    } on Object {
      return false;
    }
  }
}

final NotifierProvider<CustomSitesController, CustomSitesState>
    customSitesProvider =
    NotifierProvider<CustomSitesController, CustomSitesState>(
  CustomSitesController.new,
);
