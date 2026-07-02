import SwiftUI

struct RetroApplicationWindow<Content: View>: View {
    let app: RetroComputerApp
    let onClose: () -> Void
    let content: Content

    init(app: RetroComputerApp, onClose: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.app = app
        self.onClose = onClose
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            titleBar

            HStack(spacing: 12) {
                Text("File")
                Text("View")
                Text("Tools")
                Text("Help")
                Spacer()
            }
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(Color(red: 0.18, green: 0.18, blue: 0.20))
            .padding(.horizontal, 8)
            .frame(height: 24)
            .background(Color(red: 0.82, green: 0.83, blue: 0.84))
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Color.black.opacity(0.22))
                    .frame(height: 1)
            }

            ScrollView {
                content
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            .background(Color(red: 0.91, green: 0.91, blue: 0.88))
        }
        .background(Color(red: 0.91, green: 0.91, blue: 0.88))
        .overlay(Rectangle().stroke(Color(red: 0.03, green: 0.09, blue: 0.25), lineWidth: 2))
        .shadow(color: .black.opacity(0.42), radius: 0, x: 5, y: 5)
    }

    private var titleBar: some View {
        HStack(spacing: 6) {
            Image(systemName: app.symbolName)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.white)

            Text(app.rawValue)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(.white)
                .lineLimit(1)

            Spacer()

            WindowControl(symbol: "minus", color: Color(red: 0.78, green: 0.82, blue: 0.95), accessibilityLabel: "Decorative minimize control") {}
            WindowControl(symbol: "square", color: Color(red: 0.78, green: 0.82, blue: 0.95), accessibilityLabel: "Decorative maximize control") {}
            WindowControl(symbol: "xmark", color: Color(red: 0.88, green: 0.20, blue: 0.16), accessibilityLabel: "Close \(app.rawValue) application", action: onClose)
        }
        .padding(.leading, 8)
        .padding(.trailing, 5)
        .frame(height: 28)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.10, green: 0.39, blue: 0.94),
                    Color(red: 0.03, green: 0.16, blue: 0.60)
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
    }
}

private struct WindowControl: View {
    let symbol: String
    let color: Color
    let accessibilityLabel: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 8, weight: .black))
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(color, in: RoundedRectangle(cornerRadius: 3, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .stroke(Color.white.opacity(0.72), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}
