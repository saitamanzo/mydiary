import Foundation
import FirebaseFirestore
//import FirebaseFirestoreSwift

class PaymentService {
    private let db = Firestore.firestore()
    private let collection = "payments"
    
    func fetchPayments(completion: @escaping ([Payment]) -> Void) {
        db.collection(collection)
            .order(by: "date", descending: true)
            .getDocuments { snapshot, error in
                guard let documents = snapshot?.documents else {
                    completion([])
                    return
                }
                let payments = documents.compactMap { doc -> Payment? in
                    try? doc.data(as: Payment.self)
                }
                completion(payments)
            }
    }
    
    func addPayment(_ payment: Payment, completion: @escaping (Bool) -> Void) {
        do {
            _ = try db.collection(collection).addDocument(from: payment) { error in
                completion(error == nil)
            }
        } catch {
            completion(false)
        }
    }
    
    func updatePayment(_ payment: Payment, completion: @escaping (Bool) -> Void) {
        guard let id = payment.id else { completion(false); return }
        do {
            try db.collection(collection).document(id).setData(from: payment) { error in
                completion(error == nil)
            }
        } catch {
            completion(false)
        }
    }
    
    func deletePayment(_ payment: Payment, completion: @escaping (Bool) -> Void) {
        guard let id = payment.id else { completion(false); return }
        db.collection(collection).document(id).delete { error in
            completion(error == nil)
        }
    }
}
