/*
Proyecto Integrador ABD
Archivo: 11_spi_customer.sql
Autor: Gonzalo Mendoza Herrera

Propósito: registrar un cliente en Sales.Customer.

Precondiciones: 00_migracion_creditlimit.sql y 01_funciones_escalares.sql ejecutados.
Parámetros: @PersonID, @StoreID, @TerritoryID y @CreditLimit (opcionales, pero se exige
@PersonID o @StoreID). Devuelve @CustomerID.
Salida: @Estado 200 (éxito), 400 (validación) o 500 (error interno) y @Mensaje.

Notas:
  - CustomerID es identidad; se devuelve con SCOPE_IDENTITY().
  - AccountNumber es columna calculada: no se inserta.
  - La misma combinación de PersonID y StoreID ya registrada es duplicado.

Resultado de la ejecución: se probó con casos 200, 400 y 500 (ver 01_test_transactions.ipynb).
*/
USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE Sales.spi_customer
    @PersonID    INT   = NULL,
    @StoreID     INT   = NULL,
    @TerritoryID INT   = NULL,
    @CreditLimit MONEY = NULL,
    @CustomerID  INT            OUTPUT,
    @Estado      INT            OUTPUT,
    @Mensaje     NVARCHAR(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Estado     = NULL;
    SET @Mensaje    = NULL;
    SET @CustomerID = NULL;

    -- Validación de parámetros
    IF @PersonID IS NULL AND @StoreID IS NULL
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'Debe indicar PersonID o StoreID.';
        RETURN;
    END

    IF @PersonID <= 0
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'PersonID debe ser mayor a 0.';
        RETURN;
    END

    IF @StoreID <= 0
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'StoreID debe ser mayor a 0.';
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

        -- Validación de integridad referencial
        IF @PersonID IS NOT NULL AND NOT EXISTS (
            SELECT 1
            FROM Person.Person
            WHERE BusinessEntityID = @PersonID
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado  = 400;
            SET @Mensaje = N'No existe una persona con PersonID ' + CAST(@PersonID AS NVARCHAR(10)) + N'.';
            RETURN;
        END

        IF @StoreID IS NOT NULL AND NOT EXISTS (
            SELECT 1
            FROM Sales.Store
            WHERE BusinessEntityID = @StoreID
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado  = 400;
            SET @Mensaje = N'No existe una tienda con StoreID ' + CAST(@StoreID AS NVARCHAR(10)) + N'.';
            RETURN;
        END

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

        -- Validación de duplicados (misma persona y misma tienda)
        IF EXISTS (
            SELECT 1
            FROM Sales.Customer WITH (UPDLOCK, HOLDLOCK)
            WHERE COALESCE(PersonID, 0) = COALESCE(@PersonID, 0)
              AND COALESCE(StoreID, 0)  = COALESCE(@StoreID, 0)
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado  = 400;
            SET @Mensaje = N'Ya existe un cliente con PersonID ' + COALESCE(CAST(@PersonID AS NVARCHAR(10)), N'NULL')
                         + N' y StoreID ' + COALESCE(CAST(@StoreID AS NVARCHAR(10)), N'NULL') + N'.';
            RETURN;
        END

        INSERT INTO Sales.Customer
        (PersonID, StoreID, TerritoryID, CreditLimit, ModifiedDate)
        VALUES
        (@PersonID, @StoreID, @TerritoryID, @CreditLimit, CURRENT_TIMESTAMP);

        SET @CustomerID = SCOPE_IDENTITY();

        COMMIT TRANSACTION;

        SET @Estado  = 200;
        SET @Mensaje = N'Cliente ' + CAST(@CustomerID AS NVARCHAR(10)) + N' registrado correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        SET @CustomerID = NULL;
        SET @Estado     = 500;
        SET @Mensaje    = ERROR_MESSAGE();
    END CATCH
END;
GO
