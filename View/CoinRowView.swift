import SwiftUI

//  CoinRowView.swift
//  CryptoPulse
//
//  Created by Yael Luna on 10/01/26.

struct CoinRowView: View {
    let coin: Coin

    var body: some View {
        HStack(spacing: 12) {

            AsyncImage(url: URL(string: coin.image)) { image in
                image.resizable().scaledToFit()
            } placeholder: {
                Circle().fill(Color.secondary.opacity(0.2))
            }
            .frame(width: 32, height: 32)
            .shadow(color: .black.opacity(0.2), radius: 4)

            VStack(alignment: .leading, spacing: 4) {
                Text(coin.name).font(.headline).foregroundColor(.white)
                Text(coin.symbol.uppercased()).font(.caption).foregroundColor(.gray)
            }

            Spacer()

            if let prices = coin.sparklineIn7D?.price {
                ChartView(data: prices, lineColor: coin.priceChangePercentage24H >= 0 ? .green : .red)
                    .padding(.horizontal, 8)
            }

            VStack(alignment: .trailing, spacing: 4) {
                Text(coin.currentPrice.formatted(.currency(code: "USD")))
                    .font(.subheadline).bold()
                
                Text("\(coin.priceChangePercentage24H, specifier: "%.2f")%")
                    .font(.caption)
                    .foregroundColor(coin.priceChangePercentage24H >= 0 ? .green : .red)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(.white.opacity(0.05))
                .background(
                    
                    RoundedRectangle(cornerRadius: 15)
                        .fill(.ultraThinMaterial)
                        .opacity(0.5)
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(.white.opacity(0.1), lineWidth: 1)
        )
        .padding(.horizontal)
        .padding(.vertical, 4)
    }
}
#Preview {
    Group {
        CoinRowView(coin: .mock)
            .previewDisplayName("Subiendo")
        
        CoinRowView(coin: .mock) 
            .preferredColorScheme(.dark)
            .previewDisplayName("Modo Oscuro")
    }
    .padding()
    .previewLayout(.sizeThatFits)
}
