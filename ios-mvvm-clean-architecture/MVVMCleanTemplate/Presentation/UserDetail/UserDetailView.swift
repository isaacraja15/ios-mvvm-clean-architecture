// Presentation/UserDetail/UserDetailView.swift

import SwiftUI

struct UserDetailView: View {
    @StateObject private var viewModel: UserDetailViewModel

    init(viewModel: UserDetailViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading:
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

            case .loaded(let user):
                userDetail(user)

            case .error(let message):
                ContentUnavailableView(
                    "Could not load user",
                    systemImage: "person.slash",
                    description: Text(message)
                )
            }
        }
        .onAppear { viewModel.onAppear() }
    }

    // MARK: - Subviews

    private func userDetail(_ user: User) -> some View {
        List {
            // Header section
            Section {
                VStack(spacing: 8) {
                    Circle()
                        .fill(Color.accentColor.opacity(0.15))
                        .frame(width: 80, height: 80)
                        .overlay {
                            Text(user.initials)
                                .font(.title2.weight(.semibold))
                                .foregroundStyle(Color.accentColor)
                        }
                        .accessibilityHidden(true)

                    Text(user.name)
                        .font(.title3.weight(.semibold))

                    if user.isNewMember {
                        Label("New member", systemImage: "star.fill")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }

            // Contact section
            Section("Contact") {
                LabeledContent("Email", value: user.email)
            }

            // Account section
            Section("Account") {
                LabeledContent(
                    "Member since",
                    value: user.joinedAt.formatted(date: .abbreviated, time: .omitted)
                )
                LabeledContent("ID", value: user.id)
            }
        }
        .navigationTitle(user.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        UserDetailView(
            viewModel: DIContainer.preview.makeUserDetailViewModel(userId: "preview-id")
        )
    }
}
