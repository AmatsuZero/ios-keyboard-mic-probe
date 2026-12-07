import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                Text("键盘内 WKWebView 麦克风探针")
                    .font(.title2)

                Text("""
                1. 设置 > 通用 > 键盘 > 键盘 > 添加新键盘，启用 “Mic Probe”，并打开“允许完全访问”。
                2. 打开备忘录等输入框，切到 Mic Probe 键盘，点 “Start Mic”，允许麦克风，说几秒后点 “Stop”。
                3. 键盘页面上的事件列表即实验记录；也可以用 sysdiagnose 抓取 os_log（subsystem: com.amatsuzero.KeyboardMicProbe，category: probe）。
                """)
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                Spacer()
            }
            .padding()
            .navigationTitle("Mic Probe")
        }
    }
}
