import SwiftUI

struct PhotoView: View {
    @StateObject private var photoVM = PhotoViewModel()
    @State private var showImagePicker = false
    @State private var selectedImage: UIImage? = nil
    var body: some View {
        VStack(alignment: .leading) {
            Text("写真管理・添付・検索")
                .font(.headline)
            Button("写真を追加") {
                showImagePicker = true
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(image: $selectedImage)
            }
            if let image = selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 200)
                Button("アップロード") {
                    if let data = image.jpegData(compressionQuality: 0.8) {
                        let fileName = "photo_\(Int(Date().timeIntervalSince1970)).jpg"
                        photoVM.uploadPhoto(data: data, fileName: fileName)
                        selectedImage = nil
                    }
                }
            }
            Divider()
            Text("写真一覧（サンプル）")
                .font(.subheadline)
            ScrollView(.horizontal) {
                HStack {
                    ForEach(photoVM.photos, id: \.id) { photo in
                        if let url = URL(string: photo.url) {
                            AsyncImage(url: url) { image in
                                image.resizable().scaledToFit().frame(height: 100)
                            } placeholder: {
                                ProgressView()
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .navigationTitle("写真管理")
    }
}
