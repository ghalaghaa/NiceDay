import SwiftUI
import SwiftData

private struct RowBoundsKey: PreferenceKey {
    static var defaultValue: [UUID: Anchor<CGRect>] = [:]
    static func reduce(value: inout [UUID: Anchor<CGRect>], nextValue: () -> [UUID: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
    }
}

struct HomeView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \TaskItem.createdAt) private var allTasks: [TaskItem]

    @State private var selectedDate = Calendar.app.startOfDay(for: .now)
    @State private var editor: EditorMode?
    @State private var showCalendar = false
    @State private var openSwipeID: UUID?
    @State private var stepsTaskID: UUID?
    @State private var showFavorites = false
    @State private var showSettings = false
    @State private var showStats = false
    @AppStorage("timelineMode") private var timelineMode = false
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(L10n.nameKey) private var userName = ""

    /// The selected day's tasks: timed ones first, in time order.
    private var dayTasks: [TaskItem] {
        allTasks
            .filter { Calendar.app.isDate($0.date, inSameDayAs: selectedDate) }
            .sorted { a, b in
                switch (a.hasTime, b.hasTime) {
                case (true, true): a.startMinutes < b.startMinutes
                case (true, false): true
                case (false, true): false
                default: a.createdAt < b.createdAt
                }
            }
    }

    /// Changes whenever something the widget shows changes.
    private var widgetSignature: String {
        allTasks.map { "\($0.id)\($0.title)\($0.date.timeIntervalSince1970)\($0.progress)\($0.flagRaw)\($0.startMinutes)" }
            .joined(separator: "|")
    }

    private var listedTasks: [TaskItem] {
        showFavorites
            ? allTasks.filter(\.isFavorite).sorted { $0.date < $1.date }
            : dayTasks
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(Greeting.text(name: userName))
                        .font(.system(size: 22, weight: .medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Spacer()
                    Button {
                        closePopups()
                        showStats = true
                    } label: {
                        Image(systemName: "chart.bar")
                            .font(.system(size: 17))
                            .foregroundStyle(Theme.ink.opacity(0.5))
                            .frame(width: 34, height: 34)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Button {
                        closePopups()
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 18))
                            .foregroundStyle(Theme.ink.opacity(0.5))
                            .frame(width: 34, height: 34)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Button {
                        closePopups()
                        withAnimation(.snappy) { showFavorites.toggle() }
                    } label: {
                        Image(systemName: showFavorites ? "star.fill" : "star")
                            .font(.system(size: 19))
                            .foregroundStyle(showFavorites ? Theme.star : Theme.ink.opacity(0.5))
                            .frame(width: 34, height: 34)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 22)

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tr("Week Days"))
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.subtle)
                        Text(Self.weekRangeText(selectedDate))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Theme.ink.opacity(0.6))
                            .contentTransition(.numericText())
                    }
                    Spacer()
                    Button { showCalendar = true } label: {
                        Image(systemName: "calendar")
                            .font(.system(size: 15, weight: .light))
                            .foregroundStyle(Theme.ink.opacity(0.55))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 12)

                WeekStrip(selectedDate: $selectedDate, tasks: allTasks)
                    .padding(.top, 6)

                Text(tr(showFavorites ? "Favorites" : "Today Task"))
                    .font(.system(size: 20, weight: .medium))
                    .padding(.top, 56)

                HStack(spacing: 16) {
                    Spacer()
                    if !showFavorites {
                        Button {
                            closePopups()
                            withAnimation(.snappy) { timelineMode.toggle() }
                        } label: {
                            Image(systemName: timelineMode ? "list.bullet" : "calendar.day.timeline.left")
                                .font(.system(size: 17, weight: .light))
                                .foregroundStyle(Theme.ink.opacity(0.6))
                                .contentTransition(.symbolEffect(.replace))
                        }
                        .buttonStyle(.plain)
                    }
                    Button { closePopups(); openEditor(.add) } label: {
                        Image(systemName: "plus.circle")
                            .font(.system(size: 19, weight: .light))
                            .foregroundStyle(Theme.ink.opacity(0.6))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 10)

                if timelineMode && !showFavorites {
                    DayTimeline(
                        tasks: dayTasks,
                        date: selectedDate,
                        onTap: { task in
                            if task.hasSteps { openEditor(.edit(task)) }
                            else { withAnimation(.easeInOut(duration: 0.35)) { task.isDone.toggle() } }
                        },
                        onEdit: { task in closePopups(); openEditor(.edit(task)) }
                    )
                    .padding(.top, 14)
                } else {
                LazyVStack(spacing: 28) {
                    ForEach(listedTasks) { task in
                        SwipeRow(
                            id: task.id,
                            openID: $openSwipeID,
                            onDelete: { delete(task) }
                        ) {
                            TaskRow(
                                task: task,
                                showDate: showFavorites,
                                onTap: { tap(task) },
                                onEdit: { closePopups(); openEditor(.edit(task)) }
                            )
                        }
                        .anchorPreference(key: RowBoundsKey.self, value: .bounds) { [task.id: $0] }
                        .transition(.opacity.combined(with: .move(edge: .trailing)))
                    }
                }
                .padding(.top, 14)
                .animation(.snappy, value: listedTasks.map(\.id))
                }

                if listedTasks.isEmpty {
                    Text(tr(showFavorites ? "No favorites yet — tap ☆ on a task" : "No tasks for this day"))
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.subtle)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 30)
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 40)
        }
        .scrollIndicators(.hidden)
        .background(Theme.bg)
        .overlayPreferenceValue(RowBoundsKey.self) { anchors in
            GeometryReader { proxy in
                if let id = stepsTaskID,
                   let anchor = anchors[id],
                   let task = allTasks.first(where: { $0.id == id }) {
                    let rect = proxy[anchor]
                    ZStack(alignment: .topLeading) {
                        Color.primary.opacity(0.001)
                            .onTapGesture { withAnimation(.snappy(duration: 0.25)) { stepsTaskID = nil } }
                        StepsCard(task: task) {
                            withAnimation(.snappy(duration: 0.25)) { stepsTaskID = nil }
                        }
                        .environment(\.layoutDirection, L10n.isArabic ? .rightToLeft : .leftToRight)
                        .offset(x: L10n.isArabic ? rect.minX - 4 : rect.maxX - 146, y: rect.minY + 25)
                        .transition(.scale(scale: 0.9, anchor: .top).combined(with: .opacity))
                    }
                }
            }
            .environment(\.layoutDirection, .leftToRight)
        }
        .overlay {
            if editor != nil {
                Theme.bg.opacity(0.78)
                    .ignoresSafeArea()
                    .onTapGesture { closeEditor() }
                    .transition(.opacity)
            }
        }
        .overlay(alignment: .bottom) {
            if let mode = editor {
                BottomSheet(onDismiss: closeEditor) {
                    TaskEditorSheet(mode: mode, defaultDate: selectedDate, onClose: closeEditor)
                }
                .id(mode.id)
                .transition(.move(edge: .bottom))
            }
        }
        .sheet(isPresented: $showCalendar) {
            CalendarSheet(date: $selectedDate)
        }
        .sheet(isPresented: $showSettings) {
            SettingsSheet()
        }
        .sheet(isPresented: $showStats) {
            StatsSheet()
        }
        .task {
            #if DEBUG
            SampleData.seedIfNeeded(context)
            #endif
            refreshPlan()
        }
        .onChange(of: selectedDate) { Planner.generate(context, showing: selectedDate) }
        .onChange(of: widgetSignature) { WidgetSync.publish(allTasks) }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { refreshPlan() }
        }
    }

    /// "6 – 12 Dec 2026", "28 Dec – 3 Jan 2027" (Arabic month names in Arabic).
    static func weekRangeText(_ date: Date) -> String {
        let cal = Calendar.app
        let start = cal.dateInterval(of: .weekOfYear, for: date)!.start
        let end = cal.date(byAdding: .day, value: 6, to: start)!
        let f = DateFormatter()
        f.locale = L10n.dateLocale
        let month = L10n.isArabic ? "MMMM" : "MMM"
        let sameMonth = cal.component(.month, from: start) == cal.component(.month, from: end)
        let sameYear = cal.component(.year, from: start) == cal.component(.year, from: end)
        f.dateFormat = sameMonth ? "d" : (sameYear ? "d \(month)" : "d \(month) yyyy")
        let from = f.string(from: start)
        f.dateFormat = "d \(month) yyyy"
        return "\(from) – \(f.string(from: end))"
    }

    private func refreshPlan() {
        Planner.carryOver(context)
        Planner.generate(context, showing: selectedDate)
        WidgetSync.publish(allTasks)
    }

    private func openEditor(_ mode: EditorMode) {
        withAnimation(.spring(response: 0.38, dampingFraction: 0.9)) { editor = mode }
    }

    private func closeEditor() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        withAnimation(.spring(response: 0.32, dampingFraction: 0.95)) { editor = nil }
    }

    private func closePopups() {
        openSwipeID = nil
        stepsTaskID = nil
    }

    private func tap(_ task: TaskItem) {
        if openSwipeID != nil {
            withAnimation(.snappy) { openSwipeID = nil }
            return
        }
        if task.hasSteps {
            showSteps(task)
        } else {
            withAnimation(.easeInOut(duration: 0.35)) { task.isDone.toggle() }
        }
    }

    private func showSteps(_ task: TaskItem) {
        openSwipeID = nil
        withAnimation(.snappy(duration: 0.25)) { stepsTaskID = task.id }
    }

    private func delete(_ task: TaskItem) {
        if stepsTaskID == task.id { stepsTaskID = nil }
        Reminders.cancel(id: task.id)
        withAnimation(.snappy) { context.delete(task) }
        try? context.save()
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [TaskItem.self, TaskStep.self], inMemory: true)
}
