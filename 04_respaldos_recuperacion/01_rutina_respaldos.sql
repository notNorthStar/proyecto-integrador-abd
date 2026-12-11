/*
Proyecto Integrador ABD
Archivo: 01_rutina_respaldos.sql
Autor: Luis David Sosa Fernández

Propósito: configurar el modelo FULL, generar la primera cadena de respaldos y dejarla
programada con SQL Server Agent.

Precondiciones:
  - Ejecutar como sysadmin, después de 02_seguridad_usuarios/01_logins_y_roles.sql.
  - El usuario usr_respaldos pertenece a db_backupoperator.
  - La cuenta del servicio SQL Server puede escribir en la carpeta de respaldos:
    /respaldos en nuestro contenedor (Linux) o la carpeta predeterminada en Windows.

Política de respaldos:
    Completo      diario, 02:00          AdventureWorks2014_FULL_AAAAMMDD_HHMMSS.bak
    Diferencial   cada 6 horas           AdventureWorks2014_DIFF_AAAAMMDD_HHMMSS.bak
    Log           cada 15 minutos        AdventureWorks2014_LOG_AAAAMMDD_HHMMSS.trn
  Pérdida máxima esperada de datos: 15 minutos.

Separación de funciones: todos los respaldos se ejecutan con la identidad de
usr_respaldos, que no puede leer las tablas ni restaurar. Restaurar requiere sysadmin.

Es repetible: cada ejecución genera una cadena nueva y recrea los jobs.
*/
USE master;
GO
SET NOCOUNT ON;
IF NOT EXISTS (SELECT 1
               FROM AdventureWorks2014.sys.database_role_members AS m
               INNER JOIN AdventureWorks2014.sys.database_principals AS r ON r.principal_id = m.role_principal_id
               INNER JOIN AdventureWorks2014.sys.database_principals AS u ON u.principal_id = m.member_principal_id
               WHERE r.name = N'db_backupoperator' AND u.name = N'usr_respaldos')
    THROW 50002, N'Falta usr_respaldos en db_backupoperator. Ejecute antes 02_seguridad_usuarios/01_logins_y_roles.sql.', 1;
GO
-- 1. Modelo de recuperación: sin FULL no hay respaldos de log ni STOPAT.
ALTER DATABASE AdventureWorks2014 SET RECOVERY FULL;
GO
-- 2. Comandos de respaldo. Se guardan una vez para usarlos aquí y en los jobs.
SET NOCOUNT ON;
DROP TABLE IF EXISTS #Rutina;
CREATE TABLE #Rutina
(
    Orden       tinyint       NOT NULL PRIMARY KEY,
    Job         sysname       NOT NULL,
    Comando     nvarchar(max) NOT NULL,
    TipoSubdia  int           NOT NULL,   -- 1 = una vez al día, 4 = minutos, 8 = horas
    Intervalo   int           NOT NULL,
    HoraInicio  int           NOT NULL    -- HHMMSS
);

DECLARE @Carpeta nvarchar(260) =
    CASE WHEN (SELECT host_platform FROM sys.dm_os_host_info) = N'Linux' THEN N'/respaldos/'
         ELSE CAST(SERVERPROPERTY('InstanceDefaultBackupPath') AS nvarchar(260)) + N'\' END;

DECLARE @Plantilla nvarchar(max) = N'DECLARE @Archivo nvarchar(400) = N''{CARPETA}AdventureWorks2014_{TIPO}_''
    + FORMAT(SYSDATETIME(), ''yyyyMMdd_HHmmss'') + N''.{EXT}'';
