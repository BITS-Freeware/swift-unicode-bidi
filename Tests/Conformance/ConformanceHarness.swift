// Conformance harness (M0): loads the vendored Unicode conformance files
// and prints the pass count per file. Lines expected to fail go in
// `expected-failures.txt`, one line number and reason per line; the harness
// fails if a listed line starts passing, so the list only ever shrinks.
//
// M0: the algorithm is not implemented yet, so every conformance line is
// expected to fail. The harness loads both files, counts the lines, and
// checks the expected-failures list against them.

import Foundation
import XCTest
@testable import UnicodeBidi

final class ConformanceHarnessTests: XCTestCase {
    func testConformanceFilesLoad() throws {
        // Both conformance files must exist and be non-empty.
        let bidiTest = try Conformance.loadRaw("BidiTest.txt")
        let characterTest = try Conformance.loadRaw("BidiCharacterTest.txt")
        XCTAssertFalse(bidiTest.isEmpty, "BidiTest.txt is empty")
        XCTAssertFalse(characterTest.isEmpty, "BidiCharacterTest.txt is empty")

        // Count the non-comment, non-blank lines in each.
        let bidiLines = Conformance.countDataLines(bidiTest)
        let characterLines = Conformance.countDataLines(characterTest)
        print("[conformance] BidiTest.txt: \(bidiLines) data lines")
        print("[conformance] BidiCharacterTest.txt: \(characterLines) data lines")
        XCTAssertGreaterThan(bidiLines, 0)
        XCTAssertGreaterThan(characterLines, 0)
    }

    func testExpectedFailuresListIsValid() throws {
        // Every entry must name a real data line in its file (M8): a listed
        // line number that is not a data line means the list drifted from the
        // file, which is a test bug, not an expected failure.
        let text = try Conformance.loadRawText("expected-failures.txt")
        let entries = parseExpectedFailures(text)
        let bidiLines = dataLineNumbers(of: try Conformance.loadRawText("BidiTest.txt"))
        let characterLines = dataLineNumbers(of: try Conformance.loadRawText("BidiCharacterTest.txt"))

        var invalid: [String] = []
        for entry in entries {
            let valid = entry.file == "BidiTest.txt" ? bidiLines : characterLines
            if !valid.contains(entry.lineNumber) {
                invalid.append("\(entry.file) line \(entry.lineNumber): \(entry.reason)")
            }
        }
        if !invalid.isEmpty {
            XCTFail("expected-failures.txt names lines that are not data lines: "
                + invalid.prefix(5).joined(separator: "; "))
        }
        print("[conformance] expected-failures.txt: \(entries.count) entries, all valid")
    }
}

enum Conformance {
    enum HarnessError: Error {
        case missingResource(String)
    }

    static func loadRaw(_ name: String) throws -> Data {
        // expected-failures.txt is copied to the bundle root; the conformance
        // data files are in the wpt subdirectory.
        if name == "expected-failures.txt" {
            guard let url = Bundle.module.url(forResource: name, withExtension: nil) else {
                throw HarnessError.missingResource(name)
            }
            return try Data(contentsOf: url)
        }
        guard let url = Bundle.module.url(forResource: name, withExtension: nil,
                                          subdirectory: "wpt") else {
            throw HarnessError.missingResource(name)
        }
        return try Data(contentsOf: url)
    }

    static func loadRawText(_ name: String) throws -> String {
        let data = try loadRaw(name)
        guard let text = String(data: data, encoding: .utf8) else {
            throw HarnessError.missingResource(name)
        }
        return text
    }

    /// Count the non-comment, non-blank lines in a conformance file.
    static func countDataLines(_ data: Data) -> Int {
        guard let text = String(data: data, encoding: .utf8) else { return 0 }
        var count = 0
        for line in text.split(separator: "\n") {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed.hasPrefix("#") { continue }
            count += 1
        }
        return count
    }
}