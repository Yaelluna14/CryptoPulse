import SwiftUI
import Charts

//  ChartView.swift
//  CryptoPulse
//
//  Created by Yael Luna on 10/01/26.

struct ChartView: View {
    let data: [Double]
    let lineColor: Color

    var body: some View {
        Chart {
            ForEach(Array(data.enumerated()), id: \.offset) { index, value in
                LineMark(
                    x: .value("Tiempo", index),
                    y: .value("Precio", value)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(lineColor)
            }
        }
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .frame(width: 80, height: 40) 
    }
}
#Preview {
    ChartView(
        data: [10, 20, 15, 30, 25, 40, 35],
        lineColor: .green
    )
    .padding()
    .previewLayout(.sizeThatFits)
}
