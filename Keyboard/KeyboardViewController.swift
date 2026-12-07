import UIKit
import WebKit
import os

final class KeyboardViewController: UIInputViewController, WKScriptMessageHandler {
    private static let groupID = "group.com.amatsuzero.KeyboardMicProbe"
    private static let logger = OSLog(subsystem: "com.amatsuzero.KeyboardMicProbe", category: "probe")

    private let logURL = FileManager.default
        .containerURL(forSecurityApplicationGroupIdentifier: groupID)?
        .appendingPathComponent("probe.jsonl")

    private var webView: WKWebView!

    override func viewDidLoad() {
        super.viewDidLoad()

        let toolbar = UIStackView()
        toolbar.translatesAutoresizingMaskIntoConstraints = false
        toolbar.axis = .horizontal
        toolbar.distribution = .equalSpacing
        let next = UIButton(type: .system)
        next.setTitle("Next ⌨︎", for: .normal)
        next.addTarget(self, action: #selector(showNextKeyboard(_:with:)), for: .touchUpInside)
        toolbar.addArrangedSubview(next)
        view.addSubview(toolbar)

        let config = WKWebViewConfiguration()
        config.userContentController.add(self, name: "probe")
        config.allowsInlineMediaPlayback = true
        webView = WKWebView(frame: .zero, configuration: config)
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)

        NSLayoutConstraint.activate([
            toolbar.topAnchor.constraint(equalTo: view.topAnchor, constant: 2),
            toolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            toolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            webView.topAnchor.constraint(equalTo: toolbar.bottomAnchor, constant: 2),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        let html = Bundle.main.url(forResource: "probe", withExtension: "html")
            .flatMap { try? String(contentsOf: $0, encoding: .utf8) }
            ?? "<html><body>probe.html missing</body></html>"
        // A https base URL gives the in-memory document a secure context,
        // which getUserMedia requires, without needing a network fetch.
        webView.loadHTMLString(html, baseURL: URL(string: "https://keyboardmicprobe.local/"))

        log("keyboard.ready", [
            "hasFullAccess": hasFullAccess,
            "os": UIDevice.current.systemVersion,
            "model": UIDevice.current.model,
        ])
    }

    @objc private func showNextKeyboard(_ sender: UIButton, with event: UIEvent) {
        handleInputModeList(from: view, with: event)
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let body = message.body as? String,
              let data = body.data(using: .utf8),
              let obj = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
              let event = obj["event"] as? String else {
            log("js.unparsed", ["body": String(describing: message.body)])
            return
        }

        var detail = (obj["detail"] as? [String: Any]) ?? [:]
        if let jsTs = obj["ts"] { detail["jsTs"] = jsTs }

        if event == "insert.request", let text = detail["text"] as? String {
            textDocumentProxy.insertText(text)
            log("insert.done", ["length": text.count])
            return
        }

        log(event, detail)
    }

    private func log(_ event: String, _ detail: [String: Any]) {
        var fields: [String: Any] = [
            "event": event,
            "ts": ISO8601DateFormatter().string(from: Date()),
        ]
        for (key, value) in detail { fields[key] = value }

        let line: String
        if let data = try? JSONSerialization.data(withJSONObject: fields, options: [.sortedKeys]),
           let text = String(data: data, encoding: .utf8) {
            line = text
        } else {
            line = "{\"event\":\"\(event)\"}"
        }

        os_log("%{public}s", log: Self.logger, type: .info, line)

        guard let url = logURL else { return }
        if !FileManager.default.fileExists(atPath: url.path) {
            try? "".write(to: url, atomically: true, encoding: .utf8)
        }
        guard let handle = try? FileHandle(forWritingTo: url) else { return }
        defer { try? handle.close() }
        handle.seekToEndOfFile()
        if let data = (line + "\n").data(using: .utf8) {
            try? handle.write(contentsOf: data)
        }
    }
}
