// Copyright (c) 2026 AI-Bopomofo contributors. MIT License.
import Testing
@testable import MixedInputCore

@Suite struct FHoldEventSequenceTests {
    @Test func missedShortReleaseRestoresFOnceAndLateUStaysOutsideLayer() {
        var gesture = FHoldGesture()
        var timeline = FHoldEventTimeline()
        timeline.begin(at: 10)
        _ = gesture.handle(.press(eligible: true, repeating: false))
        // 短按已在監聽就緒前放開，尚未收到任何 key-up。
        var effects = gesture.handle(.reconcilePhysicalKey(isDown: false))
        #expect(effects == [.invalidate, .replayTap, .consume])
        timeline.finish()
        // U 實際在 F 起點後 200 ms 抵達，不能因超過門檻變成 8。
        #expect(timeline.elapsed(at: 10.2) == nil)
        effects += gesture.handle(.elapsed(0.2))
        effects += gesture.handle(.otherKeyAtElapsed(0.2))
        #expect(gesture.phase == .idle)
        effects += gesture.handle(.reconcilePhysicalKey(isDown: false))
        effects += gesture.handle(.observedRelease)
        effects += gesture.handle(.release)
        #expect(effects.filter { $0 == .replayTap }.count == 1)
        #expect(!effects.contains(.beginLayer))
    }

    @Test func physicalReleaseAfterUnusedTimerActivationRestoresOriginalOnce() {
        var gesture = FHoldGesture()
        _ = gesture.handle(.press(eligible: true, repeating: false))
        #expect(gesture.handle(.elapsed(0.152)) == [.beginLayer])
        var effects = gesture.handle(.reconcilePhysicalKey(isDown: false))
        #expect(effects == [.invalidate, .endLayer, .replayTap, .consume])
        effects += gesture.handle(.observedRelease)
        effects += gesture.handle(.release)
        #expect(effects.filter { $0 == .replayTap }.count == 1)
        #expect(gesture.phase == .idle)
    }

    @Test func physicalReleaseAfterSymbolInsertionDoesNotRestoreF() {
        var gesture = FHoldGesture()
        _ = gesture.handle(.press(eligible: true, repeating: false))
        _ = gesture.handle(.elapsed(0.152))
        guard case .updated(let composition) = QuickSymbolLayer.edit(keyCode: 32, composition: ASCIIComposition()) else {
            Issue.record("長按後的 U 應輸入映射符號"); return
        }
        #expect(composition.raw == "8")
        _ = gesture.handle(.layerCommand)
        let effects = gesture.handle(.reconcilePhysicalKey(isDown: false))
        #expect(effects == [.invalidate, .endLayer, .consume])
        #expect(!gesture.handle(.release).contains(.replayTap))
        #expect(gesture.phase == .idle)
    }

    @Test func heldPhysicalKeyKeepsNormalLongHoldAndUEightMapping() {
        var gesture = FHoldGesture()
        _ = gesture.handle(.press(eligible: true, repeating: false))
        #expect(gesture.handle(.reconcilePhysicalKey(isDown: true)).isEmpty)
        #expect(gesture.phase == .pending)
        #expect(gesture.handle(.elapsed(0.2)) == [.beginLayer])
        #expect(gesture.handle(.reconcilePhysicalKey(isDown: true)).isEmpty)
        #expect(gesture.handle(.otherKeyAtElapsed(0.2)).isEmpty)
        #expect(gesture.phase == .held)
        guard case .updated(let composition) = QuickSymbolLayer.edit(keyCode: 32, composition: ASCIIComposition()) else {
            Issue.record("實際持續按住 F 時，U 映射應保留"); return
        }
        #expect(composition.raw == "8")
    }

    @Test func staleReleaseRejectedByTimelineDoesNotEndFreshGesture() throws {
        var gesture = FHoldGesture()
        var timeline = FHoldEventTimeline()
        timeline.begin(at: 10)
        _ = gesture.handle(.press(eligible: true, repeating: false))
        _ = gesture.handle(.observedRelease)
        timeline.finish()
        timeline.begin(at: 10.1)
        _ = gesture.handle(.press(eligible: true, repeating: false))
        // 舊手勢的 IMK 放開事件晚於新 F 抵達，必須在送入 gesture 前排除。
        let oldReleaseAt = 10.05
        #expect(!timeline.acceptsRelease(at: oldReleaseAt))
        if timeline.acceptsRelease(at: oldReleaseAt) {
            _ = gesture.handle(.release)
        }
        #expect(gesture.phase == .pending)
        let elapsed = try #require(timeline.elapsed(at: 10.3))
        #expect(gesture.handle(.elapsed(elapsed)) == [.beginLayer])
        #expect(gesture.phase == .held)
    }

    @Test func connectionCancellationInvalidatesOldTimerContextWithoutReplaying() {
        for used in [false, true] {
            var gesture = FHoldGesture()
            var timeline = FHoldEventTimeline()
            var context = InitialLetterHoldContext<String>()
            let oldToken = context.begin(receiver: "old field")
            timeline.begin(at: 10)
            _ = gesture.handle(.press(eligible: true, repeating: false))
            if used {
                _ = gesture.handle(.elapsed(0.2))
                _ = gesture.handle(.layerCommand)
            }
            let cancelled = gesture.handle(.cancel)
            #expect(cancelled.contains(.invalidate))
            #expect(!cancelled.contains(.replayTap))
            context.cancel()
            timeline.cancel()
            #expect(context.resolve(oldToken) == nil)
            #expect(!timeline.acceptsRelease(at: 10.3))
            #expect(gesture.handle(.elapsed(0.3)).isEmpty)
            #expect(!gesture.handle(.reconcilePhysicalKey(isDown: false)).contains(.replayTap))

            let newToken = context.begin(receiver: "new field")
            timeline.begin(at: 11)
            _ = gesture.handle(.press(eligible: true, repeating: false))
            // 模擬原截止回呼晚到；新連線存在也不能讓原 token 再生效。
            if context.resolve(oldToken) != nil {
                _ = gesture.handle(.elapsed(1.3))
            }
            #expect(context.resolve(newToken) == "new field")
            #expect(gesture.phase == .pending)
        }
    }
}
