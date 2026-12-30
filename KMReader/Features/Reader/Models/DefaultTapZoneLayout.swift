//
// DefaultTapZoneLayout.swift
//
//

import Foundation

/// What the Default tap zone preset means to a reader. DIVINA and EPUB share
/// `TapZoneMode` and its stored raw values, but not this layout.
enum DefaultTapZoneLayout: Hashable, Sendable {
  /// Previous, controls, and next columns.
  case columns
  /// Next everywhere except the center column (controls) and the top cell on
  /// the previous side. The top center cell is the default 180° flip zone.
  case readingFirst
}
