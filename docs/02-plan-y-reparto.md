# 02 · Plan y reparto

Cada quien tiene entre 6.6 y 7 puntos de trabajo técnico, más su parte del reporte. Cada persona hace sus tareas con su propia cuenta de GitHub.

## Entrega: viernes 11 de diciembre de 2026, por Teams

Un integrante (Luis David) manda el enlace del repo. La revisión presencial es opcional (14:00, aula 102) y hay que pedirla por Teams. El correo del maestro no da hora límite para la entrega virtual: **hay que preguntarla**. Mientras, trabajamos para entregar a las 18:00.

| Hora | Qué | Quién |
|---|---|---|
| Jueves en la noche | Instalar todo, clonar y correr `.\abd desplegar -Si` | Todos |
| 08:00 a 11:00 | Código: T-04 a T-10. PR en cuanto termine cada tarea | Natalia, Jose Manuel, Miguel, Gonzalo |
| **11:00** | **Corte.** Lo que no tenga PR lo hace Luis David, con su cuenta, y se refleja en los roles del reporte | Luis David |
| 11:00 a 14:00 | Notebooks: T-11, T-12, T-14, T-15, T-16 | Cada quien el suyo |
| 14:00 a 16:00 | Capturas y conclusión individual: T-17 | Todos |
| 16:00 a 17:30 | PDF y ZIP de la base | Miguel y Luis David |
| 18:00 | `.\abd revisar final` en verde, etiqueta `entrega-final` y envío por Teams | Luis David |

Las tareas de código no dependen entre sí: todos empiezan al mismo tiempo. En `01_funciones` y `02_vistas` cada autor tiene su sección marcada y solo toca esa. En los notebooks 01 y 02 se integra en orden: Jose Manuel → Miguel → Gonzalo.

**Hecho:** T-02, T-03 y T-13.

## Tareas

### Luis David · DBA líder (fases 1 y 5: 7 pts)

| ID | Archivos | Terminada cuando |
|---|---|---|
| T-01 | Repo, `01_restauracion/AdventureWorks2014.bak`, `01_restauracion/README.md` | Repo en GitHub con los 5 invitados; `.bak` con su SHA-256 y fuente; `main` protegida |
| T-02 | `01_restore_adventureworks.sql`, `02_limpieza_objetos.sql` | Restaura dos veces seguidas sin error; `DBCC CHECKDB` limpio; elimina los 10 SPs originales y respeta los del equipo |
| T-03 | `00_migracion_creditlimit.sql` | Columna creada y poblada de forma repetible; hay clientes aprobados, no aprobados y exactamente en 7,500 |
| T-13 | `04_respaldos_recuperacion/01_rutina_respaldos.sql` | Completo, diferencial y log con fecha y hora en `/respaldos`, hechos por `usr_respaldos`; jobs de SQL Server Agent activos |
| T-14 | `05_notebooks/03_simulacro_restauracion.ipynb`; reporte §5 | Borrado con un SP, respaldo del log, restauración en `AdventureWorks2014_Recuperada` con `STOPAT` y comparación de datos |
| T-18 | `README.md`, ZIP final, etiquetas | `.\abd revisar final` en verde; el ZIP abre en ventana de incógnito |

Además revisa e integra los PR.

### Natalia · Seguridad y roles (fase 2: 7 pts)

| ID | Archivos | Terminada cuando |
|---|---|---|
| T-04 | `02_seguridad_usuarios/01_logins_y_roles.sql` | 5 logins y 3 roles del contrato; permisos por esquema; `DENY VIEW DEFINITION` en áreas ajenas |
| T-15 | `05_notebooks/04_pruebas_permisos.ipynb`; reporte §3 | Por cada usuario: algo permitido, algo denegado y qué objetos ve; el operador respalda y no lee; matriz de permisos y diagrama |

### Jose Manuel · T-SQL Empleados (6.67 pts)

| ID | Archivos | Terminada cuando |
|---|---|---|
| T-05 | `fn_CalcularEdad` en `01_funciones`; `vw_EmpleadosDepartamento` en `02_vistas` | Probada el día antes, el mismo día y el día después del cumpleaños; la vista da una fila por empleado con departamento vigente |
| T-08 | `03_spi`, `04_spu`, `05_spd`, `06_sps` `_employee.sql` | Cumplen el contrato y sus casos 200/400/500 |
| T-11 | Sección Empleados de los notebooks 01 y 02; reporte §4 | Salidas visibles; el §4 reúne también lo de Miguel y Gonzalo |

### Miguel · T-SQL Productos (6.67 pts)

| ID | Archivos | Terminada cuando |
|---|---|---|
| T-06 | `fn_CalcularPrecioConIVA` en `01_funciones`; `vw_DirectorioPersonasFinanzas` en `02_vistas` | 100 → 116.00, 0 y NULL; la vista muestra solo los últimos 4 dígitos y explica por qué una persona puede repetirse |
| T-09 | `07_spi`, `08_spu`, `09_spd`, `10_sps` `_product.sql` | Cumplen el contrato y sus casos 200/400/500 |
| T-12 | Sección Productos de los notebooks 01 y 02; portada y armado del PDF | Salidas visibles; PDF con logotipos oficiales de la UV y la FEI |

### Gonzalo · T-SQL Clientes (6.67 pts)

| ID | Archivos | Terminada cuando |
|---|---|---|
| T-07 | `fn_EvaluarCredito` en `01_funciones`; `vw_ClientesTerritorios` en `02_vistas` | 7,499.99, 7,500 y NULL; la vista no pierde a los clientes sin persona |
| T-10 | `11_spi`, `12_spu`, `13_spd`, `14_sps` `_customer.sql` | Cumplen el contrato y sus casos 200/400/500 |
| T-16 | Sección Clientes de los notebooks 01 y 02; reporte §2 (introducción y objetivos) | Salidas visibles; texto propio y revisado |

### Todos

| ID | Qué | Terminada cuando |
|---|---|---|
| T-17 | Reporte §6: capturas propias, rol y **conclusión individual** | Capturas en `06_entrega_final/evidencias/`, texto en `06_entrega_final/fuentes/` |

## Defensa (solo si piden revisión presencial; 20 min máximo)

| Min | Quién | Qué muestra |
|:-:|---|---|
| 0–3 | Luis David | Arquitectura y `.\abd desplegar -Si` ya corrido |
| 3–7 | Natalia | Un usuario de área: lo que puede, lo que no y lo que no ve |
| 7–10 | Jose Manuel | Alta de empleado 200, duplicado 400 y la baja lógica |
| 10–13 | Miguel | Producto con IVA, error 500 con rollback y la vista enmascarada |
| 13–16 | Gonzalo | Cliente, límite de crédito y `CreditLimit` |
| 16–20 | Luis David, con Miguel | Borrado accidental con `spd_product` y recuperación con `STOPAT` |
