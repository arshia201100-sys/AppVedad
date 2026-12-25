//
//  TeamCodeLoginView.swift
//  VedadTeamApp
//

import SwiftUI
import UIKit

struct TeamCodeLoginView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @State private var code: String = ""
    @State private var isChecking = false
    @State private var wrong = false
    @State private var isPinging = false
    @State private var pulse = false

    // پالت رنگ هکرانه / ترمینال
    private let bgDark = Color(red: 0.03, green: 0.05, blue: 0.04)
    private let cardDark = Color(red: 0.06, green: 0.09, blue: 0.08)
    private let neonGreen = Color(red: 0.0, green: 1.0, blue: 0.53)
    private let neonCyan = Color(red: 0.0, green: 0.85, blue: 1.0)
    private let dangerRed = Color(red: 1.0, green: 0.25, blue: 0.35)

    var body: some View {
        ZStack {
            bgDark.ignoresSafeArea()

            // خطوط افقی خیلی ظریف شبیه مانیتور CRT/ترمینال
            VStack(spacing: 5) {
                ForEach(0..<160, id: \.self) { _ in
                    Rectangle()
                        .fill(neonGreen.opacity(0.025))
                        .frame(height: 1)
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)

            // هاله نئونی ملایم پشت کارت
            Circle()
                .fill(neonGreen.opacity(0.09))
                .frame(width: 280, height: 280)
                .blur(radius: 90)
                .offset(y: -60)
                .allowsHitTesting(false)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // هدر وضعیت ترمینال
                    HStack {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(pulse ? neonGreen : neonGreen.opacity(0.35))
                                .frame(width: 8, height: 8)
                            Text("VEDAD // AUTH_NODE")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundColor(neonGreen)
                        }
                        Spacer()
                        Text("PORT:5000")
                            .font(.system(size: 10, weight: .medium, design: .monospaced))
                            .foregroundColor(.white.opacity(0.45))
                    }
                    .padding(.horizontal, 4)

                    VStack(spacing: 8) {
                        Text(">_ \(L10n.enterTeamCode)")
                            .font(.system(size: 20, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)

                        Text(L10n.getInviteCodeFromOwner)
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(.white.opacity(0.55))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 4)

                    // باکس ورودی کد با استایل ترمینال
                    HStack(spacing: 10) {
                        Text("$")
                            .font(.system(size: 16, weight: .bold, design: .monospaced))
                            .foregroundColor(neonGreen)

                        TextField(L10n.inviteCodePlaceholder, text: $code)
                            .font(.system(size: 15, weight: .semibold, design: .monospaced))
                            .foregroundColor(neonGreen)
                            .tint(neonGreen)
                            .textInputAutocapitalization(.characters)
                            .disableAutocorrection(true)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 14)
                    .background(Color.black.opacity(0.65))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                wrong ? dangerRed.opacity(0.8) : neonGreen.opacity(0.35),
                                lineWidth: 1
                            )
                    )
                    .cornerRadius(12)

                    // نمایش ارور واقعی سرور/شبکه به جای متن هاردکدشده
                    if wrong || viewModel.errorMessage != nil {
                        HStack(alignment: .top, spacing: 8) {
                            Text("[ERR]")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundColor(dangerRed)
                            Text(viewModel.errorMessage ?? L10n.invalidCode)
                                .font(.system(size: 12, design: .monospaced))
                                .foregroundColor(dangerRed.opacity(0.95))
                                .multilineTextAlignment(.leading)
                                .textSelection(.enabled)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(dangerRed.opacity(0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(dangerRed.opacity(0.35), lineWidth: 1)
                        )
                        .cornerRadius(8)
                    }

                    // دکمه اصلی تایید کد
                    Button {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        isChecking = true
                        wrong = false
                        Task {
                            let ok = await viewModel.validateTeamCode(code)
                            isChecking = false
                            if ok {
                                wrong = false
                                viewModel.setTeam(by: code)
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                    viewModel.screen = .profileSetup
                                }
                            } else {
                                wrong = true
                            }
                        }
                    } label: {
                        HStack(spacing: 10) {
                            if isChecking {
                                ProgressView()
                                    .tint(bgDark)
                            } else {
                                Image(systemName: "terminal.fill")
                                    .font(.system(size: 14, weight: .bold))
                            }
                            Text(isChecking ? "VERIFYING..." : L10n.verifyCodeButton.uppercased())
                                .font(.system(size: 14, weight: .bold, design: .monospaced))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            (isChecking || code.isEmpty)
                            ? neonGreen.opacity(0.3)
                            : neonGreen
                        )
                        .foregroundColor(bgDark)
                        .cornerRadius(12)
                        .shadow(color: (isChecking || code.isEmpty) ? .clear : neonGreen.opacity(0.35), radius: 12)
                    }
                    .disabled(isChecking || code.isEmpty)

                    // دکمه تست اتصال مستقیم دیوایس به سرور
                    Button {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        isPinging = true
                        Task {
                            let testCode = code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                ? "VEDAD-OWNER-2026"
                                : code
                            await viewModel.runConnectionCheck(code: testCode)
                            isPinging = false
                        }
                    } label: {
                        HStack(spacing: 8) {
                            if isPinging {
                                ProgressView()
                                    .scaleEffect(0.75)
                                    .tint(neonCyan)
                            } else {
                                Image(systemName: "antenna.radiowaves.left.and.right")
                                    .font(.system(size: 12))
                            }
                            Text(isPinging ? "PINGING SERVER..." : "تست اتصال به سرور (PING)")
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .foregroundColor(neonCyan)
                        .background(neonCyan.opacity(0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(neonCyan.opacity(0.35), lineWidth: 1)
                        )
                        .cornerRadius(10)
                    }
                    .disabled(isPinging)

                    // کنسول نمایش خروجی واقعی اتصال به سرور
                    if let status = viewModel.connectionStatusText {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("// CONNECTION_DIAGNOSTICS")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(.white.opacity(0.45))

                            Text(status)
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(
                                    status.contains("وصل") ? neonGreen : dangerRed
                                )
                                .multilineTextAlignment(.leading)
                                .textSelection(.enabled)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(Color.black.opacity(0.75))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(
                                    status.contains("وصل")
                                    ? neonGreen.opacity(0.35)
                                    : dangerRed.opacity(0.35),
                                    lineWidth: 1
                                )
                        )
                        .cornerRadius(10)
                    }
                }
                .padding(22)
                .background(cardDark.opacity(0.92))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(neonGreen.opacity(0.22), lineWidth: 1)
                )
                .cornerRadius(20)
                .shadow(color: Color.black.opacity(0.55), radius: 24, y: 10)
                .padding(.horizontal, 20)
                .padding(.vertical, 40)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}
