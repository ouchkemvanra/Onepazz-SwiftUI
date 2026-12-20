//
//  PaymentView.swift
//  Onepazz
//
//  Created by Claude on 1/14/26.
//

import SwiftUI

struct PaymentView: View {
    @CurrentTheme var theme

    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel: PaymentViewModel
    let selectedPlan: SubscriptionPlan

    init(selectedPlan: SubscriptionPlan, viewModel: PaymentViewModel? = nil) {
        self.selectedPlan = selectedPlan
        self._viewModel = StateObject(wrappedValue: viewModel ?? PaymentViewModel())
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Title
                    Text("payment".localized)
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(Color(theme.colors.textPrimary))
                        .padding(.horizontal, 16)
                        .padding(.top, 16)

                    // Bank Selection
                    VStack(spacing: 12) {
                        BankCard(
                            bankName: "wing_bank".localized,
                            accountNumber: nil,
                            isSelected: viewModel.selectedBank == .wing
                        ) {
                            viewModel.selectedBank = .wing
                        }

                        BankCard(
                            bankName: "aba_bank".localized,
                            accountNumber: nil,
                            isSelected: viewModel.selectedBank == .aba
                        ) {
                            viewModel.selectedBank = .aba
                        }
                    }
                    .padding(.horizontal, 16)

                    // Price Breakdown
                    VStack(spacing: 8) {
                        HStack {
                            Text("subscription_price".localized)
                                .font(.system(size: 15, weight: .regular))
                                .foregroundColor(Color(theme.colors.textSecondary))
                            Spacer()
                            Text(selectedPlan.price)
                                .font(.system(size: 15, weight: .regular))
                                .foregroundColor(Color(theme.colors.textPrimary))
                        }

                        HStack {
                            Text("vat".localized)
                                .font(.system(size: 15, weight: .regular))
                                .foregroundColor(Color(theme.colors.textSecondary))
                            Spacer()
                            Text("$0.34")
                                .font(.system(size: 15, weight: .regular))
                                .foregroundColor(Color(theme.colors.textPrimary))
                        }

                        HStack {
                            Text("total".localized)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(Color(theme.colors.textPrimary))
                            Spacer()
                            Text(viewModel.totalPrice)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(Color(theme.colors.textPrimary))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    // Instructions
                    Text("payment_instructions".localized)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(Color(theme.colors.textSecondary))
                        .padding(.horizontal, 16)
                        .padding(.top, 24)

                    // Input Fields
                    VStack(spacing: 12) {
                        // Account Holder Name
                        HStack(spacing: 8) {
                            Text("account_holder_name".localized)
                                .font(.system(size: 13, weight: .regular))
                                .foregroundColor(Color(theme.colors.textSecondary))

                            Text("Kemvanra Ouch")
                                .font(.system(size: 15, weight: .regular))
                                .foregroundColor(Color(theme.colors.textPrimary))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(theme.colors.surfaceVariant), lineWidth: 1)
                        )

                        // Transaction ID
                        HStack(spacing: 8) {
                            Text("txn_id".localized)
                                .font(.system(size: 13, weight: .regular))
                                .foregroundColor(Color(theme.colors.textSecondary))

                            TextField("", text: $viewModel.transactionId)
                                .font(.system(size: 15, weight: .regular))
                                .foregroundColor(Color(theme.colors.textPrimary))
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(theme.colors.surfaceVariant), lineWidth: 1)
                        )
                    }
                    .padding(.horizontal, 16)

                    Spacer(minLength: 80)
                }
            }

            // Pay Button
            Button {
                viewModel.processPayment(planId: selectedPlan.rawValue)
            } label: {
                Text("pay".localized)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Color(theme.colors.onPrimary))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color(theme.colors.primary))
                    .cornerRadius(12)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
            .disabled(viewModel.isLoading || viewModel.transactionId.isEmpty)
            .opacity(viewModel.isLoading || viewModel.transactionId.isEmpty ? 0.5 : 1.0)
        }
        .background(Color(theme.colors.background))
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color(theme.colors.background), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .tint(Color(theme.colors.textPrimary))
        .loadingOverlay($viewModel.isLoading, message: "processing".localized)
        .alert("error".localized, isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("try_again".localized) {
                viewModel.errorMessage = nil
            }
        } message: {
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
            }
        }
    }
}

// MARK: - Bank Card

struct BankCard: View {
    @CurrentTheme var theme

    let bankName: String
    let accountNumber: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(bankName)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(isSelected ? .white : Color(theme.colors.textSecondary))

                    if let accountNumber = accountNumber {
                        Text(accountNumber)
                            .font(.system(size: 13, weight: .regular))
                            .foregroundColor(isSelected ? .white.opacity(0.8) : Color(theme.colors.textTertiary))
                    }
                }

                Spacer()

                if isSelected {
                    Circle()
                        .fill(Color.black.opacity(0.3))
                        .frame(width: 12, height: 12)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color(theme.colors.brandPrimary) : Color(theme.colors.surface))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.clear : Color(theme.colors.surfaceVariant), lineWidth: 1)
            )
            .opacity(isSelected ? 1.0 : 0.6)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Bank Enum

enum Bank {
    case wing
    case aba
}

// MARK: - Preview

#Preview {
    NavigationStack {
        PaymentView(selectedPlan: .standard)
    }
}
