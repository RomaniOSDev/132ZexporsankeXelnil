//
//  AppExternalLink.swift
//  132ZexporsankeXelnil
//

import Foundation

/// Central place for outbound URLs (privacy, terms, etc.).
enum AppExternalLink: String {
    case privacyPolicy = "https://dradigox133borsexslan.site/privacy/82"
    case termsOfUse = "https://dradigox133borsexslan.site/terms/82"

    var displayTitle: String {
        switch self {
        case .privacyPolicy: return "Privacy Policy"
        case .termsOfUse: return "Terms of Use"
        }
    }
}
