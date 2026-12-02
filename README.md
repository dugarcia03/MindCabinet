# MindCabinet

Gestor personal de escritorio para organizar contenido multimedia y referencias
(películas, series, música, libros, documentales, videos, podcasts y más).

Construido con **Flutter** + **Material 3**, estado con **Riverpod** y
persistencia local con **Hive** (sin servidores ni servicios externos).

## Características

- Tipos de contenido definidos por el usuario (sin categorías fijas ni vacías).
- CRUD completo de contenido: crear, ver, editar y eliminar.
- Cada elemento: título, tipo, descripción y enlaces relacionados (videos,
  resúmenes, artículos… no solo videos).
- Imagen por URL: al pegar un enlace, la app **descarga y guarda la imagen
  localmente** para mostrarla sin conexión. Si no hay internet al momento,
  guarda el ítem con un placeholder y reintenta la descarga automáticamente
  cuando vuelva la conexión.
- Búsqueda por título/descripción + filtro por tipo + ordenamiento, combinables.
- Vista en cuadrícula o lista (preferencia persistida).
- Pantalla única de escritorio con barra lateral: **Biblioteca** (todo el
  contenido) + tipos + ajustes.
- Búsqueda compartida: se escribe en cualquier sección y, al pulsar Enter, se
  aplica y se comparte entre todas; borrar el campo limpia la búsqueda en todas.
- Ajustes en pantalla completa (Apariencia, Almacenamiento y datos, Enlaces,
  Comportamiento de escritorio, Acerca de).
- Comportamiento de escritorio: recordar tamaño/posición de ventana, iniciar en
  la última sección visitada y confirmación antes de eliminar.
- Exportar/importar la biblioteca en JSON y copias de seguridad (restaurar
  reemplaza todo el contenido). Las imágenes viajan por URL y se re-descargan.
- Datos guardados localmente; persisten al cerrar y reabrir la app.

## Estructura

```
lib/
├── main.dart                 # init Hive + arranque de la app
├── core/
│   ├── settings/             # modelo de preferencias (AppSettings)
│   └── theme/app_theme.dart  # tema "madera" — cambia seedColor para recolorear
├── models/                   # ContentItem, ContentType, RelatedLink (+ adapters)
├── data/repositories/        # ContentRepository, TypeRepository (CRUD sobre Hive)
├── providers/                # Riverpod: contenido, tipos, ajustes, búsqueda/filtro/orden
└── features/
    ├── home/                 # pantalla única + sidebar + resumen + panel de contenido
    ├── content/              # diálogos de formulario y detalle de contenido
    ├── types/                # diálogo de creación/edición de tipos
    └── settings/             # diálogo de ajustes + "acerca de"
```

## Requisitos

- Flutter SDK 3.13.7 o superior (Dart `^3.13.7`).
- Soporte de escritorio habilitado (Linux o Windows).

## Ejecutar

```bash
flutter pub get
flutter run -d linux     # o: -d windows
```

> Los adapters de Hive (`*.g.dart`) están incluidos en el repositorio. Si
> modificas los modelos, regenéralos con:
> `dart run build_runner build --delete-conflicting-outputs`

## Versión portable (Windows)

La app se distribuye como **carpeta portable** (sin instalador): se descomprime
y se ejecuta, sin instalar nada.

### Opción rápida (script)

Desde la raíz del proyecto, en PowerShell:

```powershell
.\scripts\build_portable.ps1
```

Genera `dist\MindCabinet-portable-win-x64-<versión>.zip`.

### Opción manual

```bash
flutter build windows --release
```

El resultado queda en `build\windows\x64\runner\Release\`. Esa carpeta completa
es portable: comprímela en un `.zip` o cópiala a otra ubicación / USB.

### Notas

- Requiere Visual Studio con "Desktop development with C++" (lo mismo que para
  `flutter run -d windows`).
- Mueve/copia **la carpeta completa** (`mind_cabinet.exe` + las DLL + `data\`),
  no solo el `.exe`.
- Los datos del usuario (biblioteca, imágenes en caché) se guardan en el perfil
  del usuario de Windows (`%APPDATA%`), no junto al ejecutable. La ruta exacta
  se muestra en **Ajustes → Almacenamiento y datos**.
- Puedes seguir desarrollando y volver a ejecutar el build cuando quieras una
  versión nueva; cada build refleja el estado actual del código.

## Temas y color

- **Modo claro / oscuro / sistema:** por defecto sigue la configuración del
  sistema operativo. Cambia con el botón sol/luna de la barra lateral o en
  **Ajustes → Apariencia**.
- **Color del tema:** en **Ajustes → Color del tema** puedes elegir un color
  distinto para el tema claro y para el oscuro (selector completo HSV/RGB).
  El valor por defecto es el tono madera `#BA8C63`; usa "Restaurar colores
  por defecto" para volver a él.

El color base por defecto se define en
`lib/core/settings/app_settings.dart` (`kDefaultLightSeed` / `kDefaultDarkSeed`).
