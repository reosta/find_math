import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/shared_preferences_provider.dart';
import 'package:find_math/features/collection/model/collection_entry.dart';

const _kCollectionKey = 'collection_v1';

/// Koleksiyon ekranı state'i. Persistent (shared_preferences); yeni doğru
/// cevap → `add(entry)` çağrılır, key bazında dedup yapılır.
class CollectionState {
  final List<CollectionEntry> entries;
  const CollectionState({this.entries = const []});

  bool get isEmpty => entries.isEmpty;
  int get count => entries.length;
}

class CollectionViewModel extends Notifier<CollectionState> {
  @override
  CollectionState build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final raw = prefs.getString(_kCollectionKey) ?? '';
    final list = CollectionEntry.decodeAll(raw);
    return CollectionState(entries: list);
  }

  /// Yeni puzzle'ı koleksiyona ekle. Aynı puzzle (key bazında) zaten varsa
  /// no-op. Eklendiyse persist et ve `true` dön.
  Future<bool> add(CollectionEntry entry) async {
    final existing = state.entries;
    if (existing.any((e) => e.key == entry.key)) return false;
    final updated = [...existing, entry];
    state = CollectionState(entries: updated);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kCollectionKey, CollectionEntry.encodeAll(updated));
    return true;
  }

  Future<void> clear() async {
    state = const CollectionState();
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_kCollectionKey);
  }
}

final collectionViewModelProvider =
    NotifierProvider<CollectionViewModel, CollectionState>(
  CollectionViewModel.new,
);
