//
//  BecomeMemberView.swift
//  Onepazz
//
//  Created by Claude on 10/26/25.
//

import SwiftUI

struct BecomeMemberView: View {
    @CurrentTheme var theme

    @State private var selectedPlan: SubscriptionPlan? = .standard
    @State private var showPayment = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.xl) {
                    // Title
                    Text("become_member".localized)
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(Color(theme.colors.textPrimary))
                        .padding(.horizontal, Spacing.xl)
                        .padding(.top, Spacing.m)

                    // Subscription Plans
                    VStack(spacing: Spacing.l) {
                        SubscriptionCard(
                            plan: .standard,
                            isSelected: selectedPlan == .standard
                        ) {
                            selectedPlan = .standard
                        }

                        SubscriptionCard(
                            plan: .premium,
                            isSelected: selectedPlan == .premium
                        ) {
                            selectedPlan = .premium
                        }

                        SubscriptionCard(
                            plan: .silver,
                            isSelected: selectedPlan == .silver
                        ) {
                            selectedPlan = .silver
                        }

                        SubscriptionCard(
                            plan: .gold,
                            isSelected: selectedPlan == .gold
                        ) {
                            selectedPlan = .gold
                        }
                    }
                    .padding(.horizontal, Spacing.xl)
                    .padding(.bottom, Spacing.xxl)
                }
            }

            // Footer
            VStack(spacing: Spacing.l) {
                // Continue Button
                Button {
                    showPayment = true
                } label: {
                    Text("continue_purchase".localized)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(Color(theme.colors.background))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.l)
                        .background(
                            RoundedRectangle(cornerRadius: Radius.m, style: .continuous)
                                .fill(Color(theme.colors.textPrimary))
                        )
                }
                .padding(.horizontal, Spacing.xl)
                .disabled(selectedPlan == nil)

                // Terms and Policy
                HStack(spacing: Spacing.m) {
                    Button {
                        // Navigate to Terms
                    } label: {
                        Text("term_condition".localized)
                            .appFont(.body)
                            .foregroundStyle(Color(theme.colors.textPrimary))
                    }

                    Text("/")
                        .appFont(.body)
                        .foregroundStyle(Color(theme.colors.textSecondary))

                    Button {
                        // Navigate to Policy
                    } label: {
                        Text("policy".localized)
                            .appFont(.body)
                            .foregroundStyle(Color(theme.colors.textPrimary))
                    }
                }
                .padding(.bottom, Spacing.l)
            }
            .padding(.top, Spacing.l)
            .background(Color(theme.colors.background))
        }
        .background(Color(theme.colors.background))
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showPayment) {
            if let selectedPlan = selectedPlan {
                PaymentView(selectedPlan: selectedPlan)
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .scanButtonVisible(false)
    }
}

// MARK: - Subscription Card

struct SubscriptionCard: View {
    @CurrentTheme var theme

    let plan: SubscriptionPlan
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(plan.name)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(isSelected ? .white : plan.accentColor)

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 4) {
                            Text("•")
                            Text("100_gyms".localized)
                                .appFont(.caption)
                        }

                        HStack(spacing: 4) {
                            Text("•")
                            Text("50_sport_clubs".localized)
                                .appFont(.caption)
                        }
                    }
                    .foregroundStyle(isSelected ? .white.opacity(0.9) : Color(theme.colors.textSecondary))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(plan.price)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(isSelected ? .white : Color(theme.colors.textPrimary))

                    Text("monthly".localized)
                        .appFont(.caption)
                        .foregroundStyle(isSelected ? .white.opacity(0.9) : Color(theme.colors.textSecondary))
                }
            }
            .padding(Spacing.xl)
            .background(
                RoundedRectangle(cornerRadius: Radius.l, style: .continuous)
                    .fill(isSelected ? plan.backgroundColor : Color(theme.colors.surface))
            )
            .overlay(
                RoundedRectangle(cornerRadius: Radius.l, style: .continuous)
                    .strokeBorder(!isSelected ? (plan == .standard ? .white : plan.accentColor) : Color.clear, lineWidth: 2)
            )
            .overlay(alignment: .leading) {
                // Selected indicator - outside the card border
                if isSelected {
                    Circle()
                        .fill(Color(red: 0.2, green: 0.3, blue: 0.4))
                        .frame(width: 44, height: 44)
                        .overlay(
                            Image(systemName: "checkmark")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(Color.yellow)
                        )
                        .offset(x: -22, y: 0)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Subscription Plan Model

enum SubscriptionPlan: String, CaseIterable {
    case standard = "Standard"
    case premium = "Premium"
    case silver = "Silver"
    case gold = "Gold"

    var name: String {
        rawValue
    }

    var price: String {
        switch self {
        case .standard: return "$29.99"
        case .premium: return "$59.99"
        case .silver: return "$89.99"
        case .gold: return "$109.99"
        }
    }

    var accentColor: Color {
        switch self {
        case .standard: return Color(red: 0.3, green: 0.5, blue: 0.6)
        case .premium: return Color.cyan
        case .silver: return Color.gray
        case .gold: return Color.yellow
        }
    }

    var backgroundColor: Color {
        Color(red: 0.3, green: 0.5, blue: 0.6)
    }

    var isHighlighted: Bool {
        self == .standard
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        BecomeMemberView()
    }
}
