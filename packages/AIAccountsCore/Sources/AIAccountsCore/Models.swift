import Foundation

/// Metrics the user can toggle per widget instance.
public enum Metric: String, CaseIterable, Codable, Sendable {
    case limit, reset, spend, tokens, requests, health, history
}

public enum AccountHealth: Codable, Equatable, Sendable {
    case ok
    case expiring(Date)
    case needsRelogin
}

/// Branding for a provider. Colors are hex; the badge falls back to a monogram so the
/// repo does not need to ship trademarked logo assets.
public struct ProviderBrand: Codable, Equatable, Sendable {
    public var displayName: String
    public var primaryHex: String
    public var secondaryHex: String
    public var monogram: String
    public init(displayName: String, primaryHex: String, secondaryHex: String, monogram: String) {
        self.displayName = displayName; self.primaryHex = primaryHex
        self.secondaryHex = secondaryHex; self.monogram = monogram
    }
}

/// Everything a provider can report. All optional: providers expose different things.
public struct Usage: Codable, Equatable, Sendable {
    public var limitFraction: Double?      // 0...1 of the current window used
    public var resetAt: Date?
    public var spendUSD: Double?
    public var budgetUSD: Double?
    public var tokens: Int?
    public var requests: Int?
    public var history: [Double]           // recent limitFraction samples, oldest first
    public init(limitFraction: Double? = nil, resetAt: Date? = nil, spendUSD: Double? = nil,
                budgetUSD: Double? = nil, tokens: Int? = nil, requests: Int? = nil, history: [Double] = []) {
        self.limitFraction = limitFraction; self.resetAt = resetAt; self.spendUSD = spendUSD
        self.budgetUSD = budgetUSD; self.tokens = tokens; self.requests = requests; self.history = history
    }
}

public struct Account: Codable, Equatable, Identifiable, Sendable {
    public var id: String
    public var providerID: String
    public var label: String               // e.g. email or nickname
    public var plan: String?
    public var isActive: Bool
    public var health: AccountHealth
    public var usage: Usage
    public init(id: String, providerID: String, label: String, plan: String? = nil,
                isActive: Bool = false, health: AccountHealth = .ok, usage: Usage = Usage()) {
        self.id = id; self.providerID = providerID; self.label = label; self.plan = plan
        self.isActive = isActive; self.health = health; self.usage = usage
    }
}

public struct ProviderState: Codable, Equatable, Identifiable, Sendable {
    public var id: String
    public var brand: ProviderBrand
    public var accounts: [Account]
    public init(id: String, brand: ProviderBrand, accounts: [Account]) {
        self.id = id; self.brand = brand; self.accounts = accounts
    }
}

/// Secret-free state the host app writes and the widget reads. Never put tokens here.
public struct Snapshot: Codable, Equatable, Sendable {
    public var updatedAt: Date
    public var providers: [ProviderState]
    public init(updatedAt: Date, providers: [ProviderState]) {
        self.updatedAt = updatedAt; self.providers = providers
    }
    public var allAccounts: [Account] { providers.flatMap(\.accounts) }
}

public protocol SnapshotReader: Sendable { func load() -> Snapshot }

/// Widget -> host commands (switch account, refresh). Slice 1 uses a no-op; the real
/// implementation (App Group command file watched by the host app) comes later.
public enum Command: Equatable, Sendable { case activate(accountID: String), refresh }
public protocol CommandChannel: Sendable { func send(_ command: Command) }
public struct NoopCommandChannel: CommandChannel {
    public init() {}
    public func send(_ command: Command) {}
}

/// Which accounts/metrics one widget instance shows.
public struct DisplayConfig: Equatable, Sendable {
    public var providerID: String?
    public var accountIDs: [String]
    public var metrics: Set<Metric>
    public init(providerID: String? = nil, accountIDs: [String] = [], metrics: Set<Metric> = Set(Metric.allCases)) {
        self.providerID = providerID; self.accountIDs = accountIDs; self.metrics = metrics
    }
}

public enum WidgetSize: Sendable { case small, medium, large }

public extension Snapshot {
    /// Accounts to render for a widget size, honoring the per-widget config.
    func visibleAccounts(for config: DisplayConfig, size: WidgetSize) -> [Account] {
        var accounts = allAccounts
        if let p = config.providerID { accounts = accounts.filter { $0.providerID == p } }
        if !config.accountIDs.isEmpty { accounts = accounts.filter { config.accountIDs.contains($0.id) } }
        switch size {
        case .small:
            let pick = accounts.first(where: \.isActive) ?? accounts.first
            return pick.map { [$0] } ?? []
        case .medium: return Array(accounts.prefix(2))
        case .large: return Array(accounts.prefix(4))
        }
    }

    func brand(for providerID: String) -> ProviderBrand? { providers.first { $0.id == providerID }?.brand }
}
