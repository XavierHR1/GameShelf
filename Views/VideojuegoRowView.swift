//
//  VideojuegoRowView.swift
//  GameShelf
//
//  Created by alumne2 on 9/11/26.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

struct VideojuegoRowView: View {
    let videojuego: Videojuego
    
    private func coverImage(named name: String) -> Image {
        #if canImport(UIKit)
        if let ui = UIImage(named: name) {
            return Image(uiImage: ui)
        } else {
            #if DEBUG
            print("⚠️ Carátula no encontrada: \(name)")
            #endif
            return Image(systemName: "photo")
        }
        #elseif canImport(AppKit)
        if let ns = NSImage(named: name) {
            return Image(nsImage: ns)
        } else {
            return Image(systemName: "photo")
        }
        #else
        return Image(name)
        #endif
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Miniatura de portada
            coverImage(named: videojuego.nombreImagen)
                .resizable()
                .scaledToFill()
                .frame(width: 44, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .accessibilityHidden(true)
            
            VStack(alignment: .leading, spacing: 4) {
                // Título
                Text(videojuego.titulo)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                // Chips plataforma + género
                VStack(spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: videojuego.plataforma.icono)
                            .imageScale(.small)
                        Text(videojuego.plataforma.nombre)
                    }
                    .font(.caption.weight(.semibold))
                    .padding(.vertical, 2)
                    .padding(.horizontal, 6)
                    .background(Capsule().fill(Color(.systemGray6)))
                    .foregroundStyle(.secondary)
                    
                    HStack(spacing: 6) {
                        Image(systemName: videojuego.genero.icono)
                            .imageScale(.small)
                        Text(videojuego.genero.nombre)
                    }
                    .font(.caption.weight(.semibold))
                    .padding(.vertical, 2)
                    .padding(.horizontal, 6)
                    .background(Capsule().fill(Color(.systemGray6)))
                    .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            // Puntuación (compacta)
            StarRatingInlineView(rating: Double(videojuego.puntuacion) / 2.0)
                .font(.callout)
        }
        .padding(.vertical, 8)
    }
}

private struct StarRatingInlineView: View {
    let rating: Double
    let max: Int
    
    init(rating: Double, max: Int = 5) {
        self.rating = rating
        self.max = max
    }
    
    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...max, id: \.self) { index in
                let threshold = Double(index)
                if rating >= threshold {
                    Image(systemName: "star.fill")
                } else if rating >= threshold - 0.5 {
                    Image(systemName: "star.leadinghalf.filled")
                } else {
                    Image(systemName: "star")
                }
            }
        }
        .foregroundStyle(.yellow)
        .accessibilityLabel("Valoración: \(String(format: "%.1f", rating)) de 5")
    }
}

#Preview {
    VideojuegoRowView(videojuego: DatosEjemplo.videojuegos[0])
        .previewLayout(.sizeThatFits)
        .padding()
}

