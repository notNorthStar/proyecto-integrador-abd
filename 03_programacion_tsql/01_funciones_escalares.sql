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

-- ===== INICIO T-06 · Autor: Miguel Angel Marcelo Taracena =====
-- PENDIENTE T-06: dbo.fn_CalcularPrecioConIVA
GO
-- ===== FIN T-06 =====

-- ===== INICIO T-07 · Autor: Gonzalo Mendoza Herrera =====
-- PENDIENTE T-07: dbo.fn_EvaluarCredito
GO
-- ===== FIN T-07 =====
