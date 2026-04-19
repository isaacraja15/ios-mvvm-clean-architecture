// Presentation/UserList/UserListView.swift
// Pure UI. Reads state, dispatches intents. Zero business logic.
// The View is a function of ViewState — nothing more.

import SwiftUI

struct UserListView: View {
    @StateObject private var viewModel: UserListViewModel

    init(viewModel: UserListViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.state {
                case .idle:
                    Color.clear

                case .loading:
                    ProgressView("Loading users…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                case .loaded(let users):
                    userList(users)

                case .empty:
                    ContentUnavailableView(
                        "No users found",
                        systemImage: "person.slash",
                        description: Text("Try a different search term.")
                    )

                case .error(let message):
                    errorView(message: message)
                }
            }
            .navigationTitle("Users")
            .searchable(text: $viewModel.searchQuery, prompt: "Search users")
            .refreshable { await viewModel.onRefresh() }
        }
        .onAppear { viewModel.onAppear() }
    }

    // MARK: - Subviews

    private func userList(_ users: [User]) -> some View {
        List(users) { user in
            NavigationLink(value: user.id) {
                UserRowView(user: user)
            }
        }
        .listStyle(.plain)
        .navigationDestination(for: String.self) { userId in
            UserDetailView(
                viewModel: DIContainer.shared.makeUserDetailViewModel(userId: userId)
            )
        }
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text(message)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button("Try again", action: viewModel.onRetry)
                .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - UserRowView

struct UserRowView: View {
    let user: User

    var body: some View {
        HStack(spacing: 12) {
            // Avatar using initials
            Circle()
                .fill(Color.accentColor.opacity(0.15))
                .frame(width: 44, height: 44)
                .overlay {
                    Text(user.initials)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.accentColor)
                }
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(user.name)
                        .font(.body.weight(.medium))
                    if user.isNewMember {
                        Text("New")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.orange)
                    }
                }
                Text(user.email)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        // Accessibility: combine into a single readable element
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "\(user.name), \(user.email)\(user.isNewMember ? ", new member" : "")"
        )
    }
}

// MARK: - Preview

#Preview {
    UserListView(viewModel: DIContainer.preview.makeUserListViewModel())
}
