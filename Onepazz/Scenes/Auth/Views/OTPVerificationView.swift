//
//  OTPVerificationView.swift
//  Onepazz
//
//  Created by Claude on 1/13/26.
//

import SwiftUI

/// OTP Verification screen
/// Follows Single Responsibility Principle - only handles UI rendering
/// Follows Dependency Inversion Principle - depends on ViewModel
struct OTPVerificationView: View {
    @CurrentTheme var theme
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel: OTPVerificationViewModel
    @FocusState private var focusedField: Int?

    let phone: String
    let countryCode: String

    init(
        phone: String,
        countryCode: String,
        authRepository: AuthRepositoryProtocol,
        sessionManager: SessionManager
    ) {
        self.phone = phone
        self.countryCode = countryCode
        _viewModel = StateObject(wrappedValue: OTPVerificationViewModel(
            phone: phone,
            countryCode: countryCode,
            authRepository: authRepository,
            sessionManager: sessionManager
        ))
    }

    var body: some View {
        ZStack {
            Color(theme.colors.background).ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.xl) {
                    // Header
                    VStack(alignment: .leading, spacing: Spacing.s) {
                        Text("verify_otp".localized)
                            .appFont(.title2)

                        Text("verify_otp_message".localized(countryCode, phone.formattedAsKhPhone()))
                            .appFont(.subhead)
                            .foregroundStyle(Color(theme.colors.textSecondary))
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    // OTP Input Fields
                    HStack(spacing: Spacing.m) {
                        ForEach(0..<6, id: \.self) { index in
                            OTPDigitField(
                                digit: binding(for: index),
                                isFocused: focusedField == index
                            )
                            .focused($focusedField, equals: index)
                        }
                    }

                    // Error message
                    if let error = viewModel.errorMessage {
                        Text(error)
                            .appFont(.caption)
                            .foregroundStyle(Color(theme.colors.error))
                    }

                    // Verify button
                    Button {
                        Task { await viewModel.verifyOTP() }
                    } label: {
                        ZStack {
                            // Hidden text to maintain height
                            Text("verify".localized)
                                .opacity(0)

                            // Actual content
                            if viewModel.isLoading {
                                ProgressView()
                                    .tint(Color(theme.colors.onPrimary))
                            } else {
                                Text("verify".localized)
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!viewModel.isOTPComplete || viewModel.isLoading)

                    // Resend OTP
                    HStack {
                        Text("didnt_receive_code".localized)
                            .appFont(.subhead)
                            .foregroundStyle(Color(theme.colors.textSecondary))

                        Button {
                            Task { await viewModel.resendOTP() }
                        } label: {
                            if viewModel.isResending {
                                ProgressView()
                                    .scaleEffect(0.8)
                            } else if viewModel.canResend {
                                Text("resend".localized)
                                    .appFont(.subhead)
                                    .foregroundStyle(Color(theme.colors.accent))
                            } else {
                                Text("resend_countdown".localized(viewModel.resendCountdown))
                                    .appFont(.subhead)
                                    .foregroundStyle(Color(theme.colors.textSecondary))
                            }
                        }
                        .disabled(!viewModel.canResend || viewModel.isResending)
                    }
                }
                .padding(.horizontal, Spacing.xl)
                .padding(.top, Spacing.xxl)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            focusedField = 0
            Task { await viewModel.verifyOTP() }
        }
    }

    private func binding(for index: Int) -> Binding<String> {
        Binding(
            get: { viewModel.otpDigits[index] },
            set: { newValue in
                // Handle synchronously so fast keystrokes never act on stale digits
                handleOTPChange(at: index, oldValue: viewModel.otpDigits[index], newValue: newValue)
            }
        )
    }

    private func handleOTPChange(at index: Int, oldValue: String, newValue: String) {
        // Move to previous field if deleted
        if newValue.isEmpty {
            viewModel.otpDigits[index] = ""
            if !oldValue.isEmpty && index > 0 { focusedField = index - 1 }
            return
        }

        // Fast typing appends to a filled box and SMS autofill/paste drops the whole code
        // into one box, so spread the digits across the following boxes
        let digits = newValue.filter(\.isNumber).map(String.init)
        let keepsOldDigit = !oldValue.isEmpty && newValue.hasPrefix(oldValue) && digits.count > 1
        let start = keepsOldDigit ? index + 1 : index
        let incoming = keepsOldDigit ? Array(digits.dropFirst(oldValue.count)) : digits

        viewModel.otpDigits[index] = keepsOldDigit ? oldValue : ""
        for (offset, digit) in incoming.enumerated() where start + offset < 6 {
            viewModel.otpDigits[start + offset] = digit
        }

        // Move to the field after the last digit entered
        if !incoming.isEmpty {
            focusedField = min(start + incoming.count, 5)
        }
    }
}

// MARK: - OTP Digit Field Component
// Follows Single Responsibility Principle - handles single digit input only

private struct OTPDigitField: View {
    @CurrentTheme var theme

    @Binding var digit: String
    let isFocused: Bool

    var body: some View {
        TextField("", text: $digit)
            .keyboardType(.numberPad)
            .textContentType(.oneTimeCode)
            .multilineTextAlignment(.center)
            .appFont(.title2)
            .frame(height: 56)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: Radius.m, style: .continuous)
                    .fill(Color(theme.colors.surface))
            )
            .overlay(
                RoundedRectangle(cornerRadius: Radius.m, style: .continuous)
                    .strokeBorder(isFocused ? Color(theme.colors.accent) : Color(theme.colors.border), lineWidth: isFocused ? 2 : 1)
            )
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        OTPVerificationView(
            phone: "012678997",
            countryCode: "+855",
            authRepository: AuthRepository(api: APIManager()),
            sessionManager: SessionManager(tokenManager: APIManager())
        )
    }
}
