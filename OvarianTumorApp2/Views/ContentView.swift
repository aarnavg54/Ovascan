import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {

    @EnvironmentObject var vm: SegmentationViewModel

    // Pickers
    @State private var showImagePicker = false
    @State private var showFilePicker = false
    @State private var showGradCAM = false
    @State private var showDeleteAlert = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // Upload Section with both pickers
                UploadSection(
                    showImagePicker: $showImagePicker,
                    showFilePicker: $showFilePicker,
                    image: vm.originalImage
                )

                // Original Image
                if let original = vm.originalImage {
                    ImageCard(title: "Original Image", image: original)
                        .frame(height: 250)
                }

                PrimaryButton(
                    title: "Run Segmentation",
                    action: { vm.runSegmentation() },
                    disabled: vm.originalImage == nil
                )

                // Segmented Image with Transparency Control
                if let segmented = vm.segmentedImage {
                    VStack(spacing: 16) {
                        ImageCard(title: "Segmented Result", image: segmented)
                            .frame(height: 250)
                        
                        TransparencySlider(opacity: $vm.overlayOpacity) { newValue in
                            vm.updateOverlayOpacity(newValue)
                        }
                        .padding(.horizontal)
                    }
                }

                // Radiomics
                PrimaryButton(
                    title: "View Radiomics Results",
                    action: { vm.showResults = true },
                    disabled: vm.radiomicsFeatures.isEmpty
                )

                // Grad-CAM
                if vm.gradcamOverlay != nil {
                    PrimaryButton(
                        title: "View Grad-CAM",
                        action: { showGradCAM = true },
                        disabled: false
                    )
                }

                // Action buttons
                HStack(spacing: 16) {

                    PrimaryButton(
                        title: "Save Image",
                        action: { vm.saveSegmentedImage() },
                        disabled: vm.segmentedImage == nil
                    )

                    Button(role: .destructive) {
                        showDeleteAlert = true
                    } label: {
                        Label("Delete All", systemImage: "trash")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.bordered)
                    .disabled(vm.originalImage == nil && vm.segmentedImage == nil)
                }

                Text(vm.statusMessage)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
        }
        .navigationTitle("Tumor Segmentation")

        // Radiomics results navigation
        .navigationDestination(isPresented: $vm.showResults) {
            RadiomicsResultsView()
                .environmentObject(vm)
        }

        // Image Picker Sheet
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(image: $vm.originalImage)
        }

        // File Picker Sheet
        .sheet(isPresented: $showFilePicker) {
            DocumentPicker(allowedTypes: [.image, .pdf]) { url in
                handleFile(url)
            }
        }

        // Grad-CAM Sheet
        .sheet(isPresented: $showGradCAM) {
            if let gradcam = vm.gradcamOverlay {
                GradCAMDisplayView(gradcamImage: gradcam)
                    .environmentObject(vm)
            }
        }

        // Delete alert
        .alert("Delete All Data?", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                vm.reset()
            }
        } message: {
            Text("This will remove the original image, segmentation, Grad-CAM, and radiomics data.")
        }
    }

    // MARK: - Handle File Upload
    private func handleFile(_ url: URL) {
        // Example: load image from file URL
        if let data = try? Data(contentsOf: url),
           let fileImage = UIImage(data: data) {
            vm.originalImage = fileImage
        } else {
            // Optional: handle unsupported file types (e.g., DICOM)
            print("Could not load file: \(url)")
        }
    }
}

// MARK: - TransparencySlider Component

struct TransparencySlider: View {
    @Binding var opacity: Double
    let onChange: (Double) -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "eye.slash.fill")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("Overlay Transparency")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Text("\(Int(opacity * 100))%")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.blue, Color.purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(minWidth: 45, alignment: .trailing)
                
                Image(systemName: "eye.fill")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            HStack(spacing: 12) {
                // Less transparent icon (left)
                Image(systemName: "opacity")
                    .font(.system(size: 14))
                    .foregroundColor(opacity < 0.3 ? .blue : .secondary)
                    .frame(width: 24)
                
                // Custom styled slider
                Slider(
                    value: Binding(
                        get: { opacity },
                        set: { newValue in
                            opacity = newValue
                            onChange(newValue)
                        }
                    ),
                    in: 0.0...1.0,
                    step: 0.05
                )
                .tint(
                    LinearGradient(
                        colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                
                // More transparent icon (right)
                Image(systemName: "circle.dotted")
                    .font(.system(size: 14))
                    .foregroundColor(opacity > 0.7 ? .purple : .secondary)
                    .frame(width: 24)
            }
            
            // Quick preset buttons
            HStack(spacing: 8) {
                ForEach([0.25, 0.5, 0.75], id: \.self) { preset in
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            opacity = preset
                            onChange(preset)
                        }
                    }) {
                        Text("\(Int(preset * 100))%")
                            .font(.caption2)
                            .fontWeight(.medium)
                            .foregroundColor(abs(opacity - preset) < 0.05 ? .white : .secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(
                                        abs(opacity - preset) < 0.05 ?
                                        LinearGradient(
                                            colors: [Color.blue, Color.purple],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ) :
                                        LinearGradient(
                                            colors: [Color.secondary.opacity(0.1), Color.secondary.opacity(0.1)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            )
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
    }
}
