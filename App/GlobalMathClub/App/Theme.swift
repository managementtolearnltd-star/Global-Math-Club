import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }

    static let gmcBackground = Color(hex: 0x111827)
    static let gmcPanel = Color(hex: 0x1F2937)
    static let gmcAmber = Color(hex: 0xF59E0B)
    static let gmcGreen = Color(hex: 0x10B981)
    static let gmcBlue = Color(hex: 0x3B82F6)
    static let gmcIndigo = Color(hex: 0x6366F1)
    static let gmcSky = Color(hex: 0x38BDF8)
    static let gmcPurple = Color(hex: 0xA855F7)
    static let gmcRed = Color(hex: 0xEF4444)
    static let gmcTrack = Color(hex: 0xEEF2F7)
    static let gmcWholeBar = Color(hex: 0xCBD5E1)
    static let gmcInk = Color(hex: 0x0F172A)
    static let gmcSubtle = Color(hex: 0x334155)
}

/// The dark header panel with the coloured "GLOBAL MATH CLUB" badge, as in the App Store screenshots.
struct HeroHeader: View {
    let badgeColor: Color
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(verbatim: "GLOBAL MATH CLUB")
                .font(.caption.weight(.heavy))
                .foregroundStyle(Color.gmcInk)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(badgeColor, in: RoundedRectangle(cornerRadius: 6))
            Text(title)
                .font(.title.bold())
                .foregroundStyle(.white)
            Text(subtitle)
                .foregroundStyle(Color.white.opacity(0.65))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color.gmcPanel, in: RoundedRectangle(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
}

/// The white rounded card that holds the visual explanations.
struct WhiteCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            content
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(Color.gmcInk)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.gmcSubtle, lineWidth: 3))
        .environment(\.colorScheme, .light)
    }
}

/// A labelled horizontal bar that fills to `value` (0...1).
struct ProgressBarRow: View {
    let label: Text
    let value: Double
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            label
                .font(.subheadline.bold())
                .foregroundStyle(Color.gmcSubtle)
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8).fill(Color.gmcTrack)
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color)
                        .frame(width: proxy.size.width * min(max(value, 0), 1))
                }
            }
            .frame(height: 34)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(Text(value, format: .percent.precision(.fractionLength(0))))
    }
}

/// A bar split into `total` equal pieces, of which the first `filled` are coloured.
struct SegmentedBar: View {
    let total: Int
    let filled: Int
    let color: Color
    var emptyColor: Color = .gmcTrack
    var numbered = false

    var body: some View {
        HStack(spacing: total > 20 ? 1 : 3) {
            ForEach(0..<max(total, 1), id: \.self) { index in
                RoundedRectangle(cornerRadius: 4)
                    .fill(index < filled ? color : emptyColor)
                    .overlay {
                        if numbered && index < filled {
                            Text(verbatim: "\(index + 1)")
                                .font(.caption2.bold())
                                .foregroundStyle(.white)
                                .minimumScaleFactor(0.5)
                        }
                    }
            }
        }
        .frame(height: 34)
        .accessibilityHidden(true)
    }
}

extension View {
    /// Keeps content at a comfortable reading width on iPad.
    func readableColumn() -> some View {
        self
            .padding(16)
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
    }

    func gmcBackground() -> some View {
        self.background(Color.gmcBackground.ignoresSafeArea())
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    var color: Color = .gmcAmber

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Color.gmcInk)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(color.opacity(configuration.isPressed ? 0.7 : 1), in: RoundedRectangle(cornerRadius: 14))
    }
}
