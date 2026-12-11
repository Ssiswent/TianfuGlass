import Foundation

enum CookieHeaderFormatter {
    static let names = ["TGT", "CNZZDATA1280142547", "BA31C2997F81913F", "UM_distinctid"]

    static func format(_ input: String) -> (header: String?, missing: [String]) {
        var values: [String: String] = [:]
        for line in input.split(whereSeparator: \.isNewline) {
            let header = line.split(separator: ":", maxSplits: 1)
            guard header.count == 2,
                  header[0].trimmingCharacters(in: .whitespaces).lowercased() == "cookie" else { continue }

            for entry in header[1].split(separator: ";") {
                let pair = entry.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
                let name = pair[0].trimmingCharacters(in: .whitespaces)
                guard names.contains(name) else { continue }
                let value = pair.count == 2 ? pair[1].trimmingCharacters(in: .whitespaces) : ""
                let content = value.count >= 2 && value.hasPrefix("\"") && value.hasSuffix("\"")
                    ? value.dropFirst().dropLast() : value[...]
                let valid = !content.isEmpty && content.utf8.allSatisfy {
                    switch $0 {
                    case 0x21, 0x23...0x2B, 0x2D...0x3A, 0x3C...0x5B, 0x5D...0x7E: true
                    default: false
                    }
                }
                values[name] = valid ? value : nil
            }
        }

        let missing = names.filter { values[$0] == nil }
        guard missing.isEmpty else { return (nil, missing) }
        let pairs = names.compactMap { name in values[name].map { "\(name)=\($0)" } }
        return (pairs.joined(separator: "; ") + ";", [])
    }
}
