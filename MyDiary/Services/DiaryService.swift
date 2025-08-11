import Foundation
import FirebaseFirestore
//import FirebaseFirestoreSwift

class DiaryService {
    private let db = Firestore.firestore()
    private let collection = "diaryEntries"
    
    func fetchEntries(completion: @escaping ([DiaryEntry]) -> Void) {
        db.collection(collection)
            .order(by: "date", descending: true)
            .getDocuments { snapshot, error in
                guard let documents = snapshot?.documents else {
                    completion([])
                    return
                }
                let entries = documents.compactMap { doc -> DiaryEntry? in
                    try? doc.data(as: DiaryEntry.self)
                }
                completion(entries)
            }
    }
    
    func addEntry(_ entry: DiaryEntry, completion: @escaping (Bool) -> Void) {
        do {
            _ = try db.collection(collection).addDocument(from: entry) { error in
                completion(error == nil)
            }
        } catch {
            completion(false)
        }
    }
    
    func updateEntry(_ entry: DiaryEntry, completion: @escaping (Bool) -> Void) {
        guard let id = entry.id else { completion(false); return }
        do {
            try db.collection(collection).document(id).setData(from: entry) { error in
                completion(error == nil)
            }
        } catch {
            completion(false)
        }
    }
    
    func deleteEntry(_ entry: DiaryEntry, completion: @escaping (Bool) -> Void) {
        guard let id = entry.id else { completion(false); return }
        db.collection(collection).document(id).delete { error in
            completion(error == nil)
        }
    }
}
