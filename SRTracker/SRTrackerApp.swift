import SwiftUI
import CoreMotion
import UserNotifications

@main
struct SRTrackerApp: App {
    var body: some Scene {
        WindowGroup { MainTabsView() }
    }
}

enum SRStyle {
    static let navy = Color(red: 16/255, green: 39/255, blue: 68/255)
    static let blue = Color(red: 30/255, green: 102/255, blue: 177/255)
    static let gold = Color(red: 232/255, green: 170/255, blue: 25/255)
    static let canvas = Color(red: 244/255, green: 247/255, blue: 251/255)
}

struct MainTabsView: View {
    @State private var selectedTab = 0
    var body: some View {
        ZStack {
            Group {
                switch selectedTab {
                case 0: DashboardView(selectedTab: $selectedTab)
                case 1: ActivityView()
                case 2: ExpenseListView()
                case 3: HabitsView()
                case 4: WellbeingView()
                default: ReminderListView()
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            HStack(spacing: 0) {
                SRTabButton(title: "Home", icon: "house.fill", selected: selectedTab == 0) { selectedTab = 0 }
                SRTabButton(title: "Activity", icon: "figure.walk", selected: selectedTab == 1) { selectedTab = 1 }
                SRTabButton(title: "Money", icon: "indianrupeesign", selected: selectedTab == 2) { selectedTab = 2 }
                SRTabButton(title: "Habits", icon: "checkmark", selected: selectedTab == 3) { selectedTab = 3 }
                SRTabButton(title: "Wellbeing", icon: "circle.circle", selected: selectedTab == 4) { selectedTab = 4 }
                SRTabButton(title: "Campus", icon: "calendar", selected: selectedTab == 5) { selectedTab = 5 }
            }
            .padding(.horizontal, 3).padding(.top, 8).padding(.bottom, 4)
            .background(.white.opacity(0.97))
            .overlay(alignment: .top) { Rectangle().fill(Color.black.opacity(0.07)).frame(height: 0.5) }
        }
        .background(SRStyle.canvas.ignoresSafeArea())
    }
}

struct SRTabButton: View {
    let title: String; let icon: String; let selected: Bool; let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 19, weight: selected ? .semibold : .regular)).frame(height: 22)
                Text(title).font(.system(size: 9, weight: selected ? .bold : .medium)).lineLimit(1).minimumScaleFactor(0.8)
            }
            .foregroundStyle(selected ? SRStyle.blue : Color(red: 0.59, green: 0.64, blue: 0.70))
            .frame(maxWidth: .infinity).frame(height: 49)
            .background(selected ? SRStyle.blue.opacity(0.08) : .clear, in: RoundedRectangle(cornerRadius: 12))
        }.buttonStyle(.plain).accessibilityLabel(title)
    }
}

