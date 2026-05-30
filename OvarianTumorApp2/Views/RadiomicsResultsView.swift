import SwiftUI

struct RadiomicsResultsView: View {

    @EnvironmentObject var vm: SegmentationViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var showExportAlert = false
    @State private var exportStatus = ""
    @State private var showShareSheet = false
    @State private var csvURL: URL?
    @State private var showCopyOption = false
    @State private var csvContent = ""
    @State private var appearContent = false
    @State private var showInfo = false
    @State private var searchText = ""

    var filteredFeatures: [(key: String, value: Double)] {
        let sorted = vm.radiomicsFeatures.sorted(by: { $0.key < $1.key })
        if searchText.isEmpty {
            return sorted
        }
        return sorted.filter { $0.key.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                ZStack {
                    Color(.systemBackground)
                    
                    // Gradient orbs
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.cyan.opacity(0.12), Color.clear],
                                center: .topLeading,
                                startRadius: 50,
                                endRadius: 300
                            )
                        )
                        .offset(x: -100, y: -100)
                        .blur(radius: 40)
                    
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.blue.opacity(0.08), Color.clear],
                                center: .bottomTrailing,
                                startRadius: 50,
                                endRadius: 300
                            )
                        )
                        .offset(x: 100, y: 100)
                        .blur(radius: 40)
                }
                .ignoresSafeArea()
                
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
                                                Color.cyan.opacity(0.3),
                                                Color.blue.opacity(0.2),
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
                                                    colors: [Color.cyan.opacity(0.7), Color.blue.opacity(0.6)],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                lineWidth: 2
                                            )
                                    )
                                
                                Image(systemName: "chart.bar.xaxis")
                                    .font(.system(size: 30))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color.cyan, Color.blue],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                            }
                            .scaleEffect(appearContent ? 1 : 0.8)
                            .opacity(appearContent ? 1 : 0)
                            
                            VStack(spacing: 8) {
                                Text("Radiomic Features")
                                    .font(.system(size: 28, weight: .bold, design: .rounded))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color.primary, Color.primary.opacity(0.8)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                
                                Text("Quantitative Image Analysis")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                
                                // Info button
                                Button(action: { showInfo.toggle() }) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "info.circle.fill")
                                            .font(.caption)
                                        Text("What are these features?")
                                            .font(.caption)
                                            .fontWeight(.medium)
                                    }
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color.cyan, Color.blue],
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
                        
                        // Stats Summary
                        if !vm.radiomicsFeatures.isEmpty {
                            RadiomicsStatsCard(featureCount: vm.radiomicsFeatures.count)
                                .padding(.horizontal, 20)
                                .opacity(appearContent ? 1 : 0)
                        }
                        
                        // Info Card (expandable)
                        if showInfo {
                            RadiomicsInfoCard()
                                .padding(.horizontal, 20)
                                .transition(.opacity.combined(with: .scale))
                        }
                        
                        // Search Bar
                        if !vm.radiomicsFeatures.isEmpty {
                            HStack {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.secondary)
                                
                                TextField("Search features...", text: $searchText)
                                    .textFieldStyle(.plain)
                                
                                if !searchText.isEmpty {
                                    Button(action: { searchText = "" }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(.ultraThinMaterial)
                            )
                            .padding(.horizontal, 20)
                            .opacity(appearContent ? 1 : 0)
                        }
                        
                        // Features List
                        if vm.radiomicsFeatures.isEmpty {
                            EmptyStateView()
                                .padding(.horizontal, 20)
                                .padding(.vertical, 40)
                        } else {
                            VStack(spacing: 12) {
                                ForEach(
                                    Array(filteredFeatures.enumerated()),
                                    id: \.element.key
                                ) { index, feature in
                                    RadiomicFeatureCard(
                                        featureName: feature.key,
                                        value: feature.value,
                                        index: index
                                    )
                                    .opacity(appearContent ? 1 : 0)
                                    .offset(y: appearContent ? 0 : 20)
                                    .animation(
                                        .easeOut(duration: 0.4).delay(Double(index) * 0.02),
                                        value: appearContent
                                    )
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        // Action Buttons
                        if !vm.radiomicsFeatures.isEmpty {
                            VStack(spacing: 12) {
                                // Export Button
                                Button(action: { exportCSV() }) {
                                    HStack(spacing: 12) {
                                        Image(systemName: "square.and.arrow.up.fill")
                                            .font(.system(size: 16))
                                        Text("Export CSV")
                                            .font(.headline)
                                    }
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(
                                        LinearGradient(
                                            colors: [Color.cyan, Color.blue],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(14)
                                    .shadow(color: Color.cyan.opacity(0.4), radius: 10, x: 0, y: 4)
                                }
                                
                                HStack(spacing: 12) {
                                    // Copy Button
                                    Button(action: { copyToClipboard() }) {
                                        HStack(spacing: 8) {
                                            Image(systemName: "doc.on.clipboard")
                                                .font(.system(size: 14))
                                            Text("Copy Data")
                                                .font(.subheadline)
                                                .fontWeight(.medium)
                                        }
                                        .foregroundColor(.primary)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12)
                                                .fill(.ultraThinMaterial)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 12)
                                                        .stroke(Color.primary.opacity(0.1), lineWidth: 1)
                                                )
                                        )
                                    }
                                    
                                    // Delete Button
                                    Button(role: .destructive, action: {
                                        vm.radiomicsFeatures.removeAll()
                                    }) {
                                        HStack(spacing: 8) {
                                            Image(systemName: "trash")
                                                .font(.system(size: 14))
                                            Text("Delete")
                                                .font(.subheadline)
                                                .fontWeight(.medium)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12)
                                                .fill(.ultraThinMaterial)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 12)
                                                        .stroke(Color.red.opacity(0.2), lineWidth: 1)
                                                )
                                        )
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            .opacity(appearContent ? 1 : 0)
                        }
                        
                        Spacer(minLength: 40)
                    }
                }
            }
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
            .alert(exportStatus, isPresented: $showExportAlert) {
                Button("OK", role: .cancel) { }
            }
            .sheet(isPresented: $showShareSheet) {
                ShareSheetView(url: csvURL)
            }
            .onAppear {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    appearContent = true
                }
            }
        }
    }
    
    func copyToClipboard() {
        guard !vm.radiomicsFeatures.isEmpty else { return }
        
        var csvString = "Feature,Value\n"
        csvString += vm.radiomicsFeatures
            .sorted(by: { $0.key < $1.key })
            .map { "\($0.key),\($0.value)" }
            .joined(separator: "\n")
        
        #if os(macOS)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(csvString, forType: .string)
        exportStatus = "Data copied to clipboard!"
        #else
        UIPasteboard.general.string = csvString
        exportStatus = "Data copied to clipboard!"
        #endif
        
        print("✅ Copied \(vm.radiomicsFeatures.count) features to clipboard")
        showExportAlert = true
    }

    func exportCSV() {
        guard !vm.radiomicsFeatures.isEmpty else {
            exportStatus = "No data to export"
            showExportAlert = true
            print("⚠️ Export failed: No radiomics features available")
            return
        }
        
        print("🚀 Starting export...")
        print("📊 Feature count: \(vm.radiomicsFeatures.count)")
        print("📋 Features: \(vm.radiomicsFeatures.keys.sorted().prefix(5))")
        
        var csvString = "Feature,Value\n"
        csvString += vm.radiomicsFeatures
            .sorted(by: { $0.key < $1.key })
            .map { "\($0.key),\($0.value)" }
            .joined(separator: "\n")
        
        print("📄 CSV length: \(csvString.count) characters")

        #if os(macOS)
        do {
            let desktopURL = FileManager.default
                .urls(for: .desktopDirectory, in: .userDomainMask)
                .first!
                .appendingPathComponent("radiomics_features.csv")

            try csvString.write(to: desktopURL, atomically: true, encoding: .utf8)
            exportStatus = "CSV saved to Desktop!\n\(desktopURL.path)"
            print("✅ CSV exported successfully to: \(desktopURL.path)")
        } catch {
            exportStatus = "Failed to save CSV: \(error.localizedDescription)"
            print("❌ Export error: \(error)")
        }
        showExportAlert = true
        #else
        do {
            let documentsURL = FileManager.default
                .urls(for: .documentDirectory, in: .userDomainMask)
                .first!
            
            let fileURL = documentsURL.appendingPathComponent("radiomics_features.csv")
            
            print("📁 Target path: \(fileURL.path)")
            
            // Remove existing file
            if FileManager.default.fileExists(atPath: fileURL.path) {
                try FileManager.default.removeItem(at: fileURL)
                print("🗑️ Removed existing file")
            }
            
            // Write file
            try csvString.write(to: fileURL, atomically: true, encoding: .utf8)
            print("✅ File written successfully")
            
            // Verify file
            if FileManager.default.fileExists(atPath: fileURL.path) {
                let attrs = try FileManager.default.attributesOfItem(atPath: fileURL.path)
                let fileSize = attrs[.size] as? Int ?? 0
                print("✅ File exists, size: \(fileSize) bytes")
                
                // Read back to verify
                let readBack = try String(contentsOf: fileURL, encoding: .utf8)
                print("✅ File readable, length: \(readBack.count)")
                print("📄 First 200 chars: \(readBack.prefix(200))")
                
                csvURL = fileURL
                csvContent = csvString
                
                print("🎬 Presenting share sheet...")
                showShareSheet = true
            } else {
                print("❌ File does not exist after writing")
                exportStatus = "File creation failed"
                showExportAlert = true
            }
        } catch {
            exportStatus = "Error: \(error.localizedDescription)"
            showExportAlert = true
            print("❌ Export error: \(error)")
            print("❌ Error details: \(error)")
        }
        #endif
    }
}

