// Core/DIContainer.swift
// Single place where all dependencies are assembled.
// The rest of the app asks for ViewModels — it never builds its own dependency graph.

import Foundation

final class DIContainer {

    static let shared = DIContainer()

    // MARK: - Data layer (singletons — shared cache, single URLSession)

    private lazy var userCache: LocalUserDataSourceProtocol = InMemoryUserCache()

    private lazy var remoteUserDataSource: RemoteUserDataSourceProtocol = RemoteUserDataSource()

    private lazy var userRepository: UserRepositoryProtocol = UserRepositoryImpl(
        remote: remoteUserDataSource,
        local: userCache
    )

    // MARK: - Use cases (lightweight value types — create fresh per ViewModel)

    private func makeFetchUsersUseCase() -> FetchUsersUseCaseProtocol {
        FetchUsersUseCase(repository: userRepository)
    }

    private func makeSearchUsersUseCase() -> SearchUsersUseCaseProtocol {
        SearchUsersUseCase(repository: userRepository)
    }

    private func makeFetchUserDetailUseCase() -> FetchUserDetailUseCaseProtocol {
        FetchUserDetailUseCase(repository: userRepository)
    }

    // MARK: - ViewModel factories (public — Views call these)

    func makeUserListViewModel() -> UserListViewModel {
        UserListViewModel(
            fetchUsersUseCase: makeFetchUsersUseCase(),
            searchUsersUseCase: makeSearchUsersUseCase()
        )
    }

    func makeUserDetailViewModel(userId: String) -> UserDetailViewModel {
        UserDetailViewModel(
            userId: userId,
            fetchUserDetailUseCase: makeFetchUserDetailUseCase()
        )
    }
}

// MARK: - Preview container
// Uses mock data — safe for SwiftUI #Preview blocks and XCTest targets.

extension DIContainer {
    static var preview: DIContainer {
        // In a real project, inject a MockUserRepository here
        // that returns hardcoded User fixtures without hitting the network.
        DIContainer()
    }
}
