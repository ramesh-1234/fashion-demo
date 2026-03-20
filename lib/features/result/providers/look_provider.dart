import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/look_model.dart';
import '../../../models/style_form_model.dart';
import '../../../services/fake_ai_stylist_service.dart';
import '../../../services/local_storage_service.dart';

final fakeAiStylistServiceProvider = Provider<FakeAiStylistService>(
  (ref) => FakeAiStylistService(),
);

final looksRefreshProvider = StateProvider<int>((ref) => 0);

class LookNotifier extends StateNotifier<AsyncValue<LookModel?>> {
  LookNotifier({
    required this.ref,
    required this.aiService,
    required this.storageService,
  }) : super(const AsyncData(null));

  final Ref ref;
  final FakeAiStylistService aiService;
  final LocalStorageService storageService;

  void _refreshLists() {
    ref.read(looksRefreshProvider.notifier).state++;
  }

  Future<void> generateLook(StyleFormModel form) async {
    state = const AsyncLoading();
    try {
      final look = await aiService.generateLook(form);
      await storageService.saveLook(look);
      state = AsyncData(look);
      _refreshLists();
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> saveCurrentLook() async {
    final current = state.value;
    if (current == null) return;

    if (current.isSaved) {
      state = AsyncData(current);
      return;
    }

    final updated = current.copyWith(isSaved: true);
    await storageService.updateLook(updated);
    state = AsyncData(updated);
    _refreshLists();
  }

  Future<void> deleteLook(String id) async {
    await storageService.deleteLook(id);

    final current = state.value;
    if (current != null && current.id == id) {
      state = const AsyncData(null);
    }

    _refreshLists();
  }

  Future<void> clearHistory() async {
    await storageService.clearAllLooks();
    state = const AsyncData(null);
    _refreshLists();
  }

  void setCurrentLook(LookModel look) {
    state = AsyncData(look);
  }

  void clear() {
    state = const AsyncData(null);
  }
}

final lookProvider =
    StateNotifierProvider<LookNotifier, AsyncValue<LookModel?>>(
  (ref) => LookNotifier(
    ref: ref,
    aiService: ref.read(fakeAiStylistServiceProvider),
    storageService: ref.read(localStorageServiceProvider),
  ),
);

final savedLooksProvider = Provider<List<LookModel>>((ref) {
  ref.watch(looksRefreshProvider);
  return ref.read(localStorageServiceProvider).getSavedLooks();
});

final historyLooksProvider = Provider<List<LookModel>>((ref) {
  ref.watch(looksRefreshProvider);
  return ref.read(localStorageServiceProvider).getAllLooks();
});
