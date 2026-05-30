import SwiftUI

// MARK: - Glossary & Demonstration View
struct GlossaryDemoView: View {
    @Environment(\.dismiss) var dismiss
    @State private var appearContent = false
    @State private var selectedTab = 0
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    // Hero Section
                    VStack(spacing: 20) {
                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [Color.blue.opacity(0.2), Color.clear],
                                        center: .center,
                                        startRadius: 30,
                                        endRadius: 60
                                    )
                                )
                                .frame(width: 100, height: 100)
                            
                            Image(systemName: "brain.head.profile")
                                .font(.system(size: 44))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.blue, Color.purple],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                        }
                        .scaleEffect(appearContent ? 1 : 0.8)
                        
                        Text("Glossary & Demonstration")
                            .font(.title.bold())
                            .multilineTextAlignment(.center)
                        
                        Text("Understanding AI-powered analysis")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)
                    .opacity(appearContent ? 1 : 0)
                    .offset(y: appearContent ? 0 : 20)
                    
                    // Tab Selector
                    Picker("", selection: $selectedTab) {
                        Text("Glossary").tag(0)
                        Text("Video Demo").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 20)
                    .opacity(appearContent ? 1 : 0)
                    
                    // Content based on selected tab
                    if selectedTab == 0 {
                        GlossaryContent()
                            .transition(.opacity.combined(with: .move(edge: .leading)))
                    } else {
                        VideoContent()
                            .transition(.opacity.combined(with: .move(edge: .trailing)))
                    }
                    
                    Spacer(minLength: 40)
                }
            }
            .background(
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color.blue.opacity(0.03)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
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
                    appearContent = true
                }
            }
        }
    }
}

// MARK: - Glossary Content
struct GlossaryContent: View {
    var body: some View {
        VStack(spacing: 16) {
            GlossaryCard(
                icon: "chart.bar.fill",
                title: "Radiomic Features",
                definition: "Quantitative metrics extracted from medical images that capture tumor characteristics invisible to the human eye.",
                importance: "These features analyze texture, shape, and intensity patterns to provide objective measurements that help distinguish benign from malignant tumors.",
                examples: [
                    "Texture analysis: Identifies patterns in pixel distribution",
                    "Shape features: Measures irregularity and smoothness",
                    "Intensity metrics: Analyzes brightness variations"
                ]
            )
            
            GlossaryCard(
                icon: "eye.fill",
                title: "Grad-CAM Visualization",
                definition: "Gradient-weighted Class Activation Mapping - a technique that highlights which regions of an image the AI model focuses on when making predictions.",
                importance: "Grad-CAM provides transparency by showing exactly where the AI 'looks' when analyzing tumors, allowing clinicians to verify the model's reasoning and build trust in AI predictions.",
                examples: [
                    "Red/hot zones: Areas most important for classification",
                    "Blue/cool zones: Areas with minimal influence",
                    "Visual validation: Confirms AI focuses on relevant regions"
                ]
            )
            
            GlossaryCard(
                icon: "waveform.path.ecg",
                title: "Tumor Segmentation",
                definition: "The process of precisely identifying and outlining tumor boundaries in medical images using AI algorithms.",
                importance: "Accurate segmentation enables volume measurements, growth tracking, and treatment planning by providing clear delineation between tumor tissue and healthy tissue.",
                examples: [
                    "Boundary detection: Marks exact tumor edges",
                    "Volume calculation: Measures tumor size precisely",
                    "Consistency: Reduces inter-observer variability"
                ]
            )
            
            // Clinical Relevance Card
            VStack(alignment: .leading, spacing: 12) {
                Label("Clinical Relevance", systemImage: "stethoscope")
                    .font(.headline)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.blue, Color.purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                Text("Together, these tools provide:")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                VStack(alignment: .leading, spacing: 8) {
                    BulletPoint(text: "Objective quantitative measurements")
                    BulletPoint(text: "Transparent AI decision-making")
                    BulletPoint(text: "Reproducible analysis across scans")
                    BulletPoint(text: "Enhanced diagnostic confidence")
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.blue.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.blue.opacity(0.3), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Glossary Card
struct GlossaryCard: View {
    let icon: String
    let title: String
    let definition: String
    let importance: String
    let examples: [String]
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack(alignment: .top, spacing: 16) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.blue.opacity(0.2), Color.purple.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.blue, Color.purple],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(title)
                        .font(.system(size: 18, weight: .bold))
                    
                    Text(definition)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            
            // Expandable Content
            if isExpanded {
                VStack(alignment: .leading, spacing: 12) {
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Why It Matters")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.blue)
                        
                        Text(importance)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Key Points")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.blue)
                        
                        ForEach(examples, id: \.self) { example in
                            BulletPoint(text: example)
                        }
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
            
            // Expand/Collapse Button
            Button(action: {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    isExpanded.toggle()
                }
            }) {
                HStack {
                    Text(isExpanded ? "Show Less" : "Learn More")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Image(systemName: isExpanded ? "chevron.up.circle.fill" : "chevron.down.circle.fill")
                        .font(.subheadline)
                }
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.blue, Color.purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
        .padding(.horizontal, 20)
    }
}

// MARK: - Video Content
struct VideoContent: View {
    @State private var videoURL = "https://www.youtube.com/watch?v=RixZtDxBoIQ"
    
    var body: some View {
        VStack(spacing: 24) {
            // Interactive Video Card
            VStack(spacing: 16) {
                Button(action: {
                    if let url = URL(string: videoURL) {
                        UIApplication.shared.open(url)
                    }
                }) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.blue.opacity(0.1),
                                        Color.purple.opacity(0.1)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(height: 220)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
                            )
                        
                        VStack(spacing: 12) {
                            Image(systemName: "play.circle.fill")
                                .font(.system(size: 60))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.blue, Color.purple],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                            
                            Text("App Walkthrough")
                                .font(.headline)
                            
                            Text("Tap to Watch on YouTube")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .buttonStyle(PlainButtonStyle())
                
                Text("Watch a complete demonstration of the app's features, including how to upload images, interpret results, and understand AI analysis.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)
            }
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Video Topic Card
struct VideoTopicCard: View {
    let icon: String
    let title: String
    let duration: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.blue, Color.purple],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(duration)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
        )
    }
}

// MARK: - Bullet Point
struct BulletPoint: View {
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 12))
                .foregroundColor(.blue)
                .frame(width: 16, height: 16)
            
            Text(text)
                .font(.caption)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Add this button to HomeView after "Resources" button
struct GlossaryButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: "book.pages.fill")
                    .font(.system(size: 15))
                Text("Glossary & Demo")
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
                            .stroke(
                                LinearGradient(
                                    colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.3)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
        }
    }
}
