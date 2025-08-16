import Foundation
import Combine
import FirebaseAuth
import UIKit

class AuthViewModel: ObservableObject {
    @Published var user: User?
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    private let service = AuthService()
    private var cancellables = Set<AnyCancellable>()

    init() {
        self.user = service.user
    }

    func signIn(email: String, password: String) {
    isLoading = true
    service.signIn(email: email, password: password) { [weak self] error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.errorMessage = error
                } else {
                    self?.user = self?.service.user
                }
        self?.isLoading = false
            }
        }
    }

    func signUp(email: String, password: String) {
    isLoading = true
    service.signUp(email: email, password: password) { [weak self] error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.errorMessage = error
                } else {
                    self?.user = self?.service.user
                }
        self?.isLoading = false
            }
        }
    }

    func signInWithGoogle(presentingVC: UIViewController) {
    isLoading = true
    service.signInWithGoogle(presentingVC: presentingVC) { [weak self] error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.errorMessage = error
                } else {
                    self?.user = self?.service.user
                }
        self?.isLoading = false
            }
        }
    }

    func signOut() {
        service.signOut()
        self.user = nil
    }
}
