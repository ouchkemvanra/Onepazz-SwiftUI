//
//  VisitsCountView.swift
//  Onepazz
//
//  Created by Claude on 1/7/26.
//

import SwiftUI

/// Visits count display component
/// Follows Single Responsibility Principle - displays monthly visit count only
struct VisitsCountView: View {
    @CurrentTheme var theme
    let count: Int
    let month: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(count)")
                .font(.system(size: 48, weight: .bold))
                .foregroundStyle(Color(theme.colors.success))

            Text("Visits in \(month)")
                .appFont(.subhead)
                .foregroundStyle(Color(theme.colors.textSecondary))
        }
    }
}