struct DashboardView: View {
    @Binding var selectedTab: Int
    @State private var steps = 0
    @State private var stepMessage = "Allow Motion access to read today's steps."
    @StateObject private var expenseStore = ExpenseStore()
    @AppStorage("sr.habit.walk") private var walk = true
    @AppStorage("sr.habit.water") private var water = true
    @AppStorage("sr.habit.review") private var review = true
    @AppStorage("sr.habit.read") private var read = false
    @AppStorage("sr.habit.plan") private var plan = false
    private let pedometer = CMPedometer()
    private var completedHabits: Int { [walk, water, review, read, plan].filter { $0 }.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        HStack(spacing: 9) {
                            Image("SRLogo").resizable().scaledToFit().frame(width: 45, height: 40)
                            Text("SR").font(.system(size: 24, weight: .heavy, design: .rounded)).foregroundStyle(SRStyle.navy)
                            + Text(" TRACKER").font(.system(size: 10, weight: .bold, design: .rounded)).tracking(1).foregroundStyle(SRStyle.gold)
                        }
                        Spacer()
                        Image(systemName: "person.crop.circle.fill").font(.system(size: 31)).foregroundStyle(SRStyle.blue.opacity(0.75))
                    }.padding(.top, 8)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day())).font(.caption).foregroundStyle(.secondary)
                        Text("Your day, in balance.").font(.system(size: 23, weight: .bold, design: .rounded)).foregroundStyle(SRStyle.navy)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        HStack { Label("TODAY'S ACTIVITY", systemImage: "figure.walk").font(.caption.weight(.bold)).foregroundStyle(.white.opacity(0.76)); Spacer(); Text("LIVE").font(.system(size: 9, weight: .bold)).foregroundStyle(.white.opacity(0.75)) }
                        HStack(alignment: .firstTextBaseline, spacing: 6) { Text(steps.formatted()).font(.system(size: 39, weight: .heavy, design: .rounded)); Text("steps").font(.subheadline).foregroundStyle(.white.opacity(0.72)); Spacer(); Text("Goal\n10,000").multilineTextAlignment(.trailing).font(.caption2.weight(.semibold)).foregroundStyle(Color(red: 0.58, green: 0.91, blue: 0.74)) }
                        ProgressView(value: min(Double(steps) / 10_000, 1)).tint(SRStyle.gold)
                        HStack { Text(stepMessage).lineLimit(1); Spacer(); Text("Goal 10,000") }.font(.caption2).foregroundStyle(.white.opacity(0.72))
                    }.foregroundStyle(.white).padding(18).background(LinearGradient(colors: [SRStyle.navy, Color(red: 20/255, green: 69/255, blue: 119/255), SRStyle.blue], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 23)).shadow(color: SRStyle.navy.opacity(0.16), radius: 12, y: 7)

                    HStack { Text("Your snapshot").font(.system(size: 15, weight: .bold, design: .rounded)).foregroundStyle(SRStyle.navy); Spacer(); Text("TODAY").font(.system(size: 9, weight: .bold)).tracking(0.8).foregroundStyle(.secondary) }
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        SnapshotTile(icon: "figure.walk", color: SRStyle.blue, trend: "MOVEMENT", value: steps.formatted(), caption: "steps · daily goal 10k")
                        SnapshotTile(icon: "indianrupeesign.circle.fill", color: SRStyle.gold, trend: "SPENDING", value: expenseStore.items.reduce(0) { $0 + $1.amount }.formatted(.currency(code: "INR")), caption: "recorded in this app")
                        SnapshotTile(icon: "checkmark.circle.fill", color: Color(red: 0.13, green: 0.59, blue: 0.42), trend: "HABITS", value: "\(completedHabits) / 5", caption: "habits completed today")
                        SnapshotTile(icon: "hourglass", color: Color(red: 0.46, green: 0.33, blue: 0.76), trend: "SCREEN TIME", value: "Not linked", caption: "iOS permission needed")
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        HStack { Text("Steps this week").font(.system(size: 13, weight: .bold, design: .rounded)); Spacer(); Text("Daily goal · 10,000").font(.caption2).foregroundStyle(.secondary) }
                        HStack(alignment: .bottom, spacing: 0) {
                            ForEach(Array(zip(["W", "T", "F", "S", "S", "M", "Today"], Array(repeating: 0.08, count: 6) + [min(max(Double(steps) / 10_000, 0.08), 1.0)]).enumerated()), id: \.offset) { entry in
                                let day = entry.element.0
                                let amount = entry.element.1
                                VStack(spacing: 5) { Capsule().fill(day == "Today" ? SRStyle.gold : Color(red: 0.84, green: 0.90, blue: 0.96)).frame(width: 11, height: 54 * amount); Text(day).font(.system(size: 8, weight: day == "Today" ? .bold : .regular)).foregroundStyle(day == "Today" ? SRStyle.navy : .secondary) }.frame(maxWidth: .infinity, alignment: .bottom)
                            }
                        }.frame(height: 72, alignment: .bottom)
                    }.padding(15).background(.white, in: RoundedRectangle(cornerRadius: 17))

                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "sparkles").foregroundStyle(SRStyle.gold)
                        VStack(alignment: .leading, spacing: 3) { Text("Your SR insight").font(.caption.weight(.bold)).foregroundStyle(SRStyle.navy); Text("Add your activity and expenses to see a personal weekly insight here.").font(.caption2).foregroundStyle(.secondary) }
                        Spacer(minLength: 0)
                    }.padding(13).background(Color(red: 1, green: 0.98, blue: 0.92), in: RoundedRectangle(cornerRadius: 15))

                    Text("Quick actions").font(.system(size: 15, weight: .bold, design: .rounded)).foregroundStyle(SRStyle.navy)
                    HStack(spacing: 9) {
                        Button { selectedTab = 2 } label: { Label("Add expense", systemImage: "plus").font(.caption.weight(.bold)).frame(maxWidth: .infinity).padding(.vertical, 13).foregroundStyle(.white).background(SRStyle.navy, in: RoundedRectangle(cornerRadius: 13)) }
                        Button { selectedTab = 5 } label: { Label("Campus reminder", systemImage: "calendar.badge.plus").font(.caption.weight(.bold)).frame(maxWidth: .infinity).padding(.vertical, 13).foregroundStyle(SRStyle.navy).background(.white, in: RoundedRectangle(cornerRadius: 13)) }
                    }
                }.padding(20)
            }
            .background(SRStyle.canvas)
            .navigationBarHidden(true)
            .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: 60) }
            .task { loadSteps() }
            .onAppear { UIDevice.current.isBatteryMonitoringEnabled = true }
        }
    }

    private func loadSteps() {
        guard CMPedometer.isStepCountingAvailable() else { stepMessage = "Step counting isn't available on this device."; return }
        let start = Calendar.current.startOfDay(for: Date())
        pedometer.queryPedometerData(from: start, to: Date()) { data, error in
            DispatchQueue.main.async {
                if let data { steps = data.numberOfSteps.intValue; stepMessage = "Today's progress · goal 10,000 steps" }
                else { stepMessage = error?.localizedDescription ?? "Step access is unavailable." }
            }
        }
    }
}

