import SwiftUI
import FirebaseAuth
import UIKit

struct SettingsView: View {
    @EnvironmentObject private var authVM: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var showSignUp = false
    @State private var showError = false
    var body: some View {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("アカウント")
                            .font(.headline)
                    if let user = authVM.user {
                        Text("ユーザーID: \(user.uid)")
                        if let email = user.email {
                            Text("メール: \(email)")
                        }
                        Button("サインアウト") { authVM.signOut() }
                            .buttonStyle(SecondaryButtonStyle())
                    } else {
                        TextField("メールアドレス", text: $email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                        SecureField("パスワード", text: $password)
                        HStack(spacing: 12) {
                            Button("ログイン") { authVM.signIn(email: email, password: password) }
                                .buttonStyle(PrimaryButtonStyle())
                            Button("新規登録") { showSignUp = true }
                                .buttonStyle(SecondaryButtonStyle())
                        }
                        Button("Googleでログイン") {
                            if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                               let rootVC = scene.windows.first?.rootViewController {
                                authVM.signInWithGoogle(presentingVC: rootVC)
                            }
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                    }
                    .appCard()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("通知・エクスポート・プライバシー")
                            .font(.headline)
                        Text("通知設定（未実装）")
                        Text("データエクスポート（未実装）")
                        Text("プライバシー設定（未実装）")
                    }
                    .appCard()
                }
                .padding()
            }
            .navigationTitle("設定")
            .alert(isPresented: $showError) {
                Alert(title: Text("エラー"), message: Text(authVM.errorMessage ?? ""), dismissButton: .default(Text("OK")))
            }
            .sheet(isPresented: $showSignUp) {
                VStack(spacing: 16) {
                    Text("新規登録")
                        .font(.title3.bold())
                    TextField("メールアドレス", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    SecureField("パスワード", text: $password)
                    Button("登録") {
                        authVM.signUp(email: email, password: password)
                        showSignUp = false
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    Button("閉じる") {
                        showSignUp = false
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
                .padding()
            }
            .onChange(of: authVM.errorMessage, initial: false) { _, err in
                showError = err != nil
            }
    }
}
