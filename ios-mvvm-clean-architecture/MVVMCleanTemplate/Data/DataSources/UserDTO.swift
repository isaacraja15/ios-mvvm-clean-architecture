// Data/DataSources/UserDTO.swift
// Data Transfer Object — mirrors the raw API JSON shape.
// Mapping to Domain Entity happens here, keeping Entity clean of Codable noise.

import Foundation

struct UserDTO: Codable {
    let id: String
    let name: String
    let email: String
    let avatar: String?
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id, name, email, avatar
        case createdAt = "created_at"
    }
}

// MARK: - DTO → Domain mapping

extension UserDTO {
    func toDomain() -> User? {
        let formatter = ISO8601DateFormatter()
        guard let joinDate = formatter.date(from: createdAt) else { return nil }

        return User(
            id: id,
            name: name,
            email: email,
            avatarURL: avatar.flatMap(URL.init(string:)),
            joinedAt: joinDate
        )
    }
}
