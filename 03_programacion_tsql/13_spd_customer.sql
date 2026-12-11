/*
Proyecto Integrador ABD
Archivo: 13_spd_customer.sql
Autor: Gonzalo Mendoza Herrera

Propósito: eliminar un cliente que no tenga pedidos.

Precondiciones: 00_migracion_creditlimit.sql y 01_funciones_escalares.sql ejecutados.
Parámetros: @CustomerID (obligatorio).
Salida: @Estado 200 (éxito), 400 (validación) o 500 (error interno) y @Mensaje.

Notas:
  - Sales.SalesOrderHeader hace referencia a Customer. Si el cliente tiene pedidos se
    responde 400: no se borra en cascada para no perder el historial de ventas.

Resultado de la ejecución: se probó con casos 200, 400 y 500 (ver 01_test_transactions.ipynb).
*/
USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE Sales.spd_customer
    @CustomerID INT,
    @Estado     INT            OUTPUT,
    @Mensaje    NVARCHAR(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Estado  = NULL;
    SET @Mensaje = NULL;

    -- Validación de parámetros
    IF @CustomerID IS NULL OR @CustomerID <= 0
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'CustomerID es obligatorio y debe ser mayor a 0.';
        RETURN;
    END

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Validación de existencia
        IF NOT EXISTS (
            SELECT 1
            FROM Sales.Customer WITH (UPDLOCK, HOLDLOCK)
            WHERE CustomerID = @CustomerID
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado  = 400;
            SET @Mensaje = N'No existe un cliente con CustomerID ' + CAST(@CustomerID AS NVARCHAR(10)) + N'.';
            RETURN;
        END

        -- Validación de dependencias
        IF EXISTS (
            SELECT 1
            FROM Sales.SalesOrderHeader
            WHERE CustomerID = @CustomerID
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado  = 400;
            SET @Mensaje = N'El cliente ' + CAST(@CustomerID AS NVARCHAR(10)) + N' tiene pedidos y no se puede eliminar.';
            RETURN;
        END

        DELETE FROM Sales.Customer
        WHERE CustomerID = @CustomerID;

        COMMIT TRANSACTION;

        SET @Estado  = 200;
        SET @Mensaje = N'Cliente ' + CAST(@CustomerID AS NVARCHAR(10)) + N' eliminado correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        SET @Estado  = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO
