//
//  DatosEjemplo.swift
//  GameShelf
//
//  Created by alumne2 on 2/11/26.
//

import Foundation
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

struct DatosEjemplo {
    // Mapeo de alias para nombres de imagen -> nombre real del asset en Assets.xcassets
    // Rellena el valor de la derecha con el nombre exacto del asset si difiere del de la izquierda
    // Por defecto los dejamos idénticos para que todo siga funcionando hasta que los ajustes
    static let assetAliases: [String: String] = [
        "zelda_botw": "zelda_botw",
        "mario_odyssey": "mario_odyssey",
        "god_of_war_2018": "god_of_war_2018",
        "gow_ragnarok": "gow_ragnarok",
        "horizon_zero_dawn": "horizon_zero_dawn",
        "horizon_forbidden_west": "horizon_forbidden_west",
        "forza_horizon_5": "forza_horizon_5",
        "halo_infinite": "halo_infinite",
        "gears_5": "gears_5",
        "gt7": "gt7",
        "mario_kart_8": "mario_kart_8",
        "animal_crossing_nh": "animal_crossing_nh",
        "splatoon_3": "splatoon_3",
        "witcher_3": "witcher_3",
        "cyberpunk_2077": "cyberpunk_2077",
        "elden_ring": "elden_ring",
        "dark_souls_3": "dark_souls_3",
        "sekiro": "sekiro",
        "rdr2": "rdr2",
        "gta_v": "gta_v",
        "minecraft": "minecraft",
        "fortnite": "fortnite",
        "cod_mw2_2022": "cod_mw2_2022",
        "overwatch_2": "overwatch_2",
        "starfield": "starfield",
        "bg3": "bg3",
        "stardew_valley": "stardew_valley",
        "league_of_legends": "league_of_legends",
        "apex_legends": "apex_legends",
        "tlou_part_2": "tlou_part_2",
        "ghost_of_tsushima": "ghost_of_tsushima",
        "metroid_dread": "metroid_dread",
        "celeste": "celeste",
        "hades": "hades",
        "fifa_23": "fifa_23",
        "the_sims_4": "the_sims_4",
        "civ_vi": "civ_vi",
        "pokemon_scarlet": "pokemon_scarlet",
        "pokemon_violet": "pokemon_violet",
        "among_us": "among_us"
    ]

    private static func slug(from titulo: String) -> String {
        let lower = titulo.lowercased()
        let folded = lower.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
        let replaced = folded.replacingOccurrences(of: "[^a-z0-9]+", with: "_", options: .regularExpression)
        return replaced.trimmingCharacters(in: CharacterSet(charactersIn: "_"))
    }

    static func assetName(forTitulo titulo: String, fallback: String) -> String {
        let base = assetAliases[fallback] ?? fallback
        #if canImport(UIKit)
        if UIImage(named: base) != nil { return base }
        let s = slug(from: titulo)
        if UIImage(named: s) != nil { return s }
        return base
        #elseif canImport(AppKit)
        if NSImage(named: base) != nil { return base }
        let s = slug(from: titulo)
        if NSImage(named: s) != nil { return s }
        return base
        #else
        return base
        #endif
    }

