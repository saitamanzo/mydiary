import Foundation
import FirebaseFirestore
import FirebaseAuth

class PaymentService {
    private let db = Firestore.firestore()
    private let collection = "payments"
    private func userCollection() -> CollectionReference? {
        guard let uid = Auth.auth().currentUser?.uid else { return nil }
        return db.collection("users").document(uid).collection(collection)
    }
    
    func fetchPayments(completion: @escaping ([Payment]) -> Void) {
        guard let col = userCollection() else { completion([]); return }
        col
            .order(by: "date", descending: true)
            .getDocuments { snapshot, error in
                guard let documents = snapshot?.documents else {
                    completion([])
                    return
                }
                let payments: [Payment] = documents.compactMap { doc in
                    var data = doc.data()
                    data["id"] = doc.documentID
                    return PaymentService.decodePayment(data: data)
                }
                completion(payments)
            }
    }
    
    func addPayment(_ payment: Payment, completion: @escaping (Bool) -> Void) {
        guard let col = userCollection() else { completion(false); return }
        let dict = PaymentService.encodePayment(payment)
        col.addDocument(data: dict) { error in
            completion(error == nil)
        }
    }
    
    func updatePayment(_ payment: Payment, completion: @escaping (Bool) -> Void) {
        guard let id = payment.id else { completion(false); return }
        guard let col = userCollection() else { completion(false); return }
        let dict = PaymentService.encodePayment(payment)
        col.document(id).setData(dict, merge: false) { error in
            completion(error == nil)
        }
    }
    
    func deletePayment(_ payment: Payment, completion: @escaping (Bool) -> Void) {
        guard let id = payment.id else { completion(false); return }
        guard let col = userCollection() else { completion(false); return }
        col.document(id).delete { error in
            completion(error == nil)
        }
    }

    // MARK: - Encoding/Decoding
    private static func encodePayment(_ p: Payment) -> [String: Any] {
        var dict: [String: Any] = [
            "date": Timestamp(date: p.date),
            "amount": p.amount,
            "type": p.type,
            "category": p.category
        ]
        if let diaryEntryId = p.diaryEntryId { dict["diaryEntryId"] = diaryEntryId }
        if let location = p.location { dict["location"] = location }
        if let photoURL = p.photoURL { dict["photoURL"] = photoURL }
        if let notes = p.notes { dict["notes"] = notes }
        dict["method"] = p.method.rawValue
        if let detail = p.detail { dict["detail"] = detail }
        if let source = p.source { dict["source"] = source }
        return dict
    }

    private static func decodePayment(data: [String: Any]) -> Payment? {
        guard
            let dateAny = data["date"],
            let amount = data["amount"] as? Double,
            let type = data["type"] as? String,
            let category = data["category"] as? String,
            let methodRaw = data["method"] as? String,
            let method = PaymentMethod(rawValue: methodRaw)
        else { return nil }
        let date: Date
        if let ts = dateAny as? Timestamp { date = ts.dateValue() }
        else if let d = dateAny as? Date { date = d }
        else { return nil }
        return Payment(
            id: data["id"] as? String,
            date: date,
            amount: amount,
            type: type,
            category: category,
            diaryEntryId: data["diaryEntryId"] as? String,
            location: data["location"] as? String,
            photoURL: data["photoURL"] as? String,
            notes: data["notes"] as? String,
            method: method,
            detail: data["detail"] as? String,
            source: data["source"] as? String
        )
    }
}
