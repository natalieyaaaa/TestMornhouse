//
//  ContentView.swift
//  TestMornhouse
//
//  Created by natautsu on 10.09.2025.
//

import SwiftUI
struct DetailScreen: View {
    
    var item: FactItem

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Число: \(item.number)")
                .font(.title2).bold()
            ScrollView {
                Text(item.fullText)
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
        .padding()
        .navigationTitle("Факт")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    DetailScreen(item: FactItem(id: UUID(), number: 2, preview: "", fullText: "fvfvfvvfv", timestamp: Date()))
}
