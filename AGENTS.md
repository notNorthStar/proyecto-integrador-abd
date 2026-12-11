# AGENTS.md · Proyecto Integrador ABD (AdventureWorks2014)

Instrucciones para cualquier agente de IA (Claude Code, Codex, Cursor, Antigravity, Copilot…). Léelas completas antes de tocar nada.

## Proyecto

Proyecto escolar de **Administración de Bases de Datos** (UV, FEI), 40 puntos, equipo de 5. Se restaura AdventureWorks2014 en SQL Server 2022 y se le agrega seguridad, T-SQL, respaldos, pruebas y un reporte. El enunciado del maestro es `README.md`. **Se entrega el viernes 11 de diciembre de 2026 por Teams**; se trabaja la noche del jueves 10; horario y cortes en `docs/02-plan-y-reparto.md`.

| Integrante | Rol | Tareas |
|---|---|---|
| Luis David Sosa Fernández (`notNorthStar`) | DBA líder: arquitectura, restauración, respaldos, integración | T-01 a T-03, T-13, T-14, T-18, T-19 |
| Natalia Guerrero Cabrera | Especialista en seguridad y roles | T-04, T-15 |
| Jose Manuel Hernández Pacheco | Programación T-SQL: Empleados | T-05, T-08, T-11 |
| Miguel Angel Marcelo Taracena | Programación T-SQL: Productos | T-06, T-09, T-12 |
| Gonzalo Mendoza Herrera | Programación T-SQL: Clientes | T-07, T-10, T-16 |

## Antes de trabajar, lee

| Necesitas… | Archivo |
|---|---|
| Qué tarea toca, sus archivos y cuándo está terminada | `docs/02-plan-y-reparto.md` |
| Nombres, parámetros, códigos y decisiones de diseño | `docs/03-contratos.md` |
| **Cómo se escribe el SQL aquí (obligatorio)** | `docs/05-estilo-sql.md` |
| Trampas reales de esta base (**léelo siempre**) | `docs/04-trampas.md` |
| Cómo se califica | `docs/01-evaluacion.md` |
| Pasos para hacer una tarea | `docs/prompts/tarea.md` |

## Comandos (PowerShell, desde la raíz)

| Comando | Qué hace |
|---|---|
| `.\abd preparar` | Crea `.env` con contraseñas aleatorias y activa los hooks de Git. Una vez por computadora |
| `.\abd levantar` | Enciende SQL Server 2022 en Docker, en `localhost,14333` |
| `.\abd desplegar -Si` | Restaura desde cero y corre todos los scripts en orden |
| `.\abd sql <archivo> [-Usuario x] [-Base y]` | Corre un script |
| `.\abd consulta "SELECT …" [-Usuario x]` | Corre una consulta en AdventureWorks2014 |
| `.\abd revisar 1\|2\|final` | Compara lo hecho contra la rúbrica de ese avance |

## Reglas obligatorias

1. **Pregunta quién es tu usuario** si no lo sabes. Trabaja solo en sus tareas y sus archivos. Si hay que tocar lo de otro, detente y dilo.
2. **Cada quien con su cuenta.** Antes del primer commit comprueba `git config user.name`, `git config user.email` y `gh auth status`: deben ser de la persona que tienes enfrente. Nunca hagas commits a nombre de otro integrante ni cambies la fecha de un commit.
3. **El contrato manda.** Nombres, orden de parámetros y códigos salen de `docs/03-contratos.md`. Si crees que está mal, no lo cambies: avisa para que lo decida Sosa.
4. **Planea antes de escribir.** Explica en 5 líneas o menos qué vas a hacer y espera el OK. En `01_funciones_escalares.sql` y `02_vistas.sql` edita solo la sección de tu usuario.
5. **Ejecuta todo.** Ningún script se entrega sin haber corrido en el laboratorio. Reporta la salida real, también cuando falla. Nunca inventes resultados, capturas ni salidas de notebook.
6. **Scripts repetibles:** `CREATE OR ALTER`, `IF NOT EXISTS`. Deben poder correrse dos veces y funcionar dentro de `.\abd desplegar -Si`.
7. **Secretos:** las contraseñas viven en `.env`. En SQL se usan como `N'$(ABD_PWD_RRHH)'`. Nunca las imprimas ni las pegues en un notebook.
8. **Estilo del curso.** Escribe el SQL como en `docs/05-estilo-sql.md`: parte de su plantilla, MAYÚSCULAS, primero funciones ANSI (`COALESCE`, `CURRENT_TIMESTAMP`, `CAST`) y nada de `SELECT *`. Un PR con otro estilo se regresa.
9. **No agregues ni renombres archivos** de las carpetas `01_` a `06_`: la estructura es obligatoria. La única adición acordada es `03_programacion_tsql/00_migracion_creditlimit.sql`.
10. **Encabezado:** sustituye el comentario "PLANTILLA SIN IMPLEMENTACIÓN" por uno real: archivo, autor, propósito, precondiciones, parámetros y resultado de la ejecución. Que no quede la palabra PENDIENTE.
11. **Git:** rama `t-XX-descripcion` desde `main` actualizado, commits pequeños en español (`feat(seguridad): roles por área [T-04]`), PR hacia `main` con `notNorthStar` como revisor. **Ninguna IA se pone como coautora**: sin `Co-Authored-By`, sin "Generated with…" y sin firmas tuyas, ni en commits ni en PRs. El autor es la persona. Un hook las quita, pero no las escribas. No hagas push a `main` ni integres PRs: eso lo hace Sosa, que aprueba todos. No uses `--no-verify`.
12. **La persona debe entenderlo.** El maestro puede preguntar. Al terminar, explica en palabras simples qué hace cada parte y resuelve sus dudas. Sé breve: hoy hay poco tiempo.
13. **Lo personal no se genera:** cada conclusión individual la escribe su autor. Puedes corregir ortografía y redacción, no inventarla. El resto del reporte lo hace Sosa; no lo toques.

## Forma de los procedimientos

Copia la plantilla de `docs/05-estilo-sql.md`: validar parámetros (400 y `RETURN`) → `BEGIN TRY` / `BEGIN TRANSACTION` → validar existencia, duplicados y llaves (`ROLLBACK`, 400 y `RETURN`) → operación → `COMMIT` y 200 → `BEGIN CATCH` con `ROLLBACK`, 500 y `ERROR_MESSAGE()`.
