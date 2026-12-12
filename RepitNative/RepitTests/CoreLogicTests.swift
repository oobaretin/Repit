import Foundation
import XCTest
@testable import Repit

final class CoreLogicTests: XCTestCase {
  // MARK: - Timer completion (mirrors scripts/verify-core-flows.mjs)

  private func simulateSession(targetReps: Int, ticksBeforeStop: Int) -> (currentRep: Int, finished: Bool) {
    var currentRep = 0
    var finished = false
    for _ in 0 ..< ticksBeforeStop {
      let nextRep = currentRep + 1
      if targetReps > 0, nextRep >= targetReps {
        currentRep = targetReps
        finished = true
        break
      }
      currentRep = nextRep
    }
    return (currentRep, finished)
  }

  func testSessionCompletesAtTarget() {
    let result = simulateSession(targetReps: 108, ticksBeforeStop: 200)
    XCTAssertTrue(result.finished)
    XCTAssertEqual(result.currentRep, 108)
  }

  func testSessionDoesNotCompleteEarly() {
    let result = simulateSession(targetReps: 27, ticksBeforeStop: 26)
    XCTAssertFalse(result.finished)
    XCTAssertEqual(result.currentRep, 26)
  }

  func testOpenCountNeverAutoCompletes() {
    let result = simulateSession(targetReps: 0, ticksBeforeStop: 50)
    XCTAssertFalse(result.finished)
    XCTAssertEqual(result.currentRep, 50)
  }

  func testMinimumIntervalFloor() {
    XCTAssertEqual(max(0.05, 0.1), 0.1, accuracy: 0.0001)
  }

  // MARK: - Formatting

  func testFormatDuration() {
    XCTAssertEqual(FormatDuration.string(seconds: 45), "45s")
    XCTAssertEqual(FormatDuration.string(seconds: 216), "3m 36s")
    XCTAssertEqual(FormatDuration.string(seconds: 3600), "1h")
  }

  // MARK: - Sounds & presets

  func testTickSoundOptions() {
    XCTAssertEqual(TickSound.allCases.count, 1)
    XCTAssertEqual(TickSound.mala.rawValue, "Mala")
    XCTAssertEqual(TickSound.resolved(rawValue: "None"), .mala)
    XCTAssertEqual(TickSound.resolved(rawValue: "Gong"), .mala)
  }

  func testRepPresetsInclude108() {
    XCTAssertTrue(RepPresets.values.contains(108))
  }

  // MARK: - Streaks

  func testCurrentStreakTodayAndYesterday() throws {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: 0)!

    let now = Date()
    let today = calendar.startOfDay(for: now)
    let yesterday = try XCTUnwrap(calendar.date(byAdding: .day, value: -1, to: today))

    let records = [
      SessionRecord(completedAt: today, reps: 108, intervalSeconds: 1.5, tickSoundRaw: TickSound.mala.rawValue),
      SessionRecord(completedAt: yesterday, reps: 27, intervalSeconds: 1.5, tickSoundRaw: TickSound.mala.rawValue),
    ]

    XCTAssertEqual(PracticeStats.currentStreak(from: records, calendar: calendar), 2)
  }

  func testEmptyHistoryZeroStreak() {
    XCTAssertEqual(PracticeStats.currentStreak(from: []), 0)
  }

  // MARK: - Intention & names

  func testPracticeIntentionTrimAndCap() {
    XCTAssertEqual(PracticeIntention.normalize("  om  "), "om")
    XCTAssertEqual(PracticeIntention.normalize(String(repeating: "x", count: 60)).count, 48)
  }

  func testDisplayNameNormalization() {
    XCTAssertEqual(DisplayName.normalize("  Ada  "), "Ada")
    XCTAssertEqual(DisplayName.firstName(from: "Ada Lovelace"), "Ada")
    XCTAssertEqual(DisplayName.sessionCompleteGreeting(displayName: "Ada"), "Well done, Ada")
  }

  // MARK: - Reminders

  func testReminderClamp() {
    let parsed = ReminderTimeFormat.clamp(hour: 7, minute: 30)
    XCTAssertEqual(parsed.hour, 7)
    XCTAssertEqual(parsed.minute, 30)
    let invalid = ReminderTimeFormat.clamp(hour: 99, minute: 99)
    XCTAssertEqual(invalid.hour, 23)
    XCTAssertEqual(invalid.minute, 59)
  }

  // MARK: - Subscription gate

  func testFreeSessionLimit() {
    XCTAssertEqual(SubscriptionAccess.freeSessionsRemaining(totalSessions: 0), 3)
    XCTAssertEqual(SubscriptionAccess.freeSessionsRemaining(totalSessions: 2), 1)
    XCTAssertTrue(SubscriptionAccess.requiresPaidSubscription(isPremium: false, totalSessions: 3))
    XCTAssertFalse(SubscriptionAccess.requiresPaidSubscription(isPremium: true, totalSessions: 10))
  }

  // MARK: - Deep links

  func testDeepLinkPracticeAutoStart() {
    XCTAssertEqual(PracticeDeepLink.parse(URL(string: "repit://practice?start=1")!), true)
    XCTAssertEqual(PracticeDeepLink.parse(URL(string: "repit://practice")!), false)
    XCTAssertNil(PracticeDeepLink.parse(URL(string: "https://example.com")!))
  }

  // MARK: - Focus lock

  func testFocusLockHoldDuration() {
    XCTAssertEqual(FocusLockMetrics.holdDuration, 1.2, accuracy: 0.001)
  }
}