struct SnapshotTile: View {
    let icon: String; let color: Color; let trend: String; let value: String; let caption: String
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack { Image(systemName: icon).font(.system(size: 14, weight: .semibold)).foregroundStyle(color).frame(width: 30, height: 30).background(color.opacity(0.11), in: RoundedRectangle(cornerRadius: 9)); Spacer(); Text(trend).font(.system(size: 8, weight: .bold)).tracking(0.4).foregroundStyle(.secondary) }
            Text(value).font(.system(size: 19, weight: .bold, design: .rounded)).foregroundStyle(SRStyle.navy).lineLimit(1).minimumScaleFactor(0.75)
            Text(caption).font(.system(size: 9)).foregroundStyle(.secondary).lineLimit(1)
        }.padding(12).frame(maxWidth: .infinity, minHeight: 92, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 16)).overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.black.opacity(0.035), lineWidth: 1))
    }
}

struct ActivityView: View {
    @State private var steps = 0
    @State private var message = "Today's step data is available on a supported iPhone."
    private let pedometer = CMPedometer()
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) { Text("Your activity").font(.system(size: 24, weight: .bold, design: .rounded)).foregroundStyle(SRStyle.navy); Text("Small steps make a big difference.").font(.caption).foregroundStyle(.secondary) }
                    VStack(alignment: .leading, spacing: 10) {
                        Text("TODAY'S STEPS").font(.caption2.weight(.bold)).tracking(0.8).foregroundStyle(.white.opacity(0.72))
                        Text(steps.formatted()).font(.system(size: 42, weight: .heavy, design: .rounded)).foregroundStyle(.white)
                        ProgressView(value: min(Double(steps) / 10_000, 1)).tint(SRStyle.gold)
                        HStack { Text(message).lineLimit(1); Spacer(); Text("Goal 10,000") }.font(.caption2).foregroundStyle(.white.opacity(0.75))
                    }.padding(18).background(LinearGradient(colors: [SRStyle.navy, SRStyle.blue], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 22))
                    HStack(spacing: 10) {
                        SnapshotTile(icon: "figure.walk", color: SRStyle.blue, trend: "DISTANCE", value: steps == 0 ? "—" : String(format: "%.1f km", Double(steps) * 0.0007), caption: "estimated walk")
                        SnapshotTile(icon: "flame.fill", color: SRStyle.gold, trend: "ACTIVE", value: steps == 0 ? "—" : "\(steps / 28) kcal", caption: "estimated activity")
                    }
                    VStack(alignment: .leading, spacing: 11) {
                        HStack { Text("Steps this week").font(.system(size: 14, weight: .bold, design: .rounded)); Spacer(); Text("Daily goal · 10,000").font(.caption2).foregroundStyle(.secondary) }
                        HStack(alignment: .bottom, spacing: 0) {
                            ForEach(Array(zip(["W", "T", "F", "S", "S", "M", "Today"], Array(repeating: 0.08, count: 6) + [min(max(Double(steps) / 10_000, 0.08), 1.0)]).enumerated()), id: \.offset) { entry in
                                let day = entry.element.0, amount = entry.element.1
                                VStack(spacing: 5) { Capsule().fill(day == "Today" ? SRStyle.gold : Color(red: 0.84, green: 0.90, blue: 0.96)).frame(width: 12, height: 74 * amount); Text(day).font(.system(size: 8, weight: day == "Today" ? .bold : .regular)).foregroundStyle(day == "Today" ? SRStyle.navy : .secondary) }.frame(maxWidth: .infinity, alignment: .bottom)
                            }
                        }.frame(height: 91, alignment: .bottom)
                    }.padding(15).background(.white, in: RoundedRectangle(cornerRadius: 17))
                    VStack(alignment: .leading, spacing: 8) { Label("Campus walking challenge", systemImage: "figure.walk.motion").font(.headline).foregroundStyle(SRStyle.navy); Text("Build a steady walking streak. Challenges can be shared with classmates in a later version.").font(.caption).foregroundStyle(.secondary); Button("Set a walking goal") {}.font(.caption.weight(.bold)).tint(SRStyle.blue) }.padding(15).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 17))
                }.padding(20)
            }.background(SRStyle.canvas).toolbar(.hidden, for: .navigationBar).task { loadSteps() }
        }
    }
    private func loadSteps() {
        guard CMPedometer.isStepCountingAvailable() else { message = "Step counting isn't available in this simulator."; return }
        pedometer.queryPedometerData(from: Calendar.current.startOfDay(for: .now), to: .now) { data, error in
            DispatchQueue.main.async { if let data { steps = data.numberOfSteps.intValue; message = "Today's progress · goal 10,000 steps" } else { message = error?.localizedDescription ?? "Step data is unavailable." } }
        }
    }
}