BACKUP {CLASE} AdventureWorks2014 TO DISK = @Archivo
WITH {OPCION}CHECKSUM, COMPRESSION, INIT, NAME = N''AdventureWorks2014 {TIPO}'';';
SET @Plantilla = REPLACE(@Plantilla, N'{CARPETA}', REPLACE(@Carpeta, N'''', N''''''));

INSERT INTO #Rutina (Orden, Job, Comando, TipoSubdia, Intervalo, HoraInicio)
SELECT v.Orden, N'ABD - Respaldo ' + v.Nombre,
       REPLACE(REPLACE(REPLACE(REPLACE(@Plantilla, N'{TIPO}', v.Tipo), N'{EXT}', v.Ext), N'{CLASE}', v.Clase), N'{OPCION}', v.Opcion),
       v.TipoSubdia, v.Intervalo, v.HoraInicio
FROM (VALUES (1, N'completo',    N'FULL', N'bak', N'DATABASE', N'',               1,  0, 20000),
             (2, N'diferencial', N'DIFF', N'bak', N'DATABASE', N'DIFFERENTIAL, ', 8,  6, 30000),
             (3, N'de log',      N'LOG',  N'trn', N'LOG',      N'',               4, 15,     0))
     AS v (Orden, Nombre, Tipo, Ext, Clase, Opcion, TipoSubdia, Intervalo, HoraInicio);

-- 3. Primera cadena: completo, diferencial y log, con la identidad del operador.
DECLARE @Orden tinyint = 1, @Comando nvarchar(max);
WHILE @Orden <= 3
BEGIN
    SELECT @Comando = Comando FROM #Rutina WHERE Orden = @Orden;
    EXECUTE AS LOGIN = N'usr_respaldos';
    EXEC sys.sp_executesql @Comando;
    REVERT;
    SET @Orden += 1;
END;

-- 4. Programación con SQL Server Agent. El propietario es el operador, no sysadmin.
DECLARE @Job sysname, @TipoSubdia int, @Intervalo int, @HoraInicio int;
SET @Orden = 1;
WHILE @Orden <= 3
BEGIN
    SELECT @Job = Job, @Comando = Comando, @TipoSubdia = TipoSubdia, @Intervalo = Intervalo, @HoraInicio = HoraInicio
    FROM #Rutina WHERE Orden = @Orden;

    IF EXISTS (SELECT 1 FROM msdb.dbo.sysjobs WHERE name = @Job)
        EXEC msdb.dbo.sp_delete_job @job_name = @Job;

    EXEC msdb.dbo.sp_add_job @job_name = @Job, @owner_login_name = N'usr_respaldos',
         @description = N'Proyecto Integrador ABD. Rutina de respaldos de AdventureWorks2014.';
    EXEC msdb.dbo.sp_add_jobstep @job_name = @Job, @step_name = N'Respaldar', @subsystem = N'TSQL',
         @database_name = N'AdventureWorks2014', @command = @Comando;
    EXEC msdb.dbo.sp_add_jobschedule @job_name = @Job, @name = @Job, @freq_type = 4, @freq_interval = 1,
         @freq_subday_type = @TipoSubdia, @freq_subday_interval = @Intervalo, @active_start_time = @HoraInicio;
    EXEC msdb.dbo.sp_add_jobserver @job_name = @Job;
    SET @Orden += 1;
END;
DROP TABLE #Rutina;
GO
-- 5. Comprobar que cada archivo de la cadena se puede restaurar.
DECLARE @Archivo nvarchar(260);
DECLARE cur_archivos CURSOR LOCAL FAST_FORWARD FOR
    SELECT TOP (3) f.physical_device_name
    FROM msdb.dbo.backupset AS b
    INNER JOIN msdb.dbo.backupmediafamily AS f ON f.media_set_id = b.media_set_id
    WHERE b.database_name = N'AdventureWorks2014'
    ORDER BY b.backup_set_id DESC;
OPEN cur_archivos;
FETCH NEXT FROM cur_archivos INTO @Archivo;
WHILE @@FETCH_STATUS = 0
BEGIN
    RESTORE VERIFYONLY FROM DISK = @Archivo WITH CHECKSUM;
    FETCH NEXT FROM cur_archivos INTO @Archivo;
END;
CLOSE cur_archivos;
DEALLOCATE cur_archivos;
GO
-- 6. Evidencia: cadena generada y jobs activos.
SELECT TOP (3) b.backup_start_date AS Inicio,
       CASE b.type WHEN 'D' THEN 'Completo' WHEN 'I' THEN 'Diferencial' WHEN 'L' THEN 'Log' END AS Tipo,
       b.user_name AS EjecutadoPor, b.recovery_model AS Modelo, f.physical_device_name AS Archivo
FROM msdb.dbo.backupset AS b
INNER JOIN msdb.dbo.backupmediafamily AS f ON f.media_set_id = b.media_set_id
WHERE b.database_name = N'AdventureWorks2014'
ORDER BY b.backup_set_id DESC;

SELECT j.name AS Job, SUSER_SNAME(j.owner_sid) AS Propietario, j.enabled AS Activo
FROM msdb.dbo.sysjobs AS j
WHERE j.name LIKE N'ABD - Respaldo%'
ORDER BY j.name;
GO