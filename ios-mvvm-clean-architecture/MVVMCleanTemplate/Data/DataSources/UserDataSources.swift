// Data/DataSources/UserDataSources.swift
// Remote: owns URLSession. Returns DTOs — never Domain Entities.
// Local:  simple in-memory cache with TTL. Swap for CoreData/Realm without touching Repository.

import Foundation

// MARK: - Remote Data Source

protocol RemoteUserDataSourceProtocol {
    func fetchUsers() async throws -> [UserDTO]
    func fetchUser(id: String) async throws -> UserDTO
    func searchUsers(query: String) async throws -> [UserDTO]
}

struct RemoteUserDataSource: RemoteUserDataSourceProtocol {
    private let baseURL: URL
    private let session: URLSession

    init(
        baseURL: URL = URL(string: "https://api.example.com/v1")!,
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.session = session
    }

    func fetchUsers() async throws -> [UserDTO] {
        let url = baseURL.appendingPathComponent("users")
        return try await get(url: url)
    }

    func fetchUser(id: String) async throws -> UserDTO {
        let url = baseURL.appendingPathComponent("users/\(id)")
        return try await get(url: url)
    }

    func searchUsers(query: String) async throws -> [UserDTO] {
        var components = URLComponents(
            url: baseURL.appendingPathComponent("users/search"),
            resolvingAgainstBaseURL: false
        )!
        components.queryItems = [URLQueryItem(name: "q", value: query)]
        guard let url = components.url else { throw URLError(.badURL) }
        return try await get(url: url)
    }

    // MARK: - Generic GET helper

    private func get<T: Decodable>(url: URL) async throws -> T {
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        switch http.statusCode {
        case 200...299:
            return try JSONDecoder().decode(T.self, from: data)
        case 401:
            throw UserDomainError.unauthorized
        case 404:
            throw UserDomainError.notFound(id: url.lastPathComponent)
        default:
            throw URLError(.badServerResponse)
        }
    }
}

// MARK: - Local Data Source (In-Memory Cache)

protocol LocalUserDataSourceProtocol {
    func cachedUsers() -> [UserDTO]?
    func cacheUsers(_ users: [UserDTO])
    func clearCache()
}

final class InMemoryUserCache: LocalUserDataSourceProtocol {
    private var cache: [UserDTO]?
    private let ttl: TimeInterval
    private var cachedAt: Date?

    init(ttl: TimeInterval = 300) { // 5 minutes default
        self.ttl = ttl
    }

    func cachedUsers() -> [UserDTO]? {
        guard let cachedAt, Date().timeIntervalSince(cachedAt) < ttl else {
            return nil
        }
        return cache
    }

    func cacheUsers(_ users: [UserDTO]) {
        cache = users
        cachedAt = Date()
    }

    func clearCache() {
        cache = nil
        cachedAt = nil
    }
}