struct HabitsView: View {
    @AppStorage("sr.habit.walk") private var walk = true
    @AppStorage("sr.habit.water") private var water = true
    @AppStorage("sr.habit.review") private var review = true
    @AppStorage("sr.habit.read") private var read = false
    @AppStorage("sr.habit.plan") private var plan = false
    private var completed: Int { [walk, water, review, read, plan].filter { $0 }.count }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) { Text("Daily habits").font(.system(size: 24, weight: .bold, design: .rounded)).foregroundStyle(SRStyle.navy); Text("Build routines that make your days better.").font(.caption).foregroundStyle(.secondary) }
                    VStack(alignment: .leading, spacing: 9) { Text("TODAY'S PROGRESS").font(.caption2.weight(.bold)).tracking(0.8).foregroundStyle(.white.opacity(0.72)); HStack(alignment: .firstTextBaseline, spacing: 5) { Text("\(completed) of 5").font(.system(size: 32, weight: .heavy, design: .rounded)); Text("habits done").font(.caption).foregroundStyle(.white.opacity(0.75)) }; ProgressView(value: Double(completed) / 5).tint(Color(red: 0.35, green: 0.82, blue: 0.62)) }.foregroundStyle(.white).padding(18).background(LinearGradient(colors: [SRStyle.navy, SRStyle.blue], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 22))
                    VStack(alignment: .leading, spacing: 4) { Text("Today · \(Date.now.formatted(.dateTime.weekday(.wide)))").font(.headline).foregroundStyle(SRStyle.navy); Text("Tap a circle when you finish.").font(.caption).foregroundStyle(.secondary) }
                    VStack(spacing: 0) {
                        HabitCheckRow(title: "Morning walk", detail: "20 min · Movement", isDone: $walk, streak: 6)
                        Divider().padding(.leading, 48)
                        HabitCheckRow(title: "Drink water", detail: "8 glasses · Wellness", isDone: $water, streak: 12)
                        Divider().padding(.leading, 48)
                        HabitCheckRow(title: "Review spending", detail: "5 min · Money", isDone: $review, streak: 3)
                        Divider().padding(.leading, 48)
                        HabitCheckRow(title: "Read for 20 minutes", detail: "Learning", isDone: $read, streak: 4)
                        Divider().padding(.leading, 48)
                        HabitCheckRow(title: "Plan tomorrow", detail: "Evening reset", isDone: $plan, streak: 2)
                    }.padding(.horizontal, 14).background(.white, in: RoundedRectangle(cornerRadius: 17))
                    Button {} label: { Label("Create a new habit", systemImage: "plus").font(.caption.weight(.bold)).frame(maxWidth: .infinity).padding(14).foregroundStyle(.white).background(SRStyle.navy, in: RoundedRectangle(cornerRadius: 13)) }
                }.padding(20)
            }.background(SRStyle.canvas).toolbar(.hidden, for: .navigationBar)
        }
    }
}

