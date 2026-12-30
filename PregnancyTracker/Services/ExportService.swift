// ExportService.swift — user-initiated export of their own data.
//
// The app stores everything on-device; export exists so the user can
// take a copy out (ShareLink / Files) whenever they choose. Nothing is
// sent anywhere by this code — it only produces Data / files locally.

import Foundation

enum ExportService {

    /// Pretty-printed, key-sorted JSON with ISO-8601 dates — the same
    /// encoding the store uses on disk, so an export can be re-imported
    /// or inspected by hand.
    static func jsonData(from data: AppData) -> Data? {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try? encoder.encode(data)
    }

    /// Daily logs as CSV (oldest first), one row per day. Fields are
    /// quoted/escaped per RFC 4180 so journal text with commas, quotes
    /// or line breaks survives a round trip through a spreadsheet.
    static func csvString(from data: AppData) -> String {
        let header = [
            "date", "symptoms", "mood", "energy", "sleep_hours",
            "water_glasses", "weight_kg", "systolic", "diastolic",
            "took_vitamins", "journal",
        ]
        let dayFormatter = DateFormatter()
        dayFormatter.calendar = Calendar(identifier: .gregorian)
        dayFormatter.locale = Locale(identifier: "en_US_POSIX")
        dayFormatter.timeZone = TimeZone.current
        dayFormatter.dateFormat = "yyyy-MM-dd"

        var lines = [header.joined(separator: ",")]
        for log in data.logs.sorted(by: { $0.date < $1.date }) {
            let fields: [String] = [
                dayFormatter.string(from: log.date),
                log.symptoms.map(\.label).joined(separator: "; "),
                log.mood?.label ?? "",
                log.energy.map(String.init) ?? "",
                log.sleepHours.map { String(format: "%.2f", $0) } ?? "",
                String(log.waterGlasses),
                log.weightKg.map { String(format: "%.2f", $0) } ?? "",
                log.systolic.map(String.init) ?? "",
                log.diastolic.map(String.init) ?? "",
                log.tookVitamins ? "yes" : "no",
                log.journal,
            ]
            lines.append(fields.map(escapeCSVField).joined(separator: ","))
        }
        return lines.joined(separator: "\n") + "\n"
    }

    private static func escapeCSVField(_ field: String) -> String {
        guard field.contains(",") || field.contains("\"")
                || field.contains("\n") || field.contains("\r") else {
            return field
        }
        return "\"" + field.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    /// Writes `contents` to a temporary file for ShareLink. Only the
    /// last path component of `filename` is used, so a caller-supplied
    /// name can never escape the temporary directory.
    static func temporaryFileURL(filename: String, contents: Data) -> URL? {
        let safeName = (filename as NSString).lastPathComponent
        guard !safeName.isEmpty else { return nil }
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(safeName)
        do {
            try contents.write(to: url, options: [.atomic])
            return url
        } catch {
            return nil
        }
    }
}
