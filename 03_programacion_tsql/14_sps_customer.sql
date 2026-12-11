/*
Proyecto Integrador ABD
Archivo: 14_sps_customer.sql
Autor: Gonzalo Mendoza Herrera

Propósito: consultar un cliente o todos, con su estatus de crédito.

Precondiciones: 00_migracion_creditlimit.sql y 01_funciones_escalares.sql ejecutados.
Parámetros: @CustomerID (opcional; sin él devuelve todos los clientes).
Salida: Id, FirstName, MiddleName, AccountNumber, CreditLimit y EstatusCredito;
@Estado 200 (éxito), 400 (validación) o 500 (error interno) y @Mensaje.

Notas:
  - LEFT JOIN a Person: los clientes que son tienda no tienen persona y salen con
    nombre NULL en vez de desaparecer.

Resultado de la ejecución: se probó con casos 200, 400 y 500 (ver 02_test_selects.ipynb).
*/
USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE Sales.sps_customer
    @CustomerID INT = NULL,
    @Estado     INT            OUTPUT,
    @Mensaje    NVARCHAR(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Estado  = NULL;
    SET @Mensaje = NULL;
    DECLARE @Filas INT;

    -- Validación de parámetros
    IF @CustomerID <= 0
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'CustomerID debe ser mayor a 0.';
        RETURN;
    END

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Validación de existencia, solo si se pidió un registro
        IF @CustomerID IS NOT NULL AND NOT EXISTS (
            SELECT 1
            FROM Sales.Customer
            WHERE CustomerID = @CustomerID
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado  = 400;
            SET @Mensaje = N'No existe un cliente con CustomerID ' + CAST(@CustomerID AS NVARCHAR(10)) + N'.';
            RETURN;
        END

        SELECT
            c.CustomerID                         AS Id,
            p.FirstName,
            p.MiddleName,
            c.AccountNumber,
            c.CreditLimit,
            dbo.fn_EvaluarCredito(c.CreditLimit) AS EstatusCredito
        FROM Sales.Customer AS c
        LEFT JOIN Person.Person AS p ON p.BusinessEntityID = c.PersonID
        WHERE c.CustomerID = ISNULL(@CustomerID, c.CustomerID)
        ORDER BY c.CustomerID;

        SET @Filas = @@ROWCOUNT;

        COMMIT TRANSACTION;

        SET @Estado  = 200;
        SET @Mensaje = N'Consulta correcta: ' + CAST(@Filas AS NVARCHAR(10)) + N' registro(s).';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        SET @Estado  = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO
