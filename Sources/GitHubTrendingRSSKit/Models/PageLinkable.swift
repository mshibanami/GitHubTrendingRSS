// Copyright (c) 2018 Manabu Nakazawa. Licensed under the MIT license. See LICENSE in the project root for license information.

import Foundation

public protocol PageLinkable: Hashable {
    var href: String { get set }
}

public extension PageLinkable {
    func url(ofPeriod period: Period, spokenLanguage: SpokenLanguage = .unspecified) -> URL {
        // `href` is already an escaped path. Keep the escapes (e.g. "%2F") so the request
        // targets the same URL GitHub uses, instead of decoding them into "/".
        let path = URL(string: href)!.path(percentEncoded: true)

        var components = URLComponents(
            url: Const.gitHubBaseURL,
            resolvingAgainstBaseURL: false
        )!

        components.percentEncodedPath = path
        var queryItems = [
            URLQueryItem(name: "since", value: period.rawValue),
        ]
        if let code = spokenLanguage.code {
            queryItems.append(URLQueryItem(name: "spoken_language_code", value: code))
        }
        components.queryItems = queryItems

        return components.url!
    }
}
