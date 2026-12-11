# 02 · Plan y reparto

Cada quien tiene entre 6.6 y 7 puntos de trabajo técnico, más su conclusión individual. El reporte lo hace Luis David. Cada persona hace sus tareas con su propia cuenta de GitHub.

## Entrega: viernes 11 de diciembre de 2026, temprano, por Teams

Entrega virtual: sin demostración ni defensa. **Todo se trabaja la noche del jueves 10.** Luis David manda el enlace del repo.

| Hora | Qué | Quién |
|---|---|---|
| 00:30 | Todo instalado y `.\abd desplegar -Si` funcionando | Todos |
| **02:00** | **Corte de código.** PR de T-04 a T-10 | Natalia, Jose Manuel, Miguel, Gonzalo |
| **03:30** | **Corte de notebooks.** PR de T-11, T-12, T-15 y T-16, y conclusión individual (T-17) | Cada quien lo suyo |
| Después | Lo que falte, simulacro, reporte PDF, ZIP y envío | Luis David |

Lo que no tenga PR a la hora del corte lo termina Luis David con su cuenta, y el reporte refleja quién hizo cada parte.

Las tareas de código no dependen entre sí: todos empiezan al mismo tiempo. En `01_funciones` y `02_vistas` cada autor tiene su sección marcada y solo toca esa. En los notebooks 01 y 02 se integra en orden: Jose Manuel → Miguel → Gonzalo.

**Hecho:** T-01 a T-06, T-08, T-09 y T-13.

## Tareas

### Luis David · DBA líder (fases 1 y 5: 7 pts)

| ID | Archivos | Terminada cuando |
|---|---|---|
| T-01 | Repo, `01_restauracion/AdventureWorks2014.bak`, `01_restauracion/README.md` | Repo en GitHub con los 5 invitados; `.bak` con su SHA-256 y fuente; `main` protegida |
| T-02 | `01_restore_adventureworks.sql`, `02_limpieza_objetos.sql` | Restaura dos veces seguidas sin error; `DBCC CHECKDB` limpio; elimina los 10 SPs originales y respeta los del equipo |
| T-03 | `00_migracion_creditlimit.sql` | Columna creada y poblada de forma repetible; hay clientes aprobados, no aprobados y exactamente en 7,500 |
| T-13 | `04_respaldos_recuperacion/01_rutina_respaldos.sql` | Completo, diferencial y log con fecha y hora en `/respaldos`, hechos por `usr_respaldos`; jobs de SQL Server Agent activos |
| T-14 | `05_notebooks/03_simulacro_restauracion.ipynb` | Borrado con un SP, respaldo del log, restauración en `AdventureWorks2014_Recuperada` con `STOPAT` y comparación de datos |
| T-18 | Reporte PDF completo, `README.md`, ZIP final, etiqueta `entrega-final` | `.\abd revisar final` en verde; el ZIP abre en ventana de incógnito |
| T-19 | Limpieza del repo, al final de todo | Quedan solo la estructura del maestro y `00_migracion_creditlimit.sql`. Se quitan `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.cursor/`, `.github/`, `docs/`, `harness/`, `abd.cmd`, `.env.example` y `respaldos/`, y el `README.md` explica el despliegue sin el harness |

Además revisa, aprueba e integra todos los PR, con apoyo de su IA (`docs/prompts/revisar-pr.md`).

### Natalia · Seguridad y roles (fase 2: 7 pts)

| ID | Archivos | Terminada cuando |
|---|---|---|
| T-04 | `02_seguridad_usuarios/01_logins_y_roles.sql` | 5 logins y 3 roles del contrato; permisos por esquema; `DENY VIEW DEFINITION` en áreas ajenas |
| T-15 | `05_notebooks/04_pruebas_permisos.ipynb` | Por cada usuario: algo permitido, algo denegado y qué objetos ve; el operador respalda y no lee |

### Jose Manuel · T-SQL Empleados (6.67 pts)

| ID | Archivos | Terminada cuando |
|---|---|---|
| T-05 | `fn_CalcularEdad` en `01_funciones`; `vw_EmpleadosDepartamento` en `02_vistas` | Probada el día antes, el mismo día y el día después del cumpleaños; la vista da una fila por empleado con departamento vigente |
| T-08 | `03_spi`, `04_spu`, `05_spd`, `06_sps` `_employee.sql` | Cumplen el contrato y sus casos 200/400/500 |
| T-11 | Sección Empleados de los notebooks 01 y 02 | 200, 400 y 500 con salidas visibles |

### Miguel · T-SQL Productos (6.67 pts)

T-06 y T-09 las cubrió Luis David.

| ID | Archivos | Terminada cuando |
|---|---|---|
| T-06 | `fn_CalcularPrecioConIVA` en `01_funciones`; `vw_DirectorioPersonasFinanzas` en `02_vistas` | 100 → 116.00, 0 y NULL; la vista muestra solo los últimos 4 dígitos y explica por qué una persona puede repetirse |
| T-09 | `07_spi`, `08_spu`, `09_spd`, `10_sps` `_product.sql` | Cumplen el contrato y sus casos 200/400/500 |
| T-12 | Sección Productos de los notebooks 01 y 02 | 200, 400 y 500 con salidas visibles |

### Gonzalo · T-SQL Clientes (6.67 pts)

| ID | Archivos | Terminada cuando |
|---|---|---|
| T-07 | `fn_EvaluarCredito` en `01_funciones`; `vw_ClientesTerritorios` en `02_vistas` | 7,499.99, 7,500 y NULL; la vista no pierde a los clientes sin persona |
| T-10 | `11_spi`, `12_spu`, `13_spd`, `14_sps` `_customer.sql` | Cumplen el contrato y sus casos 200/400/500 |
| T-16 | Sección Clientes de los notebooks 01 y 02 | 200, 400 y 500 con salidas visibles |

### Todos

| ID | Qué | Terminada cuando |
|---|---|---|
| T-17 | **Conclusión individual** (el reporte la exige), de 5 a 8 líneas y escrita por su autor | Enviada a Luis David por WhatsApp |
