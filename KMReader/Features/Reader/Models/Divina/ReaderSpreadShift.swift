//
// ReaderSpreadShift.swift
//
//

import Foundation

/// Session-only one-page shifts of the spread pairing.
///
/// A shift belongs to a run: the consecutive pairs between two breaks (cover,
/// solo page, wide page, book boundary). It shows the run's first page alone,
/// so every spread of the run moves by one page and paging stays in step in
/// both directions, without a lone page where the reader happened to shift.
struct ReaderSpreadShift {
  private(set) var anchors: Set<ReaderPageID> = []
  /// Anchors in effect in the current view items, as the generator reported.
  private(set) var appliedAnchors: Set<ReaderPageID> = []

  mutating func updateAppliedAnchors(_ appliedAnchors: Set<ReaderPageID>) {
    self.appliedAnchors = appliedAnchors
  }

  /// Anchor shifting the run that `items[index]` belongs to. A shifted run can
  /// end with a page left without a partner; `canPair` tells that page from a
  /// solo or wide page, which is a break rather than part of the run.
  func appliedAnchor(
    at index: Int,
    in items: [ReaderViewItem],
    canPair: (ReaderPageID) -> Bool
  ) -> ReaderPageID? {
    guard items.indices.contains(index) else { return nil }
    switch items[index] {
    case .dual:
      break
    case .page(let id):
      if appliedAnchors.contains(id) { return id }
      guard canPair(id) else { return nil }
    default:
      return nil
    }

    let runStart = Self.firstPairIndex(before: index, in: items)
    guard runStart > 0, case .page(let id) = items[runStart - 1] else { return nil }
    return appliedAnchors.contains(id) ? id : nil
  }

  /// Toggles the shift for the run around `items[index]` and returns the page
  /// the reader should show next, or nil when there is nothing to shift.
  /// Shifting moves the spread one page forward; undoing moves it one back.
  mutating func toggle(
    at index: Int,
    in items: [ReaderViewItem],
    canPair: (ReaderPageID) -> Bool
  ) -> ReaderPageID? {
    if let anchor = appliedAnchor(at: index, in: items, canPair: canPair) {
      anchors.remove(anchor)
      return items[index].pageID
    }
    guard items.indices.contains(index), case .dual(_, let second) = items[index] else { return nil }
    anchors.insert(items[Self.firstPairIndex(before: index, in: items)].pageID)
    return second
  }

  /// Index of the first pair in the unbroken pairs right before `index`, or
  /// `index` itself when no pair precedes it.
  private static func firstPairIndex(before index: Int, in items: [ReaderViewItem]) -> Int {
    var start = index
    while start > 0, case .dual = items[start - 1] {
      start -= 1
    }
    return start
  }
}
