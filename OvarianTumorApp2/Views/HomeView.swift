import SwiftUI

// -------------------------------------------------------
// MARK: - REFINED HOME VIEW
// -------------------------------------------------------

struct HomeView: View {
    
    @EnvironmentObject var vm: SegmentationViewModel
    @State private var showSegmentation = false
    @State private var showAbout = false
    
    @State private var showResources = false
    @State private var showGlossary = false
    
    // Animation states - only for entrance
    @State private var appearHeader = false
    @State private var appearContent = false
    
    let stats = [
        ("Accuracy", "91.6%"),
        ("Speed", "< 2s"),
        ("Images", "1.5K+")
    ]
    
    var body: some View {
        ZStack {
            // MARK: - Static Background
            StaticBackground()
            
            ScrollView {
                VStack(spacing: 50) {
                    
                    // MARK: - Clean Header
                    VStack(spacing: 24) {
                        // Icon with gentle glow
                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [
                                            Color.blue.opacity(0.2),
                                            Color.cyan.opacity(0.15),
                                            Color.clear
                                        ],
                                        center: .center,
                                        startRadius: 20,
                                        endRadius: 60
                                    )
                                )
                                .frame(width: 120, height: 120)
                                .blur(radius: 20)
                            
                            Circle()
                                .fill(.ultraThinMaterial)
                                .frame(width: 90, height: 90)
                                .overlay(
                                    Circle()
                                        .stroke(
                                            LinearGradient(
                                                colors: [Color.blue.opacity(0.6), Color.cyan.opacity(0.6)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 2
                                        )
                                )
                            
                            Image(systemName: "waveform.path.ecg")
                                .font(.system(size: 36, weight: .medium))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.blue, Color.cyan],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                        }
                        .scaleEffect(appearHeader ? 1 : 0.8)
                        .opacity(appearHeader ? 1 : 0)
                        
                        VStack(spacing: 12) {
                            Text("OvaScan")
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                                .foregroundColor(Color(red: 0.1, green: 0.15, blue: 0.25))
                            
                            Text("AI Tumor Segmentation")
                                .font(.system(size: 22, weight: .semibold, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.blue, Color.cyan],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                            
                            Text("Precision imaging for better care")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .padding(.top, 4)
                        }
                        .opacity(appearHeader ? 1 : 0)
                        .offset(y: appearHeader ? 0 : 20)
                    }
                    .padding(.top, 40)
                    
                    // MARK: - Stats Cards
                    HStack(spacing: 12) {
                        ForEach(stats.indices, id: \.self) { index in
                            VStack(spacing: 6) {
                                Text(stats[index].1)
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color.blue, Color.cyan],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                
                                Text(stats[index].0)
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(.ultraThinMaterial)
                                    .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
                            )
                            .opacity(appearContent ? 1 : 0)
                            .offset(y: appearContent ? 0 : 20)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // MARK: - Description Section
                    VStack(spacing: 20) {
                        VStack(spacing: 16) {
                            Text("How It Works")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Color(red: 0.1, green: 0.15, blue: 0.25))
                            
                            Text("Upload your ultrasound and receive instant AI-powered analysis. Our advanced model identifies tumor boundaries to support your clinical assessment.")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .lineSpacing(6)
                                .padding(.horizontal, 10)
                        }
                        .padding(28)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                )
                                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
                        )
                    }
                    .padding(.horizontal, 20)
                    .opacity(appearContent ? 1 : 0)
                    .offset(y: appearContent ? 0 : 20)
                    
                    // MARK: - Main CTA
                    VStack(spacing: 28) {
                        // Primary button with static glow
                        ZStack {
                            Circle()
                                .fill(Color.blue.opacity(0.12))
                                .frame(width: 200, height: 200)
                                .blur(radius: 40)
                            
                            PrimaryButton(
                                title: "Start Analysis",
                                icon: "arrow.right",
                                action: { showSegmentation = true },
                                disabled: false
                            )
                            .frame(maxWidth: 280)
                        }
                        .opacity(appearContent ? 1 : 0)
                        .scaleEffect(appearContent ? 1 : 0.9)
                        
                        // Features
                        VStack(spacing: 14) {
                            FeatureRow(icon: "bolt.fill", text: "Real-time processing")
                            FeatureRow(icon: "lock.shield.fill", text: "Secure & private")
                            FeatureRow(icon: "checkmark.seal.fill", text: "Clinically validated")
                        }
                        .padding(.horizontal, 40)
                        .opacity(appearContent ? 1 : 0)
                        .offset(y: appearContent ? 0 : 20)
                    }
                    
                    // MARK: - Secondary Actions
                    VStack(spacing: 16) {
                        HStack(spacing: 16) {
                            SecondaryButton(
                                title: "Learn More",
                                icon: "info.circle",
                                action: { showAbout = true }
                            )

                            SecondaryButton(
                                title: "Resources",
                                icon: "book.fill",
                                action: { showResources = true }
                            )
                        }
                        
                        // Full-width Glossary & Demo button
                        GlossaryButton(action: { showGlossary = true })
                    }
                    .padding(.horizontal, 20)
                    .opacity(appearContent ? 1 : 0)
                    
                    // MARK: - Footer
                    VStack(spacing: 8) {
                        Text("For Healthcare Professionals")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.secondary)
                        
                        Text("Assistive tool only • Clinical validation required")
                            .font(.caption2)
                            .foregroundColor(.secondary.opacity(0.7))
                    }
                    .padding(.bottom, 30)
                    .opacity(appearContent ? 1 : 0)
                }
            }
            .scrollIndicators(.hidden)
        }
        .navigationDestination(isPresented: $showSegmentation) {
            ContentView()
                .environmentObject(vm)
        }

        .navigationDestination(isPresented: $showResources) {
            ResourcesView()
        }

        .sheet(isPresented: $showAbout) {
            AboutView()
        }
        .sheet(isPresented: $showGlossary) {
            GlossaryDemoView()
        }
        .onAppear {
            // Single entrance animation sequence
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                appearHeader = true
            }
            
            withAnimation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.3)) {
                appearContent = true
            }
        }
    }
}