struct HabitCheckRow: View {
    let title: String; let detail: String; @Binding var isDone: Bool; let streak: Int
    var body: some View {
        HStack(spacing: 11) {
            Button { isDone.toggle() } label: { Image(systemName: isDone ? "checkmark.circle.fill" : "circle").font(.system(size: 22)).foregroundStyle(isDone ? Color(red: 0.13, green: 0.59, blue: 0.42) : Color.gray.opacity(0.45)) }.buttonStyle(.plain)
            VStack(alignment: .leading, spacing: 3) { Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(SRStyle.navy); Text(detail).font(.caption2).foregroundStyle(.secondary) }
            Spacer(); Text("🔥 \(streak)").font(.caption2.weight(.semibold)).foregroundStyle(SRStyle.gold)
        }.padding(.vertical, 12)
    }
}

struct WellbeingView: View {
    @State private var batteryLevel = -1.0
    @State private var charging = false
    @State private var focusStarted = false
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) { Text("Phone wellbeing").font(.system(size: 24, weight: .bold, design: .rounded)).foregroundStyle(SRStyle.navy); Text("Use your phone with more intention.").font(.caption).foregroundStyle(.secondary) }
                    HStack(spacing: 10) {
                        SnapshotTile(icon: "hourglass", color: Color(red: 0.46, green: 0.33, blue: 0.76), trend: "TODAY", value: "Not linked", caption: "Screen Time access needed")
                        SnapshotTile(icon: "battery.100percent", color: Color(red: 0.13, green: 0.59, blue: 0.42), trend: charging ? "CHARGING" : "BATTERY", value: batteryLevel >= 0 ? "\(Int(batteryLevel * 100))%" : "Unavailable", caption: "device charge level")
                    }
                    VStack(alignment: .leading, spacing: 9) {
                        Text("SCREEN TIME").font(.caption2.weight(.bold)).tracking(0.8).foregroundStyle(.secondary)
                        HStack { Image(systemName: "hourglass").foregroundStyle(Color(red: 0.46, green: 0.33, blue: 0.76)); VStack(alignment: .leading, spacing: 3) { Text("Screen Time isn't connected").font(.subheadline.weight(.semibold)).foregroundStyle(SRStyle.navy); Text("Usage summaries and app limits need Apple's Screen Time access and app approval.").font(.caption2).foregroundStyle(.secondary) } }
                    }.padding(15).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 17))
                    VStack(alignment: .leading, spacing: 10) { Text("Focus plan").font(.headline).foregroundStyle(SRStyle.navy); Text("Take a focused 25-minute study session, then pause for a short break.").font(.caption).foregroundStyle(.secondary); Button { focusStarted.toggle() } label: { Label(focusStarted ? "Focus session active · 25 min" : "Start a focus session", systemImage: focusStarted ? "pause.fill" : "timer").font(.caption.weight(.bold)).frame(maxWidth: .infinity).padding(13).foregroundStyle(.white).background(SRStyle.navy, in: RoundedRectangle(cornerRadius: 13)) } }.padding(15).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 17))
                    HStack(alignment: .top, spacing: 9) { Image(systemName: "lock.shield").foregroundStyle(SRStyle.blue); Text("Battery charge is read from this device. SR does not yet read Screen Time or per-app battery use.").font(.caption2).foregroundStyle(.secondary) }.padding(13).background(.white, in: RoundedRectangle(cornerRadius: 14))
                }.padding(20)
            }.background(SRStyle.canvas).toolbar(.hidden, for: .navigationBar).onAppear(perform: readBattery)
        }
    }
    private func readBattery() { UIDevice.current.isBatteryMonitoringEnabled = true; batteryLevel = Double(UIDevice.current.batteryLevel); charging = UIDevice.current.batteryState == .charging || UIDevice.current.batteryState == .full }
}

struct Expense: Identifiable, Codable {
    var id = UUID(); var merchant: String; var amount: Double; var category: String; var date: Date
}

