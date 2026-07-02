import SwiftUI

struct RetroDesktopView: View {
    let onShutDown: () -> Void

    @State private var activeApp: RetroComputerApp?
    @State private var isStartMenuVisible = false

    var body: some View {
        GeometryReader { proxy in
            let desktopSize = proxy.size
            let taskbarHeight = min(max(desktopSize.height * 0.08, 32), 42)

            ZStack(alignment: .bottomLeading) {
                RetroWallpaper()
                    .contentShape(Rectangle())
                    .onTapGesture {
                        isStartMenuVisible = false
                    }

                desktopShortcuts(for: desktopSize)
                    .padding(.top, 14)
                    .padding(.leading, 14)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

                if let activeApp {
                    RetroApplicationWindow(app: activeApp) {
                        self.activeApp = nil
                    } content: {
                        appContent(for: activeApp)
                    }
                    .frame(
                        width: appWindowSize(for: desktopSize, taskbarHeight: taskbarHeight).width,
                        height: appWindowSize(for: desktopSize, taskbarHeight: taskbarHeight).height
                    )
                    .position(
                        x: desktopSize.width * 0.56,
                        y: max(desktopSize.height * 0.48, 140)
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
                }

                if isStartMenuVisible {
                    StartMenu(
                        onOpenApp: { app in
                            activeApp = app
                            isStartMenuVisible = false
                        },
                        onShutDown: onShutDown
                    )
                    .frame(width: min(190, desktopSize.width * 0.54))
                    .padding(.leading, 6)
                    .padding(.bottom, taskbarHeight - 1)
                    .transition(.opacity.combined(with: .offset(y: 8)))
                    .zIndex(5)
                }

                RetroTaskbar(
                    activeApp: activeApp,
                    isStartMenuVisible: isStartMenuVisible,
                    onStartTapped: {
                        isStartMenuVisible.toggle()
                    }
                )
                .frame(height: taskbarHeight)
            }
            .animation(.easeInOut(duration: 0.15), value: activeApp)
            .animation(.easeInOut(duration: 0.15), value: isStartMenuVisible)
        }
    }

    private func desktopShortcuts(for size: CGSize) -> some View {
        let compact = size.width < 430
        let iconSize: CGFloat = compact ? 34 : 40
        let columns = size.width > 560 ? 2 : 1

        return LazyVGrid(
            columns: Array(repeating: GridItem(.fixed(compact ? 74 : 84), spacing: 8), count: columns),
            alignment: .leading,
            spacing: compact ? 8 : 12
        ) {
            ForEach(RetroComputerApp.allCases) { app in
                Button {
                    activeApp = app
                    isStartMenuVisible = false
                } label: {
                    DesktopShortcut(app: app, iconSize: iconSize)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(app.rawValue) shortcut")
            }
        }
    }

    private func appWindowSize(for size: CGSize, taskbarHeight: CGFloat) -> CGSize {
        CGSize(
            width: min(size.width * 0.74, max(size.width - 58, 180)),
            height: min(size.height * 0.66, max(size.height - taskbarHeight - 48, 180))
        )
    }

    @ViewBuilder
    private func appContent(for app: RetroComputerApp) -> some View {
        switch app {
        case .marketplace:
            MarketplacePreviewView()
        case .inventory:
            InventoryPreviewView()
        case .bank:
            BankPreviewView()
        }
    }
}

private struct DesktopShortcut: View {
    let app: RetroComputerApp
    let iconSize: CGFloat

    @State private var isPressed = false

    var body: some View {
        VStack(spacing: 5) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: app.tileColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(Color.white.opacity(0.45), lineWidth: 1)
                    )

                Image(systemName: app.symbolName)
                    .font(.system(size: iconSize * 0.48, weight: .bold))
                    .foregroundStyle(.white)
            }
            .frame(width: iconSize, height: iconSize)
            .scaleEffect(isPressed ? 0.94 : 1)

            Text(app.rawValue)
                .font(.system(size: iconSize < 38 ? 9 : 10, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .shadow(color: .black.opacity(0.9), radius: 1, x: 1, y: 1)
        }
        .frame(width: iconSize + 34, height: iconSize + 32)
        .background(isPressed ? Color.white.opacity(0.16) : Color.clear)
        .onLongPressGesture(minimumDuration: 0.01, maximumDistance: 18, pressing: { pressing in
            isPressed = pressing
        }, perform: {})
    }
}

private struct RetroWallpaper: View {
    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let height = proxy.size.height

            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.26, green: 0.66, blue: 0.98),
                        Color(red: 0.55, green: 0.82, blue: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .center
                )

                Cloud()
                    .fill(Color.white.opacity(0.88))
                    .frame(width: width * 0.23, height: height * 0.08)
                    .position(x: width * 0.72, y: height * 0.20)

