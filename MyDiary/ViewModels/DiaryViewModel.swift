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
        service.addEntry(entry) { [weak self] success in
            if success { self?.fetchEntries() }
        }
    }
    
    func updateEntry(_ entry: DiaryEntry) {
        service.updateEntry(entry) { [weak self] success in
            if success { self?.fetchEntries() }
        }
    }
    
    func deleteEntry(_ entry: DiaryEntry) {
        service.deleteEntry(entry) { [weak self] success in
            if success { self?.fetchEntries() }
        }
    }
}
