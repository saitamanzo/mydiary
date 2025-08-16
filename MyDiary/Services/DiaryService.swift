import Foundation
import FirebaseFirestore
import FirebaseAuth

class DiaryService {
    private let db = Firestore.firestore()
    private let collection = "diaryEntries"

    private func userCollection() -> CollectionReference? {
        guard let uid = Auth.auth().currentUser?.uid else { return nil }
        return db.collection("users").document(uid).collection(collection)
    }

    private func userPaymentsCollection() -> CollectionReference? {
        guard let uid = Auth.auth().currentUser?.uid else { return nil }
        return db.collection("users").document(uid).collection("payments")
    }
    
    func fetchEntries(completion: @escaping ([DiaryEntry]) -> Void) {
        guard let col = userCollection() else { completion([]); return }
        col
            .order(by: "date", descending: true)
            .getDocuments { snapshot, error in
                guard let documents = snapshot?.documents else {
                    completion([])
                    return
                }
                let entries: [DiaryEntry] = documents.compactMap { doc in
                    var data = doc.data()
                    data["id"] = doc.documentID
                    return DiaryService.decodeDiaryEntry(data: data)
                }
                completion(entries)
            }
    }
    
    func addEntry(_ entry: DiaryEntry, completion: @escaping (Bool, String?) -> Void) {
        guard let col = userCollection() else { completion(false, nil); return }
        let dict = DiaryService.encodeDiaryEntry(entry)
        var ref: DocumentReference? = nil
        ref = col.addDocument(data: dict) { error in
            completion(error == nil, error == nil ? ref?.documentID : nil)
        }
    }
    
    func updateEntry(_ entry: DiaryEntry, completion: @escaping (Bool, String?) -> Void) {
        guard let id = entry.id else { completion(false, nil); return }
        guard let col = userCollection() else { completion(false, nil); return }
        let dict = DiaryService.encodeDiaryEntry(entry)
        col.document(id).setData(dict, merge: false) { error in
            completion(error == nil, error == nil ? id : nil)
        }
    }
    
    func deleteEntry(_ entry: DiaryEntry, completion: @escaping (Bool) -> Void) {
        guard let id = entry.id else { completion(false); return }
        guard let diaryCol = userCollection() else { completion(false); return }

        // 1) 関連する同期済みPaymentを削除（source == "diaryEmbedded" && diaryEntryId == id）
        if let paymentsCol = userPaymentsCollection() {
            paymentsCol
                .whereField("diaryEntryId", isEqualTo: id)
                .whereField("source", isEqualTo: "diaryEmbedded")
                .getDocuments { [weak self] snapshot, _ in
                    let group = DispatchGroup()
                    snapshot?.documents.forEach { doc in
                        group.enter()
                        doc.reference.delete { _ in group.leave() }
                    }
                    group.notify(queue: .main) {
                        // 2) 日記本体を削除
                        diaryCol.document(id).delete { error in
                            completion(error == nil)
                        }
                    }
                }
        } else {
            // 支払いコレクションにアクセスできない場合でも日記本体の削除は継続
            diaryCol.document(id).delete { error in
                completion(error == nil)
            }
        }
    }

    // MARK: - Encoding/Decoding Helpers
    private static func encodeDiaryEntry(_ entry: DiaryEntry) -> [String: Any] {
        var dict: [String: Any] = [
            "date": Timestamp(date: entry.date),
            "text": entry.text,
            "category": entry.category,
            "photos": entry.photos,
            "tags": entry.tags
        ]
        if let location = entry.location { dict["location"] = location }
        if let rating = entry.rating { dict["rating"] = rating }
        if let wishlist = entry.wishlist { dict["wishlist"] = wishlist.map { encodeWishItem($0) } }
        if let events = entry.events { dict["events"] = events.map { encodeEvent($0) } }
        if let feelings = entry.feelings { dict["feelings"] = feelings.map { encodeFeeling($0) } }
        if let learnings = entry.learnings { dict["learnings"] = learnings.map { encodeLearning($0) } }
        if let payments = entry.payments { dict["payments"] = payments.map { encodeDiaryPaymentItem($0) } }
        return dict
    }

    private static func decodeDiaryEntry(data: [String: Any]) -> DiaryEntry? {
        guard
            let dateAny = data["date"],
            let text = data["text"] as? String,
            let category = data["category"] as? String,
            let photos = data["photos"] as? [String],
            let tags = data["tags"] as? [String]
        else { return nil }

        let date: Date
        if let ts = dateAny as? Timestamp { date = ts.dateValue() }
        else if let d = dateAny as? Date { date = d }
        else { return nil }

        let id = data["id"] as? String
        let location = data["location"] as? String
        let rating = data["rating"] as? Int

        let wishlist: [WishItem]? = (data["wishlist"] as? [[String: Any]])?.compactMap { decodeWishItem($0) }
        let events: [Event]? = (data["events"] as? [[String: Any]])?.compactMap { decodeEvent($0) }
        let feelings: [Feeling]? = (data["feelings"] as? [[String: Any]])?.compactMap { decodeFeeling($0) }
        let learnings: [Learning]? = (data["learnings"] as? [[String: Any]])?.compactMap { decodeLearning($0) }
        let payments: [DiaryPaymentItem]? = (data["payments"] as? [[String: Any]])?.compactMap { decodeDiaryPaymentItem($0) }

        return DiaryEntry(
            id: id,
            date: date,
            text: text,
            category: category,
            location: location,
            photos: photos,
            rating: rating,
            tags: tags,
            wishlist: wishlist,
            events: events,
            feelings: feelings,
            learnings: learnings,
            payments: payments
        )
    }

