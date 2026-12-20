//
//  ContentPageView.swift
//  Onepazz
//

import SwiftUI

/// One heading and paragraph of a text page, given as localization keys
struct ContentSection: Identifiable {
    let titleKey: String
    let bodyKey: String
    var id: String { titleKey }
}

/// Scrollable text page used for Our Story and Terms and Conditions
struct ContentPageView: View {
    @CurrentTheme var theme
    let titleKey: String
    let sections: [ContentSection]
    /// Shows a banner so draft copy can't be mistaken for final text
    var isPlaceholder = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                if isPlaceholder {
                    Label("placeholder_notice".localized, systemImage: "exclamationmark.triangle.fill")
                        .appFont(.footnote)
                        .foregroundStyle(Color(theme.colors.textPrimary))
                        .padding(Spacing.m)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: Radius.m, style: .continuous)
                                .fill(Color(theme.colors.warning).opacity(0.2))
                        )
                }

                ForEach(sections) { section in
                    VStack(alignment: .leading, spacing: Spacing.s) {
                        Text(section.titleKey.localized)
                            .appFont(.headline)
                            .foregroundStyle(Color(theme.colors.textPrimary))
                        Text(section.bodyKey.localized)
                            .appFont(.body)
                            .foregroundStyle(Color(theme.colors.textSecondary))
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(Spacing.xl)
        }
        .background(Color(theme.colors.background))
        .navigationTitle(titleKey.localized)
        .navigationBarTitleDisplayMode(.inline)
        .scanButtonVisible(false)
    }
}

// MARK: - Pages

extension ContentPageView {
    static var ourStory: ContentPageView {
        ContentPageView(
            titleKey: "our_story",
            sections: [
                ContentSection(titleKey: "our_story_beginning_title", bodyKey: "our_story_beginning_body"),
                ContentSection(titleKey: "our_story_mission_title", bodyKey: "our_story_mission_body"),
                ContentSection(titleKey: "our_story_today_title", bodyKey: "our_story_today_body")
            ],
            isPlaceholder: true
        )
    }

    static var termsAndConditions: ContentPageView {
        ContentPageView(
            titleKey: "terms_and_conditions",
            sections: [
                ContentSection(titleKey: "terms_acceptance_title", bodyKey: "terms_acceptance_body"),
                ContentSection(titleKey: "terms_membership_title", bodyKey: "terms_membership_body"),
                ContentSection(titleKey: "terms_checkin_title", bodyKey: "terms_checkin_body"),
                ContentSection(titleKey: "terms_payments_title", bodyKey: "terms_payments_body"),
                ContentSection(titleKey: "terms_privacy_title", bodyKey: "terms_privacy_body"),
                ContentSection(titleKey: "terms_contact_title", bodyKey: "terms_contact_body")
            ],
            isPlaceholder: true
        )
    }
}

#Preview {
    NavigationStack {
        ContentPageView.termsAndConditions
    }
}
