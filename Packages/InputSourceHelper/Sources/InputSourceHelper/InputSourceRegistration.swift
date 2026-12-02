// Copyright (c) 2026 AI-Bopomofo contributors. MIT License.
import Foundation

/// 登錄的純資料契約。來源 ID 與模式 ID 不相同，不可用字串前綴猜測。
public struct InputSourceRegistration {
    public struct Source {
        public let sourceID: String?
        public let bundleID: String?
        public let modeID: String?
        public let type: String?
        public init(sourceID: String?, bundleID: String?, modeID: String?, type: String?) {
            self.sourceID = sourceID; self.bundleID = bundleID
            self.modeID = modeID; self.type = type
        }
    }
    public enum Outcome: String {
        case alreadyRegistered, repaired, invalidConfiguration
        case registrationFailed, incompleteAfterRegistration
        public var isReady: Bool { self == .alreadyRegistered || self == .repaired }
    }
    public let bundleID: String
    public let modeSourceIDs: [String: String]

    public init?(bundleID: String, modeSourceIDs: [String: String]) {
        guard !bundleID.isEmpty, !modeSourceIDs.isEmpty,
              modeSourceIDs.allSatisfy({ !$0.key.isEmpty && !$0.value.isEmpty && $0.value != bundleID }),
              Set(modeSourceIDs.values).count == modeSourceIDs.count else { return nil }
        self.bundleID = bundleID; self.modeSourceIDs = modeSourceIDs
    }

    public init?(bundleIdentifier: String?, info: [String: Any]) {
        guard let identifier = bundleIdentifier,
              let component = info["ComponentInputModeDict"] as? [String: Any],
              let modes = component["tsInputModeListKey"] as? [String: [String: Any]] else { return nil }
        var identities: [String: String] = [:]
        for (mode, properties) in modes {
            guard let source = properties["TISInputSourceID"] as? String else { return nil }
            identities[mode] = source
        }
        self.init(bundleID: identifier, modeSourceIDs: identities)
    }

    public func isComplete(_ sources: [Source]) -> Bool {
        guard sources.contains(where: {
            $0.bundleID == bundleID && $0.sourceID == bundleID && $0.modeID == nil
                && $0.type == "TISTypeKeyboardInputMethodModeEnabled"
        }) else { return false }
        return modeSourceIDs.allSatisfy { mode, source in
            sources.contains { $0.bundleID == bundleID && $0.modeID == mode
                && $0.sourceID == source && $0.type == "TISTypeKeyboardInputMode" }
        }
    }

    /// 最多修復一次並重新核對；API 回傳成功不等於登錄完整，更不等於已能打字。
    /// 不含 enable/select/disable 動作，不改使用者選用的輸入來源。
    public func ensure(snapshot: () -> [Source], register: () -> Bool) -> Outcome {
        if isComplete(snapshot()) { return .alreadyRegistered }
        guard register() else { return .registrationFailed }
        return isComplete(snapshot()) ? .repaired : .incompleteAfterRegistration
    }
}