    private static func encodeWishItem(_ item: WishItem) -> [String: Any] {
        var dict: [String: Any] = [
            "id": item.id.uuidString,
            "name": item.name
        ]
        if let price = item.price { dict["price"] = price }
        if let plannedDate = item.plannedDate { dict["plannedDate"] = Timestamp(date: plannedDate) }
        if let priority = item.priority { dict["priority"] = priority }
        if let photoURL = item.photoURL { dict["photoURL"] = photoURL }
        if let link = item.link { dict["link"] = link }
        return dict
    }

    private static func decodeWishItem(_ data: [String: Any]) -> WishItem? {
        guard let name = data["name"] as? String else { return nil }
        var item = WishItem(
            id: (data["id"] as? String).flatMap(UUID.init) ?? UUID(),
            name: name,
            price: data["price"] as? Double,
            plannedDate: (data["plannedDate"] as? Timestamp)?.dateValue(),
            priority: data["priority"] as? Int,
            photoURL: data["photoURL"] as? String,
            link: data["link"] as? String
        )
        return item
    }

    private static func encodeEvent(_ e: Event) -> [String: Any] {
        var dict: [String: Any] = [
            "name": e.name,
            "date": Timestamp(date: e.date),
            "participants": e.participants
        ]
        if let photoURL = e.photoURL { dict["photoURL"] = photoURL }
        if let comment = e.comment { dict["comment"] = comment }
        if let rating = e.rating { dict["rating"] = rating }
        return dict
    }

    private static func decodeEvent(_ data: [String: Any]) -> Event? {
        guard
            let name = data["name"] as? String,
            let dateAny = data["date"],
            let participants = data["participants"] as? [String]
        else { return nil }
        let date: Date
        if let ts = dateAny as? Timestamp { date = ts.dateValue() }
        else if let d = dateAny as? Date { date = d }
        else { return nil }
        return Event(
            name: name,
            date: date,
            participants: participants,
            photoURL: data["photoURL"] as? String,
            comment: data["comment"] as? String,
            rating: data["rating"] as? Int
        )
    }

    private static func encodeFeeling(_ f: Feeling) -> [String: Any] {
        var dict: [String: Any] = [
            "mood": f.mood,
            "tags": f.tags
        ]
        if let weather = f.weather { dict["weather"] = weather }
        return dict
    }

    private static func decodeFeeling(_ data: [String: Any]) -> Feeling? {
        guard let mood = data["mood"] as? String, let tags = data["tags"] as? [String] else { return nil }
        return Feeling(mood: mood, tags: tags, weather: data["weather"] as? String)
    }

    private static func encodeLearning(_ l: Learning) -> [String: Any] {
        var dict: [String: Any] = [
            "title": l.title,
            "notes": l.notes
        ]
        if let referenceURL = l.referenceURL { dict["referenceURL"] = referenceURL }
        if let reviewDate = l.reviewDate { dict["reviewDate"] = Timestamp(date: reviewDate) }
        return dict
    }

    private static func decodeLearning(_ data: [String: Any]) -> Learning? {
        guard let title = data["title"] as? String, let notes = data["notes"] as? String else { return nil }
        return Learning(
            title: title,
            notes: notes,
            referenceURL: data["referenceURL"] as? String,
            reviewDate: (data["reviewDate"] as? Timestamp)?.dateValue()
        )
    }

    private static func encodeDiaryPaymentItem(_ i: DiaryPaymentItem) -> [String: Any] {
        var dict: [String: Any] = [
            "id": i.id.uuidString,
            "category": i.category,
            "amount": i.amount,
            "method": i.method.rawValue
        ]
        if let description = i.description { dict["description"] = description }
        return dict
    }

    private static func decodeDiaryPaymentItem(_ data: [String: Any]) -> DiaryPaymentItem? {
        guard
            let category = data["category"] as? String,
            let amount = data["amount"] as? Double,
            let methodRaw = data["method"] as? String,
            let method = PaymentMethod(rawValue: methodRaw)
        else { return nil }
        return DiaryPaymentItem(
            id: (data["id"] as? String).flatMap(UUID.init) ?? UUID(),
            category: category,
            amount: amount,
            description: data["description"] as? String,
            method: method
        )
    }
}
