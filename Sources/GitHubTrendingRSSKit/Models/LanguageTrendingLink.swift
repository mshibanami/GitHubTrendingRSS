// Copyright (c) 2018 Manabu Nakazawa. Licensed under the MIT license. See LICENSE in the project root for license information.

import Foundation

public struct LanguageTrendingLink: PageLinkable, Sendable {
    public var displayName: String
    public var href: String

    public var name: String {
        guard href != Const.gitHubTopTrendingURL.path else {
            return "all"
        }
        return URL(string: href)!.lastPathComponent.replacingOccurrences(of: "/", with: "-")
    }

    public init(displayName: String, href: String) {
        self.displayName = displayName
        self.href = href
    }

    private var encodedLastPathComponent: String {
        URL(string: href)!.path(percentEncoded: true)
            .split(separator: "/", omittingEmptySubsequences: true)
            .last
            .map(String.init) ?? ""
    }

    public func developerURL(ofPeriod period: Period) -> URL {
        let path: String
        if href == Const.gitHubTopTrendingURL.path {
            path = "/trending/developers"
        } else {
            path = "/trending/developers/\(encodedLastPathComponent)"
        }

        var components = URLComponents(
            url: Const.gitHubBaseURL,
            resolvingAgainstBaseURL: false
        )!

        components.percentEncodedPath = path
        components.queryItems = [
            URLQueryItem(name: "since", value: period.rawValue),
        ]

        return components.url!
    }
}
