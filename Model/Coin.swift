import Foundation

//  Coin.swift
//  CryptoPulse
//
//  Created by Yael Luna on 10/01/26.

struct Coin: Identifiable, Codable {
    let id: String
    let symbol: String
    let name: String
    let image: String
    let currentPrice: Double
    let priceChangePercentage24H: Double
    let sparklineIn7D: Sparkline?
    

    enum CodingKeys: String, CodingKey {
        case id, symbol, name, image
        case currentPrice = "current_price"
        case priceChangePercentage24H = "price_change_percentage_24h"
        case sparklineIn7D = "sparkline_in_7d"
    }
}
struct Sparkline: Codable {
    let price: [Double]
}
struct MarketChartResponse: Codable {
    let prices: [[Double]] 
}
extension Coin {
    static let mock = Coin(
        id: "bitcoin",
        symbol: "btc",
        name: "Bitcoin",
        image: "https://assets.coingecko.com/coins/images/1/large/bitcoin.png",
        currentPrice: 45000.0,
        priceChangePercentage24H: 2.5,
        sparklineIn7D: Sparkline(price: [44000, 44500, 44200, 45000, 45500, 45000])
    )
}
enum TimeRange: String, CaseIterable {
    case day = "1D"
    case week = "1W"
    case month = "1M"
    case year = "1Y"
    case fiveYears = "5Y"
}
