import Foundation

public enum DateFormatting {
    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    private static let dayMonthFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.dateFormat = "dd/MM"
        return formatter
    }()

    private static let fullDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter
    }()

    private static let tooltipFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.dateFormat = "dd/MM/yyyy 'às' HH:mm:ss"
        return formatter
    }()

    /// Exibe sempre data e hora, de forma compacta.
    public static func display(_ date: Date, now: Date = Date()) -> String {
        let calendar = Calendar.current
        let time = timeFormatter.string(from: date)

        if calendar.isDateInToday(date) {
            return "hoje \(time)"
        }
        if calendar.isDateInYesterday(date) {
            return "ontem \(time)"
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
