//
//  SettingsView.swift
//  Onepazz
//
//  Created by Claude on 10/26/25.
//

import SwiftUI

struct SettingsView: View {
    @CurrentTheme var theme
    @StateObject private var viewModel: SettingsViewModel
    @ObservedObject private var languageManager = LanguageManager.shared

    init(authRepository: any AuthRepositoryProtocol, sessionManager: any SessionManagementProtocol) {
        _viewModel = StateObject(wrappedValue: SettingsViewModel(
            authRepository: authRepository,
            sessionManager: sessionManager
        ))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                // Settings Section
                SettingsCard {
                    SettingsRow(icon: "person.circle", title: "profile".localized, destination: AnyView(ProfileView()))
                    Divider().padding(.leading, 56)
                    SettingsRow(
                        icon: "globe",
                        title: "language".localized,
                        value: languageManager.currentLanguage.nativeName,
                        destination: AnyView(LanguageView())
                    )
                    Divider().padding(.leading, 56)
                    SettingsRow(icon: "bell.circle", title: "notifications".localized, destination: AnyView(NotificationSettingsView()))
                    Divider().padding(.leading, 56)
                    SettingsRow(icon: "paintpalette", title: "theme_settings".localized, destination: AnyView(ThemeSwitcherView()))
                    Divider().padding(.leading, 56)
                    SettingsRow(icon: "creditcard.circle", title: "plan_and_pricing".localized, destination: AnyView(BecomeMemberView()))
                }

                // Info Section
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    SettingsSectionHeader(title: "info".localized)

                    SettingsCard {
                        SettingsRow(icon: "info.circle.fill", title: "about_us".localized, destination: AnyView(AboutUsView()))
                        Divider().padding(.leading, 56)
                        SettingsRow(icon: "book.circle.fill", title: "our_story".localized, destination: AnyView(ContentPageView.ourStory))
                        Divider().padding(.leading, 56)
                        SettingsRow(icon: "doc.text.fill", title: "terms_and_conditions".localized, destination: AnyView(ContentPageView.termsAndConditions))
                    }
                }

                // Social Section
                VStack(alignment: .leading, spacing: Spacing.m) {
                    SettingsSectionHeader(title: "social".localized)

                    HStack(spacing: Spacing.l) {
                        ForEach(SocialLink.allCases) { link in
                            SocialButton(link: link)
                        }
                    }
                    .padding(.horizontal, Spacing.xl)
                }

                // Sign Out Button
                Button {
                    viewModel.showSignOutConfirmation = true
                } label: {
                    Group {
                        if viewModel.isSigningOut {
                            ProgressView()
                        } else {
                            Text("sign_out".localized)
                                .appFont(.body)
                                .foregroundStyle(Color(theme.colors.error))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.l)
                    .background(
                        RoundedRectangle(cornerRadius: Radius.l, style: .continuous)
                            .fill(Color(theme.colors.surface))
                    )
                }
                .disabled(viewModel.isSigningOut)
                .padding(.horizontal, Spacing.xl)

                // Version
                Text("version_format".localized(viewModel.appVersion))
                    .appFont(.subhead)
                    .foregroundStyle(Color(theme.colors.textSecondary))
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.bottom, 100)
            }
            .padding(.top, Spacing.m)
        }
        .background(Color(theme.colors.background))
        .navigationTitle("settings".localized)
        .navigationBarTitleDisplayMode(.large)
        .scanButtonVisible(true)
        .alert("sign_out_confirm_title".localized, isPresented: $viewModel.showSignOutConfirmation) {
            Button("cancel".localized, role: .cancel) {}
            Button("sign_out".localized, role: .destructive) {
                Task { await viewModel.signOut() }
            }
        } message: {
            Text("sign_out_confirm_message".localized)
        }
    }
}

// MARK: - Settings Section Header

struct SettingsSectionHeader: View {
    @CurrentTheme var theme
    let title: String

    var body: some View {
        Text(title)
            .appFont(.headline)
            .foregroundStyle(Color(theme.colors.textSecondary))
            .padding(.horizontal, Spacing.xl)
    }
}

// MARK: - Settings Card

struct SettingsCard<Content: View>: View {
    @CurrentTheme var theme
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .background(Color(theme.colors.surface))
        .cornerRadius(Radius.l)
        .padding(.horizontal, Spacing.xl)
    }
}

// MARK: - Settings Row

struct SettingsRow: View {
    @CurrentTheme var theme
    let icon: String
    let title: String
    var value: String? = nil
    let destination: AnyView

    var body: some View {
        NavigationLink(destination: destination.customBackButton()) {
            HStack(spacing: Spacing.m) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(Color(theme.colors.textPrimary))
                    .frame(width: 24)

                Text(title)
                    .appFont(.subhead)
                    .foregroundStyle(Color(theme.colors.textPrimary))

                Spacer()

                if let value {
                    Text(value)
                        .appFont(.subhead)
                        .foregroundStyle(Color(theme.colors.textSecondary))
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundStyle(Color(theme.colors.textSecondary))
            }
            .padding(.horizontal, Spacing.l)
            .padding(.vertical, Spacing.l)
        }
    }
}

// MARK: - Social Button

struct SocialButton: View {
    @CurrentTheme var theme
    // Read here rather than in SettingsView: the action isn't Equatable, so reading it in the view
    // that owns the NavigationLinks re-renders it on every navigation change and loops the push
    @Environment(\.openURL) private var openURL
    let link: SocialLink

    var body: some View {
        Button {
            if let url = link.url { openURL(url) }
        } label: {
            Circle()
                .fill(Color(theme.colors.textPrimary))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: link.systemImage)
                        .font(.system(size: 20))
                        .foregroundStyle(Color(theme.colors.background))
                )
        }
        .accessibilityLabel(link.displayName)
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        SettingsView(
            authRepository: AuthRepository(api: APIManager()),
            sessionManager: SessionManager(tokenManager: APIManager())
        )
    }
}
