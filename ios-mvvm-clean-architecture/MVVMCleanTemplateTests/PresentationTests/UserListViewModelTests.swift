// MVVMCleanTemplateTests/PresentationTests/UserListViewModelTests.swift
// ViewModels are tested via mock UseCases — no repository, no network, no CoreData.

import XCTest
import Combine
@testable import MVVMCleanTemplate

// MARK: - Mock Use Cases

final class MockFetchUsersUseCase: FetchUsersUseCaseProtocol {
    var stubbedUsers: [User] = []
    var stubbedError: Error?

    func execute() async throws -> [User] {
        if let error = stubbedError { throw error }
        return stubbedUsers
    }
}

final class MockSearchUsersUseCase: SearchUsersUseCaseProtocol {
    var stubbedUsers: [User] = []
    var stubbedError: Error?

    func execute(query: String) async throws -> [User] {
        if let error = stubbedError { throw error }
        return stubbedUsers
    }
}

// MARK: - UserListViewModel Tests

@MainActor
final class UserListViewModelTests: XCTestCase {
    private var fetchUseCase: MockFetchUsersUseCase!
    private var searchUseCase: MockSearchUsersUseCase!
    private var sut: UserListViewModel!
    private var cancellables = Set<AnyCancellable>()

    override func setUp() {
        fetchUseCase = MockFetchUsersUseCase()
        searchUseCase = MockSearchUsersUseCase()
        sut = UserListViewModel(
            fetchUsersUseCase: fetchUseCase,
            searchUsersUseCase: searchUseCase
        )
    }

    override func tearDown() {
        cancellables.removeAll()
    }

    func test_onAppear_withUsers_transitionsToLoaded() async throws {
        fetchUseCase.stubbedUsers = [makeUser(name: "Isaac")]

        sut.onAppear()
        try await Task.sleep(nanoseconds: 100_000_000)

        if case .loaded(let users) = sut.state {
            XCTAssertEqual(users.count, 1)
            XCTAssertEqual(users.first?.name, "Isaac")
        } else {
            XCTFail("Expected .loaded, got \(sut.state)")
        }
    }

    func test_onAppear_withNoUsers_transitionsToEmpty() async throws {
        fetchUseCase.stubbedUsers = []

        sut.onAppear()
        try await Task.sleep(nanoseconds: 100_000_000)

        XCTAssertEqual(sut.state, .empty)
    }

    func test_onAppear_withError_transitionsToError() async throws {
        fetchUseCase.stubbedError = UserDomainError.networkUnavailable

        sut.onAppear()
        try await Task.sleep(nanoseconds: 100_000_000)

        if case .error = sut.state {
            // pass
        } else {
            XCTFail("Expected .error, got \(sut.state)")
        }
    }

    func test_onRetry_reloadsUsers() async throws {
        fetchUseCase.stubbedError = UserDomainError.networkUnavailable
        sut.onAppear()
        try await Task.sleep(nanoseconds: 100_000_000)

        // Fix the error and retry
        fetchUseCase.stubbedError = nil
        fetchUseCase.stubbedUsers = [makeUser(name: "Isaac")]
        sut.onRetry()
        try await Task.sleep(nanoseconds: 100_000_000)

        if case .loaded(let users) = sut.state {
            XCTAssertEqual(users.count, 1)
        } else {
            XCTFail("Expected .loaded after retry, got \(sut.state)")
        }
    }
}

// MARK: - Test Helpers

private func makeUser(
    id: String = UUID().uuidString,
    name: String = "Test User"
) -> User {
    User(id: id, name: name, email: "test@example.com", avatarURL: nil, joinedAt: Date())
}
