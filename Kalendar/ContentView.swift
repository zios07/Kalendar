//
//  ContentView.swift
//  Kalendar
//
//  Created by Zakaria KAOUKAB on 04/10/2025.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            CalendarView()
                .navigationTitle("Kalendar by ZiOS")
        }
    }
}

#Preview {
    ContentView()
}

// MARK: - Calendar View

struct CalendarView: View {
    @State private var displayedMonth: Date = Date().startOfMonth(using: .current)
    @State private var selectedDate: Date? = Date()
    private let calendar = Calendar.current
    
    var body: some View {
        VStack(spacing: 12) {
            header
            weekdayHeader
            monthGrid
        }
        .padding()
    }
    
    private var header: some View {
        HStack {
            Button {
                displayedMonth = calendar.date(byAdding: .month, value: -1, to: displayedMonth)!
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title3)
                    .padding(8)
            }
            Spacer()
            Text(displayedMonth.formatted(.dateTime.year().month(.wide)))
                .font(.title2).bold()
            Spacer()
            Button {
                displayedMonth = calendar.date(byAdding: .month, value: 1, to: displayedMonth)!
            } label: {
                Image(systemName: "chevron.right")
                    .font(.title3)
                    .padding(8)
            }
        }
    }
    
    private var weekdayHeader: some View {
        let symbols = calendar.shortStandaloneWeekdaySymbolsAdjusted
        return HStack {
            ForEach(symbols, id: \.self) { s in
                Text(s.uppercased())
                    .font(.caption).fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var monthGrid: some View {
        let days = calendar.daysForMonthGrid(containing: displayedMonth)
        let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)
        
        return LazyVGrid(columns: columns, spacing: 6) {
            ForEach(days) { day in
                DayCell(day: day,
                        isSelected: selectedDate.map { calendar.isDate($0, inSameDayAs: day.date) } ?? false,
                        isToday: calendar.isDateInToday(day.date))
                .onTapGesture { selectedDate = day.date }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: displayedMonth)
    }
}

// MARK: - Day Cell

struct DayCell: View {
    let day: Day
    let isSelected: Bool
    let isToday: Bool
    
    var body: some View {
        VStack(spacing: 4) {
            Text("\(Calendar.current.component(.day, from: day.date))")
                .font(.body.weight(.medium))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(
                    ZStack {
                        if isSelected {
                            Circle()
                                .fill(Color.accentColor.opacity(0.18))
                                .frame(width: 34, height: 34)
                        }
                        if isToday {
                            Circle()
                                .stroke(Color.accentColor, lineWidth: 2)
                                .frame(width: 34, height: 34)
                        }
                    }
                )
                .foregroundColor(day.isInDisplayedMonth ? .primary : .secondary.opacity(0.4))
            
            // Placeholder event dot (e.g., weekends)
            if Calendar.current.isDateInWeekend(day.date) {
                Circle().frame(width: 5, height: 5).opacity(day.isInDisplayedMonth ? 0.8 : 0.2)
            } else {
                Color.clear.frame(height: 5)
            }
        }
        .frame(height: 48)
        .contentShape(Rectangle())
        .opacity(day.isInDisplayedMonth ? 1 : 0.5)
    }
}

// MARK: - Model

struct Day: Identifiable, Hashable {
    let id = UUID()
    let date: Date
    let isInDisplayedMonth: Bool
}

// MARK: - Calendar Helpers

extension Calendar {
    func daysForMonthGrid(containing month: Date) -> [Day] {
        let startOfMonth = month.startOfMonth(using: self)
        let range = self.range(of: .day, in: .month, for: startOfMonth)!
        let firstWeekdayOfMonth = self.component(.weekday, from: startOfMonth)
        
        // Leading days to align with the calendar's firstWeekday
        let leading = ((firstWeekdayOfMonth - self.firstWeekday) + 7) % 7
        
        var days: [Day] = []
        
        // Previous month tail
        if let prevMonth = self.date(byAdding: .month, value: -1, to: startOfMonth),
           let prevRange = self.range(of: .day, in: .month, for: prevMonth) {
            let prevCount = prevRange.count
            for i in 0..<leading {
                let day = prevCount - leading + 1 + i
                if let d = self.date(bySetting: .day, value: day, of: prevMonth) {
                    days.append(Day(date: d, isInDisplayedMonth: false))
                }
            }
        }
        
        // Current month
        for day in range {
            if let d = self.date(bySetting: .day, value: day, of: startOfMonth) {
                days.append(Day(date: d, isInDisplayedMonth: true))
            }
        }
        
        // Fill to complete rows (42 cells = 6 weeks)
        while days.count % 7 != 0 {
            if let next = self.date(byAdding: .day, value: 1, to: days.last!.date) {
                days.append(Day(date: next, isInDisplayedMonth: false))
            }
        }
        while days.count < 42 {
            if let next = self.date(byAdding: .day, value: 1, to: days.last!.date) {
                days.append(Day(date: next, isInDisplayedMonth: false))
            }
        }
        return days
    }
    
    var shortStandaloneWeekdaySymbolsAdjusted: [String] {
        let symbols = shortStandaloneWeekdaySymbols
        let idx = (firstWeekday - 1 + 7) % 7
        return Array(symbols[idx...] + symbols[..<idx])
    }
}

extension Date {
    func startOfMonth(using calendar: Calendar = .current) -> Date {
        let comps = calendar.dateComponents([.year, .month], from: self)
        return calendar.date(from: comps)!
    }
}
