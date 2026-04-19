// Domain/Repositories/UserRepositoryProtocol.swift
// Defined in Domain so UseCases depend on this abstraction — never on the concrete Data impl.
// The Data layer implements this. Swap remote for local, or mock for tests, with zero Domain changes.

import Foundation

protocol UserRepositoryProtocol {
    func fetchUsers() async throws -> [User]
    func fetchUser(id: String) async throws -> User
    func searchUsers(query: String) async throws -> [User]
}

// MARK: - Domain Errors
// Typed errors the UseCase surfaces to the ViewModel — no URLError or CoreData noise leaking up.

enum UserDomainError: LocalizedError {
    case notFound(id: String)
    case networkUnavailable
    case unauthorized
    case unknown(underlying: Error)

    var errorDescription: String? {
        switch self {
        case .notFound(let id):       return "User \(id) could not be found."
        case .networkUnavailable:     return "No internet connection. Please try again."
        case .unauthorized:           return "Your session has expired. Please sign in again."
        case .unknown(let error):     return "Something went wrong: \(error.localizedDescription)"
        }
    }
}
