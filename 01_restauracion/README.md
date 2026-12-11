# Recursos de restauración

## Respaldo base

- Archivo: `AdventureWorks2014.bak` (46,759,936 bytes), incluido en esta carpeta porque no llega al límite de 100 MB de GitHub.
- Fuente: enlace proporcionado por el docente en el enunciado, https://drive.google.com/file/d/1lwila-guUwA1A6WOgP9HbKcHP0winRps/view
- Origen: copia tomada en SQL Server 2014 (versión interna 782); al restaurar se actualiza a SQL Server 2022 (957).
- Fecha de descarga: 10 de diciembre de 2026.
- SHA-256: `c2391f9048c606d7ae2a96f7ee0a2d08af0a29dbee0261777127e3a3a281d5df`
- Ruta desde el servidor SQL: `/proyecto/01_restauracion/AdventureWorks2014.bak`

| Nombre lógico | Tipo | Destino |
| --- | --- | --- |
| `AdventureWorks2014_Data` | Datos | Carpeta de datos predeterminada de la instancia |
| `AdventureWorks2014_Log` | Log | Carpeta de log predeterminada de la instancia |

## Orden

1. `01_restore_adventureworks.sql` restaura, ajusta la configuración y ejecuta `DBCC CHECKDB`.
2. `02_limpieza_objetos.sql` elimina los 10 procedimientos originales.

En otra instancia solo hay que cambiar `@RutaRespaldo` en el primer script.

## Diagrama

`adventureworks2008_schema.gif` es el diagrama del docente. Corresponde a la versión 2008, por lo que las columnas se verificaron en el catálogo de la base restaurada.
