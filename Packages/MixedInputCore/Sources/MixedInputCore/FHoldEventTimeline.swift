// Copyright (c) 2026 AI-Bopomofo contributors. MIT License.
import Foundation

/// 只管理 F 事件的時間歸屬；實體按鍵狀態由接收事件的控制器判斷。
public struct FHoldEventTimeline: Sendable {
    public private(set) var startedAt: TimeInterval?
    private var latestStartedAt: TimeInterval?

    public init() {}

    public mutating func begin(at time: TimeInterval) {
        guard time.isFinite, time >= 0 else { return }
        startedAt = time
        latestStartedAt = time
    }

    /// 結束手勢仍保留最近起點，讓晚到的 IMK 放開事件能核對歸屬。
    public mutating func finish() { startedAt = nil }

    /// 輸入連線取消時，連同前一手勢的時間一起清除。
    public mutating func cancel() {
        startedAt = nil
        latestStartedAt = nil
    }

    public func acceptsRelease(at time: TimeInterval) -> Bool {
        guard let latestStartedAt, time.isFinite else { return false }
        return time >= latestStartedAt
    }

    /// 不把早於目前 F 的舊事件轉成負經過時間，也不拿它判定本次手勢。
    public func elapsed(at time: TimeInterval) -> TimeInterval? {
        guard let startedAt, time.isFinite, time >= startedAt else { return nil }
        return time - startedAt
    }

    /// 依原始事件起點排程；事件延後送達時，只等待尚未經過的時間。
    public func remaining(now: TimeInterval, delay: TimeInterval) -> TimeInterval? {
        guard delay.isFinite, delay >= 0, let elapsed = elapsed(at: now) else { return nil }
        return max(0, delay - elapsed)
    }

    /// 與 FHoldGesture 相同：恰好門檻仍屬普通打字，必須超過才算長按。
    public func hasPassedDeadline(at time: TimeInterval, delay: TimeInterval) -> Bool {
        guard delay.isFinite, delay >= 0, let elapsed = elapsed(at: time) else { return false }
        return elapsed > delay
    }
}
