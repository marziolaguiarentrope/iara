import Foundation
import SwiftUI
import SwiftData

@MainActor
final class CycleViewModel: ObservableObject {

    @Published var selectedDate: Date = Date()
    @Published var displayedMonth: Date = Date()
    @Published var calendarDays: [CalendarDay] = []

    private let predictionService = CyclePredictionService()

    // MARK: - Calendar Day Model

    struct CalendarDay: Identifiable {
        let id: UUID = UUID()
        let date: Date
        let status: DayStatus
        let isToday: Bool
        let isSelected: Bool
        let hasLog: Bool
        let cycleDay: Int?

        enum DayStatus {
            case menstruation
            case fertile
            case ovulation
            case luteal
            case follicular
            case predicted(type: PredictedType)
            case future
            case empty

            enum PredictedType {
                case menstruation
                case fertile
                case ovulation
            }
        }
    }

    // MARK: - Calendar Generation

    func generateCalendar(logs: [DailyLog], prediction: CyclePrediction?) {
        let calendar = Calendar.current
        guard let monthStart = calendar.date(
            from: calendar.dateComponents([.year, .month], from: displayedMonth)
        ) else { return }

        let daysInMonth = calendar.range(of: .day, in: .month, for: displayedMonth)?.count ?? 30
        let firstWeekday = calendar.component(.weekday, from: monthStart) - 1

        var days: [CalendarDay] = []

        // Empty days before month start (align to Sunday start)
        for _ in 0..<firstWeekday {
            days.append(CalendarDay(
                date: Date(),
                status: .empty,
                isToday: false,
                isSelected: false,
                hasLog: false,
                cycleDay: nil
            ))
        }

        // Actual days
        for day in 1...daysInMonth {
            guard let date = calendar.date(byAdding: .day, value: day - 1, to: monthStart) else { continue }
            let startOfDay = date.startOfDay
            let log = logs.first { calendar.isDate($0.date, inSameDayAs: startOfDay) }
            let status = determineStatus(for: startOfDay, log: log, prediction: prediction)

            days.append(CalendarDay(
                date: startOfDay,
                status: status,
                isToday: startOfDay.isToday,
                isSelected: calendar.isDate(startOfDay, inSameDayAs: selectedDate),
                hasLog: log != nil,
                cycleDay: nil
            ))
        }

        calendarDays = days
    }

    private func determineStatus(for date: Date, log: DailyLog?, prediction: CyclePrediction?) -> CalendarDay.DayStatus {
        let today = Date().startOfDay

        // Past or today with actual log
        if date <= today {
            if log?.hasMenstruation == true {
                return .menstruation
            }
        }

        // Future predictions
        if date > today, let prediction {
            let dateRange = date...date.adding(days: 1)

            if prediction.fertileWindowStart <= date && date <= prediction.fertileWindowEnd {
                if Calendar.current.isDate(date, inSameDayAs: prediction.estimatedOvulationDate) {
                    return .predicted(type: .ovulation)
                }
                return .predicted(type: .fertile)
            }

            let periodEnd = prediction.nextPeriodDate.adding(days: 5)
            if date >= prediction.nextPeriodDate && date <= periodEnd {
                return .predicted(type: .menstruation)
            }

            return .future
        }

        // Past without log — determine phase from prediction
        if let prediction {
            if date >= prediction.fertileWindowStart && date <= prediction.fertileWindowEnd {
                return .fertile
            }
        }

        return .future
    }

    // MARK: - Month Navigation

    func previousMonth() {
        displayedMonth = Calendar.current.date(byAdding: .month, value: -1, to: displayedMonth) ?? displayedMonth
    }

    func nextMonth() {
        displayedMonth = Calendar.current.date(byAdding: .month, value: 1, to: displayedMonth) ?? displayedMonth
    }

    var displayedMonthLabel: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: displayedMonth).capitalized
    }

    // MARK: - Legend

    var weekdayHeaders: [String] {
        ["Dom", "Seg", "Ter", "Qua", "Qui", "Sex", "Sáb"]
    }

    // MARK: - Day Status Colors

    func color(for status: CalendarDay.DayStatus) -> Color {
        switch status {
        case .menstruation: return Color(red: 0.88, green: 0.36, blue: 0.48)
        case .fertile: return Color(red: 0.32, green: 0.79, blue: 0.55)
        case .ovulation: return Color(red: 0.20, green: 0.70, blue: 0.40)
        case .luteal: return Color(red: 0.75, green: 0.56, blue: 0.96)
        case .follicular: return Color(red: 0.42, green: 0.72, blue: 0.96)
        case .predicted(let type):
            switch type {
            case .menstruation: return Color(red: 0.88, green: 0.36, blue: 0.48).opacity(0.35)
            case .fertile: return Color(red: 0.32, green: 0.79, blue: 0.55).opacity(0.35)
            case .ovulation: return Color(red: 0.20, green: 0.70, blue: 0.40).opacity(0.35)
            }
        case .future: return .clear
        case .empty: return .clear
        }
    }
}
