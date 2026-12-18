import Combine
import SwiftUI

enum Tool: String, CaseIterable {
    case today = "Today", tasks = "Tasks", notes = "Quick Note", focus = "Focus", convert = "Convert"
    var icon: String {
        switch self {
        case .today: "sun.max.fill"
        case .tasks: "checklist"
        case .notes: "note.text"
        case .focus: "moon.fill"
        case .convert: "arrow.left.arrow.right"
        }
    }
    var color: Color {
        switch self {
        case .today: .orange
        case .tasks: .blue
        case .notes: .yellow
        case .focus: .indigo
        case .convert: .teal
        }
    }
}

@main struct DeskKit: App {
    @State private var selection: Tool = .today
    var body: some Scene {
        Window("DeskKit", id: "desk") {
            NavigationSplitView {
                List(selection: $selection) {
                    ForEach(Tool.allCases, id: \.self) { tool in
                        Label { Text(tool.rawValue) } icon: {
                            Image(systemName: tool.icon).foregroundStyle(tool.color)
                        }.tag(tool)
                    }
                }.navigationSplitViewColumnWidth(min: 160, ideal: 190)
            } detail: {
                Desk(selection: $selection).navigationTitle(selection.rawValue)
            }.frame(minWidth: 825, minHeight: 565)
        }.defaultSize(width: 980, height: 675)
        .commands {
            CommandMenu("Tools") {
                ForEach(Array(Tool.allCases.enumerated()), id: \.offset) { i, tool in
                    Button(tool.rawValue) { selection = tool }
                        .keyboardShortcut(KeyEquivalent(Character(String(i+1))))
                }
            }
        }
    }
}

struct Item: Codable, Identifiable {
    var id = UUID()
    var title: String
    var done = false
}

struct Desk: View {
    @Binding var selection: Tool
    @AppStorage("note") var note = ""
    @State var items = (try? JSONDecoder().decode([Item].self, from: UserDefaults.standard.data(forKey:"items") ?? Data())) ?? []
    @State var draft = ""
    @State var minutes = 25
    @State var seconds = 1500
    @State var deadline: Date?
    let tick = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            if selection == .today {
                Text(Date.now, format: .dateTime.weekday(.wide).month(.wide).day())
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                HStack(spacing: 16) {
                    VStack(spacing: 16) {
                        card(.tasks) { tasks }
                        card(.notes) { notes }
                    }
                    VStack(spacing: 16) {
                        card(.focus) { focus }
                        card(.convert) { Converter() }
                    }.frame(width: 278)
                }
            } else {
                switch selection {
                case .tasks: tasks
                case .notes: notes
                case .focus: focus
                case .convert: Converter().frame(maxWidth: 420).frame(maxWidth: .infinity)
                default: EmptyView()
                }
            }
        }.padding(24).frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .windowBackgroundColor))
        .onReceive(tick) { now in
            guard let deadline else { return }
            seconds = max(0, Int(ceil(deadline.timeIntervalSince(now))))
            if seconds == 0 { self.deadline = nil; NSSound.beep() }
        }
    }

    func card<V: View>(_ tool: Tool, @ViewBuilder content: () -> V) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Button { selection = tool } label: {
                HStack {
                    Image(systemName: tool.icon).foregroundStyle(.white).frame(width: 28,height: 28)
                        .background(tool.color.gradient, in: RoundedRectangle(cornerRadius: 8))
                    Text(tool.rawValue).font(.headline)
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(.secondary)
                }.contentShape(Rectangle())
            }.buttonStyle(.plain).help("Open " + tool.rawValue)
            content()
        }.padding(18).frame(maxWidth: .infinity,maxHeight: .infinity,alignment: .topLeading)
        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(.primary.opacity(0.08)))
    }

    func save() { UserDefaults.standard.set(try? JSONEncoder().encode(items), forKey:"items") }
    func add() {
        let title = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }
        items.insert(Item(title:title),at:0)
        draft = ""
        save()
    }
    var tasks: some View {
        VStack {
            HStack {
                TextField("New task",text:$draft).onSubmit(add)
                Button("Add", systemImage:"plus.circle.fill", action:add).labelStyle(.iconOnly)
                    .buttonStyle(.borderless).disabled(draft.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty)
            }
            if items.isEmpty {
                Label("All caught up", systemImage:"checkmark.circle").foregroundStyle(.secondary)
                    .frame(maxWidth:.infinity,maxHeight:.infinity)
            } else {
                ScrollView {
                    ForEach(items) { item in
                        HStack {
                            Button {
                                if let i = items.firstIndex(where: { $0.id == item.id }) { items[i].done.toggle(); save() }
                            } label: {
                                Label(item.title,systemImage:item.done ? "checkmark.circle.fill" : "circle")
                                    .strikethrough(item.done).multilineTextAlignment(.leading)
                            }.buttonStyle(.plain).accessibilityValue(item.done ? "Completed" : "Open")
                            Spacer()
                            Button("Delete task",systemImage:"trash") { items.removeAll { $0.id == item.id }; save() }
                                .labelStyle(.iconOnly).buttonStyle(.borderless)
                        }.padding(.vertical,5)
                        Divider()
                    }
                }
            }
        }
    }
    var notes: some View {
        TextEditor(text:$note).font(.body).scrollContentBackground(.hidden)
            .overlay(alignment:.topLeading) {
                if note.isEmpty { Text("Jot something down…").foregroundStyle(.secondary).padding(.leading,5).allowsHitTesting(false) }
            }.accessibilityLabel("Quick note")
    }
    var focus: some View {
        VStack(spacing: 12) {
            Picker("Minutes", selection:$minutes) {
                ForEach([5,15,25,50],id:\.self) { Text("\($0)m").tag($0) }
            }.labelsHidden().pickerStyle(.segmented).disabled(deadline != nil)
                .onChange(of:minutes) { seconds = minutes * 60 }
            Text(String(format:"%02d:%02d",seconds/60,seconds%60))
                .font(.system(size:selection == .today ? 40 : 84,weight:.medium,design:.rounded)).monospacedDigit()
            ProgressView(value:Double(minutes*60-seconds),total:Double(minutes*60)).tint(.indigo)
            HStack {
                Button(deadline == nil ? (seconds == minutes*60 || seconds == 0 ? "Start" : "Resume") : "Pause") {
                    if deadline != nil { deadline = nil }
                    else {
                        if seconds == 0 { seconds = minutes*60 }
                        deadline = Date().addingTimeInterval(Double(seconds))
                    }
                }.buttonStyle(.borderedProminent).tint(.indigo)
                Button("Reset") { deadline = nil; seconds = minutes*60 }
            }
        }.frame(maxWidth: 360).frame(maxWidth:.infinity,maxHeight:.infinity)
    }
}
