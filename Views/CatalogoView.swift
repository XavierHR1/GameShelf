//
//  CatalogoView.swift
//  GameShelf
//
//  Created by alumne2 on 9/11/26.
//

import SwiftUI
struct CatalogoView: View {
    
    @State private var plataformaSeleccionada: Plataforma? = nil
    @State private var textoBusqueda: String = ""
    @State private var generoSeleccionado: Genero? = nil
    @State private var soloFavoritos: Bool = false
    @State private var soloCompletados: Bool = false
    @State private var usarMaxPrecio: Bool = false
    @State private var maxPrecioValor: Double = 70
    @State private var usarMinPuntuacion: Bool = false
    @State private var minPuntuacionValor: Int = 0
    
    private var textoBusquedaNormalizado: String {
        textoBusqueda.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private enum Orden: String, CaseIterable, Hashable {
        case titulo = "Título"
        case precio = "Precio"
        case anio = "Año"
        case puntuacion = "Puntuación"
    }

    @State private var ordenSeleccionado: Orden = .titulo
    @State private var ordenAscendente: Bool = true
    private enum Vista: String, CaseIterable, Hashable { case lista = "Lista", grid = "Cuadrícula" }
    @State private var vistaSeleccionada: Vista = .lista
    
    private var plataformas: [Plataforma] {
        let uniques = Set(DatosEjemplo.videojuegos.map { $0.plataforma })
        return Array(uniques)
    }
    
    private var generos: [Genero] {
        let uniques = Set(DatosEjemplo.videojuegos.map { $0.genero })
        return Array(uniques)
    }
    
    private var totalVideojuegos: Int { DatosEjemplo.videojuegos.count }
    
    private var precioMedio: Double {
        let precios = videojuegos.map { $0.precio }
        guard !precios.isEmpty else { return 0 }
        let suma = precios.reduce(0, +)
        return suma / Double(precios.count)
    }
    
    private var completadosVisibles: Int {
        videojuegos.filter { $0.completado }.count
    }
    
    var videojuegos: [Videojuego] {
        var result = DatosEjemplo.videojuegos
        if let plataforma = plataformaSeleccionada {
            result = result.filter { $0.plataforma == plataforma }
        }
        if let genero = generoSeleccionado {
            result = result.filter { $0.genero == genero }
        }
        if soloFavoritos {
            result = result.filter { $0.esFavorito }
        }
        if soloCompletados {
            result = result.filter { $0.completado }
        }
        if usarMaxPrecio {
            result = result.filter { $0.precio <= maxPrecioValor }
        }
        if usarMinPuntuacion {
            result = result.filter { $0.puntuacion >= minPuntuacionValor }
        }
        if !textoBusquedaNormalizado.isEmpty {
            result = result.filter { $0.titulo.localizedStandardContains(textoBusquedaNormalizado) }
        }
        result.sort { a, b in
            let asc: Bool
            switch ordenSeleccionado {
            case .titulo:
                asc = a.titulo.localizedStandardCompare(b.titulo) == .orderedAscending
            case .precio:
                if a.precio != b.precio { asc = a.precio < b.precio } else { asc = a.titulo < b.titulo }
            case .anio:
                if a.anioLanzamiento != b.anioLanzamiento { asc = a.anioLanzamiento < b.anioLanzamiento } else { asc = a.titulo < b.titulo }
            case .puntuacion:
                if a.puntuacion != b.puntuacion { asc = a.puntuacion < b.puntuacion } else { asc = a.titulo < b.titulo }
            }
            return ordenAscendente ? asc : !asc
        }
        return result
    }
    
    var body: some View {
        List {
            // Controles superiores
            Section {
                textoBusquedaView
                pickerView
                generoPickerView
                favoritosToggleView
                completadosToggleView
                precioYPuntuacionFiltrosView
                filtrosActivosView
                resetFiltrosView
                resultadosView
                totalView
                precioMedioView
                completadosResumenView
                HStack(spacing: 8) {
                    ordenPickerView
                    Spacer()
                    ordenDireccionView
                }
            } header: {
                Text("Opciones")
            }

            // Contenido principal
            if videojuegos.isEmpty {
                Section {
                    VStack(alignment: .center, spacing: 8) {
                        Image(systemName: "magnifyingglass.circle")
                            .font(.system(size: 48))
                            .foregroundStyle(.secondary)
                        Text("No hay resultados que coincidan con los filtros.")
                            .font(.body)
                            .foregroundStyle(.secondary)
                        if !textoBusquedaNormalizado.isEmpty {
                            Text("Prueba a ajustar el texto de búsqueda.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                } header: {
                    Text("Videojuegos (0) – ordenado por \(ordenSeleccionado.rawValue) (\(ordenAscendente ? "ascendente" : "descendente"))")
                }
            } else if vistaSeleccionada == .lista {
                let filtrados = DatosEjemplo.videojuegos.filter { juego in
                    (plataformaSeleccionada == nil || juego.plataforma == plataformaSeleccionada) &&
                    (generoSeleccionado == nil || juego.genero == generoSeleccionado) &&
                    (!soloFavoritos || juego.esFavorito) &&
                    (!soloCompletados || juego.completado) &&
                    (!usarMaxPrecio || juego.precio <= maxPrecioValor) &&
                    (!usarMinPuntuacion || juego.puntuacion >= minPuntuacionValor) &&
                    (textoBusquedaNormalizado.isEmpty || juego.titulo.localizedStandardContains(textoBusquedaNormalizado))
                }
                let grupos = Dictionary(grouping: filtrados, by: { $0.plataforma })
                let plataformasSecciones = grupos.keys.sorted { $0.nombre < $1.nombre }
                ForEach(plataformasSecciones, id: \.self) { plataforma in
                    Section {
                        ForEach(grupos[plataforma] ?? []) { videojuego in
                            NavigationLink(destination: VideojuegoCardView(videojuego: videojuego)) {
                                VideojuegoRowView(videojuego: videojuego)
                            }
                        }
                    } header: {
                        HStack(spacing: 6) {
                            Image(systemName: plataforma.icono)
                                .imageScale(.small)
                            Text(plataforma.nombre)
                        }
                    }
                }
            } else {
                Section {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 12)], spacing: 12) {
                            ForEach(DatosEjemplo.videojuegos.filter { juego in
                                (plataformaSeleccionada == nil || juego.plataforma == plataformaSeleccionada) &&
                                (generoSeleccionado == nil || juego.genero == generoSeleccionado) &&
                                (!soloFavoritos || juego.esFavorito) &&
                                (!soloCompletados || juego.completado) &&
                                (!usarMaxPrecio || juego.precio <= maxPrecioValor) &&
                                (!usarMinPuntuacion || juego.puntuacion >= minPuntuacionValor) &&
                                (textoBusquedaNormalizado.isEmpty || juego.titulo.localizedStandardContains(textoBusquedaNormalizado))
                            }) { videojuego in
                                NavigationLink(destination: VideojuegoCardView(videojuego: videojuego)) {
                                    VideojuegoRowView(videojuego: videojuego)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                } header: {
                    Text("Catálogo (\(videojuegos.count)) – ordenado por \(ordenSeleccionado.rawValue) (\(ordenAscendente ? "ascendente" : "descendente"))")
                }
            }
        }
    }
    
    @ViewBuilder
    private var textoBusquedaView: some View {
        TextField("Buscar...", text: $textoBusqueda)
            .textFieldStyle(.roundedBorder)
            .padding(.horizontal)
    }
    
    @ViewBuilder
    private var pickerView: some View {
        Picker("", selection: $plataformaSeleccionada) {
            Text("Todas")
                .tag(nil as Plataforma?)
            
            ForEach(plataformas, id: \.self) { plataforma in
                Image(systemName: plataforma.icono)
                    .tag(plataforma as Plataforma?)
            }
            
            //Image(systemName: Plataforma.ios.icono)
              //  .tag(Plataforma.ios as Plataforma?)
            //Text("Xbox")
              //  .tag(Plataforma.xbox as Plataforma?)
            //Image(systemName: Plataforma.playStation.icono)
              //  .tag(Plataforma.playStation as Plataforma?)
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
    }
    
    @ViewBuilder
    private var generoPickerView: some View {
        Picker("", selection: $generoSeleccionado) {
            Text("Todos")
                .tag(nil as Genero?)

            ForEach(generos, id: \.self) { genero in
                Text("\(genero)")
                    .tag(genero as Genero?)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
    }

    @ViewBuilder
    private var favoritosToggleView: some View {
        Toggle(isOn: $soloFavoritos) {
            Label("Solo favoritos", systemImage: "heart.fill")
        }
        .padding(.horizontal)
    }
    
    @ViewBuilder
    private var completadosToggleView: some View {
        Toggle(isOn: $soloCompletados) {
            Label("Solo completados", systemImage: "checkmark.circle.fill")
        }
        .padding(.horizontal)
    }
    
    @ViewBuilder
    private var precioYPuntuacionFiltrosView: some View {
        VStack(spacing: 8) {
            HStack {
                Toggle(isOn: $usarMaxPrecio) {
                    Label("Precio máximo", systemImage: "eurosign")
                }
                Spacer()
                Slider(value: $maxPrecioValor, in: 0...100, step: 1)
                    .disabled(!usarMaxPrecio)
                Text(maxPrecioValor, format: .currency(code: Locale.current.currency?.identifier ?? "EUR"))
                    .frame(width: 90, alignment: .trailing)
                    .foregroundStyle(usarMaxPrecio ? .primary : .secondary)
            }
            HStack {
                Toggle(isOn: $usarMinPuntuacion) {
                    Label("Puntuación mínima", systemImage: "star.fill")
                }
                Spacer()
                Stepper(value: $minPuntuacionValor, in: 0...10) {
                    Text("\(minPuntuacionValor)")
                        .frame(width: 24, alignment: .trailing)
                }
                .disabled(!usarMinPuntuacion)
            }
        }
        .padding(.horizontal)
    }

    @ViewBuilder
    private var filtrosActivosView: some View {
        let hayBusqueda = !textoBusquedaNormalizado.isEmpty
        let hayPlataforma = plataformaSeleccionada != nil
        let hayGenero = generoSeleccionado != nil
        let hayFavoritos = soloFavoritos
        let hayCompletados = soloCompletados
        let hayFiltros = hayBusqueda || hayPlataforma || hayGenero || hayFavoritos || hayCompletados || usarMaxPrecio || usarMinPuntuacion

        if hayFiltros {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    if hayBusqueda {
                        Label("\(textoBusquedaNormalizado)", systemImage: "magnifyingglass")
                            .font(.caption.weight(.semibold))
                            .padding(.vertical, 4)
                            .padding(.horizontal, 8)
                            .background(Capsule().fill(Color(.systemGray6)))
                            .foregroundStyle(.secondary)
                    }
                    if let plataforma = plataformaSeleccionada, hayPlataforma {
                        HStack(spacing: 6) {
                            Image(systemName: plataforma.icono)
                                .imageScale(.small)
                            Text(plataforma.nombre)
                        }
                        .font(.caption.weight(.semibold))
                        .padding(.vertical, 4)
                        .padding(.horizontal, 8)
                        .background(Capsule().fill(Color(.systemGray6)))
                        .foregroundStyle(.secondary)
                    }
                    if let genero = generoSeleccionado, hayGenero {
                        HStack(spacing: 6) {
                            Image(systemName: genero.icono)
                                .imageScale(.small)
                            Text(genero.nombre)
                        }
                        .font(.caption.weight(.semibold))
                        .padding(.vertical, 4)
                        .padding(.horizontal, 8)
                        .background(Capsule().fill(Color(.systemGray6)))
                        .foregroundStyle(.secondary)
                    }
                    if hayFavoritos {
                        Label("Favoritos", systemImage: "heart.fill")
                            .font(.caption.weight(.semibold))
                            .padding(.vertical, 4)
                            .padding(.horizontal, 8)
                            .background(Capsule().fill(Color(.systemGray6)))
                            .foregroundStyle(.secondary)
                    }
                    if hayCompletados {
                        Label("Completados", systemImage: "checkmark.circle.fill")
                            .font(.caption.weight(.semibold))
                            .padding(.vertical, 4)
                            .padding(.horizontal, 8)
                            .background(Capsule().fill(Color(.systemGray6)))
                            .foregroundStyle(.secondary)
                    }
                    if usarMaxPrecio {
                        HStack(spacing: 6) {
                            Image(systemName: "eurosign")
                                .imageScale(.small)
                            Text("≤ \(maxPrecioValor, format: .currency(code: Locale.current.currency?.identifier ?? "EUR"))")
                        }
                        .font(.caption.weight(.semibold))
                        .padding(.vertical, 4)
                        .padding(.horizontal, 8)
                        .background(Capsule().fill(Color(.systemGray6)))
                        .foregroundStyle(.secondary)
                    }
                    if usarMinPuntuacion {
                        HStack(spacing: 6) {
                            Image(systemName: "star.fill")
                                .imageScale(.small)
                            Text("≥ \(minPuntuacionValor)")
                        }
                        .font(.caption.weight(.semibold))
                        .padding(.vertical, 4)
                        .padding(.horizontal, 8)
                        .background(Capsule().fill(Color(.systemGray6)))
                        .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    @ViewBuilder
    private var resetFiltrosView: some View {
        let hayBusqueda = !textoBusquedaNormalizado.isEmpty
        let hayPlataforma = plataformaSeleccionada != nil
        let hayGenero = generoSeleccionado != nil
        let hayFavoritos = soloFavoritos
        let hayCompletados = soloCompletados
        let hayFiltros = hayBusqueda || hayPlataforma || hayGenero || hayFavoritos || hayCompletados || usarMaxPrecio || usarMinPuntuacion

        if hayFiltros {
            HStack {
                Button(action: {
                    plataformaSeleccionada = nil
                    generoSeleccionado = nil
                    soloFavoritos = false
                    soloCompletados = false
                    usarMaxPrecio = false
                    maxPrecioValor = 70
                    usarMinPuntuacion = false
                    minPuntuacionValor = 0
                    textoBusqueda = ""
                }) {
                    Label("Restablecer filtros", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(.bordered)
                .tint(.secondary)
                .accessibilityLabel(Text("Restablecer filtros"))
                Spacer()
            }
            .padding(.horizontal)
        }
    }

    @ViewBuilder
    private var resultadosView: some View {
        HStack {
            Text("Resultados: \(videojuegos.count)")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(.horizontal)
    }
    
    @ViewBuilder
    private var totalView: some View {
        HStack {
            Text("Total: \(totalVideojuegos)")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(.horizontal)
    }
    
    @ViewBuilder
    private var precioMedioView: some View {
        HStack {
            if videojuegos.isEmpty {
                Text("Precio medio: —")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                Text("Precio medio: \(precioMedio, format: .currency(code: Locale.current.currency?.identifier ?? "EUR"))")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.horizontal)
    }
    
    @ViewBuilder
    private var completadosResumenView: some View {
        HStack {
            Text("Completados: \(completadosVisibles) de \(videojuegos.count)")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(.horizontal)
    }
    
    @ViewBuilder
    private var ordenDireccionView: some View {
        Toggle(isOn: $ordenAscendente) {
            Label(ordenAscendente ? "Ascendente" : "Descendente", systemImage: "arrow.up.arrow.down")
                .labelStyle(.titleAndIcon)
        }
        .toggleStyle(.switch)
        .frame(maxWidth: 220, alignment: .trailing)
    }
    
    @ViewBuilder
    private var ordenPickerView: some View {
        Picker("Orden", selection: $ordenSeleccionado) {
            ForEach(Orden.allCases, id: \.self) { criterio in
                Text(criterio.rawValue).tag(criterio)
            }
        }
        .pickerStyle(.segmented)
    }
    
    @ViewBuilder
    private var vistaPickerView: some View {
        Picker("Vista", selection: $vistaSeleccionada) {
            ForEach(Vista.allCases, id: \.self) { v in
                Text(v.rawValue).tag(v)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
    }
    
    @ViewBuilder
    private var gridView: some View {
        if videojuegos.isEmpty {
            // Reutilizamos el mismo estado vacío que la lista
            List {
                Section {
                    VStack(alignment: .center, spacing: 8) {
                        Image(systemName: "magnifyingglass.circle")
                            .font(.system(size: 48))
                            .foregroundStyle(.secondary)
                        Text("No hay resultados que coincidan con los filtros.")
                            .font(.body)
                            .foregroundStyle(.secondary)
                        if !textoBusquedaNormalizado.isEmpty {
                            Text("Prueba a ajustar el texto de búsqueda.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                }
            }
        } else {
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.adaptive(minimum: 140), spacing: 12)
                ], spacing: 12) {
                    ForEach(videojuegos) { videojuego in
                        NavigationLink(destination: VideojuegoCardView(videojuego: videojuego)) {
                            VideojuegoRowView(videojuego: videojuego)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
            }
        }
    }
    
    @ViewBuilder
    private func gridItem(for videojuego: Videojuego) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            // Intentamos mostrar la imagen si existe en assets
            Image(DatosEjemplo.assetName(forTitulo: videojuego.titulo, fallback: videojuego.nombreImagen))
                .resizable()
                .scaledToFill()
                .frame(height: 90)
                .frame(maxWidth: .infinity)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 8))
            Text(videojuego.titulo)
                .font(.caption)
                .lineLimit(2)
            HStack(spacing: 6) {
                Image(systemName: videojuego.plataforma.icono)
                    .imageScale(.small)
                Text(videojuego.plataforma.nombre)
                    .font(.caption2)
            }
            .foregroundStyle(.secondary)
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 10).fill(Color(.systemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10).stroke(.quaternary, lineWidth: 1)
        )
    }
    
    @ViewBuilder
    private var listaView: some View {
        
        List {
            if videojuegos.isEmpty {
                Section {
                    VStack(alignment: .center, spacing: 8) {
                        Image(systemName: "magnifyingglass.circle")
                            .font(.system(size: 48))
                            .foregroundStyle(.secondary)
                        Text("No hay resultados que coincidan con los filtros.")
                            .font(.body)
                            .foregroundStyle(.secondary)
                        if !textoBusquedaNormalizado.isEmpty {
                            Text("Prueba a ajustar el texto de búsqueda.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                } header: {
                    Text("Videojuegos (0) – ordenado por \(ordenSeleccionado.rawValue) (\(ordenAscendente ? "ascendente" : "descendente"))")
                }
            } else {
                let grupos = Dictionary(grouping: videojuegos, by: { $0.plataforma })
                let plataformasSecciones = grupos.keys.sorted { $0.nombre < $1.nombre }
                ForEach(plataformasSecciones, id: \.self) { plataforma in
                    Section {
                        ForEach(grupos[plataforma] ?? []) { videojuego in
                            NavigationLink(destination: VideojuegoCardView(videojuego: videojuego)) {
                                VideojuegoRowView(videojuego: videojuego)
                            }
                        }
                    } header: {
                        HStack(spacing: 6) {
                            Image(systemName: plataforma.icono)
                                .imageScale(.small)
                            Text(plataforma.nombre)
                        }
                    }
                }
            }
        }
    }
    
}

#Preview {
    NavigationStack {
        CatalogoView()
            .navigationTitle("Catálogo")
    }
}

