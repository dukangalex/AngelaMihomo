/// Attention queue ordering (Alma mechanism 1,
/// combined31): the app's existing notification
/// surface (the stacking toast) sorts by who needs
/// the user, not by who arrived last. An item the
/// user must act on — an exit that did not take
/// effect, a subscription about to expire, an update
/// that failed — stays in front until it is dealt
/// with or expires; a later "done" or "info" notice
/// tucks behind it instead of burying it.
///
/// This file owns only the ranking. It creates no
/// new surface and no new state: callers rank the
/// notices they already have.
library;

/// How much an item needs the user, highest first.
enum AttentionTier {
  /// Failed and waiting on the user (error with an
  /// action, or any error): front of the queue.
  actionRequired,

  /// Work in flight the user started (loading):
  /// visible, but never ahead of a failure.
  inProgress,

  /// Plain information.
  info,

  /// Completed successfully: the least urgent thing
  /// on screen.
  done,
}

/// Rank of one notice. Lower sorts earlier (more
/// urgent). An actionable item outranks a passive
/// one inside the same tier.
int attentionRank(AttentionTier tier, {bool hasAction = false}) {
  final base = switch (tier) {
    AttentionTier.actionRequired => 0,
    AttentionTier.inProgress => 2,
    AttentionTier.info => 3,
    AttentionTier.done => 4,
  };
  // An error carrying an action button is the single
  // most urgent shape; a passive error follows.
  if (tier == AttentionTier.actionRequired && !hasAction) return 1;
  return base;
}

/// Stable attention sort: urgent first; equal rank
/// keeps arrival order (oldest first, so the queue
/// drains in the order things went wrong). Returns
/// a new list; [items] is untouched.
List<T> sortByAttention<T>(
  List<T> items, {
  required AttentionTier Function(T item) tierOf,
  required bool Function(T item) hasActionOf,
  required int Function(T item) arrivalOrderOf,
}) {
  final decorated = [
    for (var i = 0; i < items.length; i++) (index: i, item: items[i]),
  ];
  decorated.sort((a, b) {
    final rankA = attentionRank(tierOf(a.item), hasAction: hasActionOf(a.item));
    final rankB = attentionRank(tierOf(b.item), hasAction: hasActionOf(b.item));
    if (rankA != rankB) return rankA.compareTo(rankB);
    final byArrival = arrivalOrderOf(a.item).compareTo(arrivalOrderOf(b.item));
    if (byArrival != 0) return byArrival;
    return a.index.compareTo(b.index);
  });
  return [for (final entry in decorated) entry.item];
}
