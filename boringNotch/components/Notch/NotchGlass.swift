//
//  NotchGlass.swift
//  boringNotch
//

import Defaults
import SwiftUI

enum NotchGlass {
    /// Liquid Glass needs macOS 26. Older systems keep the solid black notch.
    static var isSupported: Bool {
        if #available(macOS 26.0, *) { return true }
        return false
    }

    /// Global default behind the Liquid Glass slider in System Settings > Appearance,
    /// from 0 (clear) to 1 (tinted). It's undocumented, and unset until the slider is moved.
    static let systemTintAmountKey = "NSGlassTintAmount"
    static let defaultTintAmount = 0.5

    /// Clear glass doesn't dim what's behind it, so even the clearest setting keeps a
    /// slight tint for text.
    static func tintOpacity(for amount: Double) -> Double {
        0.05 + 0.6 * min(max(amount, 0), 1)
    }

    static var isActive: Bool { isSupported && Defaults[.liquidGlass] }

    /// Lower brightness bound for text tinted with the album art color.
    static var minimumTextBrightness: CGFloat { isActive ? 0.9 : 0.6 }
}

extension Color {
    /// Secondary text in the notch. Mid-gray disappears on glass, so use translucent white there.
    static func notchSecondary(solid: Color = .gray) -> Color {
        NotchGlass.isActive ? .white.opacity(0.75) : solid
    }
}

/// Liquid Glass in the shape of the notch, styled after the Dock: clear glass with a light rim.
struct NotchGlassBackground<S: Shape>: View {
    let shape: S

    @Default(.liquidGlassMatchesSystem) private var matchesSystem
    @Default(.liquidGlassTintAmount) private var tintAmount
    @AppStorage(NotchGlass.systemTintAmountKey) private var systemTintAmount = NotchGlass.defaultTintAmount

    private var tintOpacity: Double {
        NotchGlass.tintOpacity(for: matchesSystem ? systemTintAmount : tintAmount)
    }

    var body: some View {
        if #available(macOS 26.0, *) {
            Color.clear
                .glassEffect(.clear.tint(.black.opacity(tintOpacity)), in: shape)
                .overlay {
                    shape
                        .stroke(.white.opacity(0.25), lineWidth: 1)
                        // The notch hangs from the screen edge, so it has no rim along the top.
                        .mask { Rectangle().padding(.top, 1) }
                }
        }
    }
}

/// Fill for the parts of the notch that blend into its background: black on the solid
/// notch, see-through on glass (a hardware notch is already black there).
struct NotchBlendFill: View {
    @Default(.liquidGlass) private var liquidGlass

    var body: some View {
        liquidGlass && NotchGlass.isSupported ? Color.clear : Color.black
    }
}
