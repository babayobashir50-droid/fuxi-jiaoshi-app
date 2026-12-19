import SwiftUI

@main
struct FuXiJiaoShiApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct Lesson: Identifiable {
    let id = UUID()
    let subject: String
    let start: String
    let end: String
}

let lessons: [Lesson] = [
    Lesson(subject: "数学", start: "12:00", end: "12:40"),
    Lesson(subject: "数学", start: "12:50", end: "13:30"),
    Lesson(subject: "数学", start: "13:40", end: "14:20"),
    Lesson(subject: "数学", start: "14:30", end: "15:10"),
    Lesson(subject: "英语", start: "15:20", end: "16:00"),
    Lesson(subject: "英语", start: "16:10", end: "16:50"),
    Lesson(subject: "英语", start: "17:00", end: "17:40"),
    Lesson(subject: "语文", start: "19:00", end: "19:40"),
    Lesson(subject: "语文", start: "19:50", end: "20:30"),
    Lesson(subject: "政治", start: "20:40", end: "21:20"),
    Lesson(subject: "政治", start: "21:30", end: "22:10"),
    Lesson(subject: "历史", start: "22:20", end: "23:00"),
    Lesson(subject: "历史", start: "23:10", end: "23:50"),
]

func minutes(_ s: String) -> Int {
    let p = s.split(separator: ":").compactMap { Int($0) }
    return p.count == 2 ? p[0] * 60 + p[1] : 0
}

struct ContentView: View {
    var body: some View {
        TabView {
            ClassroomView()
                .tabItem { Label("教室", systemImage: "building.columns") }
            TimelineView()
                .tabItem { Label("时间轴", systemImage: "arrow.left.and.right") }
            ScheduleView()
                .tabItem { Label("课表", systemImage: "list.bullet") }
        }
    }
}

struct ClassroomView: View {
    @State private var now = Date()
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var status: (title: String, detail: String) {
        let cal = Calendar.current
        let cur = cal.component(.hour, from: now) * 60 + cal.component(.minute, from: now)
        for l in lessons where cur >= minutes(l.start) && cur < minutes(l.end) {
            return ("\(l.subject)课", "下课还有 \(minutes(l.end) - cur) 分钟")
        }
        for l in lessons where cur < minutes(l.start) {
            return ("课间休息", "下一节 \(l.subject) \(l.start) 开始")
        }
        return ("放学了", "今天的课上完了")
    }

    var daysLeft: Int {
        let cal = Calendar.current
        var c = DateComponents(); c.year = 2026; c.month = 12; c.day = 21
        guard let exam = cal.date(from: c) else { return 0 }
        return max(0, cal.dateComponents([.day], from: cal.startOfDay(for: now), to: exam).day ?? 0)
    }

    var body: some View {
        ZStack {
            Color(red: 0.93, green: 0.90, blue: 0.82).ignoresSafeArea()
            VStack(spacing: 24) {
                Text("好好学习 天天向上")
                    .font(.headline).foregroundColor(.red)
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(red: 0.13, green: 0.28, blue: 0.22))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.brown, lineWidth: 10))
                    VStack(spacing: 16) {
                        Text(status.title)
                            .font(.system(size: 52, weight: .bold)).foregroundColor(.white)
                        Text(status.detail)
                            .font(.title3).foregroundColor(.white.opacity(0.85))
                        Text(now, style: .time)
                            .font(.title2).foregroundColor(.yellow)
                    }.padding(32)
                }
                .frame(height: 320).padding(.horizontal, 20)
                Text("成都一诊还有 \(daysLeft) 天")
                    .font(.title2.bold())
                Spacer()
            }.padding(.top, 40)
        }
        .onReceive(timer) { now = $0 }
    }
}

struct TimelineView: View {
    let events: [(String, String)] = [
        ("约前2070", "夏朝建立"), ("前1046", "武王伐纣"), ("前770", "春秋开始"),
        ("前221", "秦统一"), ("前202", "西汉建立"), ("9", "王莽改制"),
        ("25", "东汉建立"), ("220", "三国鼎立"), ("589", "隋统一"),
        ("618", "唐朝建立"), ("755", "安史之乱"), ("960", "北宋建立"),
        ("1271", "元朝建立"), ("1368", "明朝建立"), ("1644", "清朝入关"),
        ("1840", "鸦片战争"), ("1894", "甲午战争"), ("1911", "辛亥革命"),
        ("1919", "五四运动"), ("1921", "中共成立"), ("1937", "全面抗战"),
        ("1949", "新中国成立"), ("1978", "改革开放"),
    ]
    var body: some View {
        VStack(alignment: .leading) {
            Text("中国史时间轴").font(.largeTitle.bold()).padding()
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 0) {
                    ForEach(Array(events.enumerated()), id: \.offset) { i, e in
                        VStack(spacing: 8) {
                            Text(e.0).font(.caption.bold())
                            Circle().fill(Color.red).frame(width: 14, height: 14)
                            Text(e.1).font(.subheadline)
                                .frame(width: 90).multilineTextAlignment(.center)
                        }
                        if i < events.count - 1 {
                            Rectangle().fill(Color.gray).frame(width: 60, height: 3).padding(.top, 28)
                        }
                    }
                }.padding()
            }
            Spacer()
        }
    }
}

struct ScheduleView: View {
    var body: some View {
        NavigationView {
            List(lessons) { l in
                HStack {
                    Text(l.subject).font(.headline)
                    Spacer()
                    Text("\(l.start) – \(l.end)").foregroundColor(.secondary)
                }
            }
            .navigationTitle("今日课表")
        }
    }
}
