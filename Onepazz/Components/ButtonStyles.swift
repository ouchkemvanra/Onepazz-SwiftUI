import SwiftUI

public struct PrimaryButtonStyle: ButtonStyle {
    @CurrentTheme private var theme

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.vertical, Spacing.s)
            .padding(.horizontal, Spacing.l)
            .background(Color(theme.colors.accent))
            .foregroundStyle(Color(theme.colors.onPrimary))
            .clipShape(RoundedRectangle(cornerRadius: Radius.m, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1.0)
    }
}

public struct SecondaryButtonStyle: ButtonStyle {
    @CurrentTheme private var theme

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.vertical, Spacing.s)
            .padding(.horizontal, Spacing.l)
            .background(Color(theme.colors.surfaceVariant))
            .foregroundStyle(Color(theme.colors.textPrimary))
            .clipShape(RoundedRectangle(cornerRadius: Radius.m, style: .continuous))
            .opacity(configuration.isPressed ? 0.85 : 1.0)
    }
}

public struct DestructiveButtonStyle: ButtonStyle {
    @CurrentTheme private var theme

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.vertical, Spacing.s)
            .padding(.horizontal, Spacing.l)
            .background(Color(theme.colors.error).opacity(0.15))
            .foregroundStyle(Color(theme.colors.error))
            .clipShape(RoundedRectangle(cornerRadius: Radius.m, style: .continuous))
            .opacity(configuration.isPressed ? 0.85 : 1.0)
    }
}
