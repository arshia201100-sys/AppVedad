//
//  AdminChatView.swift
//  VedadTeamApp
//

import SwiftUI

struct AdminChatView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @State private var newMessage: String = ""

    var isAdmin: Bool {
        viewModel.isCurrentUserAdmin
    }

    var body: some View {
        ZStack {
            Color.elevatedSurface.ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    List {
                        ForEach(viewModel.messages) { msg in
                            ChatBubble(message: msg, isMe: msg.senderId == viewModel.currentUser?.id)
                                .listRowInsets(EdgeInsets())
                                .listRowBackground(Color.clear)
                                .id(msg.id)
                        }
                    }
                    .listStyle(PlainListStyle())
                    .background(Color.clear)
                    .onChange(of: viewModel.messages.count) { _ in
                        if let last = viewModel.messages.last?.id {
                            withAnimation { proxy.scrollTo(last, anchor: .bottom) }
                        }
                    }
                }

                Divider()

                HStack(spacing: VedadSpacing.sm) {
                    TextField(L10n.typeMessage, text: $newMessage)
                        .textFieldStyle(.roundedBorder)
                        .disabled(!isAdmin)

                    Button {
                        let text = newMessage.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !text.isEmpty else { return }
                        newMessage = ""
                        Task {
                            await viewModel.sendMessage(text)
                        }
                    } label: {
                        Image(systemName: "paperplane.fill")
                            .font(.title3)
                            .foregroundColor(isAdmin ? Color.brandPrimary : Color(.systemGray3))
                    }
                    .disabled(!isAdmin || newMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding(.horizontal, VedadSpacing.md)
                .padding(.vertical, VedadSpacing.sm)
                .background(Color.elevatedSurface)
            }
            .navigationTitle(L10n.teamChat)
            .navigationBarTitleDisplayMode(.inline)
            .task {
                if let teamId = viewModel.currentTeam?.id {
                    await viewModel.fetchMessages(teamId: teamId)
                }
            }

            if !isAdmin {
                VStack {
                    Spacer()
                    Text(L10n.chatAdminOnly)
                        .font(Font.Vedad.caption2)
                        .foregroundColor(.secondary)
                        .padding(.bottom, VedadSpacing.lg)
                }
            }
        }
    }
}

struct ChatBubble: View {
    let message: ChatMessage
    let isMe: Bool

    var body: some View {
        HStack {
            if isMe { Spacer() }
            VStack(alignment: isMe ? .trailing : .leading, spacing: VedadSpacing.xs) {
                Text(message.text)
                    .padding(VedadSpacing.md)
                    .background(isMe ? Color.brandPrimary : Color.secondaryBackground)
                    .foregroundColor(isMe ? .white : .primary)
                    .cornerRadius(VedadRadius.md)
                Text(message.senderName)
                    .font(Font.Vedad.caption2)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, VedadSpacing.sm)
            }
            if !isMe { Spacer() }
        }
        .padding(.horizontal, VedadSpacing.sm)
        .padding(.vertical, VedadSpacing.xs)
    }
}
