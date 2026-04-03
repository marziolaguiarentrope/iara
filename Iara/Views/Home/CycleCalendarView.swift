import SwiftUI

struct CycleCalendarView: View {

    @ObservedObject var cycleViewModel: CycleViewModel
    let logs: [DailyLog]
    let prediction: CyclePrediction?
    let onDaySelected: (CycleViewModel.CalendarDay) -> Void

    var body: some View {
        VStack(spacing: IaraSpacing.md) {

            // Month navigation
            HStack {
                Button {
                    IaraHaptic.light()
                    cycleViewModel.previousMonth()
                    cycleViewModel.generateCalendar(logs: logs, prediction: prediction)
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                        .frame(width: 36, height: 36)
                        .background(Color(red: 0.97, green: 0.77, blue: 0.83).opacity(0.3))
                        .clipShape(Circle())
                }

                Spacer()

                Text(cycleViewModel.displayedMonthLabel)
                    .font(IaraFont.headline())
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                Spacer()

                Button {
                    IaraHaptic.light()
                    cycleViewModel.nextMonth()
                    cycleViewModel.generateCalendar(logs: logs, prediction: prediction)
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                        .frame(width: 36, height: 36)
                        .background(Color(red: 0.97, green: 0.77, blue: 0.83).opacity(0.3))
                        .clipShape(Circle())
                }
            }

            // Weekday headers
            HStack(spacing: 0) {
                ForEach(cycleViewModel.weekdayHeaders, id: \.self) { header in
                    Text(header)
                        .font(IaraFont.caption(11))
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }

            // Calendar grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 7), spacing: 4) {
                ForEach(cycleViewModel.calendarDays) { day in
                    if case .empty = day.status {
                        Color.clear.frame(height: 40)
                    } else {
                        CalendarDayCell(
                            day: day,
                            color: cycleViewModel.color(for: day.status)
                        )
                        .onTapGesture {
                            guard day.date <= Date() || prediction != nil else { return }
                            IaraHaptic.light()
                            onDaySelected(day)
                        }
                    }
                }
            }

            // Legend
            CalendarLegend()
        }
        .padding(IaraSpacing.md)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: IaraRadius.lg))
        .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 4)
        .onAppear {
            cycleViewModel.generateCalendar(logs: logs, prediction: prediction)
        }
    }
}

// MARK: - Calendar Day Cell

struct CalendarDayCell: View {
    let day: CycleViewModel.CalendarDay
    let color: Color

    private var isPredicted: Bool {
        if case .predicted = day.status { return true }
        return false
    }

    var body: some View {
        ZStack {
            // Background
            if color != .clear {
                if isPredicted {
                    Circle()
                        .strokeBorder(color, lineWidth: 2)
                        .background(Circle().fill(color.opacity(0.1)))
                } else {
                    Circle()
                        .fill(color)
                }
            }

            // Today ring
            if day.isToday {
                Circle()
                    .strokeBorder(Color(red: 0.91, green: 0.33, blue: 0.48), lineWidth: 2.5)
            }

            VStack(spacing: 1) {
                Text("\(day.date.dayOfMonth)")
                    .font(.system(size: 14, weight: day.isToday ? .bold : .medium, design: .rounded))
                    .foregroundColor(textColor)

                // Dot indicator for logs
                if day.hasLog && color == .clear {
                    Circle()
                        .fill(Color(red: 0.91, green: 0.33, blue: 0.48))
                        .frame(width: 4, height: 4)
                }
            }
        }
        .frame(height: 40)
    }

    private var textColor: Color {
        if color == .clear {
            return day.isToday ? Color(red: 0.91, green: 0.33, blue: 0.48) : Color(red: 0.10, green: 0.10, blue: 0.18)
        }
        if isPredicted {
            return Color(red: 0.10, green: 0.10, blue: 0.18)
        }
        return .white
    }
}

// MARK: - Calendar Legend

struct CalendarLegend: View {
    var body: some View {
        HStack(spacing: IaraSpacing.md) {
            LegendItem(color: Color(red: 0.88, green: 0.36, blue: 0.48), label: "Menstruação")
            LegendItem(color: Color(red: 0.32, green: 0.79, blue: 0.55), label: "Fértil")
            LegendItem(color: Color(red: 0.20, green: 0.70, blue: 0.40), label: "Ovulação")
            LegendItem(color: Color(red: 0.88, green: 0.36, blue: 0.48).opacity(0.35), label: "Previsto", isDashed: true)
        }
        .padding(.top, IaraSpacing.xs)
    }
}

struct LegendItem: View {
    let color: Color
    let label: String
    var isDashed: Bool = false

    var body: some View {
        HStack(spacing: 4) {
            if isDashed {
                Circle()
                    .strokeBorder(color.opacity(0.8), lineWidth: 2)
                    .frame(width: 10, height: 10)
            } else {
                Circle()
                    .fill(color)
                    .frame(width: 10, height: 10)
            }

            Text(label)
                .font(IaraFont.caption(10))
                .foregroundColor(.secondary)
        }
    }
}
