import AIAccountsCore
import AppIntents
import SwiftUI
import WidgetKit

// Thin shell: models, selection logic, and views live in packages/AIAccountsCore.
// Slice 1 reads MockSnapshotReader; the host app + App Group snapshot replace it later.

private let reader: SnapshotReader = MockSnapshotReader()
private let commands: CommandChannel = NoopCommandChannel()

// MARK: Entities

struct AiAccountsProviderEntity: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Provider"
    static var defaultQuery = AiAccountsProviderQuery()
    var id: String
    var name: String
    var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "\(name)") }
}

struct AiAccountsProviderQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [AiAccountsProviderEntity] {
        try await suggestedEntities().filter { identifiers.contains($0.id) }
    }
    func suggestedEntities() async throws -> [AiAccountsProviderEntity] {
        reader.load().providers.map { AiAccountsProviderEntity(id: $0.id, name: $0.brand.displayName) }
    }
}

struct AiAccountsAccountEntity: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Account"
    static var defaultQuery = AiAccountsAccountQuery()
    var id: String
    var label: String
    var provider: String
    var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "\(label)", subtitle: "\(provider)") }
}

struct AiAccountsAccountQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [AiAccountsAccountEntity] {
        try await suggestedEntities().filter { identifiers.contains($0.id) }
    }
    @IntentParameterDependency<AiAccountsConfigIntent>(\.$provider) var config

    func suggestedEntities() async throws -> [AiAccountsAccountEntity] {
        let providerID = config?.provider?.id
        return reader.load().allAccounts
            .filter { providerID == nil || $0.providerID == providerID }
            .map { AiAccountsAccountEntity(id: $0.id, label: $0.label, provider: $0.providerID) }
    }
}

// MARK: Intents

struct AiAccountsConfigIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "AI Accounts"
    static var description = IntentDescription("Choose providers, accounts, and the metrics to show.")

    @Parameter(title: "Provider") var provider: AiAccountsProviderEntity?
    @Parameter(title: "Accounts") var accounts: [AiAccountsAccountEntity]?
    @Parameter(title: "Usage limit", default: true) var showLimit: Bool
    @Parameter(title: "Reset time", default: true) var showReset: Bool
    @Parameter(title: "Spend / credits", default: true) var showSpend: Bool
    @Parameter(title: "Tokens", default: false) var showTokens: Bool
    @Parameter(title: "Requests", default: false) var showRequests: Bool
    @Parameter(title: "Account health", default: true) var showHealth: Bool
    @Parameter(title: "Usage history", default: true) var showHistory: Bool

    var displayConfig: DisplayConfig {
        let flags: [(Bool, Metric)] = [(showLimit, .limit), (showReset, .reset), (showSpend, .spend), (showTokens, .tokens),
                                       (showRequests, .requests), (showHealth, .health), (showHistory, .history)]
        return DisplayConfig(providerID: provider?.id, accountIDs: (accounts ?? []).map(\.id),
                             metrics: Set(flags.filter(\.0).map(\.1)))
    }
}

/// Tapping an account makes it the active one. Slice 1: stub that forwards to the command channel.
struct AiAccountsSwitchIntent: AppIntent {
    static var title: LocalizedStringResource = "Switch Account"
    static var isDiscoverable: Bool = false // internal widget action, hide from Shortcuts
    @Parameter(title: "Account ID") var accountID: String

    init() {}
    init(accountID: String) { self.accountID = accountID }

    func perform() async throws -> some IntentResult {
        commands.send(.activate(accountID: accountID))
        return .result()
    }
}

// MARK: Timeline

struct AiAccountsEntry: TimelineEntry {
    let date: Date
    let snapshot: Snapshot
    let config: DisplayConfig
}

struct AiAccountsProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> AiAccountsEntry {
        AiAccountsEntry(date: .now, snapshot: MockSnapshotReader.sample(), config: DisplayConfig())
    }
    func snapshot(for configuration: AiAccountsConfigIntent, in context: Context) async -> AiAccountsEntry {
        AiAccountsEntry(date: .now, snapshot: context.isPreview ? MockSnapshotReader.sample() : reader.load(),
                        config: configuration.displayConfig)
    }
    func timeline(for configuration: AiAccountsConfigIntent, in context: Context) async -> Timeline<AiAccountsEntry> {
        let entry = AiAccountsEntry(date: .now, snapshot: reader.load(), config: configuration.displayConfig)
        // The host app will drive reloads via WidgetCenter; this is the fallback.
        return Timeline(entries: [entry], policy: .after(.now.addingTimeInterval(15 * 60)))
    }
}

// MARK: Widget

struct AiAccountsView: View {
    @Environment(\.widgetFamily) private var family
    let entry: AiAccountsEntry

    private var size: WidgetSize {
        switch family {
        case .systemSmall: return .small
        case .systemMedium: return .medium
        default: return .large
        }
    }

    var body: some View {
        AccountsWidgetContent(snapshot: entry.snapshot, config: entry.config, size: size) { account, content in
            AnyView(Button(intent: AiAccountsSwitchIntent(accountID: account.id)) { content }
                .buttonStyle(.plain)
                .accessibilityLabel(account.isActive ? "\(account.label), active" : "Switch to \(account.label)")
                .accessibilityAddTraits(account.isActive ? .isSelected : []))
        }
        .containerBackground(.background, for: .widget)
    }
}

struct AiAccountsWidget: Widget {
    let kind = "AiAccountsWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: AiAccountsConfigIntent.self, provider: AiAccountsProvider()) { entry in
            AiAccountsView(entry: entry)
        }
        .configurationDisplayName("AI Accounts")
        .description("Usage, limits, and the active account for your AI providers.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

#Preview("Small", as: .systemSmall) {
    AiAccountsWidget()
} timeline: {
    AiAccountsEntry(date: .now, snapshot: MockSnapshotReader.sample(), config: DisplayConfig(providerID: "anthropic"))
}

#Preview("Medium", as: .systemMedium) {
    AiAccountsWidget()
} timeline: {
    AiAccountsEntry(date: .now, snapshot: MockSnapshotReader.sample(), config: DisplayConfig())
}

#Preview("Large", as: .systemLarge) {
    AiAccountsWidget()
} timeline: {
    AiAccountsEntry(date: .now, snapshot: MockSnapshotReader.sample(), config: DisplayConfig())
}
