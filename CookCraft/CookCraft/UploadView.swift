//
//  UploadView.swift
//  CookCraft
//
//  Created by Lily Pham on 10/19/24.
//

import SwiftUI

struct UploadView: View {
    let username: String
    @State var image: UIImage? = nil
    @State var isImagePickerPresented = false
    @State var sourceType: UIImagePickerController.SourceType = .camera // Default to camera
    @State var imageURLs: [String] = [] // State to store retrieved file URLs
    @State var downloadedImages: [UIImage] = []
    @State var detectedObjects: [String] = []
    

    var body: some View {
        VStack {
            Text("Add Ingredients")
                .font(.custom("Comfortaa", size: 30))
                .foregroundColor(.black)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .cornerRadius(20)
                .padding(.horizontal)
            
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 200, height: 200)
            }

            // Button for taking a photo using the camera
            Button(action: {
                openCamera()
            }) {
                Text("TAKE PHOTO")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .foregroundColor(.white)
                    .background(Color.black)
                    .cornerRadius(10)
            }
            .padding(.horizontal)

            // Button for selecting image from the photo library
            Button(action: {
                sourceType = .photoLibrary
                isImagePickerPresented = true
            }) {
                Text("SELECT IMAGE")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .foregroundColor(.white)
                    .background(Color.black)
                    .cornerRadius(10)
            }
            .padding(.horizontal)

            // Button for uploading image
            Button(action: {
                if let image = image {
                    uploadImage(image: image)
                }
            }) {
                Text("UPLOAD IMAGE")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .foregroundColor(.white)
                    .background(Color.black)
                    .cornerRadius(10)
            }
            .padding(.horizontal)
            
            if !detectedObjects.isEmpty {
                Text("Detected Objects:")
                    .font(.headline)
                    .padding(.top)

                ScrollView {
                    ForEach(detectedObjects, id: \.self) { object in
                        Text(object)
                            .padding(.vertical, 2)
                            .foregroundColor(.gray)
                    }
                }
                .frame(maxHeight: 300) // Scrollable view for long lists
            }
        }
        .sheet(isPresented: $isImagePickerPresented) {
            // Pass the correct source type to ImagePicker
            ImagePicker(image: $image, sourceType: sourceType)
        }
    }

    // Function to handle opening the camera
    func openCamera() {
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            sourceType = .camera
            isImagePickerPresented = true
        } else {
            print("Camera not available")
        }
    }
    
    func fetchImagesFromURLs() {
        for urlString in imageURLs {
            guard let url = URL(string: urlString) else { continue }
            downloadImage(from: url) { image in
                if let image = image {
                    downloadedImages.append(image)
                }
            }
        }
    }

    func downloadImage(from url: URL, completion: @escaping (UIImage?) -> Void) {
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("Error downloading image: \(error)")
                completion(nil)
                return
            }
            if let data = data, let image = UIImage(data: data) {
                DispatchQueue.main.async {
                    completion(image)
                }
            } else {
                completion(nil)
            }
        }.resume()
    }


    // Function to upload the image to the server
    func uploadImage(image: UIImage) {
            guard let imageData = image.jpegData(compressionQuality: 0.8) else {
                print("Failed to convert image to JPEG")
                return
            }

            guard let url = URL(string: "\(APIConstants.apiBaseURL)/upload?username=\(username)") else {
                print("Invalid URL")
                return
            }

            var request = URLRequest(url: url)
            request.httpMethod = "POST"

            let boundary = UUID().uuidString
            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

            var body = Data()
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"file\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            body.append(imageData)
            body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)

            URLSession.shared.uploadTask(with: request, from: body) { data, response, error in
                if let error = error {
                    print("Error uploading image: \(error.localizedDescription)")
                    return
                }

                if let data = data {
                    do {
                        if let responseDict = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                           let objects = responseDict["detected_objects"] as? [String] {
                            DispatchQueue.main.async {
                                self.detectedObjects = objects // Update state with detected objects
                            }
                        }
                    } catch {
                        print("Error parsing JSON response: \(error.localizedDescription)")
                    }
                }
            }.resume()
        }





}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    var sourceType: UIImagePickerController.SourceType = .photoLibrary  // Allow switching between camera and photo library

    func makeCoordinator() -> Coordinator {
        return Coordinator(self)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = sourceType  // Use the specified source type (camera or photo library)
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
            }
            picker.dismiss(animated: true)
        }
    }
}

#Preview {
    UploadView(username: "person1")
}
