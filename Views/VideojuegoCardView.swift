//
//  VideojuegoCardView.swift
//  GameShelf
//
//  Created by alumne2 on 2/11/26.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

struct VideojuegoCardView: View {
    
    let videojuego: Videojuego
    let completado: Bool
    let favorito: Bool
    let gratuito: Bool
    
    @State private var userRating: Int? = nil
    @State private var ratings: [Int]
    
    init(videojuego: Videojuego, completado: Bool = false, favorito: Bool = false, gratuito: Bool? = nil) {
        self.videojuego = videojuego
        self.completado = completado
        self.favorito = favorito
        self.gratuito = gratuito ?? videojuego.esGratuito
        // Inicializamos ratings con el rating inicial basado en puntuación (ahora 0-10)
        let initialRating = Int(round(Double(videojuego.puntuacion)))
        _ratings = State(initialValue: [initialRating])
    }
    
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
    
    private var averageRating: Double {
        guard !ratings.isEmpty else { return 0 }
        return Double(ratings.reduce(0, +)) / Double(ratings.count)
    }
    
    private var sugerencias: [Videojuego] {
        let candidatos = DatosEjemplo.videojuegos.filter { $0.id != videojuego.id }
        let puntuados: [(Videojuego, Int)] = candidatos.map { juego in
            var score = 0
            if juego.genero == videojuego.genero { score += 2 }
            if juego.plataforma == videojuego.plataforma { score += 1 }
            return (juego, score)
        }
        .filter { $0.1 > 0 }
        .sorted { lhs, rhs in
            if lhs.1 != rhs.1 { return lhs.1 > rhs.1 }
            if lhs.0.puntuacion != rhs.0.puntuacion { return lhs.0.puntuacion > rhs.0.puntuacion }
            return lhs.0.titulo < rhs.0.titulo
        }
        return Array(puntuados.prefix(8).map { $0.0 })
    }
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 10) {
                // 1) Portada
                coverImage(named: videojuego.nombreImagen)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 140)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .accessibilityLabel(Text(videojuego.titulo))
                    .overlay(alignment: .topTrailing) {
                        if completado {
                            HStack(spacing: 6) {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundStyle(.white)
                                    .imageScale(.small)
                                Text("Completado")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.white)
                            }
                            .padding(.vertical, 4)
                            .padding(.horizontal, 8)
                            .background(
                                Capsule().fill(Color.green.opacity(0.9))
                            )
                            .padding(8)
                            .accessibilityLabel(Text("Videojuego completado"))
                        }
                    }
                    .overlay(alignment: .topLeading) {
                        if favorito {
                            Image(systemName: "heart.fill")
                                .symbolRenderingMode(.palette)
                                .foregroundStyle(.white, .red)
                                .padding(8)
                                .background(
                                    Circle().fill(Color.red.opacity(0.85))
                                )
                                .padding(8)
                                .accessibilityLabel(Text("Favorito"))
                        }
                    }
                
                // 2) Título
                HStack(spacing: 6) {
                    Image(systemName: "gamecontroller")
                        .foregroundStyle(.secondary)
                        .imageScale(.medium)
                    Text(videojuego.titulo)
                        .bold()
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                // 3) Plataforma y 4) Género (chips en la misma fila)
                HStack(spacing: 8) {
                    // Plataforma (chip)
                    HStack(spacing: 6) {
                        Image(systemName: videojuego.plataforma.icono)
                            .imageScale(.small)
                        Text(videojuego.plataforma.nombre)
                    }
                    .font(.caption.weight(.semibold))
                    .padding(.vertical, 4)
                    .padding(.horizontal, 8)
                    .background(
                        Capsule().fill(Color(.systemGray6))
                    )
                    .foregroundStyle(.secondary)

                    // Género (chip)
                    HStack(spacing: 6) {
                        Image(systemName: videojuego.genero.icono)
                            .imageScale(.small)
                        Text(videojuego.genero.nombre)
                    }
                    .font(.caption.weight(.semibold))
                    .padding(.vertical, 4)
                    .padding(.horizontal, 8)
                    .background(
                        Capsule().fill(Color(.systemGray6))
                    )
                    .foregroundStyle(.secondary)
                }
                
                // 5) Precio y puntuación (estrellas a la derecha)
                HStack(alignment: .firstTextBaseline) {
                    HStack(spacing: 6) {
                        Image(systemName: "tag.fill")
                            .foregroundStyle(.green)
                            .imageScale(.medium)
                            .accessibilityHidden(true)
                        Text(videojuego.precioFormateado)
                    }
                    .font(.title.bold())
                    .foregroundStyle(.green)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        StarRatingView(rating: averageRating,
                                       max: 10,
                                       userRating: userRating,
                                       onRatingSelected: { selected in
                            userRating = selected
                            ratings.append(selected)
                        })
                        .font(.title3)
                        
                        HStack(spacing: 4) {
                            Image(systemName: "star.leadinghalf.filled")
                                .foregroundStyle(.yellow)
                                .imageScale(.small)
                                .accessibilityHidden(true)
                            Text(String(format: "Media: %.1f de 10 (%d votos)", averageRating, ratings.count))
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                    .frame(minWidth: 110)
                }

                Divider()
                    .padding(.vertical, 8)

                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .foregroundStyle(.secondary)
                            .imageScale(.medium)
                            .accessibilityHidden(true)
                        Text("Juegos similares")
                    }
                    .font(.headline)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(sugerencias) { juego in
                                NavigationLink(destination: VideojuegoCardView(videojuego: juego)) {
                                    SugerenciaItemView(videojuego: juego)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(.quaternary, lineWidth: 1)
            )
            .overlay(
                Group {
                    if favorito {
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.red.opacity(0.5), lineWidth: 2)
                    }
                }
            )
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        // Acción para volver, si es necesario se puede implementar con dismiss
                    }) {
                        Image(systemName: "chevron.left")
                    }
                    .accessibilityLabel(Text("Volver"))
                }
            }
        }
    }
}

