// Presentation/UserList/UserListViewModel.swift
// Owns UI state only. Knows nothing about URLSession, CoreData, or JSON.
// Calls UseCases and exposes @Published state for the View to bind to.

import Foundation
import Combine

@MainActor
final class UserListViewModel: ObservableObject {

    // MARK: - UI State

    enum ViewState: Equatable {
        case idle
        case loading
        case loaded([User])
        case empty
        case error(String)
    }

    @Published private(set) var state: ViewState = .idle
    @Published var searchQuery: String = ""

    // MARK: - Dependencies (injected protocols — never concrete types)

    private let fetchUsersUseCase: FetchUsersUseCaseProtocol
    private let searchUsersUseCase: SearchUsersUseCaseProtocol
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Init

    init(
        fetchUsersUseCase: FetchUsersUseCaseProtocol,
        searchUsersUseCase: SearchUsersUseCaseProtocol
    ) {
        self.fetchUsersUseCase = fetchUsersUseCase
        self.searchUsersUseCase = searchUsersUseCase
        bindSearch()
    }

    // MARK: - Intents (public surface the View calls)

    func onAppear() {
        Task { await loadUsers() }
    }

    func onRetry() {
        Task { await loadUsers() }
    }

    func onRefresh() async {
        await loadUsers()
    }

    // MARK: - Private

    private func loadUsers() async {
        state = .loading
        do {
            let users = try await fetchUsersUseCase.execute()
            state = users.isEmpty ? .empty : .loaded(users)
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    private func bindSearch() {
        $searchQuery
            .debounce(for: .milliseconds(350), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] query in
                guard let self else { return }
                Task {
                    if query.isEmpty {
                        await self.loadUsers()
                    } else {
                        await self.search(query: query)
                    }
                }
            }
            .store(in: &cancellables)
    }

    private func search(query: String) async {
        state = .loading
        do {
            let results = try await searchUsersUseCase.execute(query: query)
            state = results.isEmpty ? .empty : .loaded(results)
        } catch {
            state = .error(error.localizedDescription)
        }
    }
}