// MARK: - Stats Card

struct RadiomicsStatsCard: View {
    let featureCount: Int
    
    var body: some View {
        HStack(spacing: 20) {
            VStack(spacing: 6) {
                Text("\(featureCount)")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.cyan, Color.blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                Text("Features")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            
            Divider()
                .frame(height: 40)
            
            VStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title)
                    .foregroundColor(.green)
                
                Text("Extracted")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            
            Divider()
                .frame(height: 40)
            
            VStack(spacing: 6) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.title)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.cyan, Color.blue],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                
                Text("Analyzed")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: Color.cyan.opacity(0.15), radius: 10, x: 0, y: 4)
        )
    }
}

// MARK: - Info Card

struct RadiomicsInfoCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.cyan, Color.blue],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                
                Text("About Radiomic Features")
                    .font(.headline)
            }
            
            Text("Radiomics extracts quantitative features from medical images that capture tumor characteristics invisible to the human eye, including texture patterns, shape irregularities, and intensity distributions.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            
            Divider()
            
            VStack(alignment: .leading, spacing: 8) {
                FeatureTypePoint(
                    icon: "square.grid.3x3",
                    title: "Texture Features",
                    description: "Analyze pixel patterns and distributions"
                )
                
                FeatureTypePoint(
                    icon: "pentagon",
                    title: "Shape Features",
                    description: "Measure tumor geometry and boundaries"
                )
                
                FeatureTypePoint(
                    icon: "waveform",
                    title: "Intensity Features",
                    description: "Track brightness and contrast variations"
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.cyan.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.cyan.opacity(0.3), lineWidth: 1.5)
                )
        )
    }
}

