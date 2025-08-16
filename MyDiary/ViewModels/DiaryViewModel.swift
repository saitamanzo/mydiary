import Foundation
import Combine

class DiaryViewModel: ObservableObject {
    @Published var entries: [DiaryEntry] = []
    private let service = DiaryService()
    private var cancellables = Set<AnyCancellable>()
    
    func fetchEntries() {
        service.fetchEntries { [weak self] entries in
            DispatchQueue.main.async {
                self?.entries = entries
            }
        }
    }
    
    func addEntry(_ entry: DiaryEntry) {
        service.addEntry(entry) { [weak self] success, newId in
            if success {
                var e = entry
                e.id = newId
                self?.syncEmbeddedPaymentsToCollection(entry: e)
                self?.fetchEntries()
            }
        }
    }
    
    func updateEntry(_ entry: DiaryEntry) {
        service.updateEntry(entry) { [weak self] success, _ in
            if success {
                self?.syncEmbeddedPaymentsToCollection(entry: entry)
                self?.fetchEntries()
            }
        }
    }
    
    func deleteEntry(_ entry: DiaryEntry) {
        service.deleteEntry(entry) { [weak self] success in
            if success { self?.fetchEntries() }
        }
    }
}

extension DiaryViewModel {
    private func syncEmbeddedPaymentsToCollection(entry: DiaryEntry) {
        guard let entryId = entry.id else { return }
        let paymentService = PaymentService()
        // 一旦この日記に紐づいた既存の同期済みPaymentを削除し、最新の明細で置換
        paymentService.fetchPayments { payments in
            let targets = payments.filter { $0.diaryEntryId == entryId && $0.source == "diaryEmbedded" }
            targets.forEach { paymentService.deletePayment($0) { _ in } }
            guard let items = entry.payments else { return }
            for i in items {
                let p = Payment(id: nil,
                                date: entry.date,
                                amount: i.amount,
                                type: "expense",
                                category: i.category,
                                diaryEntryId: entryId,
                                location: nil,
                                photoURL: nil,
                                notes: i.description,
                                method: i.method,
                                detail: nil,
                                source: "diaryEmbedded")
                paymentService.addPayment(p) { _ in }
            }
        }
    }
}
