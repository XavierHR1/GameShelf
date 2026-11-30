//
//  Plataforma.swift
//  GameShelf
//
//  Created by alumne2 on 2/11/26.
//

import Foundation

// Plataforma en la que se puede jugar al videojuego
enum Plataforma {
    case playStation
    case xbox
    case nintendoSwitch
    case pc
    case ios
    
    // Propiedad calculada, se obtiene cuando se consulta
    var nombre: String {
        switch self {
        case .playStation: return "PlayStation"
        case .xbox: return "Xbox"
        case .nintendoSwitch: return "Nintendo Switch"
        case .pc: return "PC"
        case .ios: return "iOS"
        }
    }
    // Iconos de las plataformas
    var icono: String {
        switch self {
        case .playStation: return "playstation.logo"
        case .xbox: return "xbox.logo"
        case .nintendoSwitch: return "formfitting.gamecontroller.fill"
        case .pc: return "desktopcomputer"
        case .ios: return "iphone"
        }
    }
    
}

