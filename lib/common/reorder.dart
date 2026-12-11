/// T647 slice6-m4: the single reorder mutation behind every
/// drag-to-reorder list, migrated to the non-deprecated
/// `onReorderItem` callback semantics: [newIndex] is already the
/// final index of the moved item (the framework adjusts it), so
/// unlike the legacy `onReorder` contract there is no manual
/// `newIndex -= 1` when moving downwards. Returns a new list;
/// the input is not mutated.
List<T> reorderListItem<T>(List<T> items, int oldIndex, int newIndex) {
  final next = List<T>.from(items);
  final item = next.removeAt(oldIndex);
  next.insert(newIndex, item);
  return next;
}