    private static func aliased(_ name: String) -> String {
        // Punto de partida: alias explícito o el nombre original
        let target = assetAliases[name] ?? name
        let baseName = (target as NSString).deletingPathExtension

        // Normaliza diacríticos y espacios
        func normalize(_ s: String) -> String {
            let trimmed = s.trimmingCharacters(in: .whitespacesAndNewlines)
            let folded = trimmed.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            return folded
        }

        // Separa en palabras (alfanuméricas) para construir variantes en TitleCase, etc.
        func words(from s: String) -> [String] {
            let pattern = "[A-Za-z0-9]+"
            let regex = try? NSRegularExpression(pattern: pattern, options: [])
            let ns = s as NSString
            let matches = regex?.matches(in: s, options: [], range: NSRange(location: 0, length: ns.length)) ?? []
            return matches.map { ns.substring(with: $0.range) }
        }

        func titleCaseJoined(_ ws: [String], sep: String) -> String {
            ws.map { w in
                guard let first = w.first else { return w }
                let rest = w.dropFirst()
                return String(first).uppercased() + rest.lowercased()
            }.joined(separator: sep)
        }

        func variants(for s: String) -> [String] {
            let n = normalize(s)
            let ws = words(from: n)
            let titleNoSep = titleCaseJoined(ws, sep: "")                 // GodOfWar2018
            let titleUnderscore = titleCaseJoined(ws, sep: "_")           // God_Of_War_2018
            let titleHyphen = titleCaseJoined(ws, sep: "-")               // God-Of-War-2018
            let collapsedSpaces = n.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            let spaceToUnderscore = collapsedSpaces.replacingOccurrences(of: " ", with: "_")
            let spaceToHyphen = collapsedSpaces.replacingOccurrences(of: " ", with: "-")
            let underscoreToHyphen = n.replacingOccurrences(of: "_", with: "-")
            let hyphenToUnderscore = n.replacingOccurrences(of: "-", with: "_")
            let removeSeparators = n.replacingOccurrences(of: "[-_\\s]+", with: "", options: .regularExpression)
            let lower = n.lowercased()
            let upper = n.uppercased()
            let candidates = [
                s, n, collapsedSpaces,
                spaceToUnderscore, spaceToHyphen,
                underscoreToHyphen, hyphenToUnderscore,
                removeSeparators, lower, upper,
                titleNoSep, titleUnderscore, titleHyphen
            ]
            var seen = Set<String>()
            var result: [String] = []
            for c in candidates where !c.isEmpty {
                if !seen.contains(c) {
                    seen.insert(c)
                    result.append(c)
                }
            }
            return result
        }

        var candidates: [String] = []
        candidates.append(contentsOf: variants(for: target))
        if baseName != target {
            candidates.append(contentsOf: variants(for: baseName))
        }

        #if canImport(UIKit)
        for c in candidates {
            if UIImage(named: c) != nil {
                return c
            }
        }
        #elseif canImport(AppKit)
        for c in candidates {
            if NSImage(named: c) != nil {
                return c
            }
        }
        #endif

        #if DEBUG
        print("⚠️ No se encontró asset para '\(name)'. Variantes probadas: \(candidates)")
        #endif
        return target
    }

