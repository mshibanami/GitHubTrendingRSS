// Copyright (c) 2018 Manabu Nakazawa. Licensed under the MIT license. See LICENSE in the project root for license information.

import Foundation
import GitHubTrendingRSSKit
import XCTest

final class ModelsTests: XCTestCase {
    private let supportedEmojis = TestResources.supportedEmojis()

    override func setUp() async throws {
        try await super.setUp()
        try await DocslothManager.shared.setup()
    }

    func testNormalRepository() async throws {
        var repository1 = Repository(
            pageLink: RepositoryPageLink(href: "/user/repo"),
            summary: "dummy summary"
        )
        repository1.readMe = APIReadMe()
        repository1.readMe?.content = "Hello <img src=\"hi.png\">"
        let readMeHTML = try await repository1.makeReadMeHTML(
            includesSummary: false, supportedEmojis: supportedEmojis
        )
        let html = try XCTUnwrap(readMeHTML)
        XCTAssertTrue(html.contains("<img src=\"hi.png\""))
    }

    func testRepositoryIncludingWebsiteURL() async throws {
        let repository = Repository(
            pageLink: RepositoryPageLink(href: "/user/repo"),
            summary: "dummy summary",
            websiteURL: URL(string: "https://example.com/project")
        )

        let readMeHTML = try await repository.makeReadMeHTML(
            includesSummary: true, supportedEmojis: supportedEmojis
        )
        let html = try XCTUnwrap(readMeHTML)
        XCTAssertTrue(
            html.contains(
                #"<p><a href="https://example.com/project">https://example.com/project</a></p>"#
            )
        )
        XCTAssertFalse(html.contains("Website:"))
        XCTAssertTrue(html.contains("<p>dummy summary</p><p><a href="))
        XCTAssertTrue(html.contains("</p><hr>"))
    }

    func testRepositoryIncludingBlobImage() async throws {
        var repo = Repository(
            pageLink: RepositoryPageLink(href: "/uber/ribs"),
            summary: "Uber's cross-platform mobile architecture framework."
        )
        repo.readMe = try JSONDecoder().decode(
            APIReadMe.self,
            from: TestResources.getData(ofFileName: "api.github.com_uber_ribs_readme.json")
        )
        repo.readMe?.userID = "uber"
        repo.readMe?.repositoryName = "ribs"

        let readMeHTML = try await repo.makeReadMeHTML(
            includesSummary: true, supportedEmojis: supportedEmojis
        )
        let html = try XCTUnwrap(readMeHTML)
        XCTAssertTrue(html.contains("https://github.com/uber/ribs/raw/assets/rib_horizontal_black.png"))
        XCTAssertTrue(
            !html.contains("https://github.com/uber/ribs/blob/assets/rib_horizontal_black.png")
        )
    }

    func testRepositoryIncludingTable() async throws {
        var repo = Repository(
            pageLink: RepositoryPageLink(href: "/rook/rook"),
            summary: "Storage Orchestration for Kubernetes"
        )
        repo.readMe = try JSONDecoder().decode(
            APIReadMe.self,
            from: TestResources.getData(ofFileName: "api.github.com_rook_rook_readme.json")
        )
        repo.readMe?.userID = "rook"
        repo.readMe?.repositoryName = "rook"
        let readMeHTML = try await repo.makeReadMeHTML(
            includesSummary: true, supportedEmojis: supportedEmojis
        )
        let html = try XCTUnwrap(readMeHTML)
        XCTAssertTrue(html.contains("<table>"))
    }

    func testRepositoryIncludingGitHubEmoji() async throws {
        var repo = Repository(
            pageLink: RepositoryPageLink(href: "/WebpageFX/emoji-cheat-sheet.com"),
            summary: "A one pager for emojis on Campfire and GitHub"
        )
        repo.readMe = try JSONDecoder().decode(
            APIReadMe.self,
            from: TestResources.getData(
                ofFileName: "api.github.com_WebpageFX_emoji-cheat-sheet.com_readme.json"
            )
        )
        repo.readMe?.userID = "WebpageFX"
        repo.readMe?.repositoryName = "emoji-cheat-sheet.com"
        let readMeHTML = try await repo.makeReadMeHTML(
            includesSummary: true, supportedEmojis: supportedEmojis
        )
        let html = try XCTUnwrap(readMeHTML)
        XCTAssertTrue(html.contains("❤️"))
        XCTAssertTrue(html.contains("✨"))
    }

