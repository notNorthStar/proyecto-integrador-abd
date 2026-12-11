# Prompt · Hacer una tarea

Recibes un ID (por ejemplo T-09). Sigue estos pasos en orden.

1. **Identidad.** Confirma quién es el usuario y que la tarea es suya (`docs/02-plan-y-reparto.md`). Comprueba `git config user.name`, `git config user.email` y `gh auth status`.
2. **Contexto.** Lee la tarea, sus objetos en `docs/03-contratos.md` su sección en `docs/04-trampas.md` y **todo** `docs/05-estilo-sql.md`.
3. **Rama.** `git switch main`, `git pull`, `git switch -c t-XX-descripcion`. Si ya existe, continúa en ella.
4. **Laboratorio.** `.\abd levantar`. Si hay scripts nuevos en `main`, `.\abd desplegar -Si`.
5. **Plan.** Máximo 5 líneas en palabras simples: qué archivos, qué hará cada uno y cómo se prueba. Espera el OK.
6. **Implementa** un archivo a la vez. Después de cada uno: `.\abd sql <archivo> -Base AdventureWorks2014` dos veces, y pruébalo con casos 200, 400 y 500 si es un SP. Haz un commit por archivo terminado.
7. **Comprueba** con `.\abd revisar 1`, `2` o `final`. Es normal que falten tareas de otros; las tuyas no deben aparecer.
8. **Estilo y explicación.** Compara tu código con `docs/05-estilo-sql.md` y corrige diferencias. Cuéntale al usuario, en pocas líneas, qué hace y resuelve sus dudas.
9. **PR.** Muestra el resumen del cambio y, con su OK, `git push -u origin <rama>` y abre el PR hacia `main` con la plantilla y `notNorthStar` como revisor. La sección "Qué hice" la dicta el usuario.

Si algo falla dos veces por la misma razón, detente y explica el problema en vez de rodearlo.
