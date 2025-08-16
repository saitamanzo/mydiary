import SwiftUI
import FirebaseAuth
import UIKit

struct AuthGateView: View {
    @EnvironmentObject private var authVM: AuthViewModel

    var body: some View {
        ZStack {
            AppTheme.gradient.ignoresSafeArea()
            NavigationStack {
                Group {
                    if authVM.user != nil {
                        ContentView()
                    } else {
                        LoginScreen()
                    }
                }
            }
        }
        .animation(.easeInOut, value: authVM.user != nil)
    }
}

private struct LoginScreen: View {
    @EnvironmentObject private var authVM: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var showSignUp = false
    @State private var showToast = false

    var body: some View {
        ZStack {
            VStack(spacing: 20) {
            Spacer()
            Text("MyDiary")
                .font(.largeTitle.bold())
            Text("ログインして続行")
                .foregroundColor(.secondary)

            VStack(spacing: 12) {
                TextField("メールアドレス", text: $email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .textFieldStyle(.roundedBorder)
                SecureField("パスワード", text: $password)
                    .textFieldStyle(.roundedBorder)
            }
            .padding(.horizontal)

        Button("ログイン") { authVM.signIn(email: email, password: password) }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal)

            Button("Googleでログイン") {
                if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let rootVC = scene.windows.first?.rootViewController {
            authVM.signInWithGoogle(presentingVC: rootVC)
                }
            }
            .buttonStyle(SecondaryButtonStyle())
            .padding(.horizontal)

            Button("新規登録") { showSignUp = true }
                .buttonStyle(SecondaryButtonStyle())
                .padding(.horizontal)

            Spacer()
        }
        .overlay {
            if authVM.isLoading {
                ProgressView().progressViewStyle(.circular)
            }
        }
        .sheet(isPresented: $showSignUp) {
            VStack(spacing: 16) {
                Text("新規登録").font(.headline)
                TextField("メールアドレス", text: $email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                SecureField("パスワード", text: $password)
                Button("登録") {
                    authVM.signUp(email: email, password: password)
                }
                .buttonStyle(PrimaryButtonStyle())
                Button("閉じる") { showSignUp = false }
                    .buttonStyle(SecondaryButtonStyle())
            }
            .padding()
        }
        .padding(.bottom, 20)
        .safeAreaInset(edge: .bottom) {
            Group {
                if showToast, let message = authVM.errorMessage {
                    ToastView(message: message)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .padding(.bottom, 8)
                        .padding(.horizontal, 16)
                }
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.9), value: showToast)
        }
        .onChange(of: authVM.errorMessage, initial: false) { _, new in
            if let _ = new {
                showToast = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { showToast = false }
            }
        }
        .onChange(of: authVM.user, initial: false) { _, new in
            if new != nil { showSignUp = false }
        }
    }
}

}



