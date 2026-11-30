//
//  Videojuego.swift
//  GameShelf
//
//  Created by alumne2 on 2/11/26.
//

import Foundation

// Parámetros básicos de un videojuego
struct Videojuego: Identifiable { // Con el indentifiable hacemos que se pueda identificar el juego mediante el ID
    let id: UUID
    var titulo: String
    var desarrolladora: String
    var anioLanzamiento: Int
    var precio: Double
    var plataforma: Plataforma
    var genero: Genero
    var completado: Bool
    var esFavorito: Bool = false
    var puntuacion: Int
    var nombreImagen: String
    
    // Se calcula según el precio almacenado
    var esGratuito: Bool {
        precio == 0
    }
    
    // Utiliza el formato de moneda del dispositivo
    var precioFormateado: String {
        let code = Locale.current.currency?.identifier ?? "EUR"
        return precio.formatted(.currency(code: code))
    }
}

