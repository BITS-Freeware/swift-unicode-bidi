// The expected-failures list — `Tests/Conformance/expected-failures.txt`.
//
// The list names the data lines of the conformance files that currently fail
// and why, one entry per line:
//
//   BidiTest.txt <line number> <reason>
//   BidiCharacterTest.txt <line number> <reason>
//
// The conformance tests fail on any failing line the list does not name, and
// on any listed line that passes, so the list only ever shrinks. Line numbers
// are 1-based over the file including comment and blank lines, which is what
// the harnesses report in their failure messages.

import Foundation

/// One entry of expected-failures.txt: the file it names, the 1-based data
/// line number in that file, and the reason.
struct ExpectedFailureEntry: Hashable {
    var file: String
    var lineNumber: Int
    var reason: String
}

/// Parse expected-failures.txt into entries. Comment lines (`#`) and blank
/// lines are skipped; every other line must start with a known file name
/// followed by a line number.
func parseExpectedFailures(_ text: String) -> [ExpectedFailureEntry] {
    var entries: [ExpectedFailureEntry] = []
    for raw in text.split(separator: "\n", omittingEmptySubsequences: false) {
        let line = raw.trimmingCharacters(in: .whitespaces)
        if line.isEmpty || line.hasPrefix("#") { continue }
        var parts = line.split(separator: " ", maxSplits: 1).map(String.init)
        guard parts.count == 2 else { continue }
        let file = parts[0]
        guard file == "BidiTest.txt" || file == "BidiCharacterTest.txt" else { continue }
        // The rest is "<number> <reason>" or just "<number>".
        let remainder = parts[1]
        let restParts = remainder.split(separator: " ", maxSplits: 1).map(String.init)
        guard let numberText = restParts.first, let number = Int(numberText) else { continue }
        let reason = restParts.count > 1 ? restParts[1] : ""
        entries.append(ExpectedFailureEntry(file: file, lineNumber: number, reason: reason))
    }
    return entries
}

/// The data line numbers of a conformance file: every non-comment, non-blank
/// line that the harnesses treat as a test case. For BidiTest.txt these are
/// the `<classes>; <bitset>` lines; for BidiCharacterTest.txt the five-field
/// `...;...;...;...;...` lines. The numbers are 1-based over the whole file.
func dataLineNumbers(of file: String) -> Set<Int> {
    var numbers = Set<Int>()
    var lineNumber = 0
    for raw in file.split(separator: "\n", omittingEmptySubsequences: false) {
        lineNumber += 1
        let line = raw.trimmingCharacters(in: .whitespaces)
        if line.isEmpty || line.hasPrefix("#") { continue }
        if file == "BidiTest.txt" {
            // A data line is "<classes>; <bitset>"; @ lines are block headers.
            if line.hasPrefix("@") { continue }
            guard line.contains(";") else { continue }
        } else {
            // BidiCharacterTest.txt: a data line has five semicolon-separated
            // fields.
            guard line.split(separator: ";", omittingEmptySubsequences: false).count == 5 else { continue }
        }
        numbers.insert(lineNumber)
    }
    return numbers
}