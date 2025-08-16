import Foundation
import Combine
import FirebaseAuth
import FirebaseCore
import GoogleSignIn
import FirebaseFirestore


class AuthService: ObservableObject {
    @Published var user: User?
    private let db = Firestore.firestore()

    init() {
        self.user = Auth.auth().currentUser
    }

    func signIn(email: String, password: String, completion: @escaping (String?) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            if let user = result?.user {
                self.user = user
                completion(nil)
            } else {
                completion(error?.localizedDescription)
            }
        }
    }

    func signUp(email: String, password: String, completion: @escaping (String?) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let user = result?.user {
                self.user = user
                self.saveUserToFirestore(user: user)
                completion(nil)
            } else {
                completion(error?.localizedDescription)
            }
        }
    }

    func signInWithGoogle(presentingVC: UIViewController, completion: @escaping (String?) -> Void) {
        if GIDSignIn.sharedInstance.configuration == nil, let clientID = FirebaseApp.app()?.options.clientID {
            GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)
        }
        GIDSignIn.sharedInstance.signIn(withPresenting: presentingVC) { result, error in
            if let error = error {
                completion(error.localizedDescription)
                return
            }
                        guard let user = result?.user else {
                            completion("Google authentication failed")
                            return
                        }
                        guard let idToken = user.idToken?.tokenString else {
                            completion("Google authentication failed")
                            return
                        }
                        let accessToken = user.accessToken.tokenString
                        let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: accessToken)
            Auth.auth().signIn(with: credential) { result, error in
                if let user = result?.user {
                    self.user = user
                    self.saveUserToFirestore(user: user)
                    completion(nil)
                } else {
                    completion(error?.localizedDescription)
                }
            }
        }
    }

    func signOut() {
        do {
            try Auth.auth().signOut()
            self.user = nil
        } catch {
            // エラー処理
        }
    }

    private func saveUserToFirestore(user: User) {
        let data: [String: Any] = [
            "uid": user.uid,
            "email": user.email ?? "",
            "createdAt": FieldValue.serverTimestamp()
        ]
        db.collection("users").document(user.uid).setData(data, merge: true)
    }
}
