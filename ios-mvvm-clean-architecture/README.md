# iOS MVVM Clean Architecture Template

A production-ready Swift/SwiftUI template enforcing Clean Architecture across three layers. Clone, rename `User` to your feature, and ship.

---

## Project structure

```
MVVMCleanTemplate/
│
├── MVVMCleanTemplate.xcodeproj/
│   └── project.pbxproj                          ← Xcode project — open this
│
├── MVVMCleanTemplate/
│   │
│   ├── App/
│   │   └── MVVMCleanTemplateApp.swift            ← @main entry, wires root view via DIContainer
│   │
│   ├── Domain/                                   ← Pure Swift. Zero UIKit / network imports.
│   │   ├── Entities/
│   │   │   └── User.swift                        ← Core model + domain computed properties
│   │   ├── Repositories/
│   │   │   └── UserRepositoryProtocol.swift      ← Protocol + typed UserDomainError
│   │   └── UseCases/
│   │       └── UserUseCases.swift                ← FetchUsers / SearchUsers / FetchUserDetail
│   │
│   ├── Data/                                     ← Implements domain protocols. URLSession lives here.
│   │   ├── DataSources/
│   │   │   ├── UserDTO.swift                     ← Codable DTO + toDomain() mapping
│   │   │   └── UserDataSources.swift             ← RemoteUserDataSource + InMemoryUserCache
│   │   └── Repositories/
│   │       └── UserRepositoryImpl.swift          ← Cache-then-network strategy
│   │
│   ├── Presentation/                             ← SwiftUI views + ObservableObject ViewModels
│   │   ├── UserList/
│   │   │   ├── UserListViewModel.swift           ← ViewState enum, Combine search binding
│   │   │   └── UserListView.swift                ← List, search, pull-to-refresh, accessibility
│   │   └── UserDetail/
│   │       ├── UserDetailViewModel.swift         ← ViewState enum, loads single user
│   │       └── UserDetailView.swift              ← Detail screen with labelled sections
│   │
│   └── Core/
│       └── DIContainer.swift                     ← Single wiring point, preview variant
│
└── MVVMCleanTemplateTests/
    ├── DomainTests/
    │   └── UserDomainTests.swift                 ← Business rule tests, zero mocking needed
    └── PresentationTests/
        └── UserListViewModelTests.swift          ← State transition tests via mock use cases
```

---

## The one rule

**Dependencies point inward only.**

```
Presentation  ──▶  Domain  ◀──  Data
```

Domain imports nothing. Presentation knows Domain protocols, never Data types. Data implements Domain protocols and owns all I/O.

---

## How to open

```bash
git clone https://github.com/isaacraja/ios-mvvm-clean-architecture
open MVVMCleanTemplate/MVVMCleanTemplate.xcodeproj
```

Requires Xcode 15+ and iOS 17 deployment target.

---

## How to add a new feature

1. `Domain/Entities/` — add your plain struct with domain logic
2. `Domain/Repositories/` — define the protocol and domain error cases
3. `Domain/UseCases/` — one struct + one protocol per business operation
4. `Data/DataSources/` — add DTO + `toDomain()` mapping
5. `Data/DataSources/` — add remote/local data source implementations
6. `Data/Repositories/` — implement the domain protocol
7. `Presentation/FeatureName/` — add ViewModel (inject use case protocols) + View
8. `Core/DIContainer.swift` — add factory methods for the new ViewModels
9. `Tests/` — test domain logic with mock repository, test ViewModel with mock use cases

---

## Testing strategy

| Layer | Mock | Tests |
|---|---|---|
| Domain | Nothing (pure Swift) | Business rules, sorting, validation |
| ViewModel | Use case protocols | State transitions: idle → loading → loaded / empty / error |
| Repository | Data source protocols | Cache strategy, DTO mapping, error translation |

Domain tests run offline, in milliseconds, no simulator required.

---

## Stack

- Swift 5.9+, iOS 17+
- SwiftUI + Combine
- XCTest
- Zero third-party dependencies

---

*Isaac Raja — iOS Technical Lead · [isaacraja15@gmail.com](mailto:isaacraja15@gmail.com)*