@MainActor final class ExpenseStore: ObservableObject {
    @Published var items: [Expense] = [] { didSet { save() } }
    private let key = "sr.expenses.v1"
    init() { if let data = UserDefaults.standard.data(forKey: key), let decoded = try? JSONDecoder().decode([Expense].self, from: data) { items = decoded } }
    func save() { if let data = try? JSONEncoder().encode(items) { UserDefaults.standard.set(data, forKey: key) } }
}

struct ExpenseListView: View {
    @StateObject private var store = ExpenseStore()
    @State private var showingAdd = false
    private var total: Double { store.items.reduce(0) { $0 + $1.amount } }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) { Text("Your spending").font(.system(size: 24, weight: .bold, design: .rounded)).foregroundStyle(SRStyle.navy); Text("A clearer picture of where your money goes.").font(.caption).foregroundStyle(.secondary) }
                    VStack(alignment: .leading, spacing: 10) {
                        Text("TOTAL RECORDED · THIS MONTH").font(.caption2.weight(.bold)).tracking(0.7).foregroundStyle(.white.opacity(0.72))
                        HStack(alignment: .firstTextBaseline) { Text(total, format: .currency(code: "INR")).font(.system(size: 32, weight: .heavy, design: .rounded)); Spacer(); Image(systemName: "chart.pie.fill").font(.title).foregroundStyle(SRStyle.gold) }
                        ProgressView(value: min(total / 15_000, 1)).tint(SRStyle.gold)
                        HStack { Text("\(store.items.count) transactions saved"); Spacer(); Text("Budget ₹15,000") }.font(.caption2).foregroundStyle(.white.opacity(0.72))
                    }.foregroundStyle(.white).padding(18).background(LinearGradient(colors: [SRStyle.navy, SRStyle.blue], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 22))
                    HStack { Text("Category budgets").font(.system(size: 15, weight: .bold, design: .rounded)).foregroundStyle(SRStyle.navy); Spacer(); Text("THIS MONTH").font(.system(size: 9, weight: .bold)).tracking(0.7).foregroundStyle(.secondary) }
                    VStack(spacing: 12) {
                        ForEach([("Food & drink", 5_000.0), ("Transport", 3_000.0), ("Shopping", 4_000.0), ("Education", 3_000.0)], id: \.0) { category, limit in
                            let spent = store.items.filter { $0.category == category }.reduce(0) { $0 + $1.amount }
                            VStack(spacing: 5) { HStack { Text(category).font(.caption.weight(.medium)); Spacer(); Text("\(spent, format: .currency(code: "INR")) / ₹\(Int(limit))").font(.caption2).foregroundStyle(.secondary) }; ProgressView(value: min(spent / limit, 1)).tint(spent > limit ? .red : SRStyle.gold) }
                        }
                    }.padding(15).background(.white, in: RoundedRectangle(cornerRadius: 17))
                    HStack { Text("Recent expenses").font(.system(size: 15, weight: .bold, design: .rounded)).foregroundStyle(SRStyle.navy); Spacer(); Button("＋ Add new") { showingAdd = true }.font(.caption.weight(.semibold)).tint(SRStyle.blue) }
                    VStack(spacing: 0) {
                        if store.items.isEmpty { VStack(spacing: 7) { Image(systemName: "indianrupeesign.circle").font(.largeTitle).foregroundStyle(SRStyle.gold); Text("No expenses yet").font(.headline).foregroundStyle(SRStyle.navy); Text("Tap Add new to record a transaction.").font(.caption).foregroundStyle(.secondary) }.frame(maxWidth: .infinity).padding(22) }
                        ForEach(store.items.sorted { $0.date > $1.date }) { item in
                            HStack(spacing: 11) { Image(systemName: "indianrupeesign.circle.fill").font(.title3).foregroundStyle(SRStyle.gold).frame(width: 36, height: 36).background(SRStyle.gold.opacity(0.12), in: RoundedRectangle(cornerRadius: 11)); VStack(alignment: .leading, spacing: 3) { Text(item.merchant).font(.subheadline.weight(.semibold)).foregroundStyle(SRStyle.navy); Text("\(item.date.formatted(date: .abbreviated, time: .omitted)) · \(item.category)").font(.caption2).foregroundStyle(.secondary) }; Spacer(); Text(item.amount, format: .currency(code: "INR")).font(.subheadline.weight(.bold)).foregroundStyle(SRStyle.navy); Button { store.items.removeAll { $0.id == item.id } } label: { Image(systemName: "trash").font(.caption).foregroundStyle(.secondary) }.buttonStyle(.plain) }.padding(.vertical, 11)
                            if item.id != store.items.sorted(by: { $0.date > $1.date }).last?.id { Divider() }
                        }
                    }.padding(.horizontal, 13).background(.white, in: RoundedRectangle(cornerRadius: 17))
                    HStack(alignment: .top, spacing: 9) { Image(systemName: "info.circle").foregroundStyle(SRStyle.blue); Text("Payment messages are not read automatically. Add expenses yourself, or share a message with SR in a future version.").font(.caption2).foregroundStyle(.secondary) }.padding(13).background(.white, in: RoundedRectangle(cornerRadius: 14))
                }.padding(20)
            }
            .background(SRStyle.canvas)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button { showingAdd = true } label: { Image(systemName: "plus") }.tint(SRStyle.blue) } }
            .sheet(isPresented: $showingAdd) { AddExpenseView(store: store) }
        }
    }
}

