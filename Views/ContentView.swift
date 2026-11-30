//
//  ContentView.swift
//  GameShelf
//
//  Created by alumne2 on 2/11/26.
//

import SwiftUI

struct ContentView: View{
    
    // Body
    var body: some View {
        VStack(spacing: 20) {
            
            Spacer()
            
            VStack {
                Text("GameShelf / Proyecto transversal")
                    .font(.title)
                
                Button("Comprobar videojuegos en consola") {
                    // Se consulta directamente la propiedad estática, sin crear DatosEjemplo
                    print("Total de videojuegos: \(DatosEjemplo.videojuegos.count)")
                    
                    for videojuego in DatosEjemplo.videojuegos {
                        print("\(videojuego.titulo) | \(videojuego.plataforma.nombre) | \(videojuego.precioFormateado) | ID: \(videojuego.id)")
                    }
                    
                    // Un set elimina duplicados; así comprobamos que todos tienen un ID distinto
                    let identificadores = DatosEjemplo.videojuegos.map { $0.id }
                    print("IDs únicos: \(Set(identificadores).count == identificadores.count)")
                }
            }
            
            VStack(spacing: 16) {
                Button {
                    mostrarVideojuegos()
                } label: {
                    Label("Mostrar", systemImage: "eye")
                }
                
                // Vista de comprobación temporal: imprime los datos, no construye todavía un catálogo
            }
        }
        .padding()
    }
    
    // Métodos
    func mostrarVideojuegos() {
        for juego in DatosEjemplo.videojuegos {
            print("\(juego.titulo) · \(juego.precioFormateado)")
        }
    }
}

#Preview {
    ContentView()
}
