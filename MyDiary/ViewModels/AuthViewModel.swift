import Foundation
import Combine
import FirebaseAuth
import UIKit

class AuthViewModel: ObservableObject {
    @Published var user: User?
    @Published var errorMessage: String?
    private let service = AuthService()
    private var cancellables = Set<AnyCancellable>()

    init() {
        self.user = service.user
    }

    func signIn(email: String, password: String) {
        service.signIn(email: email, password: password) { [weak self] error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.errorMessage = error
                } else {
                    self?.user = self?.service.user
                }
            }
        }
    }

    func signUp(email: String, password: String) {
        service.signUp(email: email, password: password) { [weak self] error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.errorMessage = error
                } else {
                    self?.user = self?.service.user
                }
            }
        }
    }

    func signInWithGoogle(presentingVC: UIViewController) {
        service.signInWithGoogle(presentingVC: presentingVC) { [weak self] error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.errorMessage = error
                } else {
                    self?.user = self?.service.user
                }
            }
        }
    }

    func signOut() {
        service.signOut()
        self.user = nil
    }
}
