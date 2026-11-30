# GameShelf

GameShelf es un proyecto transversal de desarrollo de aplicaciones para el ecosistema Apple. Su objetivo es ofrecer un catálogo de videojuegos en el que se puedan explorar títulos de distintas plataformas, comparar sus características y consultar fichas individuales. El catálogo se alimenta de datos de ejemplo incluidos en el código.

## Funcionalidades del catálogo

- Buscar videojuegos por título y filtrar por plataforma, género, favoritos, completados, precio máximo y puntuación mínima.
- Alternar entre lista y cuadrícula y ordenar los resultados por título, precio, año de lanzamiento o puntuación.
- Consultar fichas con portada y datos del juego, ver títulos relacionados por género o plataforma y registrar valoraciones durante la sesión.

La aplicación arranca en `ContentView`, una pantalla de comprobación que muestra los datos de ejemplo en la consola. La vista del catálogo se puede explorar desde la vista previa de `CatalogoView` en Xcode.

## Tecnologías utilizadas

| Tecnología | Uso en GameShelf |
| --- | --- |
| **Swift** | Define los modelos de videojuegos, plataformas y géneros, y la lógica de búsqueda, filtrado y ordenación. |
| **SwiftUI** | Construye la interfaz, las listas y cuadrículas, la navegación entre fichas y las vistas previas de Xcode. Gestiona el estado de los filtros y las valoraciones mediante `@State`. |
| **Foundation** | Proporciona utilidades para identificar los videojuegos con `UUID` y formatear datos como los precios. |
| **UIKit y AppKit** | Se importan de forma condicional para cargar imágenes en iOS y macOS, respectivamente. |
| **Catálogos de Xcode** | `Assets.xcassets` contiene las portadas y `Localizable.xcstrings` reúne textos de la interfaz para su localización. |

## Estructura del repositorio

- [`App/`](App/) — punto de entrada, imágenes y catálogo de textos.
- [`ModeloDatos/`](ModeloDatos/) — modelos y catálogo de ejemplo.
- [`Views/`](Views/) — pantalla inicial, catálogo y fichas de videojuegos.
- [`Testing/`](Testing/) — vista de comprobación visual de los datos.

El repositorio contiene los archivos fuente y los recursos. Para abrirlos en Xcode, añade las cuatro carpetas a un proyecto de aplicación SwiftUI y conserva `GameShelfApp.swift` como punto de entrada.
