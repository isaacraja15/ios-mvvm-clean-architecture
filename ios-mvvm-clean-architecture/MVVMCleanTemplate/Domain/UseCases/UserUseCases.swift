// Domain/UseCases/UserUseCases.swift
// One use case = one business operation.
// Each use case has its own protocol so the ViewModel can be tested with a mock.

import Foundation

// MARK: - Fetch Users

protocol FetchUsersUseCaseProtocol {
    func execute() async throws -> [User]
}

struct FetchUsersUseCase: FetchUsersUseCaseProtocol {
    private let repository: UserRepositoryProtocol

    init(repository: UserRepositoryProtocol) {
        self.repository = repository
    }

    func execute() async throws -> [User] {
        let users = try await repository.fetchUsers()
        // Business rule: always return users sorted alphabetically by name
        return users.sorted {
            $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
    }
}

// MARK: - Search Users

protocol SearchUsersUseCaseProtocol {
    func execute(query: String) async throws -> [User]
}

struct SearchUsersUseCase: SearchUsersUseCaseProtocol {
    private let repository: UserRepositoryProtocol

    init(repository: UserRepositoryProtocol) {
        self.repository = repository
    }

    func execute(query: String) async throws -> [User] {
        // Business rule: don't hit the network for very short queries
        guard query.trimmingCharacters(in: .whitespaces).count >= 2 else {
            return []
        }
        return try await repository.searchUsers(query: query)
    }
}

// MARK: - Fetch User Detail

protocol FetchUserDetailUseCaseProtocol {
    func execute(id: String) async throws -> User
}

struct FetchUserDetailUseCase: FetchUserDetailUseCaseProtocol {
    private let repository: UserRepositoryProtocol

    init(repository: UserRepositoryProtocol) {
        self.repository = repository
    }

    func execute(id: String) async throws -> User {
        guard !id.isEmpty else {
            throw UserDomainError.notFound(id: id)
        }
        return try await repository.fetchUser(id: id)
    }
}
