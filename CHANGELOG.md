# Registro de cambios

Todos los cambios importantes de **Zoo Run** se anotan en este archivo.
Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/). Las versiones corresponden a los hitos del GDD V2.0 (sección 8.3).

> Las fechas son las del cronograma del GDD (sección 8.2). Antes de la entrega, compáralas con el historial real: `git log --date=short --pretty=format:"%ad %h %s"`.

## [Sin publicar]

### Pendiente
- Salto con clic del mouse en 1 jugador (RF-13, opcional).
- Botón «Cambiar animal o modo» en la pantalla de resultados (RF-25).
- Baches como obstáculo adicional (RF-27, opcional).
- Aviso en pantalla de que se acerca el siguiente refugio (RF-28).
- Verificar música y efectos con controles de volumen (RF-30).
- Medir el rendimiento en pantalla dividida (RNF-06) y comprobar que el repositorio se reproduce en otra PC (RNF-05).

## [1.0.0] - Entrega final (H5, 2026-12-09)

### Agregado
- Ejecutable de Windows, GDD final y demostración.
- Etiqueta `v1.0.0` y Release en GitHub con este registro de cambios.

## [0.4.1] - 2026-11-25

### Cambiado
- **SC-01:** la velocidad máxima baja de 12 a 10 m/s y se alcanza a los 1 000 m en lugar de a los 1 400 m. La constante `VELOCIDAD_MAX` en `mundo.gd` reemplaza el número 12 (Issue «Bajar la velocidad máxima a 10 m/s», rama `cambio-velocidad-maxima`).
- GDD: secciones 2.4 y 4.4 y requisito RF-14 actualizados al nuevo tope.

### Verificado
- Pruebas de no regresión PU-01, PU-05, PF-06, PF-07, PI-01 y PI-08 con el resultado esperado.

## [0.4.0] - 2026-11-25 (H4: ranking, pruebas y correcciones)

### Agregado
- Refugios cada 300 m y rescate del compañero eliminado en modo dúo (en pruebas).
- Top 10 separado para 1 jugador y para dúo, consultado desde la nube.
- Requisitos funcionales y no funcionales, diagramas de casos de uso, componentes y entidad-relación, y casos de prueba PU, PF y PI (sección 10 del GDD).

### Corregido
- D-01 Pantalla negra al ejecutar (faltaba una `Camera3D`).
- D-02 Tramos de carretera con huecos o que desaparecían.
- D-03 Escena que no cargaba al mover archivos de carpeta (rutas actualizadas).
- D-04 Pantalla dividida diminuta en una esquina.
- D-05 Obstáculos que no aparecían (campos del Inspector sin asignar).
- D-06 Trabones en pantalla dividida (sombras desactivadas y movimiento con `fposmod`).
- D-07 Edificios que aparecían a mitad de pantalla.
- D-08 Personajes casi invisibles de noche (más luz ambiental y lunar).
- D-09 Error «Node not found: Resultados» (nodo renombrado).
- D-10 No se leía la configuración de la nube (`dev.cfg` con valores sin comillas).
- D-11 Obstáculos tan juntos que no se podían saltar (separación mínima proporcional a la velocidad).
- D-12 Errores de compilación en el rescate.
- D-13 Repositorio creado en la carpeta equivocada (se rehízo con `.gitignore` actualizado).

## [0.3.0] - 2026-11-18 (H3: nube)

### Agregado
- Tablas `jugadores` y `partidas`, vista `ranking` y reglas de acceso en Supabase (`sql/schema.sql`).
- `ApiClient` (HTTPS con `HTTPRequest`) y `ScoreRepository` (guardar partida y consultar top 10).
- Mensaje comprensible y botón «Reintentar» cuando falla la conexión; el juego no se cierra ni se bloquea.
- Validación en el servidor: alias de 3 a 12 caracteres, distancia de 0 a 99 999 m, bonos múltiplos de 50 y distancia máxima de 12 m/s × duración + 5 m.
- Configuración por ambiente (`config/dev.cfg`, `config/prod.cfg`) y plantilla `config/ejemplo.cfg`.

## [0.2.0] - 2026-11-14 (H2: mecánicas y puntuación)

### Agregado
- Alias del jugador (de 3 a 12 letras) y selección de animal.
- Pantalla de resultados con distancia y total del equipo.
- Fórmula de puntaje (distancia + bonos) y pausa con cuenta regresiva de 3 s.

## [0.1.0] - 2026-11-11 (H1: GDD y prototipo)

### Agregado
- Carrera de scroll continuo con salto de una tecla, obstáculos con semilla y velocidad progresiva.
- Modo de 1 y 2 jugadores con pantalla dividida y la misma secuencia de obstáculos.
- Cielo que cambia con la distancia, parallax de edificios y farolas.
- GDD V2.0, secciones 1 a 8.
