<div align="center">

<img src="docs/logo.svg" alt="logo de winposchet — un zorro alado cian" width="150">

# winposchet próximamente

**Un optimizador de Windows gratuito y completo: ajusta, monitorea y entiende
tu PC desde un único ejecutable.**

Bloques de optimización con copia de seguridad y deshacer · modos listos en
un clic · sensores en vivo y Score del PC · overlay de FPS en el juego ·
detector de cuello de botella · informes PDF dinámicos

[![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011%20(64--bit)-0078D4?style=flat-square&logo=windows&logoColor=white)](#requisitos-y-descarga)
[![Descarga](https://img.shields.io/badge/descarga-single%20.exe-512BD4?style=flat-square)](#requisitos-y-descarga)
[![Precio](https://img.shields.io/badge/precio-100%25%20gratis-2ea44f?style=flat-square)](#créditos-donaciones-y-términos)
[![Idiomas](https://img.shields.io/badge/idiomas-EN%20%C2%B7%20PT%20%C2%B7%20ES-1f6feb?style=flat-square)](#funciones)
[![Capa de auditoría](https://img.shields.io/badge/capa%20de%20auditor%C3%ADa-abierta%20para%20inspecci%C3%B3n-f5b301?style=flat-square)](#cómo-funciona-este-repositorio)

[English](README.md) · [Português](README.pt-BR.md) · **Español**

[Funciones](#funciones) · [Cómo funciona este repositorio](#cómo-funciona-este-repositorio) ·
[Seguridad y copia de seguridad](#seguridad-y-copia-de-seguridad) · [Descarga](#requisitos-y-descarga) ·
[Documentación](#documentación) · [Créditos y términos](#créditos-donaciones-y-términos)

</div>

---

## ¿Qué es winposchet?

**winposchet** es una aplicación de optimización y diagnóstico de Windows, de
**bezerra17**. Reúne los ajustes, herramientas y mediciones que un entusiasta
del PC suele repartir entre una docena de utilidades — políticas de grupo,
controles de privacidad y telemetría, planes de energía, ajustes de red,
mantenimiento, monitoreo de hardware, un overlay en el juego e informes de
rendimiento honestos — en una interfaz oscura y minimalista que funciona
desde un único ejecutable, sin instalador.

| Principio | Qué significa en la práctica |
| --- | --- |
| **Local primero** | La optimización, los modos, el monitoreo, el overlay, la copia de seguridad y deshacer funcionan en tu PC. El uso de red se limita a los momentos enumerados en [local y sin conexión](docs/local-and-offline.md). |
| **Copia de seguridad antes de cambiar** | Los valores originales se guardan antes de la modificación donde una copia de seguridad es posible. La mayoría de los cambios se pueden deshacer; los elementos documentados sin vuelta atrás se declaran en el registro en lugar de prometerse de vuelta. |
| **Números honestos** | El éxito, el éxito parcial y el fallo se informan como ocurrieron; un sensor que no se puede leer con seguridad muestra un guion, nunca un valor inventado. |
| **Administrador solo cuando hace falta** | Un único ejecutable se abre en modo normal, marca las acciones solo de administrador con un candado y se reabre elevado solo cuando lo confirmas. |
| **Gratis para todo el mundo** | 100% gratis, sin cuenta, sin inicio de sesión, sin telemetría, sin muro de pago. |

> **Este repositorio es la capa de auditoría de winposchet.** Los scripts de
> los bloques de optimización se publican aquí exactamente como la app los
> ejecuta, junto con las claves del registro que tocan, los permisos y el
> comportamiento de red. Las demás páginas se resumen en la documentación;
> esto es una capa de auditoría, no el código fuente completo. La interfaz,
> el diseño y las ideas originales de la aplicación no forman parte de este
> repositorio.
> Consulta [cómo funciona este repositorio](#cómo-funciona-este-repositorio).

La actividad de red ocurre solo en los momentos que tú inicias o apruebas:
la comprobación de actualizaciones contra este repositorio cuando la app se
abre, las descargas e instalaciones que seleccionas explícitamente (winget,
PawnIO, controladores), las páginas oficiales que abres y las mediciones de
ping/DNS. Consulta
[local y sin conexión](docs/local-and-offline.md) y
[red y herramientas integradas](docs/network-and-embedded-tools.md).

## Funciones

### Optimizar

| Función | Detalles |
| --- | --- |
| **Bloques de optimización** | Ocho bloques auditables — políticas de grupo (51 políticas), juegos y sistema, privacidad y telemetría, Edge/Explorer/red, Wi-Fi sin retardo, ratón y teclado sin retardo, juegos/GPU y limpieza — aplicados uno a uno o todos a la vez, siempre con copia de seguridad primero. |
| **Modos listos** | **Juego**, **Equilibrado**, **Ahorro de energía** y **Silencioso** cambian el plan de energía en un clic, guardando y restaurando el plan anterior. **Presentación** es un modo separado que silencia las notificaciones; no es un plan de energía. |
| **WINPOSCHET OTIMIZA** | Rutina previa al juego en un clic: purga de la memoria en espera, cierre ordenado de los programas que marcas y ajustes de juego de Windows (plan de energía, Modo de juego, grabación en segundo plano, programación de GPU) con restauración a los originales. |
| **Juegos** | Escaneo local de la biblioteca de Steam con perfiles por juego: prioridad del proceso, energía de alto rendimiento mientras juegas, GPU dedicada, tratamiento de la optimización de pantalla completa y opciones de inicio. Nunca se pide inicio de sesión ni contraseña. |

### Monitorear y medir

| Función | Detalles |
| --- | --- |
| **Monitoreo en vivo** | Gráfico de carga de CPU (1, 5 o 15 minutos), tabla de componentes con temperatura, carga, reloj y energía leídos de Windows y del controlador gráfico, gráfico circular de memoria y disco, lista de verificación de Salud del PC y un Score del PC sobre 100. |
| **Overlay en el juego** | FPS, frametime, mínimos del 1% y del 0,1%, carga de CPU/GPU, RAM y VRAM en una lectura estilo Afterburner, con gráfico de frametime en vivo y tu elección de color, posición y tamaño. |
| **Detector de cuello de botella** | Una medición de 5 segundos de los sensores reales que clasifica qué está frenando el rendimiento — CPU, GPU, RAM, temperatura o monitor — con una sugerencia concreta, además de una prueba de estrés de CPU segura y limitada, una prueba ligera de RAM y una prueba de monitor. |
| **Benchmark** | CPU de un núcleo y multinúcleo, lectura y latencia de memoria, disco secuencial y aleatorio 4K y ping mediano: medidos en tu máquina, con el método declarado, y guardados para los informes. |

### Informar, mantener y personalizar

| Función | Detalles |
| --- | --- |
| **Informes PDF** | Dos informes generados 100% localmente y adaptados a cada máquina: un **informe corto del Score del PC** (puntuación, fórmula, puntos ganados y faltantes, elemento por elemento) y un **informe completo del PC** (hardware, sensores, salud, ajustes aplicados, ruta de copia de seguridad/deshacer y benchmark). El idioma y el color de acento siguen tu configuración. |
| **Mantenimiento y herramientas** | Actualizaciones de programas mediante el winget oficial, limpieza de archivos temporales y caché con confirmación, comprobaciones del sistema y del disco, administrador de inicio, herramientas de controladores, Timer Resolution, ajustes de TCP, paquetes de cursor y características de Windows. |
| **Copia de seguridad automática** | Los valores originales se guardan antes de que cambie nada. La página Copia de seguridad automática enumera cada copia guardada con fecha, tamaño y tipo — optimización, Windows Update, DNS, inicio, cursor, ajustes de juego y copias de controladores con fecha — y restaura desde allí con confirmación, administrador cuando el área lo requiere y validación completa antes de tocar cualquier valor. Las copias no válidas se muestran, pero nunca se restauran sobre nada. |
| **Personalización** | English (predeterminado), Português y Español en toda la app; una paleta de colores de la interfaz que recolorea el gráfico, el logo, los bordes y las constelaciones juntos, con vista previa en vivo antes de confirmar; borde de color opcional; imagen de esquina (ninguna, Kurumi o tu propia subida). La configuración se recuerda entre sesiones. |
| **Interfaz** | Diseño adaptable (barra lateral solo con iconos en ventanas estrechas, tarjetas que aprovechan pantallas anchas), cajón de registro inferior que se abre mientras el trabajo se ejecuta, densidad cómoda/compacta, encabezado en vivo con modo, plan de energía y Score, intensidad de las constelaciones con opción de reducir el movimiento, tarjetas expandibles y búsqueda rápida Ctrl+K en todas las páginas. |

## Cómo funciona este repositorio

winposchet es **medio de código abierto** por diseño. Este repositorio
publica la capa de auditoría completa — todo lo necesario para verificar qué
hace el programa en un PC — mientras el producto en sí permanece cerrado:

| Abierto aquí, para inspección | Cerrado, solo en la app compilada |
| --- | --- |
| Los scripts de los bloques de optimización, extraídos de la app real: [`Blocks.cs`](Blocks.cs) y los diez scripts en [`scripts/`](scripts/) | El código principal de la aplicación |
| Los comandos de los bloques y las claves del registro, enumerados en [`commands/`](commands/) | La interfaz, el diseño y la identidad visual |
| Una base de funcionamiento resumida en [`base/`](base/): extractos ilustrativos, no el código distribuido (arquitectura, puerta de administrador, modos de energía, comprobación de actualizaciones) | Las ideas originales: constelaciones, presentación del Score, modos tal como fueron diseñados, imagen de esquina |
| Permisos, comportamiento de red y herramientas integradas: [`docs/permissions.md`](docs/permissions.md), [`docs/network-and-embedded-tools.md`](docs/network-and-embedded-tools.md) | — |
| Créditos y términos: [`docs/credits-and-terms.md`](docs/credits-and-terms.md) | — |

En otras palabras: puedes auditar los scripts de los bloques exactamente
como se ejecutan y leer un resumen del resto antes de confiarle tu PC, pero
este repositorio no se puede clonar para obtener una copia de la aplicación.
Empieza por la [guía de auditoría](docs/audit-guide.md).

## Seguridad y copia de seguridad

| Protección | Cómo funciona |
| --- | --- |
| **Copia de seguridad antes de cambiar** | Los valores originales del registro, las políticas, el DNS, el plan de energía y el inicio se guardan antes de la modificación donde una copia de seguridad es posible, y la mayoría de los bloques tienen una ruta para deshacer; los elementos documentados sin vuelta atrás se declaran en el registro. La página Copia de seguridad automática enumera cada copia guardada (fecha, tamaño y tipo) y la restaura desde allí con confirmación y validación completa primero. |
| **Nada peligroso por defecto** | winposchet no desactiva Windows Defender, el firewall ni el servicio de Windows Update, no toca los atajos de accesibilidad ni las animaciones de ventana y nunca te pide que desactives Smart App Control. |
| **Resultados honestos** | Las acciones informan del éxito, el éxito parcial o el fallo tal como ocurrieron de verdad: un bloque que aplicó algunos elementos y omitió otros se informa como parcial, nunca como éxito total ni como fallo total; los sensores ilegibles muestran un guion; el Score explica su propia fórmula. |
| **Administrador solo cuando hace falta** | Un único ejecutable contiene ambos modos: se abre en modo normal (insignia MODO NORMAL), marca las acciones solo de administrador con un candado y se reabre como administrador (insignia ADMIN) solo cuando lo confirmas. No hay instalador ni descarga de administrador por separado. |
| **Local por defecto** | Sin cuenta, sin inicio de sesión, sin telemetría. La configuración y las copias de seguridad viven en `%AppData%\winposchet`, en tu propio PC. |

### Qué ve, a qué accede o qué cambia

El resumen está en [docs/what-it-changes.md](docs/what-it-changes.md), con
los comandos de los bloques y las claves del registro en
[`commands/`](commands/). En resumen:

- **Registro y políticas de grupo locales** (usuario actual, y sistema con
  administrador): políticas, privacidad, Modo de juego, grabación en segundo
  plano, prioridad de GPU, ratón/teclado, inicio y cursores, siempre con una
  copia de seguridad de los valores originales primero.
- **Plan de energía**, conservando el plan anterior para restaurarlo.
- **Servicios de telemetría y tareas programadas**, solo los de los bloques
  que elijas.
- **Red**: DNS, propiedades del adaptador Wi-Fi y parámetros TCP, solo en
  los bloques que elijas.
- **Archivos temporales y caché** durante la limpieza y el mantenimiento,
  con confirmación antes de eliminar.
- **Programas instalados** mediante el winget oficial, solo los que marques.
- **Sensores de hardware** leídos de Windows y del controlador gráfico; la
  temperatura de la CPU requiere el controlador opcional PawnIO, que la app
  puede instalar por ti mediante winget (`namazso.PawnIO`) solo cuando haces
  clic para instalarlo, o puedes instalarlo tú mismo desde su fuente
  oficial.
- **Biblioteca local de Steam** para la página Biblioteca; nunca se pide
  inicio de sesión ni contraseña.
- **Internet**: la comprobación de actualizaciones contra este repositorio
  de GitHub al abrir, las descargas e instalaciones que seleccionas, las
  páginas oficiales que abres (incluida una búsqueda de Google como
  alternativa para fabricantes desconocidos, identificada como tal en la
  app) y la medición de ping/DNS (incluido un destino de ping fijo, 1.1.1.1,
  identificado en la app). Sin cuenta, inicio de sesión ni telemetría.

## Requisitos y descarga

### Requisitos

- Windows 10 u 11, 64 bits.
- Derechos de administrador solo para las acciones marcadas con un candado;
  todo lo demás funciona en modo normal.
- Nada que instalar: winposchet es un único `winposchet.exe`
  autosuficiente. No hay instalador, no hay zip y no hay descarga de .NET:
  todo lo que la app necesita está incluido dentro del ejecutable.

### Descarga

> **La v2.2.0 está actualmente en pruebas y aún no se ha publicado como
> versión.** Cuando se publique, la descarga será el único
> `winposchet.exe` en la
> [página de Releases](https://github.com/Winterfoxie/winposchet/releases).
> El SHA-256 de abajo es el de la compilación de prueba actual de la v2.2.0,
> para que quienes prueban puedan verificar el archivo que recibieron; se
> volverá a publicar con la versión cuando la v2.2.0 se publique.

1. Descarga `winposchet.exe` desde la
   [página de Releases](https://github.com/Winterfoxie/winposchet/releases)
   cuando la v2.2.0 se publique (todavía está en pruebas).
2. Ejecútalo desde cualquier carpeta: Descargas, Escritorio, una memoria
   USB. No hay instalador, no hay zip y nada que configurar.
3. La app se abre en modo normal. Cuando una acción necesita administrador,
   lo pide y se reabre elevada; la insignia junto al nombre siempre muestra
   qué modo se está ejecutando.

### Aviso de Windows en el primer inicio: esperado

winposchet aún no está firmado digitalmente, así que en el primer inicio
SmartScreen de Windows puede mostrar **"Windows protegió tu PC"**. Ese aviso
no significa que el archivo sea un virus: significa que el archivo es nuevo
y aún no ha acumulado reputación. Para abrir la app, haz clic en
**Más información** y luego en **Ejecutar de todas formas**.

**Nunca desactives Windows Defender, SmartScreen ni Smart App Control para
ningún programa, incluido winposchet.** Un programa que te pide que apagues
tu protección está pidiendo exactamente lo que pide el malware. winposchet
nunca pide eso.

Cómo mantenemos el aviso honesto y en disminución:

- **Enviado a Microsoft antes de cada versión.** Como parte del proceso de
  publicación, cada compilación pública de versión se envía a Microsoft para
  su revisión de falso positivo antes de anunciarse, para que Windows
  Defender no trate la app como un troyano.
- **SHA-256 publicado.** El hash de la compilación de prueba actual de la
  v2.2.0 se publica abajo. Verifica tu archivo antes de ejecutarlo (en
  PowerShell, desde la carpeta donde lo guardaste):

  ```powershell
  Get-FileHash .\winposchet.exe -Algorithm SHA256
  ```

  Si el hash difiere, el archivo no es el original: elimínalo y descárgalo
  de nuevo desde este repositorio.
- **Explicado antes de que descargues.** Esta sección existe para que el
  aviso sea esperado, no una sorpresa.
- **Un archivo estable.** El mismo archivo publicado permanece en línea en
  lugar de recompilarse con frecuencia, así que las descargas limpias
  construyen reputación para ese archivo exacto y el aviso se desvanece por
  sí solo. Las recompilaciones frecuentes pondrían esa reputación a cero.

**SHA-256 de la compilación de prueba de la v2.2.0 (aún no publicada como
versión):**

| Archivo | Tamaño (bytes) | SHA-256 |
| --- | --- | --- |
| `winposchet.exe` | 75,363,704 | `670e61d64ed0752af10f8831c4066b5a303386c728513df8896555566017cec6` |

Guía completa: [docs/windows-warning.md](docs/windows-warning.md).

### Actualizaciones

Al abrirse, winposchet comprueba discretamente este repositorio en busca de
una versión más nueva y solo avisa en el pie de página cuando existe una:
nada se descarga hasta que haces clic en el aviso y confirmas. La
actualización entonces verifica el SHA-256 antes de instalar nada (y rechaza
la actualización si el resumen o el tamaño del archivo no coinciden),
reemplaza el ejecutable en el mismo lugar sin dejar duplicados y conserva
una copia de vuelta hasta que la nueva versión se haya ejecutado de forma
saludable. Hay una única versión de winposchet, y solo se actualiza a una
versión más nueva de esa misma versión única. Tu configuración en
`%AppData%\winposchet` se conserva entre actualizaciones. Consulta
[requisitos e instalación](docs/requirements-and-install.md).

## Documentación

Los documentos enlazados abajo están en inglés.

| Empieza aquí | Contenido |
| --- | --- |
| [Índice de la documentación](docs/README.md) | Mapa de todo lo de abajo |
| [Guía de auditoría](docs/audit-guide.md) | Cómo verificar la app contra este repositorio |
| [Cómo funciona](docs/how-it-works.md) | Arquitectura y modelo de ejecución |
| [Secciones principales](docs/main-sections.md) | Cada área de la app, página por página |

| Seguridad y transparencia | Contenido |
| --- | --- |
| [Qué cambia](docs/what-it-changes.md) | La lista completa de cambios por bloque |
| [Local y sin conexión](docs/local-and-offline.md) | Qué funciona sin conexión y los pocos momentos en línea |
| [Permisos](docs/permissions.md) | Modo normal frente a administrador, sin cuenta, sin telemetría |
| [Red y herramientas integradas](docs/network-and-embedded-tools.md) | Extremos contactados y herramientas integradas en la app |
| [Copia de seguridad y deshacer de políticas de grupo](docs/gpedit-undo.md) | Cómo se hace y se restaura la copia de seguridad de gpedit |
| [Aviso de Windows en el primer inicio](docs/windows-warning.md) | Por qué SmartScreen avisa, cómo verificar el archivo y qué nunca desactivar |

| Hardware y configuración | Contenido |
| --- | --- |
| [Leyendo datos de Windows](docs/reading-windows-data.md) | Cómo se leen los sensores y los datos del sistema |
| [Controladores](docs/drivers.md) | Páginas de controladores y el controlador opcional PawnIO |
| [Requisitos e instalación](docs/requirements-and-install.md) | Requisitos del sistema, descarga y actualizaciones |
| [Créditos y términos](docs/credits-and-terms.md) | Créditos, donación opcional y términos de uso |

## Créditos, donaciones y términos

winposchet es **100% gratis**, hecho por **bezerra17** sin ninguna intención
de ganar dinero. Si lo usas y quieres dar las gracias, la página Créditos de
la app invita a enviar solicitudes de amistad en Steam a
[esp33y](https://steamcommunity.com/id/esp33y/), y ofrece una donación en
Bitcoin discreta y totalmente opcional (cualquier cantidad, incluso un
dólar) mediante un código QR generado en la app a partir de la dirección de
recepción `bc1qmyh3u7q3xzzlzaftpa0rhn60c0kt589u9mvs6f` (solo red Bitcoin;
las transferencias de criptomonedas no se pueden reembolsar). Donar no
desbloquea nada: todas las funciones son gratis para todo el mundo.

### Créditos

- Método de políticas de grupo basado en el vídeo de **1155 do ET**.
- HUD y referencia de funciones inspirados en **ResetExplode**, de
  GustavoReset (MIT), con implementación propia: consulta
  [`credits/`](credits/).
- Referencia de funciones: **WinUtil**, de ChrisTitusTech (MIT).
- Las herramientas integradas pertenecen a sus autores: **Timer
  Resolution**, **TCPOptimizer**, **AltSnap** (de RamonUnch), los paquetes
  **Vision Cursor** y el controlador opcional **PawnIO** (de namazso),
  instalado solo con tu clic explícito. Consulta
  [red y herramientas integradas](docs/network-and-embedded-tools.md).

### Términos

La ingeniería inversa, la descompilación, el desmontaje o el intento de
extraer el código fuente de winposchet están prohibidos, excepto donde la
ley aplicable lo permita expresamente. Esta capa de auditoría es la parte
abierta; el código principal, el diseño y las ideas originales permanecen
cerrados. Consulta
[docs/credits-and-terms.md](docs/credits-and-terms.md) y
[LICENSE.md](LICENSE.md).

---

<div align="center">

**winposchet** · por bezerra17 · 100% gratis

Proyecto independiente, sin afiliación con Porsche AG ni con Microsoft.

</div>
