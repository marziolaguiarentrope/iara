import SwiftUI

// MARK: - Color Palette

extension Color {
    // Primary brand colors
    static let iaraRose = Color("IaraRose")           // #E8547A - Primary pink/rose
    static let iaraLilac = Color("IaraLilac")         // #9B6FD4 - Secondary purple
    static let iaraBlush = Color("IaraBlush")         // #F7C5D3 - Light pink background
    static let iaraCream = Color("IaraCream")         // #FDF8F0 - Warm off-white

    // Cycle phase colors
    static let phaseMenstruation = Color("PhaseMenstruation") // #E05C7B
    static let phaseFollicular = Color("PhaseFollicular")     // #6DB8F5
    static let phaseOvulation = Color("PhaseOvulation")       // #52C98D
    static let phaseLuteal = Color("PhaseLuteal")             // #C08FF5

    // Neutral & semantic
    static let iaraText = Color("IaraText")           // #1A1A2E
    static let iaraSubtext = Color("IaraSubtext")     // #6B7280
    static let iaraBackground = Color("IaraBackground") // #FAFAFA
    static let iaraCard = Color("IaraCard")           // #FFFFFF
    static let iaraDivider = Color("IaraDivider")     // #F0EBF4

    // Fallback computed colors for preview/simulator without asset catalog
    static var iaraRoseFallback: Color { Color(red: 0.91, green: 0.33, blue: 0.48) }
    static var iaraLilacFallback: Color { Color(red: 0.61, green: 0.44, blue: 0.83) }
    static var iaraBlushFallback: Color { Color(red: 0.97, green: 0.77, blue: 0.83) }
    static var iaraCreamFallback: Color { Color(red: 0.99, green: 0.97, blue: 0.94) }
}

// MARK: - Typography

struct IaraFont {
    static func display(_ size: CGFloat = 32) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    static func title(_ size: CGFloat = 22) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }

    static func headline(_ size: CGFloat = 17) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }

    static func body(_ size: CGFloat = 15) -> Font {
        .system(size: size, weight: .regular, design: .default)
    }

    static func caption(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .medium, design: .default)
    }
}

// MARK: - Spacing

enum IaraSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

// MARK: - Corner Radius

enum IaraRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let full: CGFloat = 999
}

// MARK: - Gradient

extension LinearGradient {
    static var iaraGradient: LinearGradient {
        LinearGradient(
            colors: [Color(red: 0.91, green: 0.33, blue: 0.48), Color(red: 0.61, green: 0.44, blue: 0.83)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var iараSoftGradient: LinearGradient {
        LinearGradient(
            colors: [Color(red: 0.97, green: 0.77, blue: 0.83), Color(red: 0.87, green: 0.77, blue: 0.97)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Reusable Components

struct IaraPrimaryButton: View {
    let title: String
    let action: () -> Void
    var isLoading: Bool = false
    var isDisabled: Bool = false

    var body: some View {
        Button(action: action) {
            ZStack {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text(title)
                        .font(IaraFont.headline())
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                isDisabled
                    ? Color.gray.opacity(0.4)
                    : LinearGradient.iaraGradient
            )
            .clipShape(RoundedRectangle(cornerRadius: IaraRadius.full))
        }
        .disabled(isDisabled || isLoading)
    }
}

struct IaraSecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(IaraFont.headline())
                .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(Color(red: 0.97, green: 0.77, blue: 0.83).opacity(0.3))
                .clipShape(RoundedRectangle(cornerRadius: IaraRadius.full))
        }
    }
}

struct IaraCard<Content: View>: View {
    @ViewBuilder var content: Content
    var padding: CGFloat = IaraSpacing.md

    var body: some View {
        content
            .padding(padding)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: IaraRadius.lg))
            .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 4)
    }
}

struct IaraTag: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(IaraFont.caption(11))
            .fontWeight(.semibold)
            .foregroundColor(color)
            .padding(.horizontal, IaraSpacing.sm)
            .padding(.vertical, IaraSpacing.xs)
            .background(color.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: IaraRadius.full))
    }
}

struct PremiumBadge: View {
    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "crown.fill")
                .font(.system(size: 9))
            Text("Pro")
                .font(.system(size: 10, weight: .bold))
        }
        .foregroundColor(.white)
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(LinearGradient.iaraGradient)
        .clipShape(Capsule())
    }
}

struct IaraEmptyState: View {
    let icon: String
    let title: String
    let subtitle: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: IaraSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48).opacity(0.4))

            Text(title)
                .font(IaraFont.headline())
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                .multilineTextAlignment(.center)

            Text(subtitle)
                .font(IaraFont.body())
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            if let actionTitle, let action {
                IaraPrimaryButton(title: actionTitle, action: action)
                    .padding(.top, IaraSpacing.sm)
            }
        }
        .padding(IaraSpacing.xl)
    }
}