                Cloud()
                    .fill(Color.white.opacity(0.72))
                    .frame(width: width * 0.18, height: height * 0.06)
                    .position(x: width * 0.38, y: height * 0.15)

                Hill(amplitude: 0.12, baseline: 0.58)
                    .fill(Color(red: 0.40, green: 0.76, blue: 0.24))

                Hill(amplitude: 0.10, baseline: 0.67)
                    .fill(Color(red: 0.18, green: 0.55, blue: 0.19))

                LinearGradient(
                    colors: [
                        Color.clear,
                        Color.black.opacity(0.10)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .frame(width: width, height: height)
        }
    }
}

private struct Cloud: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addEllipse(in: CGRect(x: rect.minX, y: rect.midY - rect.height * 0.28, width: rect.width * 0.42, height: rect.height * 0.42))
        path.addEllipse(in: CGRect(x: rect.minX + rect.width * 0.24, y: rect.minY, width: rect.width * 0.40, height: rect.height * 0.70))
        path.addEllipse(in: CGRect(x: rect.minX + rect.width * 0.50, y: rect.midY - rect.height * 0.34, width: rect.width * 0.45, height: rect.height * 0.50))
        path.addRect(CGRect(x: rect.minX + rect.width * 0.12, y: rect.midY - rect.height * 0.08, width: rect.width * 0.74, height: rect.height * 0.32))
        return path
    }
}

private struct Hill: Shape {
    let amplitude: CGFloat
    let baseline: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.height * baseline))
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.height * (baseline - 0.04)),
            control1: CGPoint(x: rect.width * 0.28, y: rect.height * (baseline - amplitude)),
            control2: CGPoint(x: rect.width * 0.66, y: rect.height * (baseline + amplitude * 0.4))
        )
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private struct RetroTaskbar: View {
    let activeApp: RetroComputerApp?
    let isStartMenuVisible: Bool
    let onStartTapped: () -> Void

    var body: some View {
        HStack(spacing: 7) {
            Button(action: onStartTapped) {
                HStack(spacing: 5) {
                    Image(systemName: "poweron")
                        .font(.system(size: 11, weight: .bold))
                    Text("Start")
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .frame(minHeight: 28)
                .background(
                    LinearGradient(
                        colors: [
                            Color(red: 0.28, green: 0.75, blue: 0.22),
                            Color(red: 0.07, green: 0.43, blue: 0.10)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    in: RoundedRectangle(cornerRadius: 7, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .stroke(Color.white.opacity(isStartMenuVisible ? 0.62 : 0.24), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Start button")

            if let activeApp {
                HStack(spacing: 5) {
                    Image(systemName: activeApp.symbolName)
                    Text(activeApp.rawValue)
                        .lineLimit(1)
                }
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 9)
                .frame(maxWidth: 150, minHeight: 25)
                .background(Color.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.white.opacity(0.25), lineWidth: 1))
            }

            Spacer(minLength: 4)

            HStack(spacing: 5) {
                Image(systemName: "speaker.wave.2.fill")
                Image(systemName: "wifi")
                Text("9:41 PM")
                    .font(.system(size: 10, weight: .semibold))
            }
            .foregroundStyle(.white.opacity(0.92))
            .font(.system(size: 10))
            .padding(.horizontal, 8)
            .frame(minHeight: 25)
            .background(Color.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
        }
        .padding(.horizontal, 6)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.13, green: 0.42, blue: 0.95),
                    Color(red: 0.05, green: 0.20, blue: 0.58)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.white.opacity(0.32))
                .frame(height: 1)
        }
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.black.opacity(0.38))
                .frame(height: 1)
        }
    }
}

private struct StartMenu: View {
    let onOpenApp: (RetroComputerApp) -> Void
    let onShutDown: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Dorm OS")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(
                    LinearGradient(
                        colors: [
                            Color(red: 0.13, green: 0.45, blue: 0.95),
                            Color(red: 0.04, green: 0.18, blue: 0.58)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            ForEach(RetroComputerApp.allCases) { app in
                Button {
                    onOpenApp(app)
                } label: {
                    StartMenuRow(icon: app.symbolName, title: app.rawValue)
                }
                .buttonStyle(.plain)
            }

            Divider()
                .background(Color.black.opacity(0.35))

            Button(action: onShutDown) {
                StartMenuRow(icon: "power", title: "Shut Down")
            }
            .buttonStyle(.plain)
        }
        .background(Color(red: 0.94, green: 0.94, blue: 0.88))
        .overlay(Rectangle().stroke(Color(red: 0.05, green: 0.16, blue: 0.44), lineWidth: 2))
        .shadow(color: .black.opacity(0.45), radius: 0, x: 4, y: 4)
    }
}

private struct StartMenuRow: View {
    let icon: String
    let title: String

    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color(red: 0.05, green: 0.20, blue: 0.62))
                .frame(width: 18)
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color(red: 0.10, green: 0.11, blue: 0.14))
            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}
