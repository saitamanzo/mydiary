import SwiftUI
import FirebaseAuth
import UIKit

struct SettingsView: View {
    @StateObject private var authVM = AuthViewModel()
    @State private var email = ""
    @State private var password = ""
    @State private var showSignUp = false
    @State private var showError = false
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("アカウント")) {
                    if let user = authVM.user {
                        Text("ユーザーID: \(user.uid)")
                        if let email = user.email {
                            Text("メール: \(email)")
                        }
                        Button("サインアウト") {
                            authVM.signOut()
                        }
                    } else {
                        TextField("メールアドレス", text: $email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                        SecureField("パスワード", text: $password)
                        HStack {
                            Button("ログイン") {
                                authVM.signIn(email: email, password: password)
                            }
                            Button("新規登録") {
                                showSignUp = true
                            }
                        }
                        Button("Googleでログイン") {
                            if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                               let rootVC = scene.windows.first?.rootViewController {
                                authVM.signInWithGoogle(presentingVC: rootVC)
                            }
                        }
                    }
                }
                Section(header: Text("通知・エクスポート・プライバシー")) {
                    Text("通知設定（未実装）")
                    Text("データエクスポート（未実装）")
                    Text("プライバシー設定（未実装）")
                }
            }
            .navigationTitle("設定")
            .alert(isPresented: $showError) {
                Alert(title: Text("エラー"), message: Text(authVM.errorMessage ?? ""), dismissButton: .default(Text("OK")))
            }
            .sheet(isPresented: $showSignUp) {
                VStack {
                    Text("新規登録")
                        .font(.headline)
                    TextField("メールアドレス", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    SecureField("パスワード", text: $password)
                    Button("登録") {
                        authVM.signUp(email: email, password: password)
                        showSignUp = false
                    }
                    Button("閉じる") {
                        showSignUp = false
                    }
                }
                .padding()
            }
            .onChange(of: authVM.errorMessage) { err in
                showError = err != nil
            }
        }
    }
}