    static let videojuegos: [Videojuego] = [
        Videojuego(id: UUID(), titulo: "The Legend of Zelda: Breath of the Wild", desarrolladora: "Nintendo", anioLanzamiento: 2017, precio: 59.99, plataforma: .nintendoSwitch, genero: .aventura, completado: true, puntuacion: 10, nombreImagen: assetName(forTitulo: "The Legend of Zelda: Breath of the Wild", fallback: "zelda_botw")),
        Videojuego(id: UUID(), titulo: "Super Mario Odyssey", desarrolladora: "Nintendo", anioLanzamiento: 2017, precio: 49.99, plataforma: .nintendoSwitch, genero: .aventura, completado: true, puntuacion: 9, nombreImagen: assetName(forTitulo: "Super Mario Odyssey", fallback: "mario_odyssey")),
        Videojuego(id: UUID(), titulo: "God of War", desarrolladora: "Santa Monica Studio", anioLanzamiento: 2018, precio: 39.99, plataforma: .playStation, genero: .accion, completado: true, puntuacion: 10, nombreImagen: assetName(forTitulo: "God of War", fallback: "god_of_war_2018")),
        Videojuego(id: UUID(), titulo: "God of War Ragnarök", desarrolladora: "Santa Monica Studio", anioLanzamiento: 2022, precio: 69.99, plataforma: .playStation, genero: .aventura, completado: false, puntuacion: 9, nombreImagen: assetName(forTitulo: "God of War Ragnarök", fallback: "gow_ragnarok")),
        Videojuego(id: UUID(), titulo: "Horizon Zero Dawn", desarrolladora: "Guerrilla Games", anioLanzamiento: 2017, precio: 19.99, plataforma: .playStation, genero: .aventura, completado: true, puntuacion: 9, nombreImagen: assetName(forTitulo: "Horizon Zero Dawn", fallback: "horizon_zero_dawn")),
        Videojuego(id: UUID(), titulo: "Horizon Forbidden West", desarrolladora: "Guerrilla Games", anioLanzamiento: 2022, precio: 59.99, plataforma: .playStation, genero: .aventura, completado: false, puntuacion: 8, nombreImagen: assetName(forTitulo: "Horizon Forbidden West", fallback: "horizon_forbidden_west")),
        Videojuego(id: UUID(), titulo: "Forza Horizon 5", desarrolladora: "Playground Games", anioLanzamiento: 2021, precio: 59.99, plataforma: .xbox, genero: .deportes, completado: false, puntuacion: 9, nombreImagen: assetName(forTitulo: "Forza Horizon 5", fallback: "forza_horizon_5")),
        Videojuego(id: UUID(), titulo: "Halo Infinite", desarrolladora: "343 Industries", anioLanzamiento: 2021, precio: 59.99, plataforma: .xbox, genero: .accion, completado: false, puntuacion: 8, nombreImagen: assetName(forTitulo: "Halo Infinite", fallback: "halo_infinite")),
        Videojuego(id: UUID(), titulo: "Gears 5", desarrolladora: "The Coalition", anioLanzamiento: 2019, precio: 39.99, plataforma: .xbox, genero: .accion, completado: true, puntuacion: 8, nombreImagen: assetName(forTitulo: "Gears 5", fallback: "gears_5")),
        Videojuego(id: UUID(), titulo: "Gran Turismo 7", desarrolladora: "Polyphony Digital", anioLanzamiento: 2022, precio: 69.99, plataforma: .playStation, genero: .deportes, completado: false, puntuacion: 8, nombreImagen: assetName(forTitulo: "Gran Turismo 7", fallback: "gt7")),
        Videojuego(id: UUID(), titulo: "Mario Kart 8 Deluxe", desarrolladora: "Nintendo", anioLanzamiento: 2017, precio: 59.99, plataforma: .nintendoSwitch, genero: .deportes, completado: true, puntuacion: 9, nombreImagen: assetName(forTitulo: "Mario Kart 8 Deluxe", fallback: "mario_kart_8")),
        Videojuego(id: UUID(), titulo: "Animal Crossing: New Horizons", desarrolladora: "Nintendo", anioLanzamiento: 2020, precio: 59.99, plataforma: .nintendoSwitch, genero: .simulacion, completado: false, puntuacion: 9, nombreImagen: assetName(forTitulo: "Animal Crossing: New Horizons", fallback: "animal_crossing_nh")),
        Videojuego(id: UUID(), titulo: "Splatoon 3", desarrolladora: "Nintendo", anioLanzamiento: 2022, precio: 59.99, plataforma: .nintendoSwitch, genero: .accion, completado: false, puntuacion: 8, nombreImagen: assetName(forTitulo: "Splatoon 3", fallback: "splatoon_3")),
        Videojuego(id: UUID(), titulo: "The Witcher 3: Wild Hunt", desarrolladora: "CD Projekt Red", anioLanzamiento: 2015, precio: 29.99, plataforma: .pc, genero: .rol, completado: true, puntuacion: 10, nombreImagen: assetName(forTitulo: "The Witcher 3: Wild Hunt", fallback: "witcher_3")),
        Videojuego(id: UUID(), titulo: "Cyberpunk 2077", desarrolladora: "CD Projekt Red", anioLanzamiento: 2020, precio: 59.99, plataforma: .pc, genero: .rol, completado: true, puntuacion: 9, nombreImagen: assetName(forTitulo: "Cyberpunk 2077", fallback: "cyberpunk_2077")),
        Videojuego(id: UUID(), titulo: "Elden Ring", desarrolladora: "FromSoftware", anioLanzamiento: 2022, precio: 59.99, plataforma: .pc, genero: .rol, completado: false, puntuacion: 10, nombreImagen: assetName(forTitulo: "Elden Ring", fallback: "elden_ring")),
        Videojuego(id: UUID(), titulo: "Dark Souls III", desarrolladora: "FromSoftware", anioLanzamiento: 2016, precio: 19.99, plataforma: .pc, genero: .rol, completado: true, puntuacion: 9, nombreImagen: assetName(forTitulo: "Dark Souls III", fallback: "dark_souls_3")),
        Videojuego(id: UUID(), titulo: "Sekiro: Shadows Die Twice", desarrolladora: "FromSoftware", anioLanzamiento: 2019, precio: 39.99, plataforma: .pc, genero: .accion, completado: true, puntuacion: 9, nombreImagen: assetName(forTitulo: "Sekiro: Shadows Die Twice", fallback: "sekiro")),
        Videojuego(id: UUID(), titulo: "Red Dead Redemption 2", desarrolladora: "Rockstar Games", anioLanzamiento: 2018, precio: 59.99, plataforma: .pc, genero: .aventura, completado: true, puntuacion: 10, nombreImagen: assetName(forTitulo: "Red Dead Redemption 2", fallback: "rdr2")),
        Videojuego(id: UUID(), titulo: "Grand Theft Auto V", desarrolladora: "Rockstar Games", anioLanzamiento: 2013, precio: 29.99, plataforma: .pc, genero: .accion, completado: true, puntuacion: 9, nombreImagen: assetName(forTitulo: "Grand Theft Auto V", fallback: "gta_v")),
        Videojuego(id: UUID(), titulo: "Minecraft", desarrolladora: "Mojang Studios", anioLanzamiento: 2011, precio: 26.95, plataforma: .pc, genero: .estrategia, completado: false, puntuacion: 9, nombreImagen: assetName(forTitulo: "Minecraft", fallback: "minecraft")),
        Videojuego(id: UUID(), titulo: "Fortnite", desarrolladora: "Epic Games", anioLanzamiento: 2017, precio: 0.0, plataforma: .ios, genero: .accion, completado: false, puntuacion: 7, nombreImagen: assetName(forTitulo: "Fortnite", fallback: "fortnite")),
        Videojuego(id: UUID(), titulo: "Call of Duty: Modern Warfare II", desarrolladora: "Infinity Ward", anioLanzamiento: 2022, precio: 69.99, plataforma: .xbox, genero: .accion, completado: false, puntuacion: 8, nombreImagen: assetName(forTitulo: "Call of Duty: Modern Warfare II", fallback: "cod_mw2_2022")),
        Videojuego(id: UUID(), titulo: "Overwatch 2", desarrolladora: "Blizzard Entertainment", anioLanzamiento: 2022, precio: 0.0, plataforma: .pc, genero: .accion, completado: false, puntuacion: 7, nombreImagen: assetName(forTitulo: "Overwatch 2", fallback: "overwatch_2")),
        Videojuego(id: UUID(), titulo: "Starfield", desarrolladora: "Bethesda Game Studios", anioLanzamiento: 2023, precio: 69.99, plataforma: .xbox, genero: .rol, completado: false, puntuacion: 8, nombreImagen: assetName(forTitulo: "Starfield", fallback: "starfield")),
        Videojuego(id: UUID(), titulo: "Baldur's Gate 3", desarrolladora: "Larian Studios", anioLanzamiento: 2023, precio: 59.99, plataforma: .pc, genero: .rol, completado: false, puntuacion: 10, nombreImagen: assetName(forTitulo: "Baldur's Gate 3", fallback: "bg3")),
        Videojuego(id: UUID(), titulo: "Stardew Valley", desarrolladora: "ConcernedApe", anioLanzamiento: 2016, precio: 14.99, plataforma: .ios, genero: .simulacion, completado: true, puntuacion: 9, nombreImagen: assetName(forTitulo: "Stardew Valley", fallback: "stardew_valley")),
        Videojuego(id: UUID(), titulo: "League of Legends", desarrolladora: "Riot Games", anioLanzamiento: 2009, precio: 0.0, plataforma: .pc, genero: .estrategia, completado: false, puntuacion: 8, nombreImagen: assetName(forTitulo: "League of Legends", fallback: "league_of_legends")),
        Videojuego(id: UUID(), titulo: "Apex Legends", desarrolladora: "Respawn Entertainment", anioLanzamiento: 2019, precio: 0.0, plataforma: .pc, genero: .accion, completado: false, puntuacion: 8, nombreImagen: assetName(forTitulo: "Apex Legends", fallback: "apex_legends")),
        Videojuego(id: UUID(), titulo: "The Last of Us Part II", desarrolladora: "Naughty Dog", anioLanzamiento: 2020, precio: 39.99, plataforma: .playStation, genero: .aventura, completado: true, puntuacion: 10, nombreImagen: assetName(forTitulo: "The Last of Us Part II", fallback: "tlou_part_2")),
        Videojuego(id: UUID(), titulo: "Ghost of Tsushima", desarrolladora: "Sucker Punch", anioLanzamiento: 2020, precio: 39.99, plataforma: .playStation, genero: .aventura, completado: true, puntuacion: 9, nombreImagen: assetName(forTitulo: "Ghost of Tsushima", fallback: "ghost_of_tsushima")),
        Videojuego(id: UUID(), titulo: "Metroid Dread", desarrolladora: "MercurySteam", anioLanzamiento: 2021, precio: 59.99, plataforma: .nintendoSwitch, genero: .accion, completado: true, puntuacion: 9, nombreImagen: assetName(forTitulo: "Metroid Dread", fallback: "metroid_dread")),
        Videojuego(id: UUID(), titulo: "Celeste", desarrolladora: "Maddy Makes Games", anioLanzamiento: 2018, precio: 19.99, plataforma: .nintendoSwitch, genero: .aventura, completado: true, puntuacion: 9, nombreImagen: assetName(forTitulo: "Celeste", fallback: "celeste")),
        Videojuego(id: UUID(), titulo: "Hades", desarrolladora: "Supergiant Games", anioLanzamiento: 2020, precio: 24.99, plataforma: .nintendoSwitch, genero: .accion, completado: true, puntuacion: 10, nombreImagen: assetName(forTitulo: "Hades", fallback: "hades")),
        Videojuego(id: UUID(), titulo: "FIFA 23", desarrolladora: "EA Sports", anioLanzamiento: 2022, precio: 59.99, plataforma: .playStation, genero: .deportes, completado: false, puntuacion: 7, nombreImagen: assetName(forTitulo: "FIFA 23", fallback: "fifa_23")),
        Videojuego(id: UUID(), titulo: "The Sims 4", desarrolladora: "Maxis", anioLanzamiento: 2014, precio: 0.0, plataforma: .pc, genero: .simulacion, completado: false, puntuacion: 7, nombreImagen: assetName(forTitulo: "The Sims 4", fallback: "the_sims_4")),
        Videojuego(id: UUID(), titulo: "Civilization VI", desarrolladora: "Firaxis Games", anioLanzamiento: 2016, precio: 59.99, plataforma: .pc, genero: .estrategia, completado: false, puntuacion: 8, nombreImagen: assetName(forTitulo: "Civilization VI", fallback: "civ_vi")),
        Videojuego(id: UUID(), titulo: "Pokémon Scarlet", desarrolladora: "Game Freak", anioLanzamiento: 2022, precio: 59.99, plataforma: .nintendoSwitch, genero: .rol, completado: false, puntuacion: 7, nombreImagen: assetName(forTitulo: "Pokémon Scarlet", fallback: "pokemon_scarlet")),
        Videojuego(id: UUID(), titulo: "Pokémon Violet", desarrolladora: "Game Freak", anioLanzamiento: 2022, precio: 59.99, plataforma: .nintendoSwitch, genero: .rol, completado: false, puntuacion: 7, nombreImagen: assetName(forTitulo: "Pokémon Violet", fallback: "pokemon_violet")),
        Videojuego(id: UUID(), titulo: "Among Us", desarrolladora: "Innersloth", anioLanzamiento: 2018, precio: 4.99, plataforma: .ios, genero: .estrategia, completado: true, puntuacion: 7, nombreImagen: assetName(forTitulo: "Among Us", fallback: "among_us"))
    ]
}

