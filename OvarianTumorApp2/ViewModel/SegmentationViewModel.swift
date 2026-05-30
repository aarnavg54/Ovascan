import SwiftUI
import CoreML
import UIKit

@MainActor
class SegmentationViewModel: ObservableObject {

    // MARK: - Published State
    @Published var showResults = false
    @Published var originalImage: UIImage?
    @Published var segmentedImage: UIImage?
    @Published var gradcamOverlay: UIImage?
    @Published var predictedMask: MLMultiArray?
    @Published var radiomicsFeatures: [String: Double] = [:]
    @Published var statusMessage = ""
    
    // NEW: Transparency control
    @Published var overlayOpacity: Double = 0.5
    private var cachedMaskImage: UIImage?

    // MARK: - Main Pipeline
    func runSegmentation() {
        guard let inputImage = originalImage else {
            statusMessage = "No image selected."
            return
        }

        statusMessage = "Running segmentation..."

        Task {
            do {
                // Keep original image for display
                let original = inputImage
                // Resize for model
                let resized = inputImage.resized(to: CGSize(width: 256, height: 256))

                // 1️⃣ Segmentation
                let mask256 = try predictMask(on: resized)
                // Resize mask back to original size to avoid distortion
                let maskOriginalSize = mask256.resized(to: original.size)
                
                // Store the mask separately
                cachedMaskImage = maskOriginalSize
                
                // Generate overlay with current opacity
                segmentedImage = overlayMask(maskOriginalSize, on: original, alpha: overlayOpacity)
                statusMessage = "Segmentation complete."

                guard let mask = predictedMask else {
                    statusMessage = "Segmentation mask missing."
                    return
                }

                // 2️⃣ Grad-CAM
                statusMessage = "Generating Grad-CAM..."
                GradCAMService.shared.requestGradCAM(for: resized) { [weak self] img in
                    guard let self = self, let cam256 = img else { return }
                    // Resize Grad-CAM to match original image
                    self.gradcamOverlay = cam256.resized(to: original.size)
                }

                // 3️⃣ Radiomics
                statusMessage = "Extracting radiomics..."
                try await requestRadiomics(image: resized, maskArray: mask)

                statusMessage = "All steps complete."

            } catch {
                statusMessage = "Pipeline failed: \(error.localizedDescription)"
            }
        }
    }
    
    // MARK: - Update Overlay Opacity
    func updateOverlayOpacity(_ newOpacity: Double) {
        guard let original = originalImage,
              let mask = cachedMaskImage else { return }
        
        overlayOpacity = newOpacity
        segmentedImage = overlayMask(mask, on: original, alpha: newOpacity)
    }

    // MARK: - Segmentation Helper
    private func predictMask(on image: UIImage) throws -> UIImage {
        let model = try ovarian_unet(configuration: MLModelConfiguration())

        guard let buffer = pixelBuffer(from: image) else {
            throw NSError(domain: "PixelBuffer", code: -1)
        }

        let output = try model.prediction(input_1: buffer)
        predictedMask = output.var_773

        return imageFromMultiArray(output.var_773)
    }

    // MARK: - Radiomics
    private func requestRadiomics(
        image: UIImage,
        maskArray: MLMultiArray
    ) async throws {

        let url = URL(string: "http://127.0.0.1:5050/radiomics")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let payload: [String: Any] = [
            "image": image.pngData()!.base64EncodedString(),
            "mask": binaryMaskData(from: maskArray),
            "width": Int(image.size.width),
            "height": Int(image.size.height)
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: payload)

        let (data, _) = try await URLSession.shared.data(for: request)
        radiomicsFeatures = try JSONDecoder().decode([String: Double].self, from: data)
    }

    // MARK: - Actions
    func reset() {
        originalImage = nil
        segmentedImage = nil
        gradcamOverlay = nil
        predictedMask = nil
        radiomicsFeatures.removeAll()
        statusMessage = ""
        showResults = false
        cachedMaskImage = nil
        overlayOpacity = 0.5
    }

    func saveSegmentedImage() {
        guard let img = segmentedImage else {
            statusMessage = "No segmented image to save."
            return
        }
        UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
        statusMessage = "Segmented image saved."
    }

    func saveGradCAMImage() {
        guard let img = gradcamOverlay else {
            statusMessage = "No Grad-CAM image to save."
            return
        }
        UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
        statusMessage = "Heatmap saved."
    }

    // MARK: - Helpers
    private func pixelBuffer(from image: UIImage) -> CVPixelBuffer? {
        guard let cgImage = image.cgImage else { return nil }

        var buffer: CVPixelBuffer?
        CVPixelBufferCreate(
            kCFAllocatorDefault,
            cgImage.width,
            cgImage.height,
            kCVPixelFormatType_32ARGB,
            nil,
            &buffer
        )

        guard let px = buffer else { return nil }

        CVPixelBufferLockBaseAddress(px, [])
        let ctx = CGContext(
            data: CVPixelBufferGetBaseAddress(px),
            width: cgImage.width,
            height: cgImage.height,
            bitsPerComponent: 8,
            bytesPerRow: CVPixelBufferGetBytesPerRow(px),
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue
        )

        ctx?.draw(cgImage, in: CGRect(x: 0, y: 0, width: cgImage.width, height: cgImage.height))
        CVPixelBufferUnlockBaseAddress(px, [])

        return px
    }

    private func imageFromMultiArray(_ arr: MLMultiArray) -> UIImage {
        let ptr = UnsafeMutablePointer<Float32>(OpaquePointer(arr.dataPointer))
        let h = arr.shape[2].intValue
        let w = arr.shape[3].intValue

        var rgba = [UInt8](repeating: 0, count: w * h * 4)

        for i in 0..<w * h {
            let v = max(0, min(1, ptr[i]))
            rgba[i * 4 + 0] = 255
            rgba[i * 4 + 1] = 0
            rgba[i * 4 + 2] = 0
            rgba[i * 4 + 3] = UInt8(v * 255)
        }

        let provider = CGDataProvider(data: NSData(bytes: rgba, length: rgba.count))!

        return UIImage(
            cgImage: CGImage(
                width: w,
                height: h,
                bitsPerComponent: 8,
                bitsPerPixel: 32,
                bytesPerRow: w * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGBitmapInfo(
                    rawValue: CGImageAlphaInfo.premultipliedLast.rawValue
                ),
                provider: provider,
                decode: nil,
                shouldInterpolate: false,
                intent: .defaultIntent
            )!
        )
    }

    private func binaryMaskData(from arr: MLMultiArray) -> [UInt8] {
        let ptr = UnsafeMutablePointer<Float32>(OpaquePointer(arr.dataPointer))
        let count = arr.shape[2].intValue * arr.shape[3].intValue
        return (0..<count).map { ptr[$0] > 0.5 ? 1 : 0 }
    }

    private func overlayMask(_ mask: UIImage, on image: UIImage, alpha: Double = 0.5) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: image.size)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
            mask.draw(
                in: CGRect(origin: .zero, size: image.size),
                blendMode: .normal,
                alpha: alpha
            )
        }
    }
}
