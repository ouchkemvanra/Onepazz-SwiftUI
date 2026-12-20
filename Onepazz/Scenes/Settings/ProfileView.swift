//
//  ProfileView.swift
//  Onepazz
//
//  Created by Claude on 10/26/25.
//

import SwiftUI

struct ProfileView: View {
    @CurrentTheme var theme

    @State private var userName = "Por Sokunviseth"

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.xl) {
                // Profile Avatar
                VStack(spacing: Spacing.m) {
                    Circle()
                        .fill(Color(theme.colors.surfaceVariant))
                        .frame(width: 120, height: 120)
                        .overlay(
                            Image(systemName: "person.fill")
                                .font(.system(size: 50))
                                .foregroundColor(Color(theme.colors.textTertiary))
                        )

                    HStack(spacing: Spacing.xs) {
                        Text(userName)
                            .appFont(.headline)
                            .foregroundStyle(Color(theme.colors.textPrimary))

                        Button {
                            // Handle edit name
                        } label: {
                            Image(systemName: "pencil")
                                .font(.system(size: 14))
                                .foregroundColor(Color(theme.colors.textSecondary))
                        }
                    }
                }
                .padding(.top, Spacing.l)

                // Personal Information
                InfoCard(title: "personal_information".localized) {
                    InfoRow(label: "name".localized, value: userName)
                    InfoRow(label: "gender".localized, value: "male".localized)
                    InfoRow(label: "phone".localized, value: "070 124 123")
                    InfoRow(label: "join_since".localized, value: "October 2023")
                    InfoRow(label: "company".localized, value: "Wing Bank")
                }

                // Subscription Information
                InfoCard(title: "subscription_information".localized) {
                    InfoRow(label: "type".localized, value: "standard".localized)
                    InfoRow(label: "price".localized, value: "$29.99 per month")
                    InfoRow(label: "expire_date".localized, value: "June 12 2025")

                    // Subscription Plan Section
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        HStack {
                            Button {
                                // Switch to Basic
                            } label: {
                                Text("basic".localized)
                                    .appFont(.subhead)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, Spacing.l)
                                    .padding(.vertical, Spacing.xs)
                                    .background(
                                        RoundedRectangle(cornerRadius: 20)
                                            .fill(Color.cyan)
                                    )
                            }

                            Spacer()
                        }

                        VStack(alignment: .leading, spacing: Spacing.s) {
                            Text("free".localized)
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)

                            Text("forever".localized)
                                .appFont(.subhead)
                                .foregroundColor(.white.opacity(0.8))

                            VStack(alignment: .leading, spacing: Spacing.xs) {
                                HStack(spacing: Spacing.xs) {
                                    Text("•")
                                        .foregroundColor(.white)
                                    Text("100_gyms".localized)
                                        .appFont(.subhead)
                                        .foregroundColor(.white)
                                }

                                HStack(spacing: Spacing.xs) {
                                    Text("•")
                                        .foregroundColor(.white)
                                    Text("20_sport_clubs".localized)
                                        .appFont(.subhead)
                                        .foregroundColor(.white)
                                }
                            }
                            .padding(.top, Spacing.s)
                        }
                        .padding(Spacing.l)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            LinearGradient(
                                colors: [Color(red: 0.3, green: 0.5, blue: 0.6), Color(red: 0.2, green: 0.3, blue: 0.4)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(Radius.l)
                    }
                    .padding(.top, Spacing.m)
                }

                // Subscription History
                VStack(alignment: .leading, spacing: Spacing.m) {
                    Text("subscription_history".localized)
                        .appFont(.headline)
                        .foregroundStyle(Color(theme.colors.textPrimary))

                    HistoryCard(
                        price: "$29.99",
                        type: "Standard",
                        time: "11:00 am",
                        date: "January 2025"
                    )
                }
                .padding(.horizontal, Spacing.xl)
                .padding(.bottom, Spacing.xl)
            }
        }
        .background(Color(theme.colors.background))
        .navigationTitle("profile".localized)
        .navigationBarTitleDisplayMode(.inline)
        .scanButtonVisible(false)
    }
}

// MARK: - Info Card

struct InfoCard<Content: View>: View {
    @CurrentTheme var theme

    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            Text(title)
                .appFont(.headline)
                .foregroundStyle(Color(theme.colors.textPrimary))

            VStack(spacing: 0) {
                content
            }
        }
        .padding(Spacing.l)
        .background(Color(theme.colors.surface))
        .cornerRadius(Radius.l)
        .padding(.horizontal, Spacing.xl)
    }
}

// MARK: - Info Row

struct InfoRow: View {
    @CurrentTheme var theme

    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .appFont(.subhead)
                .foregroundStyle(Color(theme.colors.textSecondary))
                .frame(width: 100, alignment: .leading)

            Text(value)
                .appFont(.subhead)
                .foregroundStyle(Color(theme.colors.textPrimary))

            Spacer()
        }
        .padding(.vertical, Spacing.m)
    }
}

// MARK: - History Card

struct HistoryCard: View {
    @CurrentTheme var theme

    let price: String
    let type: String
    let time: String
    let date: String

    var body: some View {
        HStack {
            Text("\(price) (\(type))")
                .appFont(.subhead)
                .foregroundStyle(Color(theme.colors.textPrimary))

            Spacer()

            Text(time)
                .appFont(.subhead)
                .foregroundStyle(Color(theme.colors.textSecondary))

            Spacer()

            Text(date)
                .appFont(.subhead)
                .foregroundStyle(Color(theme.colors.textSecondary))
        }
        .padding(Spacing.l)
        .background(Color(theme.colors.surface))
        .cornerRadius(Radius.l)
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        ProfileView()
    }
}
