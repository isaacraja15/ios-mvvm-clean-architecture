// Presentation/UserDetail/UserDetailViewModel.swift

import Foundation

@MainActor
final class UserDetailViewModel: ObservableObject {

    // MARK: - UI State

    enum ViewState: Equatable {
        case loading
        case loaded(User)
        case error(String)
    }

    @Published private(set) var state: ViewState = .loading

    // MARK: - Dependencies

    private let userId: String
    private let fetchUserDetailUseCase: FetchUserDetailUseCaseProtocol

    // MARK: - Init

    init(userId: String, fetchUserDetailUseCase: FetchUserDetailUseCaseProtocol) {
        self.userId = userId
        self.fetchUserDetailUseCase = fetchUserDetailUseCase
    }

    // MARK: - Intents

    func onAppear() {
        Task { await loadUser() }
    }

    // MARK: - Private

    private func loadUser() async {
        state = .loading
        do {
            let user = try await fetchUserDetailUseCase.execute(id: userId)
            state = .loaded(user)
        } catch {
            state = .error(error.localizedDescription)
        }
    }
}
