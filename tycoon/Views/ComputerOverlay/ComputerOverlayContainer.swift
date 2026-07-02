import SwiftUI

struct ComputerOverlayContainer: View {
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "desktopcomputer")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.92))

                Text("Dorm Room Computer")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.94))

                Spacer()

                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .bold))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(.white.opacity(0.92))
                .accessibilityLabel("Close computer overlay")
            }
            .frame(height: 44)
            .padding(.horizontal, 12)

            RetroDesktopView(onShutDown: onClose)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .stroke(Color.black.opacity(0.65), lineWidth: 2)
                )
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
        }
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(.ultraThinMaterial)
        )
        .overlay(alignment: .top) {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(Color.white.opacity(0.42), lineWidth: 1)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(Color.white.opacity(0.30))
                        .frame(height: 1)
                        .padding(.horizontal, 24)
                        .padding(.top, 1)
                }
        }
        .shadow(color: .black.opacity(0.42), radius: 28, x: 0, y: 18)
    }
}
