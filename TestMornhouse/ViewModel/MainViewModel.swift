//
//  MainViewModel.swift
//  TestMornhouse
//
//  Created by natautsu on 10.09.2025.
//

import Foundation

final class MainViewModel: ObservableObject {
    @Published var numberInput: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var history: [FactItem] = []

    private let network = NetworkService.shared
    private let core = CoreDataManager.shared
    
    @Published var item: FactItem? = nil

    init() {
        Task { await loadHistory() }
    }

    func loadHistory() async {
        do {
            let items = try core.fetchHistory()
            self.history = items
        } catch {
            print("Failed to fetch history: \(error)")
            self.history = []
        }
    }

    func getFact() async {
        errorMessage = nil
        guard let n = Int(numberInput.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            errorMessage = "Введіть коректне число"
            return
        }
        await fetchAndSave(number: n)
    }

    func getRandomFact() async {
        errorMessage = nil
        await fetchAndSaveRandom()
    }

    private func fetchAndSave(number: Int) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let raw = try await network.fetchFact(forNumber: number)
            let preview = Self.makePreview(from: raw)
            try core.saveFact(number: number, preview: preview, fullText: raw)
            await loadHistory()
            self.item = self.history.first
        } catch {
            errorMessage = "Не вдалося завантажити факт: \(error.localizedDescription)"
        }
    }

    private func fetchAndSaveRandom() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let (maybeNumber, raw) = try await network.fetchRandomMathFact()
            let preview = Self.makePreview(from: raw)
            let number = maybeNumber ?? 0
            try core.saveFact(number: number, preview: preview, fullText: raw)
            await loadHistory()
            self.item = self.history.first
        } catch {
            errorMessage = "Не вдалося завантажити випадковий факт: \(error.localizedDescription)"
        }
    }

    static func makePreview(from text: String) -> String {
        let singleLine = text.replacingOccurrences(of: "\n", with: " ")
        if singleLine.count <= 80 { return singleLine }
        let idx = singleLine.index(singleLine.startIndex, offsetBy: 77)
        return String(singleLine[..<idx]) + "..."
    }
}
