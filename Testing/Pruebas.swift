//
//  Pruebas.swift
//  GameShelf
//
//  Created by alumne2 on 9/11/26.
//

import SwiftUI

struct Pruebas: View {
    var body: some View {
        List {
            ForEach(DatosEjemplo.videojuegos, id: \.id) { videojuego in
                HStack {
                    Text(videojuego.titulo)
                    Spacer()
                    Image(systemName: videojuego.plataforma.icono)
                }
            }
        }
    }
}

#Preview {
    Pruebas()
}
