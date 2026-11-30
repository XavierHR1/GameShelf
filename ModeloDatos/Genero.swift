//
//  Genero.swift
//  GameShelf
//
//  Created by alumne2 on 2/11/26.
//

import Foundation

// Género o tipo de videojuego
enum Genero {
    case accion
    case aventura
    case rol
    case deportes
    case estrategia
    case simulacion
    
    // Propiedad calculada, se obtiene cuando se calcula
    var nombre: String {
        switch self {
        case .accion: return "Acción"
        case .aventura: return "Aventura"
        case .rol: return "Rol"
        case .deportes: return "Deportes"
        case .estrategia: return "Estrategia"
        case .simulacion: return "Simulación"
        }
    }
    
    // Iconos de los géneros
    var icono: String {
        switch self {
        case .accion: return "bolt.fill"
        case .aventura: return "map.fill"
        case .rol: return "shield.fill"
        case .deportes: return "sportscourt.fill"
        case .estrategia: return "brain.head.profile"
        case .simulacion: return "gearshape2.fill"
        }
    }
}
