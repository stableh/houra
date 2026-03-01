import AppKit
import SwiftUI

@MainActor
protocol MiniPanelCoordinating: AnyObject {
    var isVisible: Bool { get }
    func show(viewModel: SessionViewModel, shape: MiniPanelShape)
    func hide()
}

@MainActor
final class MiniPanelCoordinator: MiniPanelCoordinating {
    private var panel: NSPanel?
    private var currentShape: MiniPanelShape = .square
    var isVisible: Bool { panel?.isVisible ?? false }

    func show(viewModel: SessionViewModel, shape: MiniPanelShape) {
        if panel == nil {
            currentShape = shape
            panel = buildPanel(viewModel: viewModel, shape: shape)
        } else if currentShape != shape, let panel {
            currentShape = shape
            resize(panel: panel, to: shape.panelSize)
        }

        panel?.contentViewController = NSHostingController(rootView: MiniPanelView(viewModel: viewModel, shape: shape))
        panel?.orderFrontRegardless()
    }

    func hide() {
        panel?.orderOut(nil)
    }

    private func buildPanel(viewModel: SessionViewModel, shape: MiniPanelShape) -> NSPanel {
        let size = shape.panelSize
        let panel = NSPanel(
            contentRect: NSRect(x: 160, y: 220, width: size.width, height: size.height),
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

        panel.contentViewController = NSHostingController(rootView: MiniPanelView(viewModel: viewModel, shape: shape))

        return panel
    }

    private func resize(panel: NSPanel, to size: CGSize) {
        let currentFrame = panel.frame
        let newFrame = NSRect(
            x: currentFrame.minX,
            y: currentFrame.maxY - size.height,
            width: size.width,
            height: size.height
        )
        panel.setFrame(newFrame, display: true, animate: false)
    }
}
