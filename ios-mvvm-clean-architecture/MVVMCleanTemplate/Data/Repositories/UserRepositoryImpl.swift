// Data/Repositories/UserRepositoryImpl.swift
// Implements the Domain protocol. The only file that knows about both DTOs and Domain Entities.
// Cache-then-network strategy baked in — swap strategy here without touching Domain or Presentation.

import Foundation

final class UserRepositoryImpl: UserRepositoryProtocol {
    private let remote: RemoteUserDataSourceProtocol
    private let local: LocalUserDataSourceProtocol

    init(
        remote: RemoteUserDataSourceProtocol,
        local: LocalUserDataSourceProtocol
    ) {
        self.remote = remote
        self.local = local
    }

    // MARK: - UserRepositoryProtocol

    func fetchUsers() async throws -> [User] {
        // Return cached users immediately if still fresh
        if let cached = local.cachedUsers() {
            return cached.compactMap { $0.toDomain() }
        }

        do {
            let dtos = try await remote.fetchUsers()
            local.cacheUsers(dtos)
            return dtos.compactMap { $0.toDomain() }
        } catch let error as UserDomainError {
            throw error
        } catch {
            throw UserDomainError.unknown(underlying: error)
        }
    }

    func fetchUser(id: String) async throws -> User {
        // Check cache before making a network call
        if let cached = local.cachedUsers()?.first(where: { $0.id == id }),
           let entity = cached.toDomain() {
            return entity
        }

        do {
            let dto = try await remote.fetchUser(id: id)
            guard let entity = dto.toDomain() else {
                throw UserDomainError.notFound(id: id)
            }
            return entity
        } catch let error as UserDomainError {
            throw error
        } catch {
            throw UserDomainError.unknown(underlying: error)
        }
    }

    func searchUsers(query: String) async throws -> [User] {
        do {
            let dtos = try await remote.searchUsers(query: query)
            return dtos.compactMap { $0.toDomain() }
        } catch let error as UserDomainError {
            throw error
        } catch {
            throw UserDomainError.unknown(underlying: error)
        }
    }
}
