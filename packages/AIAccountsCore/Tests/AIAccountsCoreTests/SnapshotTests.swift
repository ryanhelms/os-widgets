import XCTest
@testable import AIAccountsCore

final class SnapshotTests: XCTestCase {
    func testSmallPicksActiveAccount() {
        let s = MockSnapshotReader.sample()
        let v = s.visibleAccounts(for: DisplayConfig(providerID: "anthropic"), size: .small)
        XCTAssertEqual(v.map(\.id), ["a1"])
    }
    func testMediumCapsAtThreeAndFiltersAccounts() {
        let s = MockSnapshotReader.sample()
        XCTAssertEqual(s.visibleAccounts(for: DisplayConfig(), size: .medium).count, 3)
        XCTAssertEqual(s.visibleAccounts(for: DisplayConfig(accountIDs: ["o1"]), size: .large).map(\.id), ["o1"])
    }
    func testSnapshotRoundTripsAndHasNoTokens() throws {
        let s = MockSnapshotReader.sample()
        let data = try JSONEncoder().encode(s)
        XCTAssertEqual(try JSONDecoder().decode(Snapshot.self, from: data), s)
        XCTAssertFalse(String(decoding: data, as: UTF8.self).lowercased().contains("token\":\""))
    }
}
