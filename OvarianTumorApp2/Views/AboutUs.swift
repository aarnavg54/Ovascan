import SwiftUI

// MARK: - About View
struct AboutUs: View {
    @Environment(\.dismiss) var dismiss
    @State private var appearContent = false
    @State private var rotateIcon = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    // Hero Icon
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.accentColor.opacity(0.3),
                                        Color.purple.opacity(0.2)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 120, height: 120)
                            .blur(radius: 20)
                        
                        Image(systemName: "heart.text.square.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 70)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.accentColor, Color.purple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .rotationEffect(.degrees(rotateIcon ? 5 : -5))
                            .animation(
                                Animation.easeInOut(duration: 2).repeatForever(autoreverses: true),
                                value: rotateIcon
                            )
                    }
                    .padding(.top, 20)
                    .opacity(appearContent ? 1 : 0)
                    .scaleEffect(appearContent ? 1 : 0.8)
                    .animation(.spring(response: 0.6, dampingFraction: 0.7), value: appearContent)
                    
                    VStack(spacing: 16) {
                        Text("About This App")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .opacity(appearContent ? 1 : 0)
                            .offset(y: appearContent ? 0 : 20)
                            .animation(.easeOut(duration: 0.6).delay(0.2), value: appearContent)
                        
                        Text("Advanced Medical Imaging Analysis")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .opacity(appearContent ? 1 : 0)
                            .animation(.easeOut(duration: 0.6).delay(0.3), value: appearContent)
                    }
                    
                    // Info Cards
                    VStack(spacing: 16) {
                        InfoCard(
                            icon: "cpu.fill",
                            title: "Machine Learning Powered",
                            description: "This application uses advanced machine learning-based segmentation to analyze ovarian tumor ultrasound and MRI images with clinical precision.",
                            delay: 0.4
                        )
                        .opacity(appearContent ? 1 : 0)
                        .offset(y: appearContent ? 0 : 20)
                        .animation(.easeOut(duration: 0.6).delay(0.4), value: appearContent)
                        
                        InfoCard(
                            icon: "person.crop.circle.badge.checkmark",
                            title: "Clinical Support Tool",
                            description: "Designed to help clinicians and researchers visualize tumor boundaries quickly and accurately, supporting better-informed medical decisions.",
                            delay: 0.5
                        )
                        .opacity(appearContent ? 1 : 0)
                        .offset(y: appearContent ? 0 : 20)
                        .animation(.easeOut(duration: 0.6).delay(0.5), value: appearContent)
                        
                        InfoCard(
                            icon: "exclamationmark.shield.fill",
                            title: "Important Notice",
                            description: "This tool is for research and educational purposes only. It is not intended to replace professional medical diagnosis or treatment decisions.",
                            delay: 0.6,
                            isWarning: true
                        )
                        .opacity(appearContent ? 1 : 0)
                        .offset(y: appearContent ? 0 : 20)
                        .animation(.easeOut(duration: 0.6).delay(0.6), value: appearContent)
                    }
                    .padding(.horizontal, 20)
                    
                    // Version Badge
                    HStack(spacing: 8) {
                        Image(systemName: "app.badge.fill")
                            .font(.caption)
                        Text("Version 1.0")
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(Color(.secondarySystemBackground))
                    )
                    .opacity(appearContent ? 1 : 0)
                    .animation(.easeOut(duration: 0.6).delay(0.7), value: appearContent)
                    
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 20)
            }
            .background(
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color.accentColor.opacity(0.03)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .onAppear {
                appearContent = true
                rotateIcon = true
            }
        }
    }
}

// MARK: - Info Card Component
struct InfoCard: View {
    let icon: String
    let title: String
    let description: String
    let delay: Double
    var isWarning: Bool = false
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        isWarning ?
                        LinearGradient(
                            colors: [Color.orange.opacity(0.2), Color.red.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) :
                        LinearGradient(
                            colors: [Color.accentColor.opacity(0.2), Color.blue.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 48, height: 48)
                
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(
                        isWarning ?
                        LinearGradient(
                            colors: [Color.orange, Color.red],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) :
                        LinearGradient(
                            colors: [Color.accentColor, Color.blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.primary)
                
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(
                    color: isWarning ? Color.orange.opacity(0.1) : Color.accentColor.opacity(0.1),
                    radius: 12,
                    y: 6
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    isWarning ?
                    LinearGradient(
                        colors: [Color.orange.opacity(0.3), Color.red.opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ) :
                    LinearGradient(
                        colors: [Color.accentColor.opacity(0.3), Color.blue.opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
    }
}
