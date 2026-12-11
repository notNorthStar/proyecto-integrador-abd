/*
Proyecto Integrador ABD
Archivo: 02_vistas.sql

Propósito: vistas corporativas consolidadas. Cada sección incluye el GRANT de su vista.

Precondiciones: base restaurada y 00_migracion_creditlimit.sql ejecutado.
Cada autor edita únicamente su sección, entre las líneas INICIO y FIN.
*/
USE AdventureWorks2014;
GO

-- ===== INICIO T-05 · Autor: Jose Manuel Hernández Pacheco =====
CREATE OR ALTER VIEW dbo.vw_EmpleadosDepartamento
WITH SCHEMABINDING
AS
    SELECT e.BusinessEntityID, p.FirstName, p.MiddleName, p.LastName,
           e.JobTitle, d.DepartmentID, d.Name AS Departamento,
           s.ShiftID, s.Name AS Turno
    FROM HumanResources.Employee AS e
    INNER JOIN Person.Person AS p ON p.BusinessEntityID = e.BusinessEntityID
    INNER JOIN HumanResources.EmployeeDepartmentHistory AS h ON h.BusinessEntityID = e.BusinessEntityID
    INNER JOIN HumanResources.Department AS d ON d.DepartmentID = h.DepartmentID
    INNER JOIN HumanResources.Shift AS s ON s.ShiftID = h.ShiftID
    WHERE h.EndDate IS NULL;
GO
-- El rol se crea durante el despliegue de seguridad.
IF DATABASE_PRINCIPAL_ID(N'rol_rrhh') IS NOT NULL
BEGIN
    GRANT SELECT ON OBJECT::dbo.vw_EmpleadosDepartamento TO rol_rrhh;
END;
GO
-- ===== FIN T-05 =====

-- ===== INICIO T-06 · Autor: Luis David Sosa Fernández =====
GO
-- Directorio de personas con correo, teléfono y tarjeta.
-- LEFT JOIN conserva a quien no tiene alguno de esos datos. Una persona se repite
-- si tiene más de un correo, teléfono o tarjeta. De la tarjeta solo se muestran
-- los últimos 4 dígitos.
CREATE OR ALTER VIEW dbo.vw_DirectorioPersonasFinanzas
WITH SCHEMABINDING
AS
SELECT
    p.BusinessEntityID,
    p.FirstName,
    p.MiddleName,
    p.LastName,
    ea.EmailAddress,
    pp.PhoneNumber,
    pt.Name                 AS TipoTelefono,
    cc.CardType             AS TipoTarjeta,
    RIGHT(cc.CardNumber, 4) AS UltimosCuatroDigitos,
    cc.ExpMonth             AS MesVencimiento,
    cc.ExpYear              AS AnioVencimiento
FROM Person.Person AS p
LEFT JOIN Person.EmailAddress AS ea    ON ea.BusinessEntityID = p.BusinessEntityID
LEFT JOIN Person.PersonPhone AS pp     ON pp.BusinessEntityID = p.BusinessEntityID
LEFT JOIN Person.PhoneNumberType AS pt ON pt.PhoneNumberTypeID = pp.PhoneNumberTypeID
LEFT JOIN Sales.PersonCreditCard AS pc ON pc.BusinessEntityID = p.BusinessEntityID
LEFT JOIN Sales.CreditCard AS cc       ON cc.CreditCardID = pc.CreditCardID;
GO
IF DATABASE_PRINCIPAL_ID(N'rol_ventas') IS NOT NULL
    GRANT SELECT ON dbo.vw_DirectorioPersonasFinanzas TO rol_ventas;
GO
-- ===== FIN T-06 =====

-- ===== INICIO T-07 · Autor: Gonzalo Mendoza Herrera =====
GO
-- Clientes con su persona, tienda, territorio y límite de crédito.
-- LEFT JOIN conserva a los clientes sin persona (tiendas), sin tienda o sin
-- territorio: con INNER JOIN a Person desaparecerían 701 clientes.
-- No llama a fn_EvaluarCredito: con SCHEMABINDING la vista bloquearía el
-- CREATE OR ALTER de la función y 01_funciones_escalares.sql dejaría de ser repetible.
CREATE OR ALTER VIEW dbo.vw_ClientesTerritorios
WITH SCHEMABINDING
AS
SELECT
    c.CustomerID,
    c.AccountNumber,
    p.FirstName,
    p.MiddleName,
    p.LastName,
    s.Name              AS Tienda,
    t.TerritoryID,
    t.Name              AS Territorio,
    t.CountryRegionCode AS Pais,
    t.[Group]           AS Region,
    c.CreditLimit
FROM Sales.Customer AS c
LEFT JOIN Person.Person AS p        ON p.BusinessEntityID = c.PersonID
LEFT JOIN Sales.Store AS s          ON s.BusinessEntityID = c.StoreID
LEFT JOIN Sales.SalesTerritory AS t ON t.TerritoryID = c.TerritoryID;
GO
-- El rol se crea durante el despliegue de seguridad.
IF DATABASE_PRINCIPAL_ID(N'rol_ventas') IS NOT NULL
BEGIN
    GRANT SELECT ON OBJECT::dbo.vw_ClientesTerritorios TO rol_ventas;
END;
GO
-- ===== FIN T-07 =====
