import SwiftUI

struct MiniPanelView: View {
    @ObservedObject var viewModel: SessionViewModel
    let shape: MiniPanelShape

    var body: some View {
        Surface(
            useMaterial: false,
            contentPadding: HouraSpacing.space8,
            backgroundOpacity: viewModel.miniPanelContentOpacity
        ) {
            Group {
                if viewModel.state == .finished {
                    finishedContent
                } else {
                    sessionContent
                }
            }
            .opacity(viewModel.miniPanelContentOpacity)
        }
        .frame(width: shape.panelSize.width, height: shape.panelSize.height)
    }

    private var sessionContent: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: HouraSpacing.space8) {
                TimerDisplay(
                    mode: viewModel.sessionMode,
                    seconds: viewModel.remainingSeconds,
                    style: viewModel.timerDisplayStyle,
                    progress: viewModel.timerProgress,
                    ringDiameter: shape == .wide ? 74 : 92
                )
                    .frame(maxWidth: .infinity, alignment: .center)

                if !viewModel.activeGoal.isEmpty {
                    Text(viewModel.activeGoal)
                        .font(HouraTypography.body)
                        .foregroundStyle(HouraColor.textSecondary)
                        .lineLimit(1)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, alignment: .center)
                }

                if let stateBadgeText = viewModel.stateBadgeText {
                    Text(stateBadgeText)
                        .font(HouraTypography.caption)
                        .foregroundStyle(HouraColor.accentMuted)
                        .frame(maxWidth: .infinity, alignment: .center)
                }

                HStack(spacing: HouraSpacing.space8) {
                    if viewModel.state == .running {
                        iconControlButton(
                            systemName: "pause.fill",
                            accessibilityLabel: "Pause session"
                        ) {
                            viewModel.pauseSession()
                        }
                    }

                    if viewModel.state == .paused {
                        iconControlButton(
                            systemName: "play.fill",
                            accessibilityLabel: "Resume session"
                        ) {
                            viewModel.resumeSession()
                        }
                    }

                    iconControlButton(
                        systemName: "stop.fill",
                        tint: HouraColor.danger,
                        stroke: HouraColor.danger.opacity(0.5),
                        accessibilityLabel: "End session"
                    ) {
                        viewModel.endSession()
                    }
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

            Button {
                viewModel.hideMiniPanel()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(HouraColor.textTertiary)
                    .padding(HouraSpacing.space4)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, HouraSpacing.space2)
            .accessibilityLabel("Close mini panel")
        }
    }

    private var finishedContent: some View {
        ZStack(alignment: .topTrailing) {
            if let animationKind = viewModel.finishedAnimationKind {
                LottieAnimationView(kind: animationKind)
                    .id(viewModel.finishedAnimationReplayID)
                    .padding(HouraSpacing.space4)
            }

            Button {
                viewModel.dismissFinishedState()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(HouraColor.textTertiary)
                    .padding(HouraSpacing.space4)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, HouraSpacing.space2)
            .accessibilityLabel("Close finished panel")
        }
    }

    private func iconControlButton(
        systemName: String,
        tint: Color = HouraColor.textSecondary,
        stroke: Color = HouraColor.strokeSoft,
        accessibilityLabel: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 36, height: 32, alignment: .center)
                .background(HouraColor.bgBase)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(stroke, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}
