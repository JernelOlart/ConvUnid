# ConvUnid para macOS

Reimplementación nativa para macOS de **ConvUnid 2.0**, el conversor de unidades
de ingeniería y ciencias de Carlos Castillo (1995–1998). La aplicación original
solo existe como `UNIDADES.exe` de 32 bits para Windows; esta versión corre
directamente en Mac, sin Windows, Wine ni máquinas virtuales.

<p align="center">
  <img src="Resources/ConvUnid.png" alt="ConvUnid" width="96">
  &nbsp;&nbsp;&nbsp;&nbsp;
  <img src="Resources/ns21r.png" alt="Núcleo Sepec" width="220">
</p>

## Características

- Las **24 magnitudes** y todas las unidades de la versión original.
- Conversión inmediata mientras se escribe, igual que el programa de Windows.
- 9 campos de entrada simultáneos; al escribir en cualquiera se actualizan los demás.
- Selector de **número de decimales** (0–10).
- Opción de **notación científica**.
- Ventana **siempre visible** (menú `Ver ▸ Siempre visible`, ⌘T).
- Ventana de **Constantes físicas** con 35 constantes, valores y unidades.
- Ventana de **Descripción** con la ayuda original en español.
- **Acerca de** con el logo de Núcleo Sepec, la atribución al autor original y el
  enlace a GitHub de Jernel Olart.
- Recuerda magnitud, decimales, notación científica, opción siempre visible y
  posición de la ventana entre ejecuciones.
- Atajos estándar de macOS: ⌘C, ⌘V, ⌘X, ⌘A, ⌘Q.

## Cómo ejecutar

La aplicación ya compilada está en:

```text
build/ConvUnid.app
```

Ábrela con doble clic o con:

```bash
open build/ConvUnid.app
```

Si macOS muestra un aviso de seguridad la primera vez, usa clic derecho →
**Abrir**.

## Cómo compilar

Requisitos:

- macOS 13 o posterior.
- Xcode Command Line Tools (`xcode-select --install`) o Xcode.

```bash
./build.sh
open build/ConvUnid.app
```

El script compila con `swiftc` y genera un bundle `.app` con icono y firma
ad-hoc. Genera un binario universal para Apple Silicon e Intel; si el SDK
instalado no permite compilar para las dos arquitecturas, genera el binario de
la arquitectura nativa.

## Uso

1. Elige la magnitud en el desplegable de la izquierda (Longitud, Presión,
   Densidad, etc.).
2. Escribe un número en cualquiera de las cajas de la derecha. Las demás se
   actualizan al instante.
3. Ajusta los decimales con el control numérico o activa la notación científica.
4. `Borrar` limpia todos los campos; `Constantes` abre la tabla de constantes;
   `Acerca de...` muestra la información de la versión.

Para la densidad se acepta **°API** y se convierte con la misma fórmula que el
programa original:

```text
SG = 141,5 / (131,5 + °API)
```

La temperatura incluye °C, °F, K y °R con sus desplazamientos.

### Notación científica

Se aceptan tanto el punto como la coma decimal:

```text
6.25E-8
6,25E-8
```

La presentación usa el separador decimal configurado en macOS.

## Verificación

El ejecutable incluye dos modos de prueba sin interfaz:

```bash
./build/ConvUnid.app/Contents/MacOS/ConvUnid --selftest
./build/ConvUnid.app/Contents/MacOS/ConvUnid --uitest
```

- `--selftest`: 1030 comprobaciones de factores, temperaturas, °API, ida y
  vuelta de todas las unidades, formato y lectura de números.
- `--uitest`: crea la ventana principal, la ventana de constantes y las de
  Acerca de/Descripción, y comprueba que los controles quedan dentro de la
  ventana.

## Estructura del proyecto

```text
Sources/ConvUnid/
  main.swift                     Punto de entrada y modos de prueba
  AppDelegate.swift              Ciclo de vida y menús de macOS
  Data.swift                     Magnitudes, unidades, factores y constantes
  Conversion.swift               Motor de conversión y formato numérico
  MainWindowController.swift     Ventana principal
  ConstantsWindowController.swift Tabla de constantes
  InfoWindows.swift              Acerca de y Descripción
  Branding.swift                 Logo de empresa y enlaces
Resources/ConvUnid.icns          Icono extraído de la versión original
Resources/ns21r.png              Logo de Núcleo Sepec
Info.plist                       Metadatos del bundle
build.sh                         Script de compilación
UNIDADES.exe                     Binario original de Windows (referencia)
```

## Procedencia de los datos

Los nombres de magnitudes y unidades, los factores de conversión, la lista de
constantes, los textos de ayuda y el icono se recuperaron del binario original
`UNIDADES.exe` (Delphi, PE32, Windows 95). La lógica reproduce:

- Conversión general: `valor × factor[destino] / factor[origen]`.
- Temperatura: factor de escala más desplazamiento por par origen/destino.
- Densidad °API: gravedad específica con las constantes del original.

Se corrigieron dos detalles del binario original para que las conversiones sean
consistentes:

- El desplazamiento °R → °C del original era −273,67; se usa −273,15.
- El desplazamiento °F → K usaba 255,3722 redondeado; se usa el valor preciso
  para que la ida y vuelta °F ↔ K no acumule error.

## Créditos

- Programa original: **Carlos Castillo**, ConvUnid 2.0, © 1995–1998.
- Esta reimplementación para macOS conserva la interfaz, los datos y el espíritu
  de la versión original.
- Adaptación para macOS: **Jernel Olart** — [github.com/JernelOlart](https://github.com/JernelOlart).
- Empresa: **Núcleo Sepec**.

<p>
  <img src="Resources/ns21r.png" alt="Núcleo Sepec" width="180">
</p>
