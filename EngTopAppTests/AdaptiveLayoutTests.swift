import XCTest
@testable import EngTopApp

final class AdaptiveLayoutTests: XCTestCase {

    func testColumnCountAdaptsToFoldableWidth() {
        XCTAssertEqual(AdaptiveLayout.columnCount(width: 390), 2, "折叠态窄屏保持两列")
        XCTAssertEqual(AdaptiveLayout.columnCount(width: 520), 3, "中等宽度扩展到三列")
        XCTAssertEqual(AdaptiveLayout.columnCount(width: 900), 4, "展开态最多四列")
        XCTAssertEqual(AdaptiveLayout.columnCount(width: 0), 2, "宽度尚未测得时保守取两列")
    }

    func testWideDetectionUsesWidthEvenWhenSizeClassIsCompact() {
        XCTAssertTrue(AdaptiveLayout.isWide(width: 669, sizeClass: .compact), "iPhone Duo 展开态约 669pt，即使尺寸类仍是 compact 也要按宽屏处理")
        XCTAssertTrue(AdaptiveLayout.isWide(width: 900, sizeClass: .compact), "大屏展开态必须看实际宽度")
        XCTAssertTrue(AdaptiveLayout.isWide(width: 400, sizeClass: .regular), "iPad 等 regular 尺寸类始终是宽屏")
        XCTAssertFalse(AdaptiveLayout.isWide(width: 466, sizeClass: .compact), "iPhone Duo 折叠态约 466pt，不做大屏约束")
    }

    func testGridColumnsMatchColumnCount() {
        XCTAssertEqual(AdaptiveLayout.gridColumns(width: 390, spacing: 8).count, 2)
        XCTAssertEqual(AdaptiveLayout.gridColumns(width: 900, spacing: 8).count, 4)
    }
}
