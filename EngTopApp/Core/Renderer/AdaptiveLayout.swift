import SwiftUI

/// 折叠屏 / 大屏自适应规则。
///
/// iPhone Duo 展开后可用宽度接近平板，但系统不一定把 horizontalSizeClass
/// 切到 .regular，因此除尺寸类之外，一律再用实际可用宽度做断点判断。
/// 所有视图都停留在系统安全区内，铰链区域不会被内容覆盖。
enum AdaptiveLayout {

    /// 达到该宽度即视为展开态 / 横屏 / 平板，启用多列与可读宽度约束。
    /// iPhone Duo 折叠态约 466pt、展开态约 669pt，取 600 作为分界。
    static let wideThreshold: CGFloat = 600

    /// 磁贴的理想最小宽度；列数由可用宽度推导，而不是写死 2 列。
    static let preferredTileWidth: CGFloat = 170

    static func isWide(width: CGFloat, sizeClass: UserInterfaceSizeClass?) -> Bool {
        sizeClass == .regular || width >= wideThreshold
    }

    /// 窄屏 2 列，展开态最多 4 列；宽度尚未测得时按最保守的 2 列渲染。
    static func columnCount(width: CGFloat, minTileWidth: CGFloat = preferredTileWidth) -> Int {
        guard width > 0 else { return 2 }
        return max(2, min(4, Int((width / minTileWidth).rounded(.down))))
    }

    static func gridColumns(
        width: CGFloat,
        spacing: CGFloat = Spacing.md,
        minTileWidth: CGFloat = preferredTileWidth
    ) -> [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: spacing),
              count: columnCount(width: width, minTileWidth: minTileWidth))
    }
}

// MARK: - 容器宽度读取

private struct ContentWidthPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

extension View {

    /// 读取父容器分配给当前视图的宽度（已排除安全区/铰链区域）。
    /// 用 preference 回传而不是在 ScrollView 里直接层层嵌套 GeometryReader，
    /// 避免高度提案丢失导致列表高度塌陷。
    func onContentWidthChange(_ action: @escaping (CGFloat) -> Void) -> some View {
        background(
            GeometryReader { proxy in
                Color.clear.preference(key: ContentWidthPreferenceKey.self, value: proxy.size.width)
            }
        )
        .onPreferenceChange(ContentWidthPreferenceKey.self, perform: action)
    }
}
