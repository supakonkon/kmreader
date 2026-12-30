import CoreGraphics
import Foundation

enum ReaderFlipTapZone: String, CaseIterable, Hashable {
  case disabled
  case topLeft, topCenter, topRight, middleLeft, middleRight, bottomLeft, bottomCenter, bottomRight

  /// Used until the reader picks a zone; an explicit choice is stored and kept.
  static let defaultZone: ReaderFlipTapZone = .topCenter

  /// The viewport flips only in landscape LTR or RTL reading on iPad.
  static func isAvailable(isLandscape: Bool, readingDirection: ReadingDirection) -> Bool {
    PlatformHelper.isPad && isLandscape && (readingDirection == .ltr || readingDirection == .rtl)
  }

  var cell: (row: Int, column: Int)? {
    switch self {
    case .disabled: return nil
    case .topLeft: return (0, 0)
    case .topCenter: return (0, 1)
    case .topRight: return (0, 2)
    case .middleLeft: return (1, 0)
    case .middleRight: return (1, 2)
    case .bottomLeft: return (2, 0)
    case .bottomCenter: return (2, 1)
    case .bottomRight: return (2, 2)
    }
  }

  func matches(x: CGFloat, y: CGFloat) -> Bool {
    guard let cell, x.isFinite, y.isFinite else { return false }
    let row = Int(min(max(y, 0), 0.999_999) * 3)
    let column = Int(min(max(x, 0), 0.999_999) * 3)
    return row == cell.row && column == cell.column
  }

  var displayName: String {
    switch self {
    case .disabled: return String(localized: "Disabled", table: "SupakonReader")
    case .topLeft: return String(localized: "Top left", table: "SupakonReader")
    case .topCenter: return String(localized: "Top center", table: "SupakonReader")
    case .topRight: return String(localized: "Top right", table: "SupakonReader")
    case .middleLeft: return String(localized: "Middle left", table: "SupakonReader")
    case .middleRight: return String(localized: "Middle right", table: "SupakonReader")
    case .bottomLeft: return String(localized: "Bottom left", table: "SupakonReader")
    case .bottomCenter: return String(localized: "Bottom center", table: "SupakonReader")
    case .bottomRight: return String(localized: "Bottom right", table: "SupakonReader")
    }
  }
}
