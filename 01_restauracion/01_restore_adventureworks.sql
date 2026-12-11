/*
Proyecto Integrador ABD
Archivo: 01_restore_adventureworks.sql
Autor: Luis David Sosa Fernández

Propósito: restaurar por completo AdventureWorks2014 y dejarla lista para el proyecto.

Precondiciones:
  - SQL Server 2022 y un login sysadmin.
  - AdventureWorks2014.bak en una ruta que pueda leer el SERVIDOR (no el cliente).
    En nuestro contenedor es /proyecto/01_restauracion/. En otra instancia, cambiar
    únicamente @RutaRespaldo.
  - ATENCIÓN: si AdventureWorks2014 ya existe, se reemplaza y se pierden sus cambios.

Resultado: base en línea, sin errores de integridad, en modelo FULL y compatibilidad 160.
*/
USE master;
GO
SET NOCOUNT ON;

DECLARE @RutaRespaldo NVARCHAR(260) = N'/proyecto/01_restauracion/AdventureWorks2014.bak';

-- Carpetas de datos propias de la instancia: el script sirve en Linux y en Windows.
DECLARE @RutaDatos NVARCHAR(260) = CAST(SERVERPROPERTY('InstanceDefaultDataPath') AS NVARCHAR(260)) + N'AdventureWorks2014_Data.mdf';
DECLARE @RutaLog   NVARCHAR(260) = CAST(SERVERPROPERTY('InstanceDefaultLogPath')  AS NVARCHAR(260)) + N'AdventureWorks2014_Log.ldf';

-- 1. Comprobar que el respaldo se puede leer y está completo antes de tocar nada.
RESTORE VERIFYONLY FROM DISK = @RutaRespaldo;
IF @@ERROR <> 0
    THROW 50001, N'El respaldo no es legible. Revise @RutaRespaldo; no se modificó ninguna base.', 1;

-- 2. Cerrar las conexiones abiertas si la base ya existe.
IF DB_ID(N'AdventureWorks2014') IS NOT NULL AND DATABASEPROPERTYEX(N'AdventureWorks2014', 'Status') = 'ONLINE'
    ALTER DATABASE AdventureWorks2014 SET SINGLE_USER WITH ROLLBACK IMMEDIATE;

-- 3. Restaurar. MOVE es obligatorio: el respaldo guarda rutas de otro servidor.
--    Nombres lógicos obtenidos con RESTORE FILELISTONLY.
RESTORE DATABASE AdventureWorks2014
FROM DISK = @RutaRespaldo
WITH MOVE N'AdventureWorks2014_Data' TO @RutaDatos,
     MOVE N'AdventureWorks2014_Log'  TO @RutaLog,
     REPLACE, RECOVERY, STATS = 25;
GO

-- 4. Ajustes posteriores.
ALTER DATABASE AdventureWorks2014 SET MULTI_USER;
ALTER AUTHORIZATION ON DATABASE::AdventureWorks2014 TO sa;          -- el propietario original no existe aquí
ALTER DATABASE AdventureWorks2014 SET COMPATIBILITY_LEVEL = 160;    -- habilita las mejoras de SQL Server 2022
ALTER DATABASE AdventureWorks2014 SET PAGE_VERIFY CHECKSUM;
ALTER DATABASE AdventureWorks2014 SET RECOVERY FULL;                -- requisito de los respaldos de log (fase 5)
GO

-- 5. Verificar la integridad y el resultado.
DBCC CHECKDB (N'AdventureWorks2014') WITH NO_INFOMSGS, ALL_ERRORMSGS;
GO
SELECT d.name                AS BaseDatos,
       d.state_desc          AS Estado,
       d.recovery_model_desc AS ModeloRecuperacion,
       d.compatibility_level AS Compatibilidad,
       SUSER_SNAME(d.owner_sid) AS Propietario
FROM sys.databases AS d
WHERE d.name = N'AdventureWorks2014';
GO