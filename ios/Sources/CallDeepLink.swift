import Foundation

/// The deep link an accepted call may open. It must use one of the app's own
/// URL schemes (`CFBundleURLTypes`), so the system hands it back to this app
/// and the core routes it, as on Android, where the link always starts the
/// app's own launch activity. Anything else (`https:`, `tel:`, another app's
/// scheme) stays in the app: the accept action still reaches PHP with the
/// link, and nothing is opened. Foundation only, so the rule runs in tests
/// without UIKit.
enum CallDeepLink {
    /// `CFBundleURLName` of the URL type the PAM Native host registers for its
    /// development diagnostics; a call never opens that scheme.
    static let diagnosticsURLName = "dev.pam.native.diagnostics"

    /// The URL to open for `link`, or nil when it is empty, not a URL, or not
    /// on one of `schemes`. Schemes compare case-insensitively.
    static func url(_ link: String, schemes: [String]) -> URL? {
        guard !link.isEmpty, let url = URL(string: link),
              let scheme = url.scheme?.lowercased(), !scheme.isEmpty else { return nil }
        return schemes.contains { $0.lowercased() == scheme } ? url : nil
    }

    /// The app's URL schemes, from an Info.plist dictionary (`Bundle.main.infoDictionary`),
    /// without the host's diagnostics scheme.
    static func appSchemes(_ info: [String: Any]?) -> [String] {
        let types = info?["CFBundleURLTypes"] as? [[String: Any]] ?? []
        return types
            .filter { ($0["CFBundleURLName"] as? String) != diagnosticsURLName }
            .flatMap { $0["CFBundleURLSchemes"] as? [String] ?? [] }
    }
}
