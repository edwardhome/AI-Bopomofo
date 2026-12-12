// Copyright (c) 2026 AI-Bopomofo contributors. MIT License.
import Testing
@testable import MixedInputCore

@Suite struct FHoldEventTimelineTests {
    @Test func inactiveTimelineCannotResolveEventsOrScheduleDeadline() {
        let timeline = FHoldEventTimeline()
        #expect(timeline.startedAt == nil)
        #expect(!timeline.acceptsRelease(at: 1))
        #expect(timeline.elapsed(at: 1) == nil)
        #expect(timeline.remaining(now: 1, delay: 0.15) == nil)
        #expect(!timeline.hasPassedDeadline(at: 1, delay: 0.15))
    }

    @Test func staleReleaseCannotFinishFreshF() {
        var timeline = FHoldEventTimeline()
        timeline.begin(at: 10)
        #expect(timeline.acceptsRelease(at: 10.05))
        timeline.finish()
        timeline.begin(at: 10.1)
        // 前一次 F 的 IMK key-up 晚於新 F 送達，也不能結束新手勢。
        #expect(!timeline.acceptsRelease(at: 10.05))
        #expect(timeline.startedAt == 10.1)
        #expect(timeline.acceptsRelease(at: 10.1))
        #expect(timeline.acceptsRelease(at: 10.2))
    }

    @Test func finishRetainsLatestBoundaryWithoutKeepingDeadlineActive() {
        var timeline = FHoldEventTimeline()
        timeline.begin(at: 10)
        timeline.finish()
        #expect(timeline.startedAt == nil)
        #expect(!timeline.acceptsRelease(at: 9.99))
        #expect(timeline.acceptsRelease(at: 10))
        #expect(timeline.acceptsRelease(at: 10.1))
        #expect(timeline.elapsed(at: 10.2) == nil)
        #expect(timeline.remaining(now: 10.2, delay: 0.15) == nil)
        #expect(!timeline.hasPassedDeadline(at: 10.2, delay: 0.15))
    }

    @Test func cancelClearsConnectionAndAllowsNewTimeline() {
        var timeline = FHoldEventTimeline()
        timeline.begin(at: 10)
        timeline.finish()
        timeline.cancel()
        #expect(!timeline.acceptsRelease(at: 10.2))
        #expect(timeline.elapsed(at: 10.2) == nil)
        timeline.begin(at: 1)
        #expect(timeline.startedAt == 1)
        #expect(timeline.acceptsRelease(at: 1))
    }

    @Test func delayedDeliveryWaitsOnlyRemainingInterval() throws {
        var timeline = FHoldEventTimeline()
        timeline.begin(at: 10)
        let remaining = try #require(timeline.remaining(now: 10.1, delay: 0.15))
        #expect(abs(remaining - 0.05) < 0.000_001)
        #expect(timeline.remaining(now: 10.2, delay: 0.15) == 0)
        #expect(timeline.remaining(now: 20, delay: 0.15) == 0)
    }

    @Test func deadlineKeepsStrictBoundaryAndFreshPressResetsIt() {
        var timeline = FHoldEventTimeline()
        timeline.begin(at: 0)
        #expect(timeline.remaining(now: 0.15, delay: 0.15) == 0)
        #expect(!timeline.hasPassedDeadline(at: 0.15, delay: 0.15))
        #expect(timeline.hasPassedDeadline(at: 0.151, delay: 0.15))
        timeline.finish()
        timeline.begin(at: 1)
        #expect(timeline.remaining(now: 1, delay: 0.15) == 0.15)
        #expect(!timeline.hasPassedDeadline(at: 1, delay: 0.15))
    }

    @Test func olderEventsNeverProduceNegativeElapsedTime() {
        var timeline = FHoldEventTimeline()
        timeline.begin(at: 10)
        for oldTime in [-1.0, 0, 9.99] {
            #expect(timeline.elapsed(at: oldTime) == nil)
            #expect(timeline.remaining(now: oldTime, delay: 0.15) == nil)
            #expect(!timeline.hasPassedDeadline(at: oldTime, delay: 0.15))
            #expect(!timeline.acceptsRelease(at: oldTime))
        }
        #expect(timeline.elapsed(at: 10) == 0)
    }

    @Test func invalidTimesAndDelaysCannotStartOrAdvanceGesture() {
        var timeline = FHoldEventTimeline()
        for invalidTime in [-1.0, .infinity, -.infinity, .nan] {
            timeline.begin(at: invalidTime)
            #expect(timeline.startedAt == nil)
        }
        timeline.begin(at: 10)
        for invalidTime in [Double.infinity, -.infinity, .nan] {
            #expect(!timeline.acceptsRelease(at: invalidTime))
            #expect(timeline.elapsed(at: invalidTime) == nil)
        }
        for invalidDelay in [-0.1, Double.infinity, -.infinity, .nan] {
            #expect(timeline.remaining(now: 10.2, delay: invalidDelay) == nil)
            #expect(!timeline.hasPassedDeadline(at: 10.2, delay: invalidDelay))
        }
    }
}
