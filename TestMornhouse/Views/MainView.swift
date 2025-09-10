//
//  MainView.swift
//  TestMornhouse
//
//  Created by natautsu on 10.09.2025.
//

import Foundation
import SwiftUI

struct MainView: View {
    @StateObject private var vm = MainViewModel()

    var body: some View {
        
        NavigationView {
            VStack(spacing: 12) {
                
                topSection
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 12).strokeBorder())
                    .padding([.leading, .trailing])

                Text("Історія пошуків")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)

                historyList

                Spacer()
                
            }
            .navigationTitle("Цікаві факти про числа")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if vm.isLoading {
                        ProgressView()
                    }
                }
            }
            .alert(item: Binding(get: { vm.errorMessage == nil ? nil : vm.errorMessage! }, set: { _ in vm.errorMessage = nil })) { msg in
                Alert(title: Text("Помилка"), message: Text(msg), dismissButton: .default(Text("ОК")))
            }
        }
    }

    private var topSection: some View {
        VStack(spacing: 10) {
            HStack {
                TextField("Введіть число...", text: $vm.numberInput)
                    .keyboardType(.numbersAndPunctuation)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                Button("Отримати факт") {
                    Task { await vm.getFact() }

                }
                .disabled(vm.isLoading)
                
                NavigationLink(
                    destination: Group {
                        if let item = vm.item {
                            DetailScreen(item: item)
                        } else {
                            EmptyView()
                        }
                    },
                    isActive: Binding(
                        get: { vm.item != nil },
                        set: { if !$0 { vm.item = nil } }
                    )
                ) {
                    EmptyView()
                }
            }

            Button("Отримати факт про випадкове число") {
                Task { await vm.getRandomFact() }
            }
            .disabled(vm.isLoading)
        }
    }

    private var historyList: some View {
        List {
            ForEach(vm.history) { item in
                NavigationLink {
                    DetailScreen(item: item)
            } label: {
                    HStack {
                        Text("\(item.number)")
                            .font(.system(.body, design: .monospaced))
                            .frame(width: 60, alignment: .leading)
                        Text(item.preview)
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }
                    .padding(.vertical, 6)
                }
            }
        }
        .listStyle(PlainListStyle())
    }
}


#Preview {
    MainView()
}

extension String: Identifiable {
    public var id: String { self }
}
