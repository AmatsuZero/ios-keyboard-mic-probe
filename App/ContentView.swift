import SwiftUI

struct ContentView: View {
    private static let groupID = "group.com.amatsuzero.KeyboardMicProbe"
    private static let logName = "probe.jsonl"

    @State private var logs = ""

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                Text("键盘内 WKWebView 麦克风探针")
                    .font(.title2)

                Text("""
                1. 设置 > 通用 > 键盘 > 键盘 > 添加新键盘，启用 “Mic Probe”，并打开“允许完全访问”。
                2. 打开备忘录等输入框，切到 Mic Probe 键盘，点 “Start Mic”。
                3. 回到本页刷新日志，点“复制日志”导出。
                """)
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                HStack {
                    Button("刷新日志") { logs = Self.readLog() }
                    Button("复制日志") { UIPasteboard.general.string = logs }
                    Button("清空日志") {
                        Self.clearLog()
                        logs = ""
                    }
                }

                ScrollView {
                    Text(logs.isEmpty ? "（暂无日志）" : logs)
                        .font(.system(size: 11, design: .monospaced))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding()
            .navigationTitle("Mic Probe")
            .onAppear { logs = Self.readLog() }
        }
    }

    private static func logURL() -> URL? {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: groupID)?
            .appendingPathComponent(logName)
    }

    private static func readLog() -> String {
        guard let url = logURL(),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return "" }
        return text
    }

    private static func clearLog() {
        guard let url = logURL() else { return }
        try? "".write(to: url, atomically: true, encoding: .utf8)
    }
}
