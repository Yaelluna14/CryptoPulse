import SwiftUI
import Charts

//  CoinDetailView.swift
//  CryptoPulse
//
//  Created by Yael Luna on 17/02/26.

struct CoinDetailView: View {
    let coin: Coin
    @State private var selectedTimeRange: TimeRange = .day
    @StateObject var viewModel = CoinViewModel()
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    
                    headerSection
                    
                    Picker("Rango de tiempo", selection: $selectedTimeRange) {
                        ForEach(TimeRange.allCases, id: \.self) { range in
                            Text(range.rawValue).tag(range)
                        }
                    }
                    .pickerStyle(.segmented)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
                    .padding(.horizontal)
                    
                    chartSection
                        .frame(height: 250)
                        .padding()
                        .background(.white.opacity(0.05))
                        .cornerRadius(20)
                        .chartYScale(domain: .automatic(includesZero: false))
                        .animation(.easeInOut, value: selectedTimeRange)
                    
                    statsGrid
                }
                .padding()
            }
        }
        .onAppear {
            Task {
                await viewModel.fetchHistoricalData(coinId: coin.id, range: selectedTimeRange)
            }
        }
        .onChange(of: selectedTimeRange) { oldValue, newValue in
            Task {
                await viewModel.fetchHistoricalData(coinId: coin.id, range: newValue)
            }
        }
        .navigationTitle(coin.name)
        .navigationBarTitleDisplayMode(.inline)
        .preferredColorScheme(.dark)
    }
    
    private var headerSection: some View {
        VStack(spacing: 8) {
            Text(coin.currentPrice.formatted(.currency(code: "USD")))
                .font(.system(size: 40, weight: .bold, design: .rounded))
            
            Text("\(coin.priceChangePercentage24H >= 0 ? "+" : "")\(coin.priceChangePercentage24H, specifier: "%.2f")%")
                .font(.title3)
                .foregroundColor(coin.priceChangePercentage24H >= 0 ? .green : .red)
        }
        .padding(.top)
    }

    private var chartSection: some View {
            Chart {
                ForEach(Array(viewModel.historicalPrices.enumerated()), id: \.offset) { index, value in
                    LineMark(
                        x: .value("Punto", index),
                        y: .value("Precio", value)
                    )
                    .foregroundStyle(coin.priceChangePercentage24H >= 0 ? .green : .red)
                    .interpolationMethod(.catmullRom)
                    
                    AreaMark(
                        x: .value("Punto", index),
                        y: .value("Precio", value)
                    )
                    .foregroundStyle(LinearGradient(
                        colors: [coin.priceChangePercentage24H >= 0 ? .green.opacity(0.3) : .red.opacity(0.3), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    ))
                }
            }
            .chartYScale(domain: .automatic(includesZero: false))
            .chartXAxis(.hidden)
            .animation(.easeInOut, value: viewModel.historicalPrices)
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
            StatCard(title: "Market Cap Rank", value: "#\(coin.id.count)")
            StatCard(title: "Simbolo", value: coin.symbol.uppercased())
            StatCard(title: "Alta 24h", value: (coin.currentPrice * 1.02).formatted(.currency(code: "USD")))
            StatCard(title: "Baja 24h", value: (coin.currentPrice * 0.98).formatted(.currency(code: "USD")))
        }
    }
}


struct StatCard: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.caption).foregroundColor(.gray)
            Text(value).font(.headline).foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(15)
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(.white.opacity(0.1), lineWidth: 0.5))
    }
}
#Preview {
    NavigationView {
        CoinDetailView(coin: .mock)
    }
}
