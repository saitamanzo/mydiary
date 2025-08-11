import Foundation
import Combine

class PaymentViewModel: ObservableObject {
    @Published var payments: [Payment] = []
    private let service = PaymentService()
    private var cancellables = Set<AnyCancellable>()
    
    func fetchPayments() {
        service.fetchPayments { [weak self] payments in
            DispatchQueue.main.async {
                self?.payments = payments
            }
        }
    }
    
    func addPayment(_ payment: Payment) {
        service.addPayment(payment) { [weak self] success in
            if success { self?.fetchPayments() }
        }
    }
    
    func updatePayment(_ payment: Payment) {
        service.updatePayment(payment) { [weak self] success in
            if success { self?.fetchPayments() }
        }
    }
    
    func deletePayment(_ payment: Payment) {
        service.deletePayment(payment) { [weak self] success in
            if success { self?.fetchPayments() }
        }
    }
}