// MARK: - Feature Card

struct RadiomicFeatureCard: View {
    let featureName: String
    let value: Double
    let index: Int
    
    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            // Index badge
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.cyan.opacity(0.2), Color.blue.opacity(0.15)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 36, height: 36)
                
                Text("\(index + 1)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.cyan)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(featureName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                    .lineLimit(2)
                
                Text(String(format: "%.6f", value))
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .monospacedDigit()
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary.opacity(0.5))
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .shadow(color: Color.cyan.opacity(0.08), radius: 6, x: 0, y: 3)
        )
    }
}

// MARK: - Empty State

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.gray.opacity(0.1))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "chart.bar.xaxis")
                    .font(.system(size: 36))
                    .foregroundColor(.secondary)
            }
            
            Text("No Features Available")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text("Run segmentation to extract radiomic features from your medical image.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
        }
        .padding(40)
    }
}

// MARK: - Helper Components

struct FeatureTypePoint: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.cyan, Color.blue],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 24)
            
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

// MARK: - Share Sheet (iOS only)

#if os(iOS)
struct ShareSheetView: UIViewControllerRepresentable {
    let url: URL?
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        print("🎬 Creating UIActivityViewController...")
        
        guard let url = url else {
            print("❌ URL is nil!")
            return UIActivityViewController(activityItems: ["No file available"], applicationActivities: nil)
        }
        
        print("✅ URL is valid: \(url.path)")
        print("✅ File exists: \(FileManager.default.fileExists(atPath: url.path))")
        
        let controller = UIActivityViewController(
            activityItems: [url],
            applicationActivities: nil
        )
        
        // iPad support
        controller.popoverPresentationController?.sourceView = UIView()
        controller.popoverPresentationController?.sourceRect = CGRect(x: UIScreen.main.bounds.midX, y: UIScreen.main.bounds.midY, width: 0, height: 0)
        controller.popoverPresentationController?.permittedArrowDirections = []
        
        print("✅ Activity controller created")
        
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
#endif
