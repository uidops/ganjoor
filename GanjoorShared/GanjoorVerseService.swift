import Foundation

struct GanjoorVerse: Equatable, Sendable {
    let firstLine: String
    let secondLine: String
    let poet: String
    let sourceURL: URL?

    static let placeholder = GanjoorVerse(
        firstLine: "سیف فرغانی دگر با خویشتن نامد ز شوق",
        secondLine: "تا تو رفتی و ورا بی‌خویشتن بگذاشتی",
        poet: "سیف فرغانی",
        sourceURL: URL(string: "https://ganjoor.net/")
    )

    static let unavailable = GanjoorVerse(
        firstLine: "دریافت بیت تازه ممکن نشد.",
        secondLine: "لطفا کمی بعد دوباره نگاه کنید.",
        poet: "گنجور",
        sourceURL: URL(string: "https://ganjoor.net/")
    )
}

enum GanjoorVerseParser {
    static func parse(_ script: String) -> GanjoorVerse? {
        let html = concatenateGanjoorHTML(from: script)
        guard !html.isEmpty else { return nil }

        guard
            let firstLineHTML = firstCapture(
                #"<div\s+class\s*=\s*["']ganjoor-m1["'][^>]*>(.*?)</div>"#,
                in: html
            ),
            let secondLineHTML = firstCapture(
                #"<div\s+class\s*=\s*["']ganjoor-m2["'][^>]*>(.*?)</div>"#,
                in: html
            )
        else {
            return nil
        }

        let poetLinkHTML = firstCapture(
            #"<div\s+class\s*=\s*["']ganjoor-poet["'][^>]*>\s*(.*?)\s*</div>"#,
            in: html
        ) ?? ""
        let poetHref = firstCapture(#"<a\s+[^>]*href\s*=\s*["']([^"']+)["']"#, in: poetLinkHTML)
        let poetName = cleanedText(fromHTMLFragment: poetLinkHTML)

        let firstLine = cleanedText(fromHTMLFragment: firstLineHTML)
        let secondLine = cleanedText(fromHTMLFragment: secondLineHTML)

        guard !firstLine.isEmpty, !secondLine.isEmpty else { return nil }

        return GanjoorVerse(
            firstLine: firstLine,
            secondLine: secondLine,
            poet: poetName.isEmpty ? "گنجور" : poetName,
            sourceURL: poetHref.flatMap(URL.init(string:))
        )
    }

    private static func concatenateGanjoorHTML(from script: String) -> String {
        let pattern = #"gabjoorblock\s*\+=\s*'((?:\\.|[^'])*)'\s*;"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return "" }

        let nsRange = NSRange(script.startIndex..<script.endIndex, in: script)
        return regex.matches(in: script, range: nsRange).compactMap { match in
            guard let range = Range(match.range(at: 1), in: script) else { return nil }
            return decodeJavaScriptSingleQuotedString(String(script[range]))
        }.joined()
    }

    private static func decodeJavaScriptSingleQuotedString(_ value: String) -> String {
        var result = ""
        var iterator = value.makeIterator()

        while let character = iterator.next() {
            guard character == "\\" else {
                result.append(character)
                continue
            }

            guard let escaped = iterator.next() else {
                result.append("\\")
                break
            }

            switch escaped {
            case "'": result.append("'")
            case "\"": result.append("\"")
            case "\\": result.append("\\")
            case "n": result.append("\n")
            case "r": result.append("\r")
            case "t": result.append("\t")
            case "b": result.append("\u{08}")
            case "f": result.append("\u{0C}")
            default:
                result.append(escaped)
            }
        }

        return result
    }

    private static func cleanedText(fromHTMLFragment fragment: String) -> String {
        fragment
            .replacingOccurrences(of: #"<br\s*/?>"#, with: "\n", options: .regularExpression)
            .replacingOccurrences(of: #"<[^>]+>"#, with: "", options: .regularExpression)
            .htmlEntityDecoded()
            .replacingOccurrences(of: "\u{00A0}", with: " ")
            .replacingOccurrences(of: "\u{200C}", with: "\u{200C}")
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func firstCapture(_ pattern: String, in text: String) -> String? {
        guard let regex = try? NSRegularExpression(
            pattern: pattern,
            options: [.caseInsensitive, .dotMatchesLineSeparators]
        ) else {
            return nil
        }

        let nsRange = NSRange(text.startIndex..<text.endIndex, in: text)
        guard
            let match = regex.firstMatch(in: text, range: nsRange),
            let range = Range(match.range(at: 1), in: text)
        else {
            return nil
        }

        return String(text[range])
    }
}

private extension String {
    func htmlEntityDecoded() -> String {
        var output = ""
        var index = startIndex

        while index < endIndex {
            guard self[index] == "&",
                  let semicolon = self[index...].firstIndex(of: ";") else {
                output.append(self[index])
                index = self.index(after: index)
                continue
            }

            let entityStart = self.index(after: index)
            let entity = String(self[entityStart..<semicolon])
            if let decoded = Self.decodeHTMLEntity(entity) {
                output.append(decoded)
                index = self.index(after: semicolon)
            } else {
                output.append(self[index])
                index = self.index(after: index)
            }
        }

        return output
    }

    private static func decodeHTMLEntity(_ entity: String) -> String? {
        switch entity {
        case "amp": return "&"
        case "lt": return "<"
        case "gt": return ">"
        case "quot": return "\""
        case "apos": return "'"
        case "nbsp": return "\u{00A0}"
        case "zwnj": return "\u{200C}"
        default:
            return decodeNumericHTMLEntity(entity)
        }
    }

    private static func decodeNumericHTMLEntity(_ entity: String) -> String? {
        let scalarValue: UInt32?

        if entity.hasPrefix("#x") || entity.hasPrefix("#X") {
            scalarValue = UInt32(entity.dropFirst(2), radix: 16)
        } else if entity.hasPrefix("#") {
            scalarValue = UInt32(entity.dropFirst(), radix: 10)
        } else {
            scalarValue = nil
        }

        guard
            let scalarValue,
            let scalar = UnicodeScalar(scalarValue)
        else {
            return nil
        }

        return String(Character(scalar))
    }
}

actor GanjoorVerseService {
    static let shared = GanjoorVerseService()

    private let endpoint = URL(string: "https://c.ganjoor.net/beyt.php")!

    func fetchVerse() async -> GanjoorVerse {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "GET"
        request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        request.timeoutInterval = 15

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse,
                  (200..<300).contains(httpResponse.statusCode),
                  let body = String(data: data, encoding: .utf8),
                  let verse = GanjoorVerseParser.parse(body)
            else {
                return .unavailable
            }

            return verse
        } catch {
            return .unavailable
        }
    }
}
