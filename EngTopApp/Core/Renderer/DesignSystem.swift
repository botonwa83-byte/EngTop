import SwiftUI

// MARK: - 设计系统（移植自 PhysicsApex）：统一间距 / 圆角 / 字阶 / 卡片样式

enum Spacing {
    static let xxs: CGFloat = 2
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    /// 输入框 / 表单行内边距
    static let field: CGFloat = 14
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    /// 页面左右留白
    static let page: CGFloat = 24
    static let xxl: CGFloat = 28
}

enum Radius {
    static let chip: CGFloat = 8
    /// 输入框 / 小控件
    static let field: CGFloat = 10
    static let inner: CGFloat = 12
    /// 卡片 / 磁贴
    static let tile: CGFloat = 16
    static let card: CGFloat = 20
    static let hero: CGFloat = 24
}

enum AppFont {
    static let sectionTitle = Font.headline
    static let cardTitle = Font.subheadline.weight(.bold)
    static let body = Font.subheadline
    static let caption = Font.caption
    static let chip = Font.system(size: 11, weight: .semibold)
    /// 11 号正文（辅助说明）
    static let micro = Font.system(size: 11)
    /// 12 号正文
    static let small = Font.system(size: 12)
    /// 13 号说明
    static let footnote = Font.system(size: 13)
    /// 14 号小标题
    static let subhead = Font.system(size: 14, weight: .semibold)
    /// 16 号加粗
    static let bodyBold = Font.system(size: 16, weight: .bold)
    /// 大数字展示
    static let heroNumber = Font.system(size: 48)
    static func bigStat(_ size: CGFloat = 30) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }
}

extension View {
    func cardShadow() -> some View {
        shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
    func cardSurface(padding: CGFloat = Spacing.xl) -> some View {
        self
            .padding(padding)
            .background(Color.apexCardSurface)
            .cornerRadius(Radius.card)
            .cardShadow()
    }

    /// 大屏适配：在 regular 宽度（iPad）或折叠屏展开态下把正文限制为可读最大宽度并居中，
    /// 避免卡片/文字在大屏上拉满变形；窄屏（折叠态 iPhone）下完全无影响。
    /// 用法：套在 ScrollView 内容容器（如 VStack）的最外层。
    func readableWidth(_ maxWidth: CGFloat = 640) -> some View {
        modifier(ReadableWidthModifier(maxWidth: maxWidth))
    }
}

private struct ReadableWidthModifier: ViewModifier {
    let maxWidth: CGFloat
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var measuredWidth: CGFloat = 0

    func body(content: Content) -> some View {
        // 只能用 background 里的 GeometryReader 测量宽度：直接把滚动内容包进
        // GeometryReader 会让 ScrollView 的 contentSize 塌成极小值，导致翻不到底。
        let measured = content
            .background(
                GeometryReader { proxy in
                    Color.clear.preference(key: ContentWidthPreferenceKey.self, value: proxy.size.width)
                }
            )
            .onPreferenceChange(ContentWidthPreferenceKey.self) { measuredWidth = $0 }

        Group {
            if AdaptiveLayout.isWide(width: measuredWidth, sizeClass: sizeClass) {
                measured
                    .frame(maxWidth: maxWidth)
                    .frame(maxWidth: .infinity)   // 撑满可用宽度并把受限内容居中
            } else {
                measured
            }
        }
    }
}

// MARK: - 流式布局（标签自动换行）

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(proposal: proposal, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (positions: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            maxX = max(maxX, x)
        }
        return (positions, CGSize(width: maxX, height: y + rowHeight))
    }
}

// MARK: - 通用小组件

/// 段位 / 标签药丸
struct TagChip: View {
    let text: String
    var color: Color = .apexLava
    var body: some View {
        Text(text)
            .font(AppFont.chip)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .foregroundColor(color)
            .clipShape(Capsule())
    }
}

/// 区块标题
struct SectionHeader: View {
    let title: String
    var systemImage: String? = nil
    var accent: Color = .apexLava
    var body: some View {
        HStack(spacing: 6) {
            if let systemImage {
                Image(systemName: systemImage).foregroundColor(accent)
            }
            Text(title).font(AppFont.sectionTitle)
            Spacer()
        }
    }
}

/// 空状态（iOS16 兼容 ContentUnavailableView）
struct ContentUnavailableViewCompat: View {
    let title: String
    let systemImage: String
    let description: String
    var body: some View {
        VStack(spacing: Spacing.md) {
            Image(systemName: systemImage).font(.system(size: 48)).foregroundColor(.secondary)
            Text(title).font(.headline)
            Text(description).font(.subheadline).foregroundColor(.secondary)
                .multilineTextAlignment(.center).padding(.horizontal, Spacing.xxl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.apexBackground.ignoresSafeArea())
    }
}
