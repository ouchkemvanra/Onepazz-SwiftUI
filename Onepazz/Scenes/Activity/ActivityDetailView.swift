//
//  ActivityDetailView.swift
//  Onepazz
//

import SwiftUI
import UIKit

/// Details of a single check-in, opened from the Activity tab's monthly list
/// Purely presentational: all formatting lives in `ActivityTimeFormatter`
struct ActivityDetailView: View {
    @CurrentTheme var theme
    @Environment(\.openURL) private var openURL

    let activity: ActivityItem
    var formatter = ActivityTimeFormatter()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                ActivityGymHeader(activity: activity)

                visitCard

                addressCard

                NavigationLink {
                    GymDetailView(gym: .mock)
                } label: {
                    Text("view_gym".localized)
                        .appFont(.headline)
                        .foregroundStyle(Color(theme.colors.onPrimary))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.l)
                        .background(
                            RoundedRectangle(cornerRadius: Radius.m, style: .continuous)
                                .fill(Color(theme.colors.primary))
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, Spacing.xl)
            .padding(.top, Spacing.m)
            .padding(.bottom, Spacing.xxl)
        }
        .background(Color(theme.colors.background))
        .navigationTitle("activity_detail_title".localized)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .scanButtonVisible(false)
        .customBackButton()
    }

    // MARK: - Visit

    private var visitCard: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            Text("activity_visit_section".localized)
                .appFont(.headline)
                .foregroundStyle(Color(theme.colors.textPrimary))

            ActivityInfoRow(
                icon: "calendar",
                title: "activity_date".localized,
                value: formatter.dateText(activity.checkInDate)
            )
            ActivityInfoRow(
                icon: "arrow.right.circle",
                title: "activity_check_in_time".localized,
                value: formatter.timeText(activity.checkInDate)
            )
            ActivityInfoRow(
                icon: "arrow.left.circle",
                title: "activity_check_out_time".localized,
                value: activity.checkOutDate.map(formatter.timeText) ?? "activity_no_checkout".localized
            )
            ActivityInfoRow(
                icon: "timer",
                title: "activity_duration".localized,
                value: formatter.durationText(from: activity.checkInDate, to: activity.checkOutDate),
                isHighlighted: activity.checkOutDate != nil
            )
        }
        .padding(Spacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(theme.colors.surface))
        .cornerRadius(Radius.l)
    }

    // MARK: - Address

    private var addressCard: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            Text("activity_location_section".localized)
                .appFont(.headline)
                .foregroundStyle(Color(theme.colors.textPrimary))

            HStack(alignment: .top, spacing: Spacing.m) {
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(Color(theme.colors.primary))

                Text(activity.address)
                    .appFont(.subhead)
                    .foregroundStyle(Color(theme.colors.textSecondary))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button(action: openDirections) {
                Label("get_direction".localized, systemImage: "arrow.triangle.turn.up.right.diamond")
                    .appFont(.subhead)
                    .foregroundStyle(Color(theme.colors.primary))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.m)
                    .background(
                        RoundedRectangle(cornerRadius: Radius.m, style: .continuous)
                            .stroke(Color(theme.colors.primary), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(Spacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(theme.colors.surface))
        .cornerRadius(Radius.l)
    }

    /// Opens Apple Maps searching for the gym's address
    private func openDirections() {
        var components = URLComponents(string: "https://maps.apple.com/")
        components?.queryItems = [URLQueryItem(name: "q", value: "\(activity.displayName), \(activity.address)")]
        if let url = components?.url {
            openURL(url)
        }
    }
}

// MARK: - Gym Header

private struct ActivityGymHeader: View {
    @CurrentTheme var theme

    let activity: ActivityItem

    private var image: UIImage? {
        activity.imageName.flatMap { UIImage(named: $0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            ZStack {
                Rectangle()
                    .fill(Color(theme.colors.surfaceVariant))

                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: "dumbbell.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(Color(theme.colors.textTertiary))
                }
            }
            .frame(height: 180)
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: Radius.l, style: .continuous))

            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(activity.gymName)
                    .appFont(.title2)
                    .foregroundStyle(Color(theme.colors.textPrimary))

                Label(activity.branch, systemImage: "building.2")
                    .appFont(.subhead)
                    .foregroundStyle(Color(theme.colors.textSecondary))
            }
        }
    }
}

// MARK: - Info Row

private struct ActivityInfoRow: View {
    @CurrentTheme var theme

    let icon: String
    let title: String
    let value: String
    var isHighlighted = false

    var body: some View {
        HStack(spacing: Spacing.m) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color(theme.colors.primary))
                .frame(width: 32, height: 32)
                .background(Circle().fill(Color(theme.colors.surfaceVariant)))

            Text(title)
                .appFont(.subhead)
                .foregroundStyle(Color(theme.colors.textSecondary))

            Spacer(minLength: Spacing.s)

            Text(value)
                .appFont(isHighlighted ? .headline : .subhead)
                .foregroundStyle(Color(theme.colors.textPrimary))
                .multilineTextAlignment(.trailing)
        }
    }
}

// MARK: - Preview

#Preview("Completed visit") {
    NavigationStack {
        ActivityDetailView(activity: ActivityItem.mockList[0])
    }
}

#Preview("No check-out") {
    NavigationStack {
        ActivityDetailView(activity: ActivityItem.mockList[3])
    }
}
