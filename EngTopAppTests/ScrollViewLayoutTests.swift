import XCTest
import SwiftUI
import UIKit
@testable import EngTopApp

/// 回归测试：readableWidth 不能改变 ScrollView 的 contentSize，
/// 否则页面会“翻不到底”。曾因直接用 GeometryReader 包裹滚动内容导致高度塌缩到 10pt。
final class ScrollViewLayoutTests: XCTestCase {

    private func findScrollView(_ view: UIView) -> UIScrollView? {
        if let scroll = view as? UIScrollView { return scroll }
        for sub in view.subviews {
            if let found = findScrollView(sub) { return found }
        }
        return nil
    }

    private func measure(width: CGFloat = 390, _ make: () -> ScrollView<some View>) -> CGSize {
        let host = UIHostingController(rootView: make())
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: width, height: 600))
        window.rootViewController = host
        window.makeKeyAndVisible()
        host.view.setNeedsLayout()
        host.view.layoutIfNeeded()
        return findScrollView(host.view)?.contentSize ?? .zero
    }

    private func longList() -> ScrollView<some View> {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(0..<60, id: \.self) { i in
                    Text("row \(i)").frame(height: 44).frame(maxWidth: .infinity)
                }
            }
        }
    }

    func testUnmodifiedScrollContentHeight() {
        XCTAssertGreaterThan(measure { longList() }.height, 2000)
    }

    func testReadableWidthKeepsScrollContentReachableOnCompactScreen() {
        let size = measure {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(0..<60, id: \.self) { i in
                        Text("row \(i)").frame(height: 44).frame(maxWidth: .infinity)
                    }
                }
                .readableWidth()
            }
        }
        XCTAssertGreaterThan(size.height, 2000, "窄屏下必须能滚动到列表底部")
    }

    func testReadableWidthKeepsScrollContentReachableWhenUnfolded() {
        let size = measure(width: 669) {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(0..<60, id: \.self) { i in
                        Text("row \(i)").frame(height: 44).frame(maxWidth: .infinity)
                    }
                }
                .readableWidth()
            }
        }
        XCTAssertGreaterThan(size.height, 2000, "折叠屏展开态也必须能滚动到列表底部")
    }
}
