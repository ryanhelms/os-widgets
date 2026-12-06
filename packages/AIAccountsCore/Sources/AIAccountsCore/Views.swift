import SwiftUI

public extension Color {
    init(hex: String) {
        let s = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var v: UInt64 = 0
        Scanner(string: s).scanHexInt64(&v)
        self.init(red: Double((v >> 16) & 0xFF) / 255, green: Double((v >> 8) & 0xFF) / 255, blue: Double(v & 0xFF) / 255)
    }
}

public enum DeepLink {
    public static func addAccount(providerID: String) -> URL? {
        guard let id = providerID.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) else { return nil }
        return URL(string: "oswidgets://ai-accounts/provider/\(id)/add")
    }
}

/// Lets the widget target wrap an account in an interactive control (AppIntent button)
/// without this package depending on WidgetKit/AppIntents.
public typealias AccountWrapper = (Account, AnyView) -> AnyView

public struct ProviderBadge: View {
    let brand: ProviderBrand
    var size: CGFloat
    public init(brand: ProviderBrand, size: CGFloat = 22) { self.brand = brand; self.size = size }
    public var body: some View {
        Text(brand.monogram)
            .font(.system(size: size * 0.55, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(Circle().fill(Color(hex: brand.primaryHex)))
            .accessibilityHidden(true)
    }
}

public struct UsageRing: View {
    let fraction: Double?
    let tint: Color
    var lineWidth: CGFloat
    public init(fraction: Double?, tint: Color, lineWidth: CGFloat = 8) {
        self.fraction = fraction; self.tint = tint; self.lineWidth = lineWidth
    }
    private var color: Color { (fraction ?? 0) >= 0.9 ? .red : (fraction ?? 0) >= 0.75 ? .orange : tint }
    public var body: some View {
        ZStack {
            Circle().stroke(tint.opacity(0.18), lineWidth: lineWidth)
            Circle().trim(from: 0, to: fraction ?? 0)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text(fraction.map { "\(Int((min(max($0, 0), 1) * 100).rounded()))%" } ?? "—")
                .font(.system(.title3, design: .rounded).weight(.semibold)).minimumScaleFactor(0.6)
        }
        .accessibilityElement()
        .accessibilityLabel("Usage")
        .accessibilityValue(fraction.map { "\(Int((min(max($0, 0), 1) * 100).rounded())) percent" } ?? "unknown")
    }
}

public struct Sparkline: View {
    let values: [Double]
    let tint: Color
    public init(values: [Double], tint: Color) { self.values = values; self.tint = tint }
    public var body: some View {
        GeometryReader { g in
            Path { p in
                guard values.count > 1 else { return }
                for (i, v) in values.enumerated() {
                    let pt = CGPoint(x: g.size.width * CGFloat(i) / CGFloat(values.count - 1),
                                     y: g.size.height * (1 - CGFloat(min(max(v, 0), 1))))
                    i == 0 ? p.move(to: pt) : p.addLine(to: pt)
                }
            }.stroke(tint, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
        }
        .accessibilityHidden(true)
    }
}

struct HealthTag: View {
    let health: AccountHealth
    var body: some View {
        switch health {
        case .ok: EmptyView()
        case .expiring: Label("Expiring", systemImage: "exclamationmark.triangle.fill").foregroundStyle(.orange)
        case .needsRelogin: Label("Re-login", systemImage: "key.slash").foregroundStyle(.red)
        }
    }
}

struct AccountDetails: View {
    let account: Account
    let config: DisplayConfig
    var body: some View {
        let u = account.usage
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Text(account.label).font(.caption.weight(.semibold)).lineLimit(1)
                if account.isActive {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                        .accessibilityLabel("Active account")
                }
            }
            Group {
                if config.metrics.contains(.reset), let r = u.resetAt { if r > .now { Text("Resets in \(r, style: .relative)") } else { Text("Reset") } }
                if config.metrics.contains(.spend), let s = u.spendUSD {
                    let spend = s.formatted(.currency(code: "USD"))
                    Text(u.budgetUSD.map { "\(spend) / \($0.formatted(.currency(code: "USD").precision(.fractionLength(0))))" } ?? spend)
                }
                if config.metrics.contains(.tokens), let t = u.tokens { Text("\(t.formatted(.number.notation(.compactName))) tokens") }
                if config.metrics.contains(.requests), let n = u.requests { Text("\(n.formatted()) requests") }
                if config.metrics.contains(.health) { HealthTag(health: account.health) }
            }.font(.caption2).foregroundStyle(.secondary).lineLimit(1)
        }
    }
}

/// Renders one widget instance. Pure SwiftUI so it can be type-checked with `swift build`.
public struct AccountsWidgetContent: View {
    let snapshot: Snapshot
    let config: DisplayConfig
    let size: WidgetSize
    let wrap: AccountWrapper

    public init(snapshot: Snapshot, config: DisplayConfig, size: WidgetSize,
                wrap: @escaping AccountWrapper = { _, view in view }) {
        self.snapshot = snapshot; self.config = config; self.size = size; self.wrap = wrap
    }

    public var body: some View {
        let accounts = snapshot.visibleAccounts(for: config, size: size)
        if accounts.isEmpty {
            Text("No accounts").font(.caption).foregroundStyle(.secondary)
        } else if size == .small {
            small(accounts[0])
        } else {
            list(accounts)
        }
    }

    private func tint(_ a: Account) -> Color { Color(hex: snapshot.brand(for: a.providerID)?.primaryHex ?? "#888888") }

    private func providerHeader(_ providerID: String) -> some View {
        Group {
            if let brand = snapshot.brand(for: providerID) {
                let label = HStack(spacing: 6) {
                    ProviderBadge(brand: brand, size: 18)
                    Text(brand.displayName).font(.caption.weight(.bold))
                    Image(systemName: "plus.circle").font(.caption).foregroundStyle(.secondary)
                }
                if let url = DeepLink.addAccount(providerID: providerID) {
                    Link(destination: url) { label }.accessibilityLabel("Add \(brand.displayName) account")
                } else { label }
            }
        }
    }

    private func small(_ a: Account) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            providerHeader(a.providerID)
            wrap(a, AnyView(
                VStack(spacing: 6) {
                    if config.metrics.contains(.limit) { UsageRing(fraction: a.usage.limitFraction, tint: tint(a), lineWidth: 7).frame(maxHeight: 64) }
                    AccountDetails(account: a, config: config).frame(maxWidth: .infinity, alignment: .leading)
                }
            ))
        }
    }

    private func list(_ accounts: [Account]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(accounts) { a in
                VStack(alignment: .leading, spacing: 4) {
                    if a.id == accounts.first(where: { $0.providerID == a.providerID })?.id { providerHeader(a.providerID) }
                    wrap(a, AnyView(
                        HStack(spacing: 8) {
                            if config.metrics.contains(.limit) { UsageRing(fraction: a.usage.limitFraction, tint: tint(a), lineWidth: 4).frame(width: 34, height: 34) }
                            AccountDetails(account: a, config: config)
                            Spacer(minLength: 0)
                            if config.metrics.contains(.history), a.usage.history.count > 1 {
                                Sparkline(values: a.usage.history, tint: tint(a)).frame(width: 48, height: 18)
                            }
                        }
                    ))
                }
            }
            Spacer(minLength: 0)
        }
    }
}
