//
//  LanguageView.swift
//  Onepazz
//

import SwiftUI

struct LanguageView: View {
    @CurrentTheme var theme
    @ObservedObject private var languageManager: LanguageManager

    init(languageManager: LanguageManager = .shared) {
        self.languageManager = languageManager
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.s) {
                SettingsCard {
                    ForEach(Array(AppLanguage.allCases.enumerated()), id: \.element) { index, language in
                        if index > 0 {
                            Divider().padding(.leading, Spacing.l)
                        }
                        LanguageRow(
                            language: language,
                            isSelected: language == languageManager.currentLanguage
                        ) {
                            languageManager.setLanguage(language)
                        }
                    }
                }

                Text("language_footer".localized)
                    .appFont(.footnote)
                    .foregroundStyle(Color(theme.colors.textSecondary))
                    .padding(.horizontal, Spacing.xl + Spacing.l)
            }
            .padding(.top, Spacing.m)
        }
        .background(Color(theme.colors.background))
        .navigationTitle("language".localized)
        .navigationBarTitleDisplayMode(.inline)
        .scanButtonVisible(false)
    }
}

// MARK: - Language Row

private struct LanguageRow: View {
    @CurrentTheme var theme
    let language: AppLanguage
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack {
                Text(language.nativeName)
                    .appFont(.body)
                    .foregroundStyle(Color(theme.colors.textPrimary))

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color(theme.colors.accent))
                }
            }
            .padding(Spacing.l)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    NavigationStack {
        LanguageView()
    }
}
