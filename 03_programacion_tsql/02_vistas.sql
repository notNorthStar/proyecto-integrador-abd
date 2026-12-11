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

-- ===== INICIO T-06 · Autor: Miguel Angel Marcelo Taracena =====
-- PENDIENTE T-06: dbo.vw_DirectorioPersonasFinanzas
GO
-- ===== FIN T-06 =====

-- ===== INICIO T-07 · Autor: Gonzalo Mendoza Herrera =====
-- PENDIENTE T-07: dbo.vw_ClientesTerritorios
GO
-- ===== FIN T-07 =====
