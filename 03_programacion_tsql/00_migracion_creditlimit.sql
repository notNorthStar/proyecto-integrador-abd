/*
Proyecto Integrador ABD
Archivo: 00_migracion_creditlimit.sql
Autor: Luis David Sosa Fernández

Propósito: agregar Sales.Customer.CreditLimit. El enunciado pide el límite de crédito
del cliente, pero AdventureWorks2014 no incluye esa columna.

Precondición: base restaurada. Debe ejecutarse antes que 01_funciones_escalares.sql.

Regla de los valores iniciales (datos de demostración, no información real): se asignan
según el total histórico de compras del cliente, siempre con el mismo resultado.
    Sin compras            2,500
    Menos de 1,000         5,000
    De 1,000 a 4,999.99    7,500   (límite exacto para ser 'Aprobado')
    De 5,000 a 49,999.99  15,000
    50,000 o más          50,000

Es repetible: solo asigna valor donde CreditLimit es NULL.
*/
USE AdventureWorks2014;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF COL_LENGTH(N'Sales.Customer', N'CreditLimit') IS NULL
    ALTER TABLE Sales.Customer ADD CreditLimit money NULL;
GO
IF OBJECT_ID(N'Sales.CK_Customer_CreditLimit', N'C') IS NULL
    ALTER TABLE Sales.Customer WITH CHECK
        ADD CONSTRAINT CK_Customer_CreditLimit CHECK (CreditLimit >= 0);
GO
BEGIN TRY
    BEGIN TRANSACTION;

    WITH Compras AS
    (
        SELECT c.CustomerID, SUM(h.TotalDue) AS Total
        FROM Sales.Customer AS c
        LEFT JOIN Sales.SalesOrderHeader AS h ON h.CustomerID = c.CustomerID
        GROUP BY c.CustomerID
    )
    UPDATE c
    SET CreditLimit = CASE WHEN t.Total IS NULL   THEN 2500
                           WHEN t.Total <  1000   THEN 5000
                           WHEN t.Total <  5000   THEN 7500
                           WHEN t.Total < 50000   THEN 15000
                           ELSE 50000 END
    FROM Sales.Customer AS c
    INNER JOIN Compras AS t ON t.CustomerID = c.CustomerID
    WHERE c.CreditLimit IS NULL;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT CreditLimit, COUNT(*) AS Clientes
FROM Sales.Customer
GROUP BY CreditLimit
ORDER BY CreditLimit;
GO