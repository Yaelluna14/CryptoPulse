import SwiftUI

//  HomeView.swift
//  CryptoPulse
//
//  Created by Yael Luna on 10/01/26.

struct HomeView: View {
    @StateObject var viewModel = CoinViewModel()
    @State private var searchText = ""
    
    init() {
            UICollectionView.appearance().backgroundColor = .clear
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView {
                    LazyVStack(spacing: 0) {
                        if viewModel.isLoading {
                            ProgressView()
                                .tint(.white)
                                .padding(.top, 50)
                        } else {
                            ForEach(filteredCoins) { coin in
                                NavigationLink(destination: CoinDetailView(coin: coin)) {
                                    CoinRowView(coin: coin)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                }
                .refreshable {
                    await viewModel.fetchCoins()
                }
            }
            .preferredColorScheme(.dark)
            .navigationTitle("CryptoPulse")
            .searchable(text: $searchText, prompt: "Buscar moneda...")
            .toolbarColorScheme(.dark, for: .navigationBar) 
            .toolbarBackground(.visible, for: .navigationBar)
            .task {
                await viewModel.fetchCoins()
            }
        }
    }
    var filteredCoins: [Coin] {
        if searchText.isEmpty { return viewModel.coins }
        return viewModel.coins.filter { $0.name.lowercased().contains(searchText.lowercased()) }
    }
}
#Preview {
    HomeView()
}
