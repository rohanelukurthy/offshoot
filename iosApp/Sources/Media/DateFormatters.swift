import Foundation

enum GardenDateFormatter {
    static func shortDate(epochMillis: Int64) -> String {
        let date = Date(timeIntervalSince1970: Double(epochMillis) / 1000.0)
        return date.formatted(.dateTime.month(.abbreviated).day())
    }

    static func fullDate(epochMillis: Int64) -> String {
        let date = Date(timeIntervalSince1970: Double(epochMillis) / 1000.0)
        return date.formatted(.dateTime.month(.abbreviated).day().year())
    }

    static func relativeDayNumber(from baselineEpochMillis: Int64?, to targetEpochMillis: Int64) -> Int? {
        guard let baselineEpochMillis else { return nil }
        let start = Date(timeIntervalSince1970: Double(baselineEpochMillis) / 1000.0)
        let end = Date(timeIntervalSince1970: Double(targetEpochMillis) / 1000.0)
        let calendar = Calendar.current
        let startDay = calendar.startOfDay(for: start)
        let endDay = calendar.startOfDay(for: end)
        let days = calendar.dateComponents([.day], from: startDay, to: endDay).day ?? 0
        return max(1, days + 1)
    }
}
