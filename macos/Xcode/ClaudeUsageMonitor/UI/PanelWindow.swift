// The borderless, non-activating floating window that hosts the panel view.

import AppKit

final class PanelWindow: NSPanel {
    let panelView: PanelView
    private let settings: Settings

    init(settings: Settings, view: PanelView) {
        self.settings = settings
        self.panelView = view
        super.init(contentRect: NSRect(origin: .zero, size: view.frame.size),
                   styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isFloatingPanel = true
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false                  // the view draws its own soft shadow
        hidesOnDeactivate = false
        isMovableByWindowBackground = false
        isReleasedWhenClosed = false
        animationBehavior = .none
        collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        title = AppInfo.name
        contentView = view
        view.onSizeChanged = { [weak self] size in self?.resize(to: size) }
        applySettings(initial: true)
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    func applySettings(initial: Bool = false) {
        level = settings.alwaysOnTop ? .floating : .normal
        ignoresMouseEvents = settings.clickThrough
        alphaValue = CGFloat(settings.opacity)
        panelView.applySettings()
        if initial { restorePosition() }
    }

    /// Keep the top-left corner where it is when the content grows or shrinks.
    private func resize(to size: NSSize) {
        var f = frame
        let topLeft = NSPoint(x: f.minX, y: f.maxY)
        f.size = size
        f.origin = NSPoint(x: topLeft.x, y: topLeft.y - size.height)
        setFrame(f, display: true)
    }

    func restorePosition() {
        if settings.positionSaved {
            let origin = NSPoint(x: settings.posX, y: settings.posY)
            let center = NSPoint(x: origin.x + frame.width / 2, y: origin.y + frame.height / 2)
            if NSScreen.screens.contains(where: { $0.frame.contains(center) }) {
                setFrameOrigin(origin)
                return
            }
        }
        defaultPosition()
    }

    /// Top-right corner of the main screen (the shadow margin hangs over the edge).
    func defaultPosition() {
        guard let scr = NSScreen.main else { return }
        let a = scr.visibleFrame
        setFrameOrigin(NSPoint(x: a.maxX - frame.width + shadowMargin - 8, y: a.maxY - frame.height + shadowMargin - 24))
    }

    /// The display in use: under the pointer for a click on the menu bar icon, otherwise the display of the
    /// frontmost app's front window (Alfred, Raycast or a script sent the command), falling back to the pointer.
    static func activeScreen(useMouse: Bool) -> NSScreen? {
        let mouse = NSEvent.mouseLocation
        let underPointer = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) }
        if useMouse { return underPointer }
        if let pid = NSWorkspace.shared.frontmostApplication?.processIdentifier,
           let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]],
           let info = list.first(where: { ($0[kCGWindowOwnerPID as String] as? pid_t) == pid && ($0[kCGWindowLayer as String] as? Int) == 0 }),
           let dict = info[kCGWindowBounds as String] as? NSDictionary,
           let cg = CGRect(dictionaryRepresentation: dict),
           let primary = NSScreen.screens.first {
            // CoreGraphics measures from the top of the primary display, AppKit from its bottom
            let rect = NSRect(x: cg.minX, y: primary.frame.maxY - cg.maxY, width: cg.width, height: cg.height)
            if let best = largestOverlap(with: rect) { return best }
        }
        return underPointer
    }

    private static func largestOverlap(with rect: NSRect) -> NSScreen? {
        var best: NSScreen?, bestArea: CGFloat = 0
        for s in NSScreen.screens {
            let i = s.frame.intersection(rect)
            if !i.isNull, i.width * i.height > bestArea { best = s; bestArea = i.width * i.height }
        }
        return best
    }

    /// Moves the panel to `target`, keeping its distance from the nearest corner of the display it is on now.
    func move(to target: NSScreen) {
        guard let current = PanelWindow.largestOverlap(with: frame), current != target else { return }
        let c = current.visibleFrame, t = target.visibleFrame
        let fromLeft = frame.minX - c.minX, fromRight = c.maxX - frame.maxX
        let fromBottom = frame.minY - c.minY, fromTop = c.maxY - frame.maxY
        var x = fromRight < fromLeft ? t.maxX - fromRight - frame.width : t.minX + fromLeft
        var y = fromTop < fromBottom ? t.maxY - fromTop - frame.height : t.minY + fromBottom
        x = min(max(x, t.minX - shadowMargin), t.maxX - frame.width + shadowMargin)
        y = min(max(y, t.minY - shadowMargin), t.maxY - frame.height + shadowMargin)
        setFrameOrigin(NSPoint(x: x, y: y))
    }

    func savePosition() {
        settings.posX = frame.origin.x
        settings.posY = frame.origin.y
        settings.positionSaved = true
    }
}
