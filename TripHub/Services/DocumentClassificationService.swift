import CoreML
import QuickLookThumbnailing
import UIKit
import Vision

struct DocumentClassificationResult {
    let category: DocumentCategory
    let confidence: Double
}

actor DocumentClassificationService {
    static let shared = DocumentClassificationService()

    private var visionModel: VNCoreMLModel?

    func classify(image: UIImage) async -> DocumentClassificationResult? {
        guard let cgImage = await image.normalizedCGImage else { return nil }

        do {
            let model = try loadModel()
            let observations = try await performClassification(with: model, cgImage: cgImage)
            guard let bestMatch = observations.first,
                  let category = Self.mapCategory(from: bestMatch.identifier) else {
                return nil
            }

            return DocumentClassificationResult(
                category: category,
                confidence: Double(bestMatch.confidence)
            )
        } catch {
            print("❌ Failed to classify image: \(error)")
            return nil
        }
    }

    func classify(documentAt url: URL) async -> DocumentClassificationResult? {
        do {
            let previewImage = try await renderPreviewImage(for: url)
            return await classify(image: previewImage)
        } catch {
            print("❌ Failed to render document preview: \(error)")
            return nil
        }
    }

    private func loadModel() throws -> VNCoreMLModel {
        if let visionModel {
            return visionModel
        }

        guard let compiledModelURL = Bundle.main.url(forResource: "TripHubFinalModel", withExtension: "mlmodelc") else {
            throw NSError(domain: "TripHub.Model", code: 404, userInfo: [
                NSLocalizedDescriptionKey: "TripHubFinalModel.mlmodelc not found in app bundle."
            ])
        }

        let model = try MLModel(contentsOf: compiledModelURL)
        let visionModel = try VNCoreMLModel(for: model)
        self.visionModel = visionModel
        return visionModel
    }

    private func performClassification(
        with model: VNCoreMLModel,
        cgImage: CGImage
    ) async throws -> [VNClassificationObservation] {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNCoreMLRequest(model: model) { request, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                let observations = request.results as? [VNClassificationObservation] ?? []
                continuation.resume(returning: observations)
            }

            request.imageCropAndScaleOption = .centerCrop

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    try handler.perform([request])
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    private func renderPreviewImage(for url: URL) async throws -> UIImage {
        let request = QLThumbnailGenerator.Request(
            fileAt: url,
            size: CGSize(width: 1024, height: 1024),
            scale: 1,
            representationTypes: .thumbnail
        )

        return try await withCheckedThrowingContinuation { continuation in
            QLThumbnailGenerator.shared.generateBestRepresentation(for: request) { representation, error in
                if let image = representation?.uiImage {
                    continuation.resume(returning: image)
                } else {
                    continuation.resume(throwing: error ?? NSError(
                        domain: "TripHub.Thumbnail",
                        code: -1,
                        userInfo: [NSLocalizedDescriptionKey: "Unable to generate document preview image."]
                    ))
                }
            }
        }
    }

    private static func mapCategory(from identifier: String) -> DocumentCategory? {
        let normalized = identifier
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .replacingOccurrences(of: "_", with: " ")

        if normalized.contains("ticket") || normalized.contains("boarding pass") || normalized.contains("boardingpass") {
            return .ticket
        }

        if normalized.contains("booking") || normalized.contains("reservation") || normalized.contains("hotel") {
            return .booking
        }

        if normalized.contains("identity")
            || normalized.contains("passport")
            || normalized == "id"
            || normalized.contains("identity card")
            || normalized.contains("visa") {
            return .identity
        }

        if normalized.contains("other") {
            return .others
        }

        return DocumentCategory.allCases.first(where: {
            $0.rawValue.lowercased() == normalized
        })
    }
}

private extension UIImage {
    var normalizedCGImage: CGImage? {
        if imageOrientation == .up, let cgImage {
            return cgImage
        }

        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1

        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        let normalizedImage = renderer.image { _ in
            draw(in: CGRect(origin: .zero, size: size))
        }

        return normalizedImage.cgImage
    }
}
