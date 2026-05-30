import SwiftUI

struct PrimaryButton: View {
    let title: String
    var icon: String? = nil
    var role: ButtonRole? = nil
    let action: () -> Void
    var disabled: Bool = false

    @State private var pressed = false
    @State private var appear = false

    var body: some View {
        Button(action: action) {
            HStack {
                if let icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                (role == .destructive ?
                 Color.red.opacity(disabled ? 0.3 : 0.9) :
                 Color.accentColor.opacity(disabled ? 0.3 : 0.9))
            )
            .foregroundColor(.white)
            .cornerRadius(14)
            .scaleEffect(pressed ? 0.95 : 1)
            .shadow(color: Color.black.opacity(0.15), radius: 6, y: 3)
        }
        .disabled(disabled)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
                        pressed = true
                    }
                }
                .onEnded { _ in
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
                        pressed = false
                    }
                }
        )
        .onAppear {
            withAnimation(.easeOut(duration: 0.3)) {
                appear = true
            }
        }
    }
}
