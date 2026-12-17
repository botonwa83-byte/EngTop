import XCTest
@testable import EngTopApp

final class EliteTierTests: XCTestCase {

    func testEliteTierContainsExactlyOneHundredHardQuestions() {
        let added = QuestionBank.eliteTier + QuestionBank.paper6EliteSupplement
        XCTAssertEqual(added.count, 100, "本轮应在原有题库上新增 100 道难题")
        XCTAssertEqual(QuestionBank.all.count, 537, "题库总量应为原有 437 题 + 100 题")
        XCTAssertEqual(Set(added.map(\.id)).count, 100, "新增题 ID 必须唯一")
        XCTAssertTrue(added.allSatisfy { $0.difficulty >= 0.7 }, "新增题必须全部为拔高难度")
        XCTAssertTrue(added.allSatisfy { !$0.strategy.isEmpty && !$0.trap.isEmpty }, "新增题须带决策树与陷阱")
    }

    func testNewQuestionsAreCoveredByFixedPapers() {
        let papers = MockEngine.fixedPapers(from: QuestionBank.all)
        let covered = Set(papers.flatMap { $0.map(\.id) })
        let added = Set((QuestionBank.eliteTier + QuestionBank.paper6EliteSupplement).map(\.id))
        XCTAssertTrue(added.isSubset(of: covered), "新增题应全部进入六套模考")
    }
}
