/// Combines the [bundled] and [saved] copies of a list, item by item.
///
/// When both have an item, the newer one wins, and a tie goes to [saved]. Going
/// item by item means a half-filled cache can never hide a bundled hospital.
/// The cost: an item deleted on the server stays until an app update removes
/// it. To retire a facility, set its status to CLOSED instead.
List<T> mergeNewest<T>({
  required List<T> bundled,
  required List<T> saved,
  required String Function(T item) idOf,
  required DateTime Function(T item) updatedAtOf,
}) {
  final byId = {for (final item in bundled) idOf(item): item};
  for (final item in saved) {
    final current = byId[idOf(item)];
    if (current == null || !updatedAtOf(item).isBefore(updatedAtOf(current))) {
      byId[idOf(item)] = item;
    }
  }
  return List.unmodifiable(byId.values);
}
