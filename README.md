# Zoo Run

Juego arcade casual de carreras y saltos para 1 o 2 jugadores, hecho en Godot. Una tormenta abre todas las jaulas del zoológico y los animales deben correr hasta la Reserva Verde antes del amanecer. En modo dúo, cuando un compañero cae, el otro debe llegar al siguiente refugio para revivirlo. Cada partida se guarda en una base de datos en la nube y el juego muestra un top 10 por modo.

> Producto integrador de la asignatura **Proyecto de Videojuegos 2D** (grupo 7-01), ISOF, Universidad Autónoma de Occidente, Unidad Regional Salvador Alvarado. Profesor: Jorge Sandoval Leal.

## Participantes

| Integrante | Rol principal |
|---|---|
| Luis Macario López Hernández | Programación y arquitectura: mecánicas, pantalla dividida, generador de obstáculos e integración con la nube |
| María José Castañeda Santos | Arte, interfaz y documentación: logo, botones, menús, audio y redacción del GDD |

Ambos participan en el diseño y las pruebas. El detalle del proyecto está en el documento **GDD V2.0**.

## Tecnologías y requisitos previos

| Componente | Versión | Uso |
|---|---|---|
| Godot Engine (versión estándar, no .NET) | **4.7.2** | Motor y editor |
| GDScript | La del motor | Todo el código |
| Plantillas de exportación de Godot | 4.7.2 | Solo si se quiere generar el `.exe` |
| Supabase (PostgreSQL + API REST) | Servicio en la nube, sin instalación | Base de datos de puntajes |
| Git o GitHub Desktop | Cualquier versión reciente | Descargar el proyecto |

Todos los integrantes deben usar la misma versión de Godot (4.7.2) para evitar diferencias en los archivos `.tscn`.

**Equipo mínimo:** Windows 10, CPU x86_64 con SSE4.2, 4 GB de RAM, gráficos con OpenGL 3.3 o Direct3D 11, pantalla de 1280×720 e Internet para guardar y ver el ranking. Sin conexión se puede jugar; el puntaje queda pendiente hasta reintentar.

## Descargar, configurar y ejecutar

