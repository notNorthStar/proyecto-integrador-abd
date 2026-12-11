/*
Proyecto Integrador ABD
Archivo: 12_spu_customer.sql
Autor: Gonzalo Mendoza Herrera

Propósito: actualizar el territorio y el límite de crédito de un cliente.

Precondiciones: 00_migracion_creditlimit.sql y 01_funciones_escalares.sql ejecutados.
Parámetros: @CustomerID (obligatorio), @TerritoryID y @CreditLimit (NULL = no cambiar).
Salida: @Estado 200 (éxito), 400 (validación) o 500 (error interno) y @Mensaje.

Resultado de la ejecución: se probó con casos 200, 400 y 500 (ver 01_test_transactions.ipynb).
*/
USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE Sales.spu_customer
    @CustomerID  INT,
    @TerritoryID INT   = NULL,
    @CreditLimit MONEY = NULL,
    @Estado      INT            OUTPUT,
    @Mensaje     NVARCHAR(4000) OUTPUT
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

    IF @TerritoryID IS NULL AND @CreditLimit IS NULL
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'Debe indicar al menos un dato para actualizar.';
        RETURN;
    END

    IF @TerritoryID <= 0
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'TerritoryID debe ser mayor a 0.';
        RETURN;
    END

    IF @CreditLimit < 0
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'CreditLimit no puede ser negativo.';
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

        -- Validación de integridad referencial
        IF @TerritoryID IS NOT NULL AND NOT EXISTS (
            SELECT 1
            FROM Sales.SalesTerritory
            WHERE TerritoryID = @TerritoryID
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado  = 400;
            SET @Mensaje = N'No existe un territorio con TerritoryID ' + CAST(@TerritoryID AS NVARCHAR(10)) + N'.';
            RETURN;
        END

        -- Actualización (la PK solo va en el WHERE)
        UPDATE Sales.Customer
        SET TerritoryID  = COALESCE(@TerritoryID, TerritoryID),
            CreditLimit  = COALESCE(@CreditLimit, CreditLimit),
            ModifiedDate = CURRENT_TIMESTAMP
        WHERE CustomerID = @CustomerID;

        COMMIT TRANSACTION;

        SET @Estado  = 200;
        SET @Mensaje = N'Cliente ' + CAST(@CustomerID AS NVARCHAR(10)) + N' actualizado correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        SET @Estado  = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO
