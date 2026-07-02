import SwiftUI

struct ComputerOverlayPreviewScreen: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isComputerVisible = true

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                ComputerPreviewBackground()
                    .blur(radius: isComputerVisible ? 8 : 0)
                    .overlay(Color.black.opacity(isComputerVisible ? 0.30 : 0.04))
                    .animation(animation, value: isComputerVisible)
                    .ignoresSafeArea()

                if isComputerVisible {
                    ComputerOverlayContainer(
                        onClose: {
                            setComputerVisible(false)
                        }
                    )
                    .frame(width: overlaySize(for: proxy.size).width, height: overlaySize(for: proxy.size).height)
                    .transition(overlayTransition)
                    .zIndex(1)
                } else {
                    Button {
                        setComputerVisible(true)
                    } label: {
                        Label("Show Computer", systemImage: "desktopcomputer")
                            .font(.headline)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 12)
                            .background(.ultraThinMaterial, in: Capsule())
                            .overlay(
                                Capsule()
                                    .stroke(Color.white.opacity(0.28), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.white)
                    .accessibilityLabel("Show Computer")
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }

    private var animation: Animation {
        if reduceMotion {
            .easeInOut(duration: 0.16)
        } else {
            .spring(response: 0.34, dampingFraction: 0.86, blendDuration: 0.08)
        }
    }

    private var overlayTransition: AnyTransition {
        if reduceMotion {
            .opacity
        } else {
            .asymmetric(
                insertion: .opacity
                    .combined(with: .scale(scale: 0.96, anchor: .center))
                    .combined(with: .offset(y: 18)),
                removal: .opacity
                    .combined(with: .scale(scale: 0.97, anchor: .center))
                    .combined(with: .offset(y: 16))
            )
        }
    }

    private func setComputerVisible(_ visible: Bool) {
        withAnimation(animation) {
            isComputerVisible = visible
        }
    }

    private func overlaySize(for availableSize: CGSize) -> CGSize {
        let isLandscape = availableSize.width > availableSize.height
        let isTablet = max(availableSize.width, availableSize.height) >= 900

        if isTablet {
            return CGSize(
                width: min(availableSize.width * 0.78, 850),
                height: min(availableSize.height * 0.78, 620)
            )
        }

        if isLandscape {
            return CGSize(
                width: availableSize.width * 0.86,
                height: availableSize.height * 0.82
            )
        }

        return CGSize(
            width: availableSize.width * 0.90,
            height: availableSize.height * 0.64
        )
    }
}

private struct ComputerPreviewBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.04, green: 0.07, blue: 0.10),
                    Color(red: 0.07, green: 0.11, blue: 0.16),
                    Color(red: 0.12, green: 0.12, blue: 0.14)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            GeometryReader { proxy in
                let width = proxy.size.width
                let height = proxy.size.height

                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.05))
                    .frame(width: width * 0.44, height: height * 0.18)
                    .rotationEffect(.degrees(-7))
                    .position(x: width * 0.24, y: height * 0.36)

                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.blue.opacity(0.07))
                    .frame(width: width * 0.34, height: height * 0.12)
                    .rotationEffect(.degrees(9))
                    .position(x: width * 0.76, y: height * 0.62)

                Rectangle()
                    .fill(Color.white.opacity(0.04))
                    .frame(width: width * 0.72, height: 2)
                    .position(x: width * 0.5, y: height * 0.78)
            }
        }
    }
}
