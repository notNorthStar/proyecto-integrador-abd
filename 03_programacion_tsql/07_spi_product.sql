/*
Proyecto Integrador ABD
Archivo: 07_spi_product.sql
Autor: Luis David Sosa Fernández

Propósito: registrar un producto.

Precondiciones: 00_migracion_creditlimit.sql y 01_funciones_escalares.sql ejecutados.
Salida: @Estado 200 (éxito), 400 (validación) o 500 (error interno) y @Mensaje.

Notas:
  - ProductID es identidad; se devuelve con SCOPE_IDENTITY().
*/
USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE Production.spi_product
    @Name                 NVARCHAR(50),
    @ProductNumber        NVARCHAR(25),
    @StandardCost         MONEY,
    @ListPrice            MONEY,
    @SafetyStockLevel     SMALLINT,
    @ReorderPoint         SMALLINT,
    @DaysToManufacture    INT,
    @SellStartDate        DATETIME,
    @ProductSubcategoryID INT          = NULL,
    @Color                NVARCHAR(15) = NULL,
    @ProductID            INT            OUTPUT,
    @Estado               INT            OUTPUT,
    @Mensaje              NVARCHAR(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Estado  = NULL;
    SET @Mensaje = NULL;
    SET @ProductID = NULL;

    -- Validación de parámetros
    IF @Name IS NULL OR LTRIM(RTRIM(@Name)) = N''
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'Name es obligatorio.';
        RETURN;
    END

    IF @ProductNumber IS NULL OR LTRIM(RTRIM(@ProductNumber)) = N''
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'ProductNumber es obligatorio.';
        RETURN;
    END

    IF @StandardCost IS NULL OR @StandardCost < 0
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'StandardCost es obligatorio y no puede ser negativo.';
        RETURN;
    END

    IF @ListPrice IS NULL OR @ListPrice < 0
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'ListPrice es obligatorio y no puede ser negativo.';
        RETURN;
    END

    IF @SafetyStockLevel IS NULL OR @SafetyStockLevel <= 0
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'SafetyStockLevel es obligatorio y debe ser mayor a 0.';
        RETURN;
    END

    IF @ReorderPoint IS NULL OR @ReorderPoint <= 0
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'ReorderPoint es obligatorio y debe ser mayor a 0.';
        RETURN;
    END

    IF @DaysToManufacture IS NULL OR @DaysToManufacture < 0
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'DaysToManufacture es obligatorio y no puede ser negativo.';
        RETURN;
    END

    IF @SellStartDate IS NULL
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'SellStartDate es obligatorio.';
        RETURN;
    END

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Validación de duplicados
        IF EXISTS (
            SELECT 1
            FROM Production.Product WITH (UPDLOCK, HOLDLOCK)
            WHERE Name = @Name
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado  = 400;
            SET @Mensaje = N'Ya existe un producto con Name "' + @Name + N'".';
            RETURN;
        END

        IF EXISTS (
            SELECT 1
            FROM Production.Product WITH (UPDLOCK, HOLDLOCK)
            WHERE ProductNumber = @ProductNumber
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado  = 400;
            SET @Mensaje = N'Ya existe un producto con ProductNumber ' + @ProductNumber + N'.';
            RETURN;
        END

        -- Validación de integridad referencial
        IF @ProductSubcategoryID IS NOT NULL AND NOT EXISTS (
            SELECT 1
            FROM Production.ProductSubcategory
            WHERE ProductSubcategoryID = @ProductSubcategoryID
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado  = 400;
            SET @Mensaje = N'No existe una subcategoría con ProductSubcategoryID ' + CAST(@ProductSubcategoryID AS NVARCHAR(10)) + N'.';
            RETURN;
        END

        INSERT INTO Production.Product
        (Name, ProductNumber, StandardCost, ListPrice, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate, ProductSubcategoryID, Color)
        VALUES
        (@Name, @ProductNumber, @StandardCost, @ListPrice, @SafetyStockLevel, @ReorderPoint, @DaysToManufacture, @SellStartDate, @ProductSubcategoryID, @Color);

        SET @ProductID = SCOPE_IDENTITY();

        COMMIT TRANSACTION;

        SET @Estado  = 200;
        SET @Mensaje = N'Producto ' + CAST(@ProductID AS NVARCHAR(10)) + N' registrado correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        SET @ProductID = NULL;
        SET @Estado  = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO
