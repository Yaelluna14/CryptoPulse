import Foundation
internal import Combine

//  CoinViewModel.swift
//  CryptoPulse
//
//  Created by Yael Luna on 10/01/26.

@MainActor
class CoinViewModel: ObservableObject {
    
    @Published var coins: [Coin] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedRange: TimeRange = .day
    @Published var historicalPrices: [Double] = []
    

    private let urlString = "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=20&page=1&sparkline=true&price_change_percentage=24h"

    func fetchCoins() async {
        isLoading = true
        errorMessage = nil
        
        guard let url = URL(string: urlString) else { return }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard (response as? HTTPURLResponse)?.statusCode == 200 else {
                self.errorMessage = "Error en el servidor"
                return
            }
            let decodedCoins = try JSONDecoder().decode([Coin].self, from: data)
            
            self.coins = decodedCoins
            self.isLoading = false
            
        } catch {
            self.errorMessage = "Error al cargar datos: \(error.localizedDescription)"
            self.isLoading = false
        }
    }
    // MARK: - Networking
    /// Descarga datos históricos de la API para un rango específico.
    /// - Parameters:
    ///   - coinId: El identificador único de la moneda (ej. "bitcoin").
    ///   - range: El periodo de tiempo seleccionado por el usuario.
    func fetchHistoricalData(coinId: String, range: TimeRange) async {
        // Usamos el endpoint de market_chart porque el básico no incluye historial
        let days: String
        switch range {
            case .day: days = "1"
            case .week: days = "7"
            case .month: days = "30"
            case .year: days = "365"
            case .fiveYears: days = "1825"
        }
        
        let urlString = "https://api.coingecko.com/api/v3/coins/\(coinId)/market_chart?vs_currency=usd&days=\(days)"
        
        guard let url = URL(string: urlString) else { return }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let result = try JSONDecoder().decode(MarketChartResponse.self, from: data)
            
            // La API devuelve [Timestamp, Precio], solo necesitamos el Precio (índice 1)
            self.historicalPrices = result.prices.map { $0[1] }
        } catch {
            print("Error cargando historial: \(error)")
        }
    }
}