    func testAsciiDoc() async throws {
        var repo = Repository(
            pageLink: RepositoryPageLink(href: "/spring-projects/spring-authorization-server"),
            summary:
            "A community-driven project led by the Spring Security team and is focused on delivering Authorization Server support to the Spring community"
        )
        repo.readMe = try JSONDecoder().decode(
            APIReadMe.self,
            from: TestResources.getData(
                ofFileName: "api.github.com_spring-projects_spring-authorization-server_readme.json"
            )
        )
        repo.readMe?.userID = "spring-projects"
        repo.readMe?.repositoryName = "spring-authorization-server"
        let readMeHTML = try await repo.makeReadMeHTML(
            includesSummary: true, supportedEmojis: supportedEmojis
        )
        let html = try XCTUnwrap(readMeHTML)
        XCTAssertTrue(
            html.contains(
                #"<h1 id="_spring_authorization_server" class="sect0">Spring Authorization Server</h1>"#
            )
        )
    }

    func testRepositoryIncludingCheckbox() async throws {
        var repo = Repository(
            pageLink: RepositoryPageLink(href: "/blueedgetechno/windows11"),
            summary: "windows 11 in react 💻🌈⚡"
        )
        repo.readMe = try JSONDecoder().decode(
            APIReadMe.self,
            from: TestResources.getData(ofFileName: "api.github.com_blueedgetechno_windows11_readme.json")
        )
        repo.readMe?.userID = "blueedgetechno"
        repo.readMe?.repositoryName = "windows11"
        let readMeHTML = try await repo.makeReadMeHTML(
            includesSummary: true, supportedEmojis: supportedEmojis
        )
        let html = try XCTUnwrap(readMeHTML)
        XCTAssertTrue(html.contains("checkbox"))
        XCTAssertTrue(html.contains("checked=\"true\"") || html.contains("checked"))
        XCTAssertTrue(html.contains("disabled=\"true\"") || html.contains("disabled"))
    }

    func testSanitizedSVGImage1() async throws {
        var repository1 = Repository(
            pageLink: RepositoryPageLink(href: "/user/repo"),
            summary: "dummy summary"
        )
        repository1.readMe = APIReadMe()
        repository1.readMe?.userID = "user"
        repository1.readMe?.repositoryName = "repo"
        repository1.readMe?.url = "https://api.github.com/repos/user/repo/contents/README.md?ref=master"
        repository1.readMe?.content = "![hi](/world.svg)"
        let readMeHTML = try await repository1.makeReadMeHTML(
            includesSummary: true, supportedEmojis: supportedEmojis
        )
        let html = try XCTUnwrap(readMeHTML)
        XCTAssertTrue(
            html.contains("https://raw.githubusercontent.com/user/repo/master/world.svg?sanitize=true")
        )
    }

    func testRootURL() async throws {
        var repository1 = Repository(
            pageLink: RepositoryPageLink(href: "/user/repo"),
            summary: "dummy summary"
        )
        repository1.readMe = APIReadMe()
        repository1.readMe?.userID = "user"
        repository1.readMe?.repositoryName = "repo"
        repository1.readMe?.url = "https://api.github.com/repos/user/repo/contents/README.md?ref=master"
        repository1.readMe?.content = "[hello](/world.jpg)"
        let readMeHTML = try await repository1.makeReadMeHTML(
            includesSummary: true, supportedEmojis: supportedEmojis
        )
        let html = try XCTUnwrap(readMeHTML)
        XCTAssertTrue(html.contains("https://raw.githubusercontent.com/user/repo/master/world.jpg"))
    }

