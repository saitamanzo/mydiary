import SwiftUI

struct PhotoView: View {
    @StateObject private var photoVM = PhotoViewModel()
    @State private var showImagePicker = false
    @State private var selectedImage: UIImage? = nil
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("写真管理・添付・検索")
                    .font(.title3.bold())
                    .padding(.horizontal)
                Button("写真を追加") { showImagePicker = true }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal)
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(image: $selectedImage)
            }
                if let image = selectedImage {
                    VStack(alignment: .leading, spacing: 12) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 220)
                            .clipped()
                            .cornerRadius(12)
                        Button("アップロード") {
                            if let data = image.jpegData(compressionQuality: 0.8) {
                                let fileName = "photo_\(Int(Date().timeIntervalSince1970)).jpg"
                                photoVM.uploadPhoto(data: data, fileName: fileName)
                                selectedImage = nil
                            }
                        }
                        .buttonStyle(SecondaryButtonStyle())
                    }
                    .padding(.horizontal)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("写真一覧")
                        .font(.headline)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(photoVM.photos, id: \.id) { photo in
                                if let url = URL(string: photo.url) {
                                    AsyncImage(url: url) { image in
                                        image.resizable().scaledToFill().frame(width: 140, height: 100).clipped().cornerRadius(10)
                                    } placeholder: {
                                        ZStack { ProgressView() }.frame(width: 140, height: 100).background(Color.secondary.opacity(0.08)).cornerRadius(10)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)
                .appCard()
                .padding(.horizontal)
            }
        }
        .navigationTitle("写真管理")
    }
}
