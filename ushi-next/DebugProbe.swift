//
//  DebugProbe.swift
//  UshiNext
//
//  Только для отладочной сборки: проверка интерфейса без участия человека.
//  Команды приходят распределённым уведомлением com.icemac.UshiNext.debug
//  (object — строка):
//    open:<uuid>   — открыть запись
//    scroll:<y>    — прокрутить главную прокрутку окна к y
//    snapshot      — снять окно Ushi в /tmp/ushi-debug.png
//  В релизной сборке этого файла нет.
//

#if DEBUG
import AppKit

extension Notification.Name {
    static let ushiDebugOpenRecording = Notification.Name("ushiDebugOpenRecording")
}

@MainActor
enum DebugProbe {
    static func install() {
        DistributedNotificationCenter.default().addObserver(
            forName: Notification.Name("com.icemac.UshiNext.debug"), object: nil, queue: .main
        ) { note in
            guard let command = note.object as? String else { return }
            MainActor.assumeIsolated { handle(command) }
        }
    }

    private static func handle(_ command: String) {
        if command.hasPrefix("open:"), let id = UUID(uuidString: String(command.dropFirst(5))) {
            NotificationCenter.default.post(name: .ushiDebugOpenRecording, object: id)
        } else if command.hasPrefix("scroll:"), let y = Double(command.dropFirst(7)) {
            guard let scroll = mainScrollView() else { return }
            scroll.contentView.scroll(to: NSPoint(x: 0, y: y))
            scroll.reflectScrolledClipView(scroll.contentView)
        } else if command == "snapshot" {
            snapshot()
        }
    }

    private static var mainWindow: NSWindow? {
        NSApp.windows.filter { $0.isVisible && $0.frame.width > 400 }.max { $0.frame.width < $1.frame.width }
    }

    /// Самая высокая прокрутка в окне — содержимое текущего экрана.
    private static func mainScrollView() -> NSScrollView? {
        guard let root = mainWindow?.contentView?.superview else { return nil }
        var found: [NSScrollView] = []
        func walk(_ v: NSView) {
            if let s = v as? NSScrollView { found.append(s) }
            v.subviews.forEach(walk)
        }
        walk(root)
        // Видимые и широкие (не боковая панель), из них — с самым длинным содержимым.
        let visible = found.filter { !$0.isHiddenOrHasHiddenAncestor && $0.frame.width > 400 }
        return visible.max { ($0.documentView?.frame.height ?? 0) < ($1.documentView?.frame.height ?? 0) }
    }

    private static func snapshot() {
        guard let frame = mainWindow?.contentView?.superview,
              let rep = frame.bitmapImageRepForCachingDisplay(in: frame.bounds) else { return }
        frame.cacheDisplay(in: frame.bounds, to: rep)
        try? rep.representation(using: .png, properties: [:])?
            .write(to: URL(fileURLWithPath: "/tmp/ushi-debug.png"))
    }
}
#endif
