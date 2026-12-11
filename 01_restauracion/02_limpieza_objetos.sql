/*
Proyecto Integrador ABD
Archivo: 02_limpieza_objetos.sql
Autor: Luis David Sosa Fernández

Propósito: eliminar todos los procedimientos almacenados que trae AdventureWorks2014,
sin escribir sus nombres a mano, para dejar la base lista para la arquitectura propia.

Precondición: haber ejecutado 01_restore_adventureworks.sql.

Alcance: solo procedimientos. Las funciones se conservan porque el modelo las usa
(Sales.Customer.AccountNumber se calcula con dbo.ufnLeadingZeros). Los procedimientos
del equipo (spi_, spu_, spd_, sps_) se respetan, así que se puede ejecutar de nuevo.

Consecuencia conocida: ocho triggers originales llaman a uspPrintError y uspLogError
en su bloque CATCH. Funcionan normalmente, pero si uno falla, el error reportado será
que no se encontró ese procedimiento.

Resultado: 10 procedimientos eliminados la primera vez, 0 al repetir.
*/
USE AdventureWorks2014;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @Pendientes TABLE (Id INT IDENTITY(1,1) PRIMARY KEY, Objeto NVARCHAR(300) NOT NULL);

INSERT INTO @Pendientes (Objeto)
SELECT QUOTENAME(s.name) + N'.' + QUOTENAME(p.name)
FROM sys.procedures AS p
INNER JOIN sys.schemas AS s ON s.schema_id = p.schema_id
WHERE p.is_ms_shipped = 0
  AND p.name NOT LIKE N'sp[iuds][_]%'
ORDER BY s.name, p.name;

-- Inventario previo: deja evidencia de lo que se va a eliminar.
SELECT Id, Objeto AS ProcedimientoPorEliminar FROM @Pendientes ORDER BY Id;

DECLARE @Objeto NVARCHAR(300), @Sql NVARCHAR(400), @Eliminados INT = 0;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE cur_procedimientos CURSOR LOCAL FAST_FORWARD FOR
        SELECT Objeto FROM @Pendientes ORDER BY Id;
    OPEN cur_procedimientos;
    FETCH NEXT FROM cur_procedimientos INTO @Objeto;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @Sql = N'DROP PROCEDURE ' + @Objeto + N';';
        EXEC sys.sp_executesql @Sql;
        SET @Eliminados += 1;
        FETCH NEXT FROM cur_procedimientos INTO @Objeto;
    END;

    CLOSE cur_procedimientos;
    DEALLOCATE cur_procedimientos;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;   -- o se eliminan todos o ninguno
    THROW;
END CATCH;

SELECT @Eliminados AS Eliminados,
       (SELECT COUNT(*) FROM sys.procedures WHERE is_ms_shipped = 0 AND name NOT LIKE N'sp[iuds][_]%') AS Restantes;
GO