// MARK: - Supporting Views

struct StaticBackground: View {
    var body: some View {
        ZStack {
            // Beautiful gradient: purple-pink to cyan (softened purple)
            LinearGradient(
                colors: [
                    Color(red: 0.592, green: 0.851, blue: 0.882),  // #97d9e1 - Light cyan
                    Color(red: 0.88, green: 0.78, blue: 0.88)      // Lighter purple-pink
                ],
                startPoint: .bottom,
                endPoint: .top
            )
            
            // Subtle gradient orbs for modern depth
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.cyan.opacity(0.08),
                            Color.clear
                        ],
                        center: .topLeading,
                        startRadius: 50,
                        endRadius: 400
                    )
                )
                .offset(x: -100, y: -70)
                .blur(radius: 50)
            
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.blue.opacity(0.06),
                            Color.clear
                        ],
                        center: .bottomTrailing,
                        startRadius: 50,
                        endRadius: 400
                    )
                )
                .offset(x: 100, y: 70)
                .blur(radius: 50)
        }
        .ignoresSafeArea()
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.blue, Color.cyan],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: 20)
            
            Text(text)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
        }
    }
}

struct SecondaryButton: View {
    let title: String
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 15))
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .foregroundColor(.primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.primary.opacity(0.1), lineWidth: 1)
                    )
            )
        }
    }
}

// -------------------------------------------------------
// MARK: - REFINED ABOUT VIEW
// -------------------------------------------------------

struct AboutView: View {
    @Environment(\.dismiss) var dismiss
    @State private var appear = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 32) {
                    
                    // Header
                    VStack(spacing: 20) {
                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [Color.blue.opacity(0.15), Color.clear],
                                        center: .center,
                                        startRadius: 30,
                                        endRadius: 60
                                    )
                                )
                                .frame(width: 100, height: 100)
                            
                            Image(systemName: "info.circle.fill")
                                .font(.system(size: 44))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.blue, Color.purple],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                        }
                        .scaleEffect(appear ? 1 : 0.8)
                        
                        Text("About This App")
                            .font(.title.bold())
                    }
                    .padding(.top, 20)
                    
                    // Features
                    VStack(spacing: 16) {
                        FeatureCard(
                            icon: "brain.head.profile",
                            title: "AI-Powered Analysis",
                            description: "Advanced machine learning trained on thousands of medical images for precise tumor segmentation."
                        )
                        
                        FeatureCard(
                            icon: "stethoscope",
                            title: "Clinical Support",
                            description: "Helps medical professionals visualize tumor boundaries during preliminary assessments."
                        )
                        
                        FeatureCard(
                            icon: "lock.shield.fill",
                            title: "Privacy First",
                            description: "Secure processing with zero permanent data storage. Your privacy is our priority."
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // Disclaimer
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Important", systemImage: "exclamationmark.triangle.fill")
                            .font(.headline)
                            .foregroundColor(.orange)
                        
                        Text("This is an **assistive tool only**, not a diagnostic device. All results must be validated by qualified healthcare professionals.")
                            .font(.callout)
                            .foregroundColor(.secondary)
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.orange.opacity(0.08))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                            )
                    )
                    .padding(.horizontal, 20)
                    
                    Text("Version 1.0")
                        .font(.caption)
                        .foregroundColor(.secondary.opacity(0.6))
                        .padding(.top, 10)
                }
                .padding(.bottom, 40)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.medium)
                }
            }
            .onAppear {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    appear = true
                }
            }
        }
    }
}

struct FeatureCard: View {
    let icon: String
    let title: String
    let description: String
    @State private var appear = false
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.blue, Color.purple],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 36)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.headline)
                
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
        .opacity(appear ? 1 : 0)
        .offset(y: appear ? 0 : 20)
        .onAppear {
            withAnimation(.easeOut(duration: 0.5).delay(0.1)) {
                appear = true
            }
        }
    }
}
