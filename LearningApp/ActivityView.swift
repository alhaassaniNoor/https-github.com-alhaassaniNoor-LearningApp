//
//
import SwiftUI

// MARK: - Data Model
// This struct stores the user's learning activity progress
struct ActivityProgress: Codable {
    var learnedDays: Int
    var freezedDays: Int
    var streak: Int
    var lastLoggedDate: Date?
    var state: String
    var dayHistory: [String: String] // Stores what happened on each date (learned/freezed)

    // Default empty progress
    static var `default`: ActivityProgress {
        ActivityProgress(
            learnedDays: 0,
            freezedDays: 0,
            streak: 0,
            lastLoggedDate: nil,
            state: "normal",
            dayHistory: [:]
        )
    }
}

// MARK: - Main View
struct ActivityView: View {

    // Possible states for the current day
    enum ActivityState: String {
        case normal, learned, freezed
    }

    // MARK: - User Data (State variables)
    @State private var progress = ActivityProgress.default
    @State private var currentDate = Date()
    @State private var weekAnchor = Date()
    @State private var showMonthPicker = false

    // MARK: - UI Constants
    private let calendar = Calendar.current
    private let accent = Color.orange
    private let freezeTint = Color.cyan.opacity(0.9)
    private let todayTint = Color.cyan.opacity(0.95)
    private let chipSize: CGFloat = 40
    private let storageKey = "ActivityProgressData"

    // MARK: - Computed properties
    private var maxFreezes: Int { 2 }
    private var state: ActivityState { ActivityState(rawValue: progress.state) ?? .normal }