1. **Instala Godot 4.7.2** desde [godotengine.org](https://godotengine.org/download/archive/). Descarga la versión estándar y descomprímela (no requiere instalación).
2. **Descarga el proyecto.** Con Git:
   ```bash
   git clone https://github.com/mariajose2818/zoo-run.git
   ```
   Con GitHub Desktop: **File → Clone repository → URL** y pega la dirección del repositorio.
3. **Configura la nube** siguiendo la sección siguiente. Sin este paso el juego abre, pero no puede guardar ni mostrar el ranking.
4. **Abre el proyecto en Godot:** en el administrador de proyectos pulsa **Import**, elige el archivo `project.godot` de la carpeta del repositorio y pulsa **Import & Edit**.
5. **Ejecuta** con el botón de reproducir o la tecla `F5`. Si Godot pregunta por la escena principal, elige `escenas/menu.tscn`.

Opcional, para generar un ejecutable de Windows: **Project → Export → Add… → Windows Desktop**, instala las plantillas de exportación 4.7.2 cuando Godot lo pida y pulsa **Export Project**.

## Controles

| Acción | Jugador 1 | Jugador 2 |
|---|---|---|
| Saltar | `Espacio` (en 1 jugador también clic izquierdo) | `Enter` |
| Pausa | `Esc` o `P` (también el botón en pantalla) | `Esc` o `P` |
| Menús | Flechas y `Enter`, o clic | Igual |

- El juego tiene una sola acción: saltar, con altura fija. Chocar con un obstáculo elimina al jugador.
- En modo 2 jugadores, la pantalla se divide en dos mitades (arriba y abajo) y ambos ven la misma secuencia de obstáculos.
- Cada 300 m hay un refugio. En dúo, el jugador vivo que llega a uno revive a su compañero.
- La pausa congela todo y al reanudar hay una cuenta regresiva de 3 s. El juego se pausa solo si la ventana pierde el foco.
- El volumen de música, el de efectos y el silencio general se ajustan en las opciones del menú y en la pausa.

## Configurar la nube sin exponer secretos

El juego usa [Supabase](https://supabase.com) por HTTPS con la clase `HTTPRequest` de Godot, sin SDK.

1. Crea una cuenta y un proyecto nuevo en Supabase.
2. Abre **SQL Editor → New query**, pega el contenido de [`sql/schema.sql`](sql/schema.sql) y pulsa **Run**. Esto crea las tablas `jugadores` y `partidas`, la vista `ranking` y las reglas de acceso.
3. Entra a **Project Settings → API** y copia solo dos datos:
   - la **URL del proyecto**,
   - la **clave publicable** (`sb_publishable_...`).
4. Copia [`config/ejemplo.cfg`](config/ejemplo.cfg) como `config/dev.cfg` (desarrollo) o `config/prod.cfg` (producción) y escribe los dos valores **entre comillas**.
5. Comprueba que Git no ve el archivo: `git status` no debe listar `config/dev.cfg` ni `config/prod.cfg`.

**Reglas de seguridad del proyecto**

- `config/dev.cfg`, `config/prod.cfg`, `.env` y `*.secret.cfg` están en `.gitignore` y nunca se suben.
- En el juego solo van la URL y la clave publicable. La clave secreta (`service_role` / secret), la contraseña de la base de datos y cualquier token privado **no se usan ni se guardan** en el repositorio.
- La clave publicable solo puede insertar jugadores y partidas y leer el ranking; no puede actualizar ni borrar.
- Si se filtra una clave: rótala en el panel de Supabase, actualiza tu `dev.cfg` o `prod.cfg` y avisa al equipo.

## Pruebas y verificación del ranking

Los casos de prueba completos (con entradas y resultados esperados) están en la **sección 10 del GDD**: 7 pruebas unitarias (PU-01 a PU-07), 14 funcionales (PF-01 a PF-14) y 10 de integración (PI-01 a PI-10).

| Tipo | Cómo se ejecuta |
|---|---|
| Unitarias (PU) | Con el script de pruebas del proyecto o con mensajes en el panel **Salida** de Godot. Comparan el resultado de cada función con el valor esperado. |
| Funcionales (PF) | Se juegan a mano siguiendo el procedimiento de cada caso (sección 10.5 del GDD). |
| Integración (PI) | Se juegan con la nube configurada y se comparan con las tablas de Supabase (sección 10.6 del GDD). |

**Prueba rápida de regresión** (después de cualquier cambio): PF-01, PF-05, PF-06, PI-01 y PI-05.

**Cómo verificar el ranking**

1. Juega una partida de 1 jugador y choca con un obstáculo. La pantalla de resultados debe mostrar «Guardando…» y después «Puntaje guardado en la nube».
2. El top 10 que aparece debe estar ordenado de mayor a menor puntaje.
3. En Supabase abre **Table Editor → partidas**: debe haber una fila nueva con el mismo puntaje que muestra el juego (`puntuacion_total`).
4. También puedes consultar el ranking en **SQL Editor**:
   ```sql
   select modo, alias_1, alias_2, puntuacion_total
   from public.ranking
   where modo = 1
   order by puntuacion_total desc
   limit 10;
   ```
5. Prueba sin conexión: apaga el Wi-Fi y termina una partida. Debe aparecer un mensaje claro con el botón **Reintentar**, sin que el juego se cierre. Al reconectar y pulsar **Reintentar**, la partida se guarda una sola vez.

## Limitaciones conocidas

- **Puntajes manipulables dentro de los límites:** el juego envía la distancia, así que alguien con conocimientos podría enviar valores falsos que pasen las restricciones. El servidor solo bloquea lo imposible (distancia mayor a 12 m/s × duración + 5 m, fuera de rango, bonos que no sean múltiplos de 50).
- La URL y la clave publicable van dentro del ejecutable y pueden extraerse; por eso la seguridad real está en las reglas del servidor.
- El alias no identifica a nadie y no se revisa. No hay límite de partidas por minuto.
- Dos jugadores comparten un teclado y algunos teclados no registran `Espacio` y `Enter` al mismo tiempo; conviene probarlo en el equipo de la demostración.
- El proyecto es 2.5D (escenas 3D con cámara lateral y jugabilidad en un solo plano).
- Funciones pendientes u opcionales: salto con clic del mouse en 1 jugador, botón «Cambiar animal o modo» en resultados, baches, aviso en pantalla del siguiente refugio y música y efectos con revisión final.
- Rendimiento en pantalla dividida pendiente de medir en un equipo modesto (meta: 60 cuadros por segundo, mínimo 30).
- El plan gratuito de Supabase puede pausar proyectos inactivos: conviene probar la conexión un día antes de la demostración.

## Créditos y licencias de recursos externos

| Recurso | Autor / fuente | Licencia |
|---|---|---|
| Edificios y carreteras (modelos 3D) | [Kenney](https://kenney.nl/assets) | Creative Commons CC0 |
| Animales (modelos 3D) | [Kenney](https://kenney.nl/assets) | Creative Commons CC0 |
| Fuente Milany Regular | Rantaustudio | Licencia de Rantaustudio |
| Imágenes de interfaz (logo y botones) | María José Castañeda Santos | Creación propia |
| Efectos y música | [Kenney](https://kenney.nl/assets) y [Freesound](https://freesound.org/) | Licencias libres de uso personal |
| Godot Engine | Godot Foundation y colaboradores | MIT |

## Estructura del repositorio

```
escenas/      menú, juego (pantalla dividida), carril, jugador y obstáculos
script/       jugabilidad (mundo, obstáculos, jugador, carril, juego, menú, metros) y ambiente
network/      ApiClient (HTTPS) y ScoreRepository (guardar partida y consultar top 10)
assets/       modelos 3D, imágenes de interfaz, fuentes y audio
config/       ejemplo.cfg (plantilla sin secretos)
sql/          schema.sql (tablas, vista y reglas de la base de datos)
CHANGELOG.md  registro de cambios por versión
```

## Flujo de trabajo del equipo

- `main` siempre contiene una versión que corre. Los cambios se hacen en ramas (`cambio-...`, `fix-...`), se envían con Pull request enlazado a su Issue (`Closes #N`) y los revisa el otro integrante antes de fusionar.
- Los commits son descriptivos (por ejemplo, `Corrige: ...`, `Refactor: ...`) y los defectos y solicitudes de cambio se registran como Issues.
- Ver [`CHANGELOG.md`](CHANGELOG.md) para el historial de versiones.
