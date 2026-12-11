# 01 · Cómo se evalúa

Resumen del enunciado (`README.md`) convertido en lista verificable. Como la revisión la hará una IA, cada punto debe poder encontrarse: nombre exacto, en la carpeta exacta y con evidencia de que se ejecutó.

## Puntos

| Fase | Pts | Lo que se busca | Responsable |
|---|:-:|---|---|
| 1. Restauración y limpieza | 3 | `.bak` presente, `RESTORE` con `MOVE`, borrado dinámico de **todos** los SPs originales | Sosa |
| 2. Seguridad | 7 | `db_owner`; un usuario por área con CRUD solo en su esquema; `DENY VIEW DEFINITION` en las ajenas; contraseñas de 12 o más; operador `db_backupoperator` sin acceso a datos | Natalia |
| 3. Funciones y SPs | 14 | 3 UDFs y 12 SPs con `@Estado`, `@Mensaje`, ID por `OUTPUT`, `TRY/CATCH` y transacciones | Jose Manuel, Miguel, Gonzalo |
| 4. Vistas | 6 | 3 vistas sin `SELECT *`, nombres calificados, `JOIN` justificados | Jose Manuel, Miguel, Gonzalo |
| 5. Respaldos | 4 | Modelo `FULL`, `.bak` y `.trn` fechados hechos por el operador, rutina programada, `STOPAT` en vivo | Sosa |
| 6. Reporte y defensa | 6 | PDF con los seis apartados, evidencias, roles, conclusiones y demostración (máximo 20 min) | Todos |
| **Total** | **40** | | |

## Revisión

Por el correo del maestro, la entrega es el **11 de diciembre de 2026**: presencial a las 14:00 en el aula 102 (avisando por Teams) o virtual, con el enlace del repositorio por Teams. El README debe permitir descargar una copia completa de la base ya optimizada.

| Comprobación | Contiene |
|---|---|
| `.\abd revisar 1` | Carpetas 01 y 02 |
| `.\abd revisar 2` | Lo anterior más la carpeta 03 |
| `.\abd revisar final` | Todo, más PDF, notebooks y README |

`revisar` comprueba estructura, nombres, parámetros y permisos. **No** comprueba que la lógica sea correcta: eso lo demuestran los notebooks.

Si la entrega es virtual no hay demostración en vivo: los notebooks con salidas y las capturas son **toda** la evidencia.

## Donde es fácil perder puntos

- **Los notebooks no tienen puntaje propio**, pero son la prueba de las fases 2, 3 y 5. Sin salidas visibles, el código parece no probado.
- Cada SP debe mostrar 200, 400 **y 500**. El 500 hay que provocarlo a propósito.
- Las capturas deben salir de Docker y de VS Code: contenedor y volúmenes, estados, explorador de objetos con un usuario de área, archivos `.bak`/`.trn` y la restauración.
- `README.md` raíz: matrículas, roles, orden de ejecución y enlace al ZIP que abra sin iniciar sesión.

## Contradicciones del enunciado

| Tema | Dice | Usamos |
|---|---|---|
| Carpeta del PDF | `05_entrega_final/` y `06_entrega_final/` | `06_`, como el árbol obligatorio y las aclaraciones |
| Prefijo de consultas | `spr_` y `sps_` | `sps_` |
| `CreditLimit` | Se pide, pero `Sales.Customer` no lo tiene | Columna nueva por migración (D-1 en `03-contratos.md`) |
| `.bak` | Se pide en la carpeta, pero `.gitignore` lo excluye | Se sube: pesa 44.6 MB y el límite de GitHub es 100 MB |
| Borrar empleados | Se pide un delete, pero la base lo impide | Baja lógica (D-2 en `03-contratos.md`) |

## Preguntas para el maestro

1. ¿Hasta qué hora se recibe la entrega virtual?
2. ¿Acepta la columna nueva `CreditLimit` en `Sales.Customer`? La plantilla pide acordarlo con él.
3. ¿Acepta la baja lógica en `spd_employee`, porque la base impide el borrado?
4. ¿Confirma `06_entrega_final/` para el PDF?
