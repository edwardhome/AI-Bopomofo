// Copyright (c) 2026 AI-Bopomofo contributors. MIT License.
import Foundation
import Testing
@testable import InputSourceHelper

@Suite struct InputSourceRegistrationTests {
    private let bundle = "org.example.ime"
    private let modes = ["mode.zh": "org.example.ime.zh", "mode.plain": "org.example.ime.plain"]
    private var contract: InputSourceRegistration {
        InputSourceRegistration(bundleID: bundle, modeSourceIDs: modes)!
    }
    private var registered: [InputSourceRegistration.Source] {
        [.init(sourceID: bundle, bundleID: bundle, modeID: nil, type: "TISTypeKeyboardInputMethodModeEnabled")]
        + modes.map { .init(sourceID: $0.value, bundleID: bundle, modeID: $0.key, type: "TISTypeKeyboardInputMode") }
    }

    @Test func healthyRegistrationDoesNotWriteOrRebuild() {
        var calls = 0
        let result = contract.ensure(snapshot: { registered }, register: { calls += 1; return true })
        #expect(result == .alreadyRegistered); #expect(calls == 0)
    }
    @Test func missingCatalogRepairsOnceAndVerifiesReadback() {
        var calls = 0; var reads = 0
        let result = contract.ensure(snapshot: {
            reads += 1; return calls == 0 ? [] : registered
        }, register: { calls += 1; return true })
        #expect(result == .repaired); #expect(calls == 1); #expect(reads == 2)
    }
    @Test func parentAloneDoesNotMeanModesAreRegistered() {
        #expect(!contract.isComplete([registered[0]]))
    }
    @Test func modesWithoutParentAreIncomplete() {
        #expect(!contract.isComplete(Array(registered.dropFirst())))
    }
    @Test func nilOrWrongTypeIsNotAUsableRegistration() {
        for type in [nil, "", "TISTypeKeyboardLayout"] as [String?] {
            var records = registered
            let old = records[1]
            records[1] = .init(sourceID: old.sourceID, bundleID: old.bundleID, modeID: old.modeID, type: type)
            #expect(!contract.isComplete(records))
        }
    }
    @Test func sourceIdentityCannotBeConfusedWithModeOrAnotherBundle() {
        var records = registered; let old = records[1]
        records[1] = .init(sourceID: old.modeID, bundleID: old.bundleID, modeID: old.modeID, type: old.type)
        #expect(!contract.isComplete(records))
        records[1] = .init(sourceID: old.sourceID, bundleID: "another.ime", modeID: old.modeID, type: old.type)
        #expect(!contract.isComplete(records))
    }
    @Test func successfulAPIWithIncompleteReadbackIsFailure() {
        var calls = 0
        let result = contract.ensure(snapshot: { [] }, register: { calls += 1; return true })
        #expect(result == .incompleteAfterRegistration); #expect(!result.isReady); #expect(calls == 1)
    }
    @Test func permissionFailureDoesNotRetryOrReadBack() {
        var reads = 0; var calls = 0
        let result = contract.ensure(snapshot: { reads += 1; return [] }, register: { calls += 1; return false })
        #expect(result == .registrationFailed); #expect(!result.isReady)
        #expect(reads == 1); #expect(calls == 1)
    }
    @Test func malformedConfigurationIsRejected() {
        #expect(InputSourceRegistration(bundleID: "", modeSourceIDs: modes) == nil)
        #expect(InputSourceRegistration(bundleID: bundle, modeSourceIDs: [:]) == nil)
        #expect(InputSourceRegistration(bundleID: bundle, modeSourceIDs: ["a":"same", "b":"same"]) == nil)
        #expect(InputSourceRegistration(bundleIdentifier: bundle, info: [:]) == nil)
        let old = ["ComponentInputModeDict": ["tsInputModeListKey": ["mode.zh": ["TISIntendedLanguage": "zh-Hant"]]]]
        #expect(InputSourceRegistration(bundleIdentifier: bundle, info: old) == nil)
    }
    @Test func unrelatedSourcesDoNotRequireRegistrationChanges() {
        let unrelated = InputSourceRegistration.Source(sourceID: "com.apple.keylayout.US", bundleID: nil,
                                                       modeID: nil, type: "TISTypeKeyboardLayout")
        #expect(contract.isComplete(registered + [unrelated]))
    }
    @Test func productMetadataPreservesExistingModeAndSourceIdentities() throws {
        var root = URL(fileURLWithPath: #filePath)
        for _ in 0..<5 { root.deleteLastPathComponent() }
        let data = try Data(contentsOf: root.appendingPathComponent("Source/McBopomofo-Info.plist"))
        let info = try #require(try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any])
        let id = "org.aibopomofo.inputmethod.AIBopomofo"
        let product = try #require(InputSourceRegistration(bundleIdentifier: id, info: info))
        #expect(product.modeSourceIDs == [id + ".Bopomofo": id + ".AIBopomofo.Bopomofo",
                                         id + ".PlainBopomofo": id + ".AIBopomofo.PlainBopomofo"])
    }
}
