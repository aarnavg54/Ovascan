import UIKit

class GradCAMService {

    static let shared = GradCAMService()
    private init() {}

    func requestGradCAM(for image: UIImage, completion: @escaping (UIImage?) -> Void) {

        guard let imageData = image.jpegData(compressionQuality: 0.9) else {
            completion(nil)
            return
        }

        let json: [String: Any] = [
            "image": imageData.base64EncodedString()
        ]

        let url = URL(string: "http://127.0.0.1:5050/gradcam")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: json)

        URLSession.shared.dataTask(with: request) { data, _, _ in
            guard
                let data = data,
                let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                let base64 = json["gradcam"] as? String,
                let imgData = Data(base64Encoded: base64),
                let img = UIImage(data: imgData)
            else {
                DispatchQueue.main.async { completion(nil) }
                return
            }

            DispatchQueue.main.async {
                completion(img)
            }
        }.resume()
    }
}
