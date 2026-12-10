import XCTest
// Generated plugin target: PamPlugin<index>PushinbrPamNativeCalls (index = plugin order).
@testable import PamPlugin0PushinbrPamNativeCalls

/// The deep link rule of an accepted call. Foundation only: it also runs on
/// Linux (see the pull request of push-in/pam-team#450 for the command).
final class CallDeepLinkTests: XCTestCase {
    private let info: [String: Any] = [
        "CFBundleURLTypes": [
            ["CFBundleURLName": "dev.pam.native.diagnostics", "CFBundleURLSchemes": ["pam-diag-abc"]],
            ["CFBundleURLName": "com.example.app", "CFBundleURLSchemes": ["myapp", "MyApp-Alt"]],
        ],
    ]

    func testTheAppsOwnSchemesWithoutTheDiagnosticsOne() {
        XCTAssertEqual(CallDeepLink.appSchemes(info), ["myapp", "MyApp-Alt"])
        XCTAssertEqual(CallDeepLink.appSchemes(nil), [])
        XCTAssertEqual(CallDeepLink.appSchemes(["CFBundleURLTypes": "not a list"]), [])
    }

    func testOpensALinkOnOneOfTheAppsSchemes() {
        let schemes = CallDeepLink.appSchemes(info)
        XCTAssertEqual(CallDeepLink.url("myapp://call/123", schemes: schemes)?.absoluteString, "myapp://call/123")
        XCTAssertEqual(CallDeepLink.url("MYAPP://x", schemes: schemes)?.absoluteString, "MYAPP://x")
        XCTAssertNotNil(CallDeepLink.url("myapp-alt:room?id=1", schemes: schemes))
    }

    func testOpensNothingElse() {
        let schemes = CallDeepLink.appSchemes(info)
        for link in [
            "", "https://evil.example/login", "http://evil.example", "tel:1", "sms:1", "facetime:a@b.c",
            "otherapp://x", "pam-diag-abc://diagnostics/0123456789abcdef0123456789abcdef",
            "myapp", "/call/123", "call/123", "not a url", "myappx://x", "javascript:alert(1)",
        ] {
            XCTAssertNil(CallDeepLink.url(link, schemes: schemes), link)
        }
        XCTAssertNil(CallDeepLink.url("myapp://call/1", schemes: []))
    }
}
