// MVVMCleanTemplateTests/DomainTests/UserDomainTests.swift
// Domain layer is pure Swift — no mocking of UIKit or URLSession needed.
// Fast, offline, deterministic.

import XCTest
@testable import MVVMCleanTemplate

// MARK: - Mock Repository

final class MockUserRepository: UserRepositoryProtocol {
    var stubbedUsers: [User] = []
    var stubbedError: Error?
    private(set) var fetchCallCount = 0
    private(set) var lastSearchQuery: String?

    func fetchUsers() async throws -> [User] {
        fetchCallCount += 1
        if let error = stubbedError { throw error }
        return stubbedUsers
    }

    func fetchUser(id: String) async throws -> User {
        if let error = stubbedError { throw error }
        guard let user = stubbedUsers.first(where: { $0.id == id }) else {
            throw UserDomainError.notFound(id: id)
        }
        return user
    }

    func searchUsers(query: String) async throws -> [User] {
        lastSearchQuery = query
        if let error = stubbedError { throw error }
        return stubbedUsers.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
}

// MARK: - FetchUsersUseCase Tests

final class FetchUsersUseCaseTests: XCTestCase {
    private var repository: MockUserRepository!
    private var sut: FetchUsersUseCase!

    override func setUp() {
        repository = MockUserRepository()
        sut = FetchUsersUseCase(repository: repository)
    }

    func test_execute_returnsSortedByName() async throws {
        repository.stubbedUsers = [
            makeUser(id: "1", name: "Zara"),
            makeUser(id: "2", name: "Aaron"),
            makeUser(id: "3", name: "Maya")
        ]
        let result = try await sut.execute()
        XCTAssertEqual(result.map(\.name), ["Aaron", "Maya", "Zara"])
    }

    func test_execute_propagatesRepositoryError() async {
        repository.stubbedError = UserDomainError.networkUnavailable
        do {
            _ = try await sut.execute()
            XCTFail("Expected error")
        } catch UserDomainError.networkUnavailable {
            // pass
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }

    func test_execute_returnsEmptyWhenNoUsers() async throws {
        repository.stubbedUsers = []
        let result = try await sut.execute()
        XCTAssertTrue(result.isEmpty)
    }
}

// MARK: - SearchUsersUseCase Tests

final class SearchUsersUseCaseTests: XCTestCase {
    private var repository: MockUserRepository!
    private var sut: SearchUsersUseCase!

    override func setUp() {
        repository = MockUserRepository()
        sut = SearchUsersUseCase(repository: repository)
    }

    func test_shortQuery_returnsEmptyWithoutCallingRepository() async throws {
        let result = try await sut.execute(query: "a")
        XCTAssertTrue(result.isEmpty)
        XCTAssertNil(repository.lastSearchQuery)
    }

    func test_validQuery_callsRepository() async throws {
        repository.stubbedUsers = [makeUser(id: "1", name: "Aaron")]
        _ = try await sut.execute(query: "Aaron")
        XCTAssertEqual(repository.lastSearchQuery, "Aaron")
    }

    func test_whitespaceOnlyQuery_treatedAsShort() async throws {
        let result = try await sut.execute(query: "   ")
        XCTAssertTrue(result.isEmpty)
        XCTAssertNil(repository.lastSearchQuery)
    }
}

// MARK: - User Entity Tests

final class UserEntityTests: XCTestCase {

    func test_initials_twoWordName() {
        let user = makeUser(name: "Isaac Raja")
        XCTAssertEqual(user.initials, "IR")
    }

    func test_initials_singleName() {
        let user = makeUser(name: "Isaac")
        XCTAssertEqual(user.initials, "I")
    }

    func test_initials_threeWords_takeFirstTwo() {
        let user = makeUser(name: "Isaac Raja Dev")
        XCTAssertEqual(user.initials, "IR")
    }

    func test_isNewMember_recentUser_returnsTrue() {
        let user = makeUser(joinedAt: Date())
        XCTAssertTrue(user.isNewMember)
    }

    func test_isNewMember_oldUser_returnsFalse() {
        let oldDate = Calendar.current.date(byAdding: .day, value: -60, to: Date())!
        let user = makeUser(joinedAt: oldDate)
        XCTAssertFalse(user.isNewMember)
    }
}

// MARK: - Test Helpers

private func makeUser(
    id: String = "test-id",
    name: String = "Test User",
    email: String = "test@example.com",
    joinedAt: Date = Date()
) -> User {
    User(id: id, name: name, email: email, avatarURL: nil, joinedAt: joinedAt)
}
