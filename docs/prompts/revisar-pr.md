# Prompt · Revisar un PR (solo Sosa con su IA)

1. `gh pr view <n>` y `gh pr diff <n>`. El autor del PR y de los commits debe ser el dueño de la tarea, y solo debe tocar sus archivos.
2. `gh pr checkout <n>`, `.\abd desplegar -Si` y `.\abd revisar 1|2|final`.
3. Contrasta con la columna "Terminada cuando" de la tarea, con `docs/03-contratos.md` con `docs/04-trampas.md` y con `docs/05-estilo-sql.md`.
4. Ejecuta tú mismo un caso 200, un 400 y un 500 por cada SP. Comprueba que tras el 500 los datos no cambian y que `@@TRANCOUNT` es 0.
5. Presenta los hallazgos a Sosa, del más grave al menor. No publiques comentarios, no apruebes ni integres sin su OK.
6. Al integrar usa *merge commit* (no *squash*), para conservar los commits de cada autor.
