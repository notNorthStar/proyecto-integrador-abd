# 00 · Empieza aquí

No necesitas saber Git ni SQL para arrancar: le escribes a tu IA y ella corre los comandos. Lo que sí te toca es **leer lo que hace y entenderlo**, porque el maestro puede preguntarte.

## Instalación (una vez)

1. Crea tu cuenta de **GitHub** y mándale tu usuario a Sosa. Acepta la invitación que te llega por correo.
2. Instala **Git**, **GitHub CLI**, **Docker Desktop**, **VS Code** con la extensión **SQL Server (mssql)** y tu IA (recomendada: **Antigravity**, gratis con tu Gmail personal; respaldo: Codex).
3. Abre Docker Desktop y espera a que diga *running*.
4. Abre tu IA en una carpeta vacía y escríbele, con tu nombre y el enlace que pasó Sosa:

   > Soy Natalia. Inicia mi sesión de GitHub con `gh auth login`, configura Git con mi nombre y el correo de mi cuenta, clona ENLACE_DEL_REPO y entra a la carpeta. Lee AGENTS.md. Después corre `.\abd preparar`, `.\abd levantar` y `.\abd desplegar -Si`. Dime si algo falla.

5. Desde entonces abre siempre esa carpeta en tu IA.

## Qué le escribes a tu IA

| Para… | Escribe |
|---|---|
| Saber qué te toca | `Soy Miguel. Lee AGENTS.md y docs/02-plan-y-reparto.md. ¿Qué sigue?` |
| **Hacer una tarea** | `Lee y sigue docs/prompts/tarea.md para T-09.` |
| Seguir al día siguiente | `Sigue con T-09; ya tengo la rama.` |
| Corregir lo que pidió Sosa | `Atiende los comentarios de mi PR.` |
| Prepararte para la defensa | `Hazme preguntas de maestro sobre mis archivos, una por una, y corrígeme.` |

## Reglas de oro

- Trabajas **desde tu cuenta** y solo en **tus archivos**.
- Sube avance a tu rama cada día que trabajes, aunque esté a medias.
- No integras PRs: los integra Sosa.
- Si te atoras más de una hora, avisa en el grupo.
- `.\abd reiniciar -Si` borra tu base de laboratorio, no tus archivos. Si algo quedó raro, úsalo y despliega otra vez.
