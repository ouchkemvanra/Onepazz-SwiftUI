//
//  SocialLink.swift
//  Onepazz
//

import Foundation

/// Social accounts shown on the Settings tab
enum SocialLink: String, CaseIterable, Identifiable {
    case facebook, instagram, youtube, telegram, tiktok

    var id: String { rawValue }

    // TODO: Replace with the official Onepazz account URLs before release.
    // Only Telegram is confirmed (it matches the About Us page); the rest are placeholders.
    static let urls: [SocialLink: URL] = [
        .facebook: URL(string: "https://www.facebook.com/onepazz")!,
        .instagram: URL(string: "https://www.instagram.com/onepazz")!,
        .youtube: URL(string: "https://www.youtube.com/@onepazz")!,
        .telegram: URL(string: "https://t.me/onepazz")!,
        .tiktok: URL(string: "https://www.tiktok.com/@onepazz")!
    ]

    var url: URL? { Self.urls[self] }

    /// SF Symbols has no brand logos, so each platform gets a distinct stand-in symbol
    var systemImage: String {
        switch self {
        case .facebook: return "f.circle.fill"
        case .instagram: return "camera.fill"
        case .youtube: return "play.rectangle.fill"
        case .telegram: return "paperplane.fill"
        case .tiktok: return "music.note"
        }
    }

    var displayName: String {
        switch self {
        case .facebook: return "Facebook"
        case .instagram: return "Instagram"
        case .youtube: return "YouTube"
        case .telegram: return "Telegram"
        case .tiktok: return "TikTok"
        }
    }
}
