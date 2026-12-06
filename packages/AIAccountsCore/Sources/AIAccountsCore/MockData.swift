import Foundation

/// Fake data so the widget renders end to end before any real provider exists.
public struct MockSnapshotReader: SnapshotReader {
    public init() {}
    public func load() -> Snapshot { Self.sample() }

    public static func sample(now: Date = .now) -> Snapshot {
        func hist(_ end: Double) -> [Double] { (0..<12).map { max(0, min(1, end * Double($0 + 1) / 12)) } }
        let anthropic = ProviderBrand(displayName: "Anthropic", primaryHex: "#D97757", secondaryHex: "#F4E4DC", monogram: "A")
        let openai = ProviderBrand(displayName: "OpenAI", primaryHex: "#10A37F", secondaryHex: "#DDF3EC", monogram: "O")
        let google = ProviderBrand(displayName: "Google", primaryHex: "#4285F4", secondaryHex: "#E3ECFD", monogram: "G")
        return Snapshot(updatedAt: now, providers: [
            ProviderState(id: "anthropic", brand: anthropic, accounts: [
                Account(id: "a1", providerID: "anthropic", label: "work@example.com", plan: "Max", isActive: true,
                        usage: Usage(limitFraction: 0.42, resetAt: now.addingTimeInterval(3 * 3600), spendUSD: 12.4, budgetUSD: 100,
                                     tokens: 1_240_000, requests: 310, history: hist(0.42))),
                Account(id: "a2", providerID: "anthropic", label: "personal@example.com", plan: "Pro",
                        usage: Usage(limitFraction: 0.93, resetAt: now.addingTimeInterval(1 * 3600), spendUSD: 0, tokens: 880_000,
                                     requests: 120, history: hist(0.93))),
            ]),
            ProviderState(id: "openai", brand: openai, accounts: [
                Account(id: "o1", providerID: "openai", label: "team@example.com", plan: "Plus", health: .expiring(now.addingTimeInterval(86_400)),
                        usage: Usage(limitFraction: 0.15, resetAt: now.addingTimeInterval(5 * 3600), spendUSD: 3.1, budgetUSD: 50,
                                     tokens: 200_000, requests: 44, history: hist(0.15))),
                Account(id: "o2", providerID: "openai", label: "old@example.com", health: .needsRelogin),
            ]),
            ProviderState(id: "google", brand: google, accounts: [
                Account(id: "g1", providerID: "google", label: "dev@example.com", plan: "AI Pro", isActive: true,
                        usage: Usage(limitFraction: 0.67, resetAt: now.addingTimeInterval(8 * 3600), tokens: 2_000_000,
                                     requests: 500, history: hist(0.67))),
            ]),
        ])
    }
}