struct AddExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: ExpenseStore
    @State private var merchant = ""; @State private var amount = ""; @State private var category = "Food & drink"
    private let categories = ["Food & drink", "Transport", "Shopping", "Education", "Other"]
    var body: some View {
        NavigationStack {
            Form {
                Section("Transaction") {
                    TextField("Merchant", text: $merchant)
                    TextField("Amount (₹)", text: $amount).keyboardType(.decimalPad)
                    Picker("Category", selection: $category) { ForEach(categories, id: \.self) { Text($0) } }
                }
                Section { Text("Payment messages are not read automatically. A future version can accept a message you choose to share.").font(.caption).foregroundStyle(.secondary) }
            }
            .navigationTitle("Add expense")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }; ToolbarItem(placement: .confirmationAction) { Button("Save") { add() }.disabled(merchant.isEmpty || Double(amount) == nil) } }
        }
    }
    private func add() { guard let value = Double(amount) else { return }; store.items.append(Expense(merchant: merchant, amount: value, category: category, date: .now)); dismiss() }
}

struct CampusReminder: Identifiable, Codable {
    var id = UUID(); var title: String; var kind: String; var detail: String; var due: Date; var priority: String; var completed = false
}

@MainActor final class ReminderStore: ObservableObject {
    @Published var items: [CampusReminder] = [] { didSet { save() } }
    private let key = "sr.reminders.v1"
    init() { if let data = UserDefaults.standard.data(forKey: key), let decoded = try? JSONDecoder().decode([CampusReminder].self, from: data) { items = decoded } }
    func save() { if let data = try? JSONEncoder().encode(items) { UserDefaults.standard.set(data, forKey: key) } }
}