private struct StarRatingView: View {
    let rating: Double
    let max: Int
    let userRating: Int?
    let onRatingSelected: ((Int) -> Void)?
    
    init(rating: Double,
         max: Int = 5,
         userRating: Int? = nil,
         onRatingSelected: ((Int) -> Void)? = nil) {
        self.rating = rating
        self.max = max
        self.userRating = userRating
        self.onRatingSelected = onRatingSelected
    }
    
    private func starImageName(for index: Int) -> String {
        // Each star represents 1 point on the 0..max scale; show half when rating is within 0.5 below the index
        let threshold = Double(index)
        if rating >= threshold {
            return "star.fill"
        } else if rating >= threshold - 0.5 {
            return "star.leadinghalf.filled"
        } else {
            return "star"
        }
    }
    
    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<max, id: \.self) { (i: Int) in
                let index = i + 1
                Image(systemName: (userRating == index) ? "star.circle.fill" : starImageName(for: index))
                    .foregroundColor(userRating == index ? .blue : .yellow)
                    .onTapGesture {
                        if let onRatingSelected = onRatingSelected {
                            onRatingSelected(index)
                        }
                    }
                    .accessibilityLabel(Text("Seleccionar \(index) estrellas"))
                    .accessibilityAddTraits(userRating == index ? .isSelected : [])
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("Valoración media: \(String(format: "%.1f", rating)) de \(max)"))
    }
}

private struct SugerenciaItemView: View {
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
        VStack(alignment: .leading, spacing: 6) {
            coverImage(named: videojuego.nombreImagen)
                .resizable()
                .scaledToFill()
                .frame(width: 120, height: 70)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 8))
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Image(systemName: "gamecontroller")
                    .foregroundStyle(.secondary)
                    .imageScale(.small)
                    .accessibilityHidden(true)
                Text(videojuego.titulo)
            }
            .font(.caption)
            .lineLimit(2)
            HStack(spacing: 6) {
                Image(systemName: "rectangle.and.hand.point.up.left.fill")
                    .imageScale(.small)
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                Image(systemName: videojuego.plataforma.icono)
                    .imageScale(.small)
                Text(videojuego.plataforma.nombre)
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
        .frame(width: 130, alignment: .leading)
    }
}

