/*
Proyecto Integrador ABD
Archivo: 08_spu_product.sql
Autor: Luis David Sosa Fernández

Propósito: actualizar nombre, costos y fin de venta de un producto.

Precondiciones: 00_migracion_creditlimit.sql y 01_funciones_escalares.sql ejecutados.
Salida: @Estado 200 (éxito), 400 (validación) o 500 (error interno) y @Mensaje.

Notas:
  - Un parámetro en NULL conserva el valor actual.
*/
USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE Production.spu_product
    @ProductID    INT,
    @Name         NVARCHAR(50) = NULL,
    @StandardCost MONEY        = NULL,
    @ListPrice    MONEY        = NULL,
    @SellEndDate  DATETIME     = NULL,
    @Estado       INT            OUTPUT,
    @Mensaje      NVARCHAR(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Estado  = NULL;
    SET @Mensaje = NULL;

    -- Validación de parámetros
    IF @ProductID IS NULL OR @ProductID <= 0
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'ProductID es obligatorio y debe ser mayor a 0.';
        RETURN;
    END

    IF @Name IS NULL AND @StandardCost IS NULL AND @ListPrice IS NULL AND @SellEndDate IS NULL
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'Debe indicar al menos un dato para actualizar.';
        RETURN;
    END

    IF @Name IS NOT NULL AND LTRIM(RTRIM(@Name)) = N''
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'Name no puede quedar vacío.';
        RETURN;
    END

    IF @StandardCost < 0
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'StandardCost no puede ser negativo.';
        RETURN;
    END

    IF @ListPrice < 0
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'ListPrice no puede ser negativo.';
        RETURN;
    END

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Validación de existencia
        IF NOT EXISTS (
            SELECT 1
            FROM Production.Product WITH (UPDLOCK, HOLDLOCK)
            WHERE ProductID = @ProductID
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado  = 400;
            SET @Mensaje = N'No existe un producto con ProductID ' + CAST(@ProductID AS NVARCHAR(10)) + N'.';
            RETURN;
        END

        -- Validación de auto-exclusión
        IF EXISTS (
            SELECT 1
            FROM Production.Product WITH (UPDLOCK, HOLDLOCK)
            WHERE Name = @Name
              AND ProductID <> @ProductID
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado  = 400;
            SET @Mensaje = N'Ya existe otro producto con Name "' + @Name + N'".';
            RETURN;
        END

        -- Validación de fechas
        IF EXISTS (
            SELECT 1
            FROM Production.Product
            WHERE ProductID = @ProductID
              AND SellStartDate > @SellEndDate
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado  = 400;
            SET @Mensaje = N'SellEndDate no puede ser anterior a SellStartDate.';
            RETURN;
        END

        -- Actualización (la PK solo va en el WHERE)
        UPDATE Production.Product
        SET Name         = COALESCE(@Name,         Name),
            StandardCost = COALESCE(@StandardCost, StandardCost),
            ListPrice    = COALESCE(@ListPrice,    ListPrice),
            SellEndDate  = COALESCE(@SellEndDate,  SellEndDate),
            ModifiedDate = CURRENT_TIMESTAMP
        WHERE ProductID = @ProductID;

        COMMIT TRANSACTION;

        SET @Estado  = 200;
        SET @Mensaje = N'Producto ' + CAST(@ProductID AS NVARCHAR(10)) + N' actualizado correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        SET @Estado  = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO
