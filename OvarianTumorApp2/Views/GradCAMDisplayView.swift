import SwiftUI

struct GradCAMDisplayView: View {
    let gradcamImage: UIImage
    @EnvironmentObject var vm: SegmentationViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var appearContent = false
    @State private var showInfo = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    
                    // Header Section
                    VStack(spacing: 16) {
                        // Icon with glow
                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [
                                            Color.teal.opacity(0.2),
                                            Color.cyan.opacity(0.15),
                                            Color.clear
                                        ],
                                        center: .center,
                                        startRadius: 20,
                                        endRadius: 50
                                    )
                                )
                                .frame(width: 100, height: 100)
                                .blur(radius: 15)
                            
                            Circle()
                                .fill(.ultraThinMaterial)
                                .frame(width: 70, height: 70)
                                .overlay(
                                    Circle()
                                        .stroke(
                                            LinearGradient(
                                                colors: [Color.teal.opacity(0.5), Color.cyan.opacity(0.4)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 2
                                        )
                                )
                            
                            Image(systemName: "eye.fill")
                                .font(.system(size: 30))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.teal, Color.cyan],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                        }
                        .scaleEffect(appearContent ? 1 : 0.8)
                        .opacity(appearContent ? 1 : 0)
                        
                        VStack(spacing: 8) {
                            Text("xAI Grad-CAM")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.primary, Color.primary.opacity(0.8)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                            
                            Text("Heat Map Visualization")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            // Info button
                            Button(action: { showInfo.toggle() }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "info.circle.fill")
                                        .font(.caption)
                                    Text("What does this show?")
                                        .font(.caption)
                                        .fontWeight(.medium)
                                }
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.teal, Color.cyan],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                            }
                            .padding(.top, 4)
                        }
                        .opacity(appearContent ? 1 : 0)
                        .offset(y: appearContent ? 0 : 20)
                    }
                    .padding(.top, 20)
                    
                    // Heat Map Legend
                    if !showInfo {
                        HeatMapLegend()
                            .padding(.horizontal, 20)
                            .opacity(appearContent ? 1 : 0)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                    
                    // Info Card (expandable)
                    if showInfo {
                        GradCAMInfoCard()
                            .padding(.horizontal, 20)
                            .transition(.opacity.combined(with: .scale))
                    }
                    
                    // Heat Map Image
                    VStack(spacing: 16) {
                        Text("AI Focus Regions")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(.systemBackground))
                                .shadow(color: .black.opacity(0.1), radius: 15, x: 0, y: 8)
                            
                            Image(uiImage: gradcamImage)
                                .resizable()
                                .scaledToFit()
                                .cornerRadius(16)
                                .padding(8)
                        }
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(
                                    LinearGradient(
                                        colors: [Color.teal.opacity(0.3), Color.cyan.opacity(0.2)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 2
                                )
                        )
                    }
                    .padding(.horizontal, 20)
                    .opacity(appearContent ? 1 : 0)
                    .scaleEffect(appearContent ? 1 : 0.95)
                    
                    // Interpretation Guide
                    InterpretationGuide()
                        .padding(.horizontal, 20)
                        .opacity(appearContent ? 1 : 0)
                    
                    // Action Button
                    VStack(spacing: 12) {
                        Button(action: {
                            vm.saveGradCAMImage()
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "square.and.arrow.down.fill")
                                    .font(.system(size: 18))
                                Text("Save Heat Map")
                                    .font(.headline)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: 280)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    colors: [Color.teal, Color.cyan],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(14)
                            .shadow(color: Color.teal.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                    }
                    .opacity(appearContent ? 1 : 0)
                    .scaleEffect(appearContent ? 1 : 0.9)
                    
                    Spacer(minLength: 40)
                }
            }
            .background(
                ZStack {
                    Color(.systemBackground)
                    
                    // Subtle gradient orbs
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.teal.opacity(0.04), Color.clear],
                                center: .topTrailing,
                                startRadius: 50,
                                endRadius: 300
                            )
                        )
                        .offset(x: 100, y: -100)
                        .blur(radius: 40)
                    
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.cyan.opacity(0.03), Color.clear],
                                center: .bottomLeading,
                                startRadius: 50,
                                endRadius: 300
                            )
                        )
                        .offset(x: -100, y: 100)
                        .blur(radius: 40)
                }
                .ignoresSafeArea()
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
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    appearContent = true
                }
            }
        }
    }
}

// MARK: - Heat Map Legend

struct HeatMapLegend: View {
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 4) {
                Image(systemName: "chart.bar.fill")
                    .font(.caption)
                Text("Activation Intensity")
                    .font(.caption)
                    .fontWeight(.semibold)
            }
            .foregroundColor(.secondary)
            
            HStack(spacing: 0) {
                ForEach(0..<20, id: \.self) { i in
                    Rectangle()
                        .fill(
                            Color(
                                red: Double(i) / 19.0,
                                green: 0.0,
                                blue: 1.0 - Double(i) / 19.0
                            )
                        )
                        .frame(height: 12)
                }
            }
            .cornerRadius(6)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
            
            HStack {
                Text("Low")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Spacer()
                Text("High")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
    }
}

// MARK: - GradCAM Info Card (renamed to avoid conflict)

struct GradCAMInfoCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.teal, Color.cyan],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                
                Text("Understanding Grad-CAM")
                    .font(.headline)
            }
            
            Text("Gradient-weighted Class Activation Mapping (Grad-CAM) visualizes which regions of the image the AI model focuses on when making predictions.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            
            Divider()
            
            VStack(alignment: .leading, spacing: 8) {
                HeatMapInterpretationPoint(
                    color: .red,
                    title: "Hot Zones (Red/Orange)",
                    description: "High activation - most important for classification"
                )
                
                HeatMapInterpretationPoint(
                    color: .yellow,
                    title: "Moderate Zones (Yellow)",
                    description: "Medium activation - supporting features"
                )
                
                HeatMapInterpretationPoint(
                    color: .blue,
                    title: "Cool Zones (Blue/Purple)",
                    description: "Low activation - minimal influence"
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.teal.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.teal.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

// MARK: - Interpretation Guide

struct InterpretationGuide: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundColor(.green)
                Text("Clinical Interpretation")
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                ClinicalGuidePoint(
                    icon: "1.circle.fill",
                    text: "Hot zones indicate regions the AI considers most relevant for tumor detection"
                )
                
                ClinicalGuidePoint(
                    icon: "2.circle.fill",
                    text: "Verify that highlighted areas align with clinically significant features"
                )
                
                ClinicalGuidePoint(
                    icon: "3.circle.fill",
                    text: "Use this visualization to validate AI decision-making process"
                )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
    }
}

// MARK: - Helper Components (renamed to avoid conflicts)

struct HeatMapInterpretationPoint: View {
    let color: Color
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(color)
                .frame(width: 12, height: 12)
                .padding(.top, 4)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                
                Text(description)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct ClinicalGuidePoint: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.teal, Color.cyan],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 20)
            
            Text(text)
                .font(.caption)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
