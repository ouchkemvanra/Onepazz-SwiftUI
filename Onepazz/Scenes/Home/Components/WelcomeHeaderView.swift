//
//  WelcomeHeaderView.swift
//  Onepazz
//
//  Created by Claude on 1/7/26.
//

import SwiftUI

/// Welcome header component
/// Follows Single Responsibility Principle - displays user welcome section only
struct WelcomeHeaderView: View {
    @CurrentTheme var theme
    let user: HomeUser

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome")
                    .appFont(.title2)
                    .foregroundStyle(Color(theme.colors.textPrimary))

                HStack(spacing: 4) {
                    Text("👋")
                    Text(user.name)
                        .appFont(.body)
                        .foregroundStyle(Color(theme.colors.textPrimary))
                }
            }

            Spacer()

            Circle()
                .fill(Color(theme.colors.surfaceVariant))
                .frame(width: 56, height: 56)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.system(size: 24))
                        .foregroundColor(Color(theme.colors.textTertiary))
                )
                .overlay(
                    Circle()
                        .strokeBorder(Color(theme.colors.background), lineWidth: 2)
                )
        }
    }
}
