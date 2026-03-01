import AppKit
import SwiftUI

@MainActor
protocol MiniPanelCoordinating: AnyObject {
    func show(viewModel: SessionViewModel)
    func hide()
}

@MainActor
final class MiniPanelCoordinator: MiniPanelCoordinating {
    private var panel: NSPanel?
    private let panelSize = NSSize(width: 280, height: 280)

    func show(viewModel: SessionViewModel) {
        if panel == nil {
            panel = buildPanel(viewModel: viewModel)
        }

        panel?.contentViewController = NSHostingController(rootView: MiniPanelView(viewModel: viewModel))
        panel?.makeKeyAndOrderFront(nil)
        panel?.orderFrontRegardless()
    }

    func hide() {
        panel?.orderOut(nil)
    }

    private func buildPanel(viewModel: SessionViewModel) -> NSPanel {
        let panel = NSPanel(
            contentRect: NSRect(x: 160, y: 220, width: panelSize.width, height: panelSize.height),
            styleMask: [.nonactivatingPanel, .borderless],
            backing: .buffered,
            defer: false
        )

        panel.isMovableByWindowBackground = true
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = true
        panel.hidesOnDeactivate = false

        panel.contentViewController = NSHostingController(rootView: MiniPanelView(viewModel: viewModel))

        return panel
    }
}
