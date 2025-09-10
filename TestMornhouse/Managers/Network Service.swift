//
//  Network Service.swift
//  TestMornhouse
//
//  Created by natautsu on 10.09.2025.
//

import Foundation

enum NumberAPI {
    
    static func urlFor(number: Int) -> URL { URL(string: "http://numbersapi.com/\(number)")! }
    static var urlForRandomMath: URL { URL(string: "http://numbersapi.com/random/math")! }
}

final class NetworkService {
    static let shared = NetworkService()
    
    func fetchFact(forNumber number: Int) async throws -> String {
        let url = NumberAPI.urlFor(number: number)
        return try await fetchRaw(url: url)
    }
    
    func fetchRandomMathFact() async throws -> (number: Int?, text: String) {
        let url = NumberAPI.urlForRandomMath
        let text = try await fetchRaw(url: url)
        if let firstSpaceIndex = text.firstIndex(of: " ") {
            let firstToken = String(text[..<firstSpaceIndex])
            if let n = Int(firstToken.filter({ $0.isNumber || $0 == "-" })) {
                return (n, text)
            }
        }
        return (nil, text)
    }
    
    private func fetchRaw(url: URL) async throws -> String {
        var request = URLRequest(url: url)
        request.timeoutInterval = 15
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        guard let s = String(data: data, encoding: .utf8) else {
            throw URLError(.cannotDecodeContentData)
        }
        return s
    }
}
