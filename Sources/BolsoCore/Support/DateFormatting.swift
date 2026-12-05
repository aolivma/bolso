import Foundation

public enum DateFormatting {
    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.dateFormat = CoreStrings.Dates.timeFormat
        return formatter
    }()

    private static let dayMonthFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.dateFormat = CoreStrings.Dates.dayMonthFormat
        return formatter
    }()

    private static let fullDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.dateFormat = CoreStrings.Dates.fullDateFormat
        return formatter
    }()

    private static let tooltipFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.dateFormat = CoreStrings.Dates.tooltipDateFormat
        return formatter
    }()

    /// Exibe sempre data e hora, de forma compacta.
    public static func display(_ date: Date, now: Date = Date()) -> String {
        let calendar = Calendar.current
        let time = timeFormatter.string(from: date)

        if calendar.isDateInToday(date) {
            return "\(CoreStrings.Dates.todayPrefix) \(time)"
        }
        if calendar.isDateInYesterday(date) {
            return "\(CoreStrings.Dates.yesterdayPrefix) \(time)"
        }
        if calendar.isDate(date, equalTo: now, toGranularity: .year) {
            return "\(dayMonthFormatter.string(from: date)) \(time)"
        }
        return "\(fullDateFormatter.string(from: date)) \(time)"
    }

    public static func tooltip(_ date: Date) -> String {
        tooltipFormatter.string(from: date)
    }
}
