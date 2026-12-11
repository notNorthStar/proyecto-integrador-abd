# 04 · Trampas de AdventureWorks2014

Comprobadas en la base restaurada o en el script original de Microsoft (`instawdb.sql`).

## Restauración y limpieza
- `RESTORE` corre dentro del contenedor. El respaldo está en `/proyecto/01_restauracion/AdventureWorks2014.bak` y los datos van en `/var/opt/mssql/data/`. El `.bak` viene de Windows, así que `MOVE` es obligatorio.
- Nombres lógicos: `AdventureWorks2014_Data` y `AdventureWorks2014_Log`.
- La imagen de Docker no incluye texto completo, pero la base restaura sin problema y `DBCC CHECKDB` sale limpio.
- Son **10** SPs originales: 7 en `dbo` y 3 en `HumanResources`, todos `usp*`. Solo SPs: **no borres funciones**, porque `Sales.Customer.AccountNumber` usa `dbo.ufnLeadingZeros`.
- Ocho triggers originales llaman a `uspPrintError` y `uspLogError` en su `CATCH`. Tras la limpieza, si uno de esos triggers falla, el mensaje será "no se encontró el procedimiento". Es consecuencia del enunciado: va documentada en el reporte.

## Empleados
- **`DELETE` no funciona.** El trigger `dEmployee` (`INSTEAD OF DELETE`) manda un aviso de severidad 10, que `CATCH` no captura, y hace `ROLLBACK`. Por eso la baja es lógica.
- `BusinessEntityID` **no** es identidad en `Employee`: nace en `Person.BusinessEntity`.
- `BirthDate` entre 1930-01-01 y hace 18 años; `HireDate` desde 1996-07-01; `MaritalStatus` M o S; `Gender` M o F.
- `NationalIDNumber` y `LoginID` son únicos.
- Un empleado puede tener varios departamentos en su historial.

## Productos
- `Name` y `ProductNumber` son únicos: valida los dos.
- `SafetyStockLevel` y `ReorderPoint` mayores que 0; precios desde 0; `SellEndDate` igual o posterior a `SellStartDate`.
- 13 tablas apuntan a `Product`. Casi ningún producto original se puede borrar: para el caso 200 crea uno y bórralo.

## Clientes
- `AccountNumber` es calculada: no se inserta.
- `PersonID`, `StoreID` y `TerritoryID` admiten `NULL`. Con `INNER JOIN` a `Person` desaparecen 701 de los 19,820 clientes.
- `SalesOrderHeader` apunta a `Customer`: con pedidos no se borra, se responde 400.

## T-SQL
- Corre todo con `QUOTED_IDENTIFIER ON` (`.\abd` ya lo hace). Un SP creado con `OFF` falla al escribir en tablas con columnas calculadas indexadas, como `Customer`.
- `CREATE OR ALTER` debe ser lo primero del lote: pon `GO` antes.
- La edad con solo `DATEDIFF(YEAR, …)` está mal antes del cumpleaños.
- **Cómo provocar un 500:** en el laboratorio, crea un trigger temporal en la tabla que haga `THROW`, ejecuta el SP, comprueba `@Estado = 500`, que los datos no cambiaron y que `@@TRANCOUNT = 0`, y borra el trigger.

## Seguridad
- Prueba con conexiones reales (`-Usuario usr_rrhh`), no solo con `EXECUTE AS`.
- Al ejecutar un SP de su área, el usuario puede afectar tablas de otro esquema (por ejemplo `Person`) sin permiso directo: se llama *ownership chaining* y funciona porque todo pertenece a `dbo`.
- Los logins viven en el servidor y los usuarios en la base: al restaurar, los usuarios se pierden y los logins quedan. El script debe tolerarlo.

## Respaldos y STOPAT
- Pasar a `FULL` no basta: la cadena de logs empieza con el primer respaldo completo posterior.
- `usr_respaldos` respalda pero **no** puede restaurar; la restauración la hace `sa`.
- Guarda la hora con `SYSDATETIME()` **antes** del borrado, espera unos segundos, borra y después respalda el log. `STOPAT` va en el `RESTORE LOG` y usa la hora del contenedor (Ciudad de México).
- El job respalda el log cada 15 minutos. Si corre durante el simulacro, ese `.trn` también es parte de la cadena: consulta `msdb.dbo.backupset` en vez de suponer cuáles archivos van.
- `STOPAT` no acepta una variable `DATETIME2` (error 3217): pásale la hora como texto, `CONVERT(NVARCHAR(30), @Hora, 126)`.
- Los archivos intermedios se restauran con `NORECOVERY`; solo el último con `RECOVERY`.

## Notebooks
- Usa la extensión **SQL Server (mssql)** de VS Code y elige el kernel **MSSQL**. La plantilla trae un kernel llamado `SQL`: si no lo reconoce, cámbialo al abrir. Azure Data Studio ya no tiene soporte.
- Guarda después de ejecutar y comprueba que el `.ipynb` conserve las salidas.
- Conexión: `localhost,14333`, autenticación SQL, *Trust server certificate*.
