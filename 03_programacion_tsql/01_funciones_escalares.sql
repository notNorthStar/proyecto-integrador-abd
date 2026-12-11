/*
Proyecto Integrador ABD
Archivo: 01_funciones_escalares.sql

Propósito: funciones escalares de edad, precio con IVA y estatus de crédito.

Precondiciones: base restaurada y 00_migracion_creditlimit.sql ejecutado.
Cada autor edita únicamente su sección, entre las líneas INICIO y FIN.
*/
USE AdventureWorks2014;
GO

-- ===== INICIO T-05 · Autor: Jose Manuel Hernández Pacheco =====
CREATE OR ALTER FUNCTION dbo.fn_CalcularEdad (
    @BirthDate DATE
)
RETURNS INT
WITH SCHEMABINDING
AS
BEGIN
    DECLARE @Hoy DATE = CAST(CURRENT_TIMESTAMP AS DATE);

    IF @BirthDate IS NULL OR @BirthDate > @Hoy
    BEGIN
        RETURN NULL;
    END;

    -- Descontar el año en curso si aún no llega el cumpleaños.
    DECLARE @Edad INT = DATEDIFF(YEAR, @BirthDate, @Hoy);
    RETURN @Edad - CASE WHEN DATEADD(YEAR, @Edad, @BirthDate) > @Hoy THEN 1 ELSE 0 END;
END;
GO
-- ===== FIN T-05 =====

-- ===== INICIO T-06 · Autor: Luis David Sosa Fernández =====
GO
-- Precio de lista más 16% de IVA, redondeado a 2 decimales. NULL devuelve NULL
CREATE OR ALTER FUNCTION dbo.fn_CalcularPrecioConIVA(
    @ListPrice MONEY
)
RETURNS DECIMAL(19, 2)
WITH SCHEMABINDING
AS
BEGIN
    RETURN CAST(ROUND(CAST(@ListPrice AS DECIMAL(19, 4)) * 1.16, 2) AS DECIMAL(19, 2));
END;
GO
-- ===== FIN T-06 =====

-- ===== INICIO T-07 · Autor: Gonzalo Mendoza Herrera =====
GO
-- Estatus de crédito: 7,500 o más es 'Aprobado'; menor o NULL es 'No aprobado'
CREATE OR ALTER FUNCTION dbo.fn_EvaluarCredito (
    @CreditLimit MONEY
)
RETURNS VARCHAR(12)
WITH SCHEMABINDING
AS
BEGIN
    RETURN CASE WHEN @CreditLimit >= 7500 THEN 'Aprobado'
                ELSE 'No aprobado'
           END;
END;
GO
-- ===== FIN T-07 =====
