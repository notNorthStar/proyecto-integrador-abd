/* Revisa el catalogo contra docs/03-contratos.md. No modifica nada.
   Imprime "FALTA [avance] ..." por cada diferencia; .\abd revisar las cuenta. */
SET NOCOUNT ON;
DECLARE @p TABLE (objeto sysname, parametros varchar(800));
INSERT @p VALUES
('HumanResources.spi_employee','@FirstName,@MiddleName,@LastName,@NationalIDNumber,@LoginID,@JobTitle,@BirthDate,@MaritalStatus,@Gender,@HireDate,@DepartmentID,@ShiftID,@BusinessEntityID>,@Estado>,@Mensaje>'),
('HumanResources.spu_employee','@BusinessEntityID,@JobTitle,@BirthDate,@MaritalStatus,@Gender,@Estado>,@Mensaje>'),
('HumanResources.spd_employee','@BusinessEntityID,@Estado>,@Mensaje>'),
('HumanResources.sps_employee','@BusinessEntityID,@Estado>,@Mensaje>'),
('Production.spi_product','@Name,@ProductNumber,@StandardCost,@ListPrice,@SafetyStockLevel,@ReorderPoint,@DaysToManufacture,@SellStartDate,@ProductSubcategoryID,@Color,@ProductID>,@Estado>,@Mensaje>'),
('Production.spu_product','@ProductID,@Name,@StandardCost,@ListPrice,@SellEndDate,@Estado>,@Mensaje>'),
('Production.spd_product','@ProductID,@Estado>,@Mensaje>'),
('Production.sps_product','@ProductID,@Estado>,@Mensaje>'),
('Sales.spi_customer','@PersonID,@StoreID,@TerritoryID,@CreditLimit,@CustomerID>,@Estado>,@Mensaje>'),
('Sales.spu_customer','@CustomerID,@TerritoryID,@CreditLimit,@Estado>,@Mensaje>'),
('Sales.spd_customer','@CustomerID,@Estado>,@Mensaje>'),
('Sales.sps_customer','@CustomerID,@Estado>,@Mensaje>');

DECLARE @r TABLE (linea varchar(1200));

INSERT @r SELECT 'FALTA [1] quedan ' + CAST(COUNT(*) AS varchar(10)) + ' SPs predeterminados (usp*) sin eliminar'
FROM sys.procedures WHERE name LIKE 'usp%' HAVING COUNT(*) > 0;

INSERT @r SELECT 'FALTA [1] usuario ' + v.u + ' en el rol ' + v.rol
FROM (VALUES ('adm_abd','db_owner'),('usr_rrhh','rol_rrhh'),('usr_produccion','rol_produccion'),('usr_ventas','rol_ventas'),('usr_respaldos','db_backupoperator')) v(u, rol)
WHERE NOT EXISTS (SELECT 1 FROM sys.database_role_members m
    JOIN sys.database_principals r ON r.principal_id = m.role_principal_id
    JOIN sys.database_principals u ON u.principal_id = m.member_principal_id
    WHERE u.name = v.u AND r.name = v.rol);

INSERT @r SELECT 'FALTA [1] DENY VIEW DEFINITION a ' + v.rol + ' sobre ' + v.esq
FROM (VALUES ('rol_rrhh','Production'),('rol_rrhh','Sales'),('rol_produccion','HumanResources'),('rol_produccion','Sales'),('rol_ventas','HumanResources'),('rol_ventas','Production')) v(rol, esq)
WHERE NOT EXISTS (SELECT 1 FROM sys.database_permissions p
    JOIN sys.database_principals u ON u.principal_id = p.grantee_principal_id
    WHERE p.class = 3 AND p.state = 'D' AND p.permission_name = 'VIEW DEFINITION' AND u.name = v.rol AND p.major_id = SCHEMA_ID(v.esq));

INSERT @r SELECT 'FALTA [2] ' + v.o
FROM (VALUES ('dbo.fn_CalcularEdad','FN'),('dbo.fn_CalcularPrecioConIVA','FN'),('dbo.fn_EvaluarCredito','FN'),
             ('dbo.vw_EmpleadosDepartamento','V'),('dbo.vw_DirectorioPersonasFinanzas','V'),('dbo.vw_ClientesTerritorios','V')) v(o, t)
WHERE OBJECT_ID(v.o, v.t) IS NULL;

INSERT @r SELECT 'FALTA [2] columna Sales.Customer.CreditLimit' WHERE COL_LENGTH('Sales.Customer','CreditLimit') IS NULL;

INSERT @r SELECT 'FALTA [2] ' + p.objeto + CASE WHEN OBJECT_ID(p.objeto,'P') IS NULL THEN '' ELSE ': parametros distintos al contrato. Tiene ' + ISNULL(x.lista,'ninguno') END
FROM @p p
OUTER APPLY (SELECT STRING_AGG(CAST(s.name + CASE WHEN s.is_output = 1 THEN '>' ELSE '' END AS varchar(800)), ',') WITHIN GROUP (ORDER BY s.parameter_id) AS lista
             FROM sys.parameters s WHERE s.object_id = OBJECT_ID(p.objeto,'P')) x
WHERE OBJECT_ID(p.objeto,'P') IS NULL OR ISNULL(x.lista,'') <> p.parametros;

INSERT @r SELECT 'FALTA [2] ' + p.objeto + ' no usa ' + f.txt
FROM @p p JOIN sys.sql_modules m ON m.object_id = OBJECT_ID(p.objeto,'P')
CROSS JOIN (VALUES ('BEGIN TRY'),('BEGIN TRAN'),('COMMIT'),('ROLLBACK'),('ERROR_MESSAGE()')) f(txt)
WHERE m.definition NOT LIKE '%' + f.txt + '%' ;

INSERT @r SELECT 'FALTA [final] modelo de recuperacion FULL (esta en ' + recovery_model_desc + ')'
FROM sys.databases WHERE name = 'AdventureWorks2014' AND recovery_model_desc <> 'FULL';
INSERT @r SELECT 'FALTA [final] respaldo tipo ' + v.n + ' hecho por usr_respaldos'
FROM (VALUES ('D','completo'),('I','diferencial'),('L','de log')) v(t, n)
WHERE NOT EXISTS (SELECT 1 FROM msdb.dbo.backupset b WHERE b.database_name = 'AdventureWorks2014' AND b.type = v.t AND b.user_name = 'usr_respaldos');

IF NOT EXISTS (SELECT 1 FROM @r) INSERT @r VALUES ('OK: el catalogo coincide con los contratos');
DECLARE @l varchar(1200);
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT linea FROM @r ORDER BY linea;
OPEN c; FETCH NEXT FROM c INTO @l;
WHILE @@FETCH_STATUS = 0 BEGIN PRINT @l; FETCH NEXT FROM c INTO @l; END;
GO
