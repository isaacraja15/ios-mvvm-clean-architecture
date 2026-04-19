// Domain/Entities/User.swift
// Pure Swift model — no UIKit, no Foundation network types, no framework imports.
// This is the heart of the domain. It knows nothing about how it's fetched or displayed.

import Foundation

struct User: Equatable, Identifiable {
    let id: String
    let name: String
    let email: String
    let avatarURL: URL?
    let joinedAt: Date

    // Computed domain logic lives here — NOT in ViewModel, NOT in Repository
    var initials: String {
        name.split(separator: " ")
            .prefix(2)
            .compactMap { $0.first.map(String.init) }
            .joined()
            .uppercased()
    }

    var isNewMember: Bool {
        Calendar.current.dateComponents([.day], from: joinedAt, to: .now).day ?? 0 < 30
    }
}