    func testSanitizedSVGIsAppliedOnlyForImage() async throws {
        var repository1 = Repository(
            pageLink: RepositoryPageLink(href: "/user/repo"),
            summary: "dummy summary"
        )
        repository1.readMe = APIReadMe()
        repository1.readMe?.userID = "user"
        repository1.readMe?.repositoryName = "repo"
        repository1.readMe?.url = "https://api.github.com/repos/user/repo/contents/README.md?ref=master"
        repository1.readMe?.content = "[hi](hello.svg)"
        let readMeHTML = try await repository1.makeReadMeHTML(
            includesSummary: true, supportedEmojis: supportedEmojis
        )
        let html = try XCTUnwrap(readMeHTML)
        XCTAssertTrue(html.contains(#""https://raw.githubusercontent.com/user/repo/master/hello.svg""#))
    }

    func testPageLinkableURLWithSpokenLanguage() {
        let link = LanguageTrendingLink(displayName: "Swift", href: "/swift")

        let unspecifiedURL = link.url(ofPeriod: .daily, spokenLanguage: .unspecified)
        XCTAssertEqual(unspecifiedURL.absoluteString, "https://github.com/swift?since=daily")

        let enURL = link.url(ofPeriod: .daily, spokenLanguage: .en)
        XCTAssertEqual(
            enURL.absoluteString, "https://github.com/swift?since=daily&spoken_language_code=en"
        )
    }

    func testLanguageWithSlashInNameUsesEscapedURLAndSafeSlug() {
        let link = LanguageTrendingLink(displayName: "PL/I", href: "/trending/pl%2Fi?since=daily")

        XCTAssertEqual(link.name, "pl-i")

        XCTAssertEqual(
            link.url(ofPeriod: .daily).absoluteString,
            "https://github.com/trending/pl%2Fi?since=daily"
        )
        XCTAssertEqual(
            link.url(ofPeriod: .weekly, spokenLanguage: .en).absoluteString,
            "https://github.com/trending/pl%2Fi?since=weekly&spoken_language_code=en"
        )
        XCTAssertEqual(
            link.developerURL(ofPeriod: .monthly).absoluteString,
            "https://github.com/trending/developers/pl%2Fi?since=monthly"
        )
    }

    func testSimpleLanguageDeveloperURL() {
        let link = LanguageTrendingLink(displayName: "Swift", href: "/trending/swift")

        XCTAssertEqual(link.name, "swift")
        XCTAssertEqual(
            link.developerURL(ofPeriod: .daily).absoluteString,
            "https://github.com/trending/developers/swift?since=daily"
        )
    }

    func testSpokenLanguageOutputDirectory() {
        let baseURL = URL(fileURLWithPath: "/tmp/output")

        let unspecifiedDir = SpokenLanguage.unspecified.outputDirectory(
            relativeTo: baseURL, period: .daily
        )
        XCTAssertEqual(unspecifiedDir.path, "/tmp/output/daily")

        let enDir = SpokenLanguage.en.outputDirectory(relativeTo: baseURL, period: .weekly)
        XCTAssertEqual(enDir.path, "/tmp/output/en/weekly")
    }

    func testSanitizedURL() {
        XCTAssertNil(URL(sanitizedURLString: nil))
        XCTAssertNil(URL(sanitizedURLString: ""))
        XCTAssertNil(URL(sanitizedURLString: "   \n\t  "))
        XCTAssertEqual(
            URL(sanitizedURLString: "https://example.com")?.absoluteString,
            "https://example.com"
        )
        XCTAssertEqual(
            URL(sanitizedURLString: "http://example.com/path?foo=bar#baz")?.absoluteString,
            "http://example.com/path?foo=bar#baz"
        )
        XCTAssertEqual(
            URL(sanitizedURLString: "openseo.so")?.absoluteString,
            "https://openseo.so"
        )
        XCTAssertEqual(
            URL(sanitizedURLString: "   openseo.so/path   ")?.absoluteString,
            "https://openseo.so/path"
        )
        XCTAssertNil(URL(sanitizedURLString: "https://"))
        XCTAssertNil(URL(sanitizedURLString: "http://"))
        XCTAssertNil(URL(sanitizedURLString: "http:///"))
    }
}