private struct VideojuegoCardCompactView: View {
    let videojuego: Videojuego
    let completado: Bool
    let favorito: Bool

    @State private var userRating: Int? = nil
    @State private var ratings: [Int]

    init(videojuego: Videojuego, completado: Bool = false, favorito: Bool = false) {
        self.videojuego = videojuego
        self.completado = completado
        self.favorito = favorito
        let initialRating = Int(round(Double(videojuego.puntuacion)))
        _ratings = State(initialValue: [initialRating])
    }

    private func coverImage(named name: String) -> Image {
        #if canImport(UIKit)
        if let ui = UIImage(named: name) {
            return Image(uiImage: ui)
        } else {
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

    private var averageRating: Double {
        guard !ratings.isEmpty else { return 0 }
        return Double(ratings.reduce(0, +)) / Double(ratings.count)
    }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            coverImage(named: videojuego.nombreImagen)
                .resizable()
                .scaledToFill()
                .frame(width: 80, height: 60)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(alignment: .topTrailing) {
                    if completado {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundStyle(.white)
                            .imageScale(.small)
                            .padding(4)
                            .background(Circle().fill(Color.green.opacity(0.9)))
                            .accessibilityHidden(true)
                    }
                }
                .overlay(alignment: .topLeading) {
                    if favorito {
                        Image(systemName: "heart.fill")
                            .foregroundStyle(.white)
                            .imageScale(.small)
                            .padding(4)
                            .background(Circle().fill(Color.red.opacity(0.9)))
                            .accessibilityHidden(true)
                    }
                }

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: "gamecontroller")
                        .foregroundStyle(.secondary)
                        .imageScale(.small)
                    Text(videojuego.titulo)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .truncationMode(.tail)
                }

                HStack(spacing: 6) {
                    HStack(spacing: 4) {
                        Image(systemName: videojuego.plataforma.icono)
                            .imageScale(.small)
                        Text(videojuego.plataforma.nombre)
                    }
                    .font(.caption2.weight(.semibold))
                    .padding(.vertical, 2)
                    .padding(.horizontal, 6)
                    .background(Capsule().fill(Color(.systemGray6)))
                    .foregroundStyle(.secondary)

                    HStack(spacing: 4) {
                        Image(systemName: videojuego.genero.icono)
                            .imageScale(.small)
                        Text(videojuego.genero.nombre)
                    }
                    .font(.caption2.weight(.semibold))
                    .padding(.vertical, 2)
                    .padding(.horizontal, 6)
                    .background(Capsule().fill(Color(.systemGray6)))
                    .foregroundStyle(.secondary)
                }

                HStack(spacing: 8) {
                    HStack(spacing: 4) {
                        Image(systemName: "tag.fill")
                            .foregroundStyle(.green)
                            .imageScale(.small)
                        Text(videojuego.precioFormateado)
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.green)

                    Spacer(minLength: 0)

                    StarRatingView(rating: averageRating, max: 10, userRating: userRating, onRatingSelected: { selected in
                        userRating = selected
                        ratings.append(selected)
                    })
                    .font(.caption)
                }
            }
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 12).fill(Color(.systemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(favorito ? Color.red.opacity(0.5) : Color(.quaternaryLabel), lineWidth: favorito ? 2 : 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 2, x: 0, y: 1)
    }
}

#Preview {
    NavigationStack {
        VStack(spacing: 16) {
            VideojuegoCardView(videojuego: DatosEjemplo.videojuegos[0], completado: true, favorito: true)
            VideojuegoCardCompactView(videojuego: DatosEjemplo.videojuegos[1], completado: false, favorito: true)
        }
        .padding()
    }
}

