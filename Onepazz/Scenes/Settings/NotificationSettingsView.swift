//
//  NotificationSettingsView.swift
//  Onepazz
//

import SwiftUI

/// Notification preferences, stored on the device only for now
struct NotificationSettingsView: View {
    @CurrentTheme var theme

    @AppStorage("notifications.checkInReminders") private var checkInReminders = true
    @AppStorage("notifications.membershipUpdates") private var membershipUpdates = true
    @AppStorage("notifications.promotions") private var promotions = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.s) {
                SettingsCard {
                    NotificationToggleRow(
                        title: "checkin_reminders".localized,
                        subtitle: "checkin_reminders_description".localized,
                        isOn: $checkInReminders
                    )
                    Divider().padding(.leading, Spacing.l)
                    NotificationToggleRow(
                        title: "membership_updates".localized,
                        subtitle: "membership_updates_description".localized,
                        isOn: $membershipUpdates
                    )
                    Divider().padding(.leading, Spacing.l)
                    NotificationToggleRow(
                        title: "promotions".localized,
                        subtitle: "promotions_description".localized,
                        isOn: $promotions
                    )
                }

                Text("notifications_footer".localized)
                    .appFont(.footnote)
                    .foregroundStyle(Color(theme.colors.textSecondary))
                    .padding(.horizontal, Spacing.xl + Spacing.l)
            }
            .padding(.top, Spacing.m)
        }
        .background(Color(theme.colors.background))
        .navigationTitle("notifications".localized)
        .navigationBarTitleDisplayMode(.inline)
        .scanButtonVisible(false)
    }
}

// MARK: - Notification Toggle Row

private struct NotificationToggleRow: View {
    @CurrentTheme var theme
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(title)
                    .appFont(.body)
                    .foregroundStyle(Color(theme.colors.textPrimary))
                Text(subtitle)
                    .appFont(.footnote)
                    .foregroundStyle(Color(theme.colors.textSecondary))
            }
        }
        .tint(Color(theme.colors.success))
        .padding(Spacing.l)
    }
}

#Preview {
    NavigationStack {
        NotificationSettingsView()
    }
}