struct ReminderListView: View {
    @StateObject private var store = ReminderStore()
    @State private var showingAdd = false
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) { Text("Campus reminders").font(.system(size: 24, weight: .bold, design: .rounded)).foregroundStyle(SRStyle.navy); Text("Classes, assignments, meetings, internals, and projects.").font(.caption).foregroundStyle(.secondary) }
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 6) { Text("UPCOMING TASKS").font(.caption2.weight(.bold)).foregroundStyle(.white.opacity(0.72)); Text("\(store.items.filter { !$0.completed }.count)").font(.system(size: 36, weight: .heavy, design: .rounded)); Text("Keep your campus week on track").font(.caption2).foregroundStyle(.white.opacity(0.75)) }
                        Spacer(); Image(systemName: "calendar.badge.clock").font(.system(size: 34)).foregroundStyle(SRStyle.gold)
                    }.foregroundStyle(.white).padding(18).frame(maxWidth: .infinity, alignment: .leading).background(LinearGradient(colors: [SRStyle.navy, SRStyle.blue], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 22))
                    Button { requestNotifications() } label: { Label("Enable reminder notifications", systemImage: "bell.badge").font(.caption.weight(.bold)).frame(maxWidth: .infinity).padding(.vertical, 13).foregroundStyle(SRStyle.navy).background(.white, in: RoundedRectangle(cornerRadius: 13)) }
                    HStack { Text("Upcoming & tasks").font(.system(size: 15, weight: .bold, design: .rounded)).foregroundStyle(SRStyle.navy); Spacer(); Text("\(store.items.count) TOTAL").font(.system(size: 9, weight: .bold)).tracking(0.7).foregroundStyle(.secondary) }
                    VStack(spacing: 0) {
                        if store.items.isEmpty { VStack(spacing: 7) { Image(systemName: "calendar.badge.clock").font(.largeTitle).foregroundStyle(SRStyle.gold); Text("No reminders yet").font(.headline).foregroundStyle(SRStyle.navy); Text("Add an assignment, teacher meeting, internal, project, or record.").font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center) }.frame(maxWidth: .infinity).padding(22) }
                        ForEach(store.items.sorted { $0.due < $1.due }) { item in
                            HStack(spacing: 10) {
                                Button { toggle(item) } label: { Image(systemName: item.completed ? "checkmark.circle.fill" : "circle").font(.title3).foregroundStyle(item.completed ? .green : SRStyle.blue) }.buttonStyle(.plain)
                                VStack(alignment: .leading, spacing: 3) { Text(item.title).font(.subheadline.weight(.semibold)).foregroundStyle(SRStyle.navy).strikethrough(item.completed); Text("\(item.kind) · \(item.detail)").font(.caption2).foregroundStyle(.secondary); Text(item.due.formatted(date: .abbreviated, time: .shortened)).font(.caption2.weight(.medium)).foregroundStyle(SRStyle.blue) }
                                Spacer(minLength: 2); Text(item.priority.uppercased()).font(.system(size: 8, weight: .bold)).foregroundStyle(item.priority == "Urgent" ? .red : SRStyle.gold)
                            }.padding(.vertical, 12)
                            if item.id != store.items.sorted(by: { $0.due < $1.due }).last?.id { Divider() }
                        }
                    }.padding(.horizontal, 13).background(.white, in: RoundedRectangle(cornerRadius: 17))
                    HStack(alignment: .top, spacing: 9) { Image(systemName: "bell").foregroundStyle(SRStyle.gold); Text("Reminders are saved on this device and use iOS local notifications after you allow alerts.").font(.caption2).foregroundStyle(.secondary) }.padding(13).background(.white, in: RoundedRectangle(cornerRadius: 14))
                }.padding(20)
            }
            .background(SRStyle.canvas)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Enable alerts") { requestNotifications() }.font(.caption) }; ToolbarItem(placement: .topBarTrailing) { Button { showingAdd = true } label: { Image(systemName: "plus") } } }
            .sheet(isPresented: $showingAdd) { AddReminderView(store: store) }
        }
    }
    private func toggle(_ item: CampusReminder) { guard let i = store.items.firstIndex(where: { $0.id == item.id }) else { return }; store.items[i].completed.toggle() }
    private func requestNotifications() { UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in } }
}

struct AddReminderView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: ReminderStore
    @State private var title = ""; @State private var kind = "Assignment"; @State private var detail = ""; @State private var due = Date().addingTimeInterval(3600); @State private var priority = "Normal"
    private let kinds = ["Assignment", "Meet teacher", "Internal exam", "Project", "Record / lab work", "Class", "Personal"]
    var body: some View {
        NavigationStack {
            Form {
                Section("What do you need to remember?") { TextField("Title", text: $title); Picker("Type", selection: $kind) { ForEach(kinds, id: \.self) { Text($0) } }; TextField("Subject, teacher, or notes", text: $detail) }
                Section("When") { DatePicker("Due date and time", selection: $due) }
                Section("Priority") { Picker("Priority", selection: $priority) { Text("Normal").tag("Normal"); Text("Important").tag("Important"); Text("Urgent").tag("Urgent") } }
                Section { Text("SR will ask iOS to show a local notification at the due time after you enable alerts.").font(.caption).foregroundStyle(.secondary) }
            }
            .navigationTitle("New reminder")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }; ToolbarItem(placement: .confirmationAction) { Button("Save") { add() }.disabled(title.isEmpty) } }
        }
    }
    private func add() {
        let item = CampusReminder(title: title, kind: kind, detail: detail.isEmpty ? "Campus" : detail, due: due, priority: priority)
        store.items.append(item)
        let content = UNMutableNotificationContent(); content.title = "SR Tracker · \(kind)"; content.body = title + (detail.isEmpty ? "" : " — \(detail)"); content.sound = .default
        let trigger = UNCalendarNotificationTrigger(dateMatching: Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: due), repeats: false)
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: item.id.uuidString, content: content, trigger: trigger))
        dismiss()
    }
}