    // Generates the 7 days of the current week
    private var weekDates: [Date] {
        let start = calendar.dateInterval(of: .weekOfMonth, for: weekAnchor)?.start ?? weekAnchor
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    // MARK: - Body
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    headerSection
                    calendarCard
                    statsSection
                    buttonsSection
                }
                .padding()
            }
        }
        .onAppear {
            loadProgress()
            checkStreakReset()
            checkDailyReset()
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - UI Sections
extension ActivityView {

    // Top header section
    private var headerSection: some View {
        HStack {
            Text("Activity")
                .font(.system(size: 34, weight: .bold))
                .foregroundColor(.white)
            Spacer()
            HStack(spacing: 20) {
                Button(action: {}) {
                    Image(systemName: "calendar")
                        .foregroundColor(.white)
                        .font(.system(size: 22))
                }
                Button(action: {}) {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(.white)
                        .font(.system(size: 22))
                }
            }
        }
    }

    // Calendar week card
    private var calendarCard: some View {
        VStack(alignment: .leading, spacing: 14) {

            // Month Header
            HStack {
                Text(monthYearString)
                    .font(.title3.weight(.semibold))
                Spacer()
                HStack(spacing: 18) {
                    Button {
                        weekAnchor = calendar.date(byAdding: .weekOfYear, value: -1, to: weekAnchor) ?? weekAnchor
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                    Button {
                        weekAnchor = calendar.date(byAdding: .weekOfYear, value: 1, to: weekAnchor) ?? weekAnchor
                    } label: {
                        Image(systemName: "chevron.right")
                    }
                }
                .font(.headline)
                .foregroundStyle(accent)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)

            // Weekday names (S, M, T, ...)
            HStack {
                ForEach(calendar.shortWeekdaySymbols, id: \.self) { s in
                    Text(s.uppercased())
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 16)

            // Dates of the current week
            HStack(spacing: 8) {
                ForEach(weekDates, id: \.self) { date in
                    Button {
                        withAnimation {
                            currentDate = date
                        }
                    } label: {
                        Text(dayNumber(for: date))
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(textColor(for: date))
                            .frame(width: chipSize, height: chipSize)
                            .background(Circle().fill(dayColor(for: date)))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(.ultraThinMaterial)
                .shadow(color: Color.black.opacity(0.3), radius: 10, x: 0, y: 5)
        )
    }

    // Stats (learned days / freezed days)
    private var statsSection: some View {
        VStack(spacing: 10) {
            HStack {
                Text("Learning Swift")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
            }

            HStack(spacing: 12) {
                statCard(icon: "flame.fill", color: .orange, count: progress.learnedDays, title: "Days Learned")
                statCard(icon: "cube.fill", color: .cyan, count: progress.freezedDays, title: "Days Freezed")
            }
        }
    }

    // Small card for stats
    private func statCard(icon: String, color: Color, count: Int, title: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.system(size: 24))
            VStack(alignment: .leading, spacing: 2) {
                Text("\(count)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                Text(title)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.7))
            }
            Spacer()
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(color == .orange
                      ? Color(red: 0.35, green: 0.22, blue: 0.13)
                      : Color(red: 0.13, green: 0.28, blue: 0.32))
        )
    }

    // Buttons section
    private var buttonsSection: some View {
        VStack(spacing: 20) {

            // Center round button
            Button(action: logAsLearned) {
                ZStack {
                    Circle()
                        .fill(
                            (state == .learned
                             ? AnyShapeStyle(Color.orange.opacity(0.7))
                             : AnyShapeStyle(
                                LinearGradient(
                                    colors: [.orange, .orange.opacity(0.8)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                             ))
                        )
                        .frame(width: 220, height: 220)

                    Text(centerButtonTitle)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .disabled(state != .normal)

            // Freezed button
            Button(action: logAsFreezed) {
                Text("Log as Freezed")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(
                        RoundedRectangle(cornerRadius: 26).fill(freezeButtonColor)
                    )
            }
            .disabled(progress.freezedDays >= maxFreezes || state != .normal)

            Text("\(progress.freezedDays) out of \(maxFreezes) Freezes used")
                .font(.system(size: 13))
                .foregroundColor(.gray)
        }
        .padding(.horizontal, 30)
    }
}

// MARK: - Logic + Helpers
extension ActivityView {

    // Logs today as "learned"
    private func logAsLearned() {
        guard state == .normal else { return }
        let today = dateToString(Date())
        progress.state = "learned"
        progress.learnedDays += 1
        progress.streak += 1
        progress.lastLoggedDate = Date()
        progress.dayHistory[today] = "learned"
        saveProgress()
    }

    // Logs today as "freezed"
    private func logAsFreezed() {
        guard state == .normal, progress.freezedDays < maxFreezes else { return }
        let today = dateToString(Date())
        progress.state = "freezed"
        progress.freezedDays += 1
        progress.lastLoggedDate = Date()
        progress.dayHistory[today] = "freezed"
        saveProgress()
    }

    // Resets state each day
    private func checkDailyReset() {
        let today = dateToString(Date())
        let lastDay = progress.lastLoggedDate.map { dateToString($0) }
        if lastDay != today {
            progress.state = "normal"
            saveProgress()
        }
    }

    // Resets streak if too many hours passed
    private func checkStreakReset() {
        guard let last = progress.lastLoggedDate else { return }
        let hours = Date().timeIntervalSince(last) / 3600
        if hours > 32 {
            progress.streak = 0
            saveProgress()
        }
    }

    // Save to UserDefaults
    private func saveProgress() {
        if let encoded = try? JSONEncoder().encode(progress) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }

    // Load from UserDefaults
    private func loadProgress() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let saved = try? JSONDecoder().decode(ActivityProgress.self, from: data)
        else { return }
        progress = saved
    }

    // --- Date Helpers ---

    private func dayColor(for date: Date) -> Color {
        let key = dateToString(date)
        if let status = progress.dayHistory[key] {
            return status == "learned" ? accent : freezeTint
        }
        return isToday(date) ? todayTint : Color(white: 0.2)
    }

    private func textColor(for date: Date) -> Color {
        let key = dateToString(date)
        if progress.dayHistory[key] != nil { return .black }
        return isToday(date) ? .black : .white.opacity(0.5)
    }

    private func isToday(_ date: Date) -> Bool {
        Calendar.current.isDateInToday(date)
    }

    private func dateToString(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    private func dayNumber(for date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "d"
        return f.string(from: date)
    }

    private var monthYearString: String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f.string(from: weekAnchor)
    }

    private var centerButtonTitle: String {
        switch state {
        case .normal: return "Log as Learned"
        case .learned: return "Learned Today"
        case .freezed: return "Day Freezed"
        }
    }

    private var freezeButtonColor: Color {
        (progress.freezedDays >= maxFreezes || state != .normal)
        ? .gray.opacity(0.3)
        : .cyan
    }
}

// MARK: - Preview
#Preview {
    ActivityView()
}
