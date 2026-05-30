import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct UploadSection: View {

    @Binding var showImagePicker: Bool
    @Binding var showFilePicker: Bool
    let image: UIImage?
    @State private var appear = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            Text("Upload Medical Image")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.primary)

            // Image picker section
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(Color(.secondaryLabel), style: StrokeStyle(lineWidth: 1.5, dash: [8]))
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.secondarySystemBackground))
                    )
                    .frame(height: 190)

                VStack(spacing: 10) {
                    Image(systemName: "photo.on.rectangle")
                        .font(.system(size: 40))
                        .foregroundColor(.blue)

                    Text(image == nil ? "Tap to select an image" : "Image selected")
                        .foregroundColor(.primary.opacity(0.8))
                }
            }
            .onTapGesture { showImagePicker = true }

            // File picker button
            Button(action: { showFilePicker = true }) {
                HStack {
                    Image(systemName: "doc")
                        .font(.system(size: 24))
                    Text("Select a file")
                        .fontWeight(.semibold)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemBackground)))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color(.secondaryLabel), lineWidth: 1.5)
                )
            }
        }
        .opacity(appear ? 1 : 0)
        .offset(y: appear ? 0 : 10)
        .onAppear {
            withAnimation(.easeOut(duration: 0.3)) {
                appear = true
            }
        }
    }
}

// MARK: - Document Picker Wrapper
struct DocumentPicker: UIViewControllerRepresentable {
    var allowedTypes: [UTType] = [.image, .pdf]
    var onPick: (URL) -> Void

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: allowedTypes, asCopy: true)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) { }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let parent: DocumentPicker
        init(_ parent: DocumentPicker) { self.parent = parent }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            parent.onPick(url)
        }
    }
}
