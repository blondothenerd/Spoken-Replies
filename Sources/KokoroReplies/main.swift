import AppKit
import AVFoundation
import KokoroTTS

@MainActor
final class VoiceBridge: NSObject, NSApplicationDelegate, NSWindowDelegate {
    var tts: KokoroTTS?
    let engine = AVAudioEngine()
    let player = AVAudioPlayerNode()
    var speechTask: Task<Void, Never>?
    var engineReady = false
    let picker = NSPopUpButton(frame: NSRect(x: 20, y: 80, width: 420, height: 25))
    let status = NSTextField(labelWithString: "Ready")
    var window: NSWindow!
    var compact: NSPanel!
    let input = NSTextField(frame: NSRect(x: 20, y: 40, width: 300, height: 30))
    var timer: Timer?
    var busy = false
    var last = ""
    var misses = 0
    func applicationDidFinishLaunching(_ notification: Notification) {
        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 460, height: 170), styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
        window.title = "Spoken Replies"
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.center()
        let view = window.contentView!
        let label = NSTextField(labelWithString: "Kokoro Heart. Local text handoff; no screen capture.")
        label.frame = NSRect(x: 20, y: 120, width: 420, height: 22)
        view.addSubview(label)
        picker.addItem(withTitle: "Kokoro Heart")
        view.addSubview(picker)
        input.target = self
        input.action = #selector(submit)
        view.addSubview(input)
        let button = NSButton(title: "Speak", target: self, action: #selector(submit))
        button.frame = NSRect(x: 330, y: 40, width: 100, height: 30)
        view.addSubview(button)
        window.makeFirstResponder(input)
        status.frame = NSRect(x: 20, y: 10, width: 420, height: 22)
        view.addSubview(status)
        makeCompact()
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }

    func makeCompact() {
        let f = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 800, height: 600)
        compact = NSPanel(contentRect: NSRect(x: f.midX + 100, y: f.maxY - 58, width: 42, height: 42), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        compact.isOpaque = false
        compact.backgroundColor = .clear
        compact.hasShadow = true
        compact.level = .floating
        compact.hidesOnDeactivate = false
        compact.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        compact.isReleasedWhenClosed = false
        let button = NSButton(frame: NSRect(x: 0, y: 0, width: 42, height: 42))
        button.image = NSApp.applicationIconImage
        button.imageScaling = .scaleProportionallyUpOrDown
        button.isBordered = false
        button.toolTip = "Open Spoken Replies"
        button.target = self
        button.action = #selector(showInput)
        compact.contentView?.addSubview(button)
        compact.orderFrontRegardless()
    }
    @objc func showInput() {
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        window.makeFirstResponder(input)
    }
    func windowShouldClose(_ sender: NSWindow) -> Bool {
        sender.orderOut(nil)
        return false
    }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showInput()
        return true
    }
    func speak(_ message: String) {
        speechTask?.cancel()
        player.stop()
        speechTask = Task { @MainActor in
            do {
                status.stringValue = "Preparing voice..."
                if tts == nil { tts = try await KokoroTTS.load(resources: .huggingFace()) }
                guard !Task.isCancelled, let tts else { return }
                let audio = try await tts.synthesize(message, voice: .afHeart)
                guard !Task.isCancelled else { return }
                let buffer = try audio.makePCMBuffer()
                if !engineReady {
                    engine.attach(player)
                    engine.connect(player, to: engine.mainMixerNode, format: buffer.format)
                    engineReady = true
                }
                if !engine.isRunning { try engine.start() }
                player.scheduleBuffer(buffer, completionHandler: nil)
                player.play()
                status.stringValue = timer == nil ? "Ready" : "Listening locally"
            } catch {
                if !Task.isCancelled { status.stringValue = "Voice error: \(error.localizedDescription)" }
            }
        }
    }
    @objc func submit() {
        let message = input.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !message.isEmpty else { return }
        input.stringValue = ""
        window.orderOut(nil)
        speak(message)
    }
}

MainActor.assumeIsolated {
    let app = NSApplication.shared
    let delegate = VoiceBridge()
    app.delegate = delegate
    app.setActivationPolicy(.regular)
    app.run()
}
