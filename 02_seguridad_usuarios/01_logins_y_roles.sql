/*
Proyecto integrador ABD
Archivo: 01_logins_y_roles.sql
Autora: Natalia Guerrero

Propósito: crear los accesos de administración, las tres áreas y el operador de respaldos.
Precondiciones: AdventureWorks2014 restaurada y ejecución como sysadmin mediante SQLCMD.
Parámetros: cinco variables ABD_PWD_* del .env local. Se usan al crear cada login.
Resultado: cinco usuarios vinculados a sus logins y miembros de sus roles en la base.
Los procedimientos de cada área heredan el permiso EXECUTE de su esquema.
Verificación local: dos ejecuciones, conexiones con las cinco cuentas y un respaldo COPY_ONLY.
*/

USE master;
GO

-- Validar todas las contraseñas antes de crear los logins.
IF EXISTS (
    SELECT 1
    FROM (VALUES
        (N'$(ABD_PWD_ADMIN)'),
        (N'$(ABD_PWD_RRHH)'),
        (N'$(ABD_PWD_PRODUCCION)'),
        (N'$(ABD_PWD_VENTAS)'),
        (N'$(ABD_PWD_RESPALDOS)')
    ) AS p(Clave)
    WHERE LEN(p.Clave) < 12
       OR p.Clave COLLATE Latin1_General_100_BIN2 NOT LIKE N'%[A-Z]%'
       OR p.Clave COLLATE Latin1_General_100_BIN2 NOT LIKE N'%[a-z]%'
       OR p.Clave COLLATE Latin1_General_100_BIN2 NOT LIKE N'%[0-9]%'
)
BEGIN
    THROW 50004, N'Cada contraseña ABD_PWD_* requiere al menos 12 caracteres, con mayúsculas, minúsculas y números.', 1;
END;

-- Los logins permanecen en el servidor al restaurar la base.
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'adm_abd')
BEGIN
    CREATE LOGIN [adm_abd] WITH PASSWORD = N'$(ABD_PWD_ADMIN)', CHECK_POLICY = ON;
END;
ELSE IF EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = N'adm_abd' AND is_policy_checked = 0)
BEGIN
    ALTER LOGIN [adm_abd] WITH CHECK_POLICY = ON;
END;

IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'usr_rrhh')
BEGIN
    CREATE LOGIN [usr_rrhh] WITH PASSWORD = N'$(ABD_PWD_RRHH)', CHECK_POLICY = ON;
END;
ELSE IF EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = N'usr_rrhh' AND is_policy_checked = 0)
BEGIN
    ALTER LOGIN [usr_rrhh] WITH CHECK_POLICY = ON;
END;

IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'usr_produccion')
BEGIN
    CREATE LOGIN [usr_produccion] WITH PASSWORD = N'$(ABD_PWD_PRODUCCION)', CHECK_POLICY = ON;
END;
ELSE IF EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = N'usr_produccion' AND is_policy_checked = 0)
BEGIN
    ALTER LOGIN [usr_produccion] WITH CHECK_POLICY = ON;
END;

IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'usr_ventas')
BEGIN
    CREATE LOGIN [usr_ventas] WITH PASSWORD = N'$(ABD_PWD_VENTAS)', CHECK_POLICY = ON;
END;
ELSE IF EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = N'usr_ventas' AND is_policy_checked = 0)
BEGIN
    ALTER LOGIN [usr_ventas] WITH CHECK_POLICY = ON;
END;

IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'usr_respaldos')
BEGIN
    CREATE LOGIN [usr_respaldos] WITH PASSWORD = N'$(ABD_PWD_RESPALDOS)', CHECK_POLICY = ON;
END;
ELSE IF EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = N'usr_respaldos' AND is_policy_checked = 0)
BEGIN
    ALTER LOGIN [usr_respaldos] WITH CHECK_POLICY = ON;
END;
GO

USE AdventureWorks2014;
GO

-- Vincular los usuarios con los logins del servidor.
IF DATABASE_PRINCIPAL_ID(N'adm_abd') IS NULL
BEGIN
    CREATE USER [adm_abd] FOR LOGIN [adm_abd];
END;
ELSE IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'adm_abd' AND sid <> SUSER_SID(N'adm_abd'))
BEGIN
    ALTER USER [adm_abd] WITH LOGIN = [adm_abd];
END;

IF DATABASE_PRINCIPAL_ID(N'usr_rrhh') IS NULL
BEGIN
    CREATE USER [usr_rrhh] FOR LOGIN [usr_rrhh];
END;
ELSE IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'usr_rrhh' AND sid <> SUSER_SID(N'usr_rrhh'))
BEGIN
    ALTER USER [usr_rrhh] WITH LOGIN = [usr_rrhh];
END;

IF DATABASE_PRINCIPAL_ID(N'usr_produccion') IS NULL
BEGIN
    CREATE USER [usr_produccion] FOR LOGIN [usr_produccion];
END;
ELSE IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'usr_produccion' AND sid <> SUSER_SID(N'usr_produccion'))
BEGIN
    ALTER USER [usr_produccion] WITH LOGIN = [usr_produccion];
END;

IF DATABASE_PRINCIPAL_ID(N'usr_ventas') IS NULL
BEGIN
    CREATE USER [usr_ventas] FOR LOGIN [usr_ventas];
END;
ELSE IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'usr_ventas' AND sid <> SUSER_SID(N'usr_ventas'))
BEGIN
    ALTER USER [usr_ventas] WITH LOGIN = [usr_ventas];
END;

IF DATABASE_PRINCIPAL_ID(N'usr_respaldos') IS NULL
BEGIN
    CREATE USER [usr_respaldos] FOR LOGIN [usr_respaldos];
END;
ELSE IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'usr_respaldos' AND sid <> SUSER_SID(N'usr_respaldos'))
BEGIN
    ALTER USER [usr_respaldos] WITH LOGIN = [usr_respaldos];
END;

-- Crear los roles de área.
IF DATABASE_PRINCIPAL_ID(N'rol_rrhh') IS NULL
BEGIN
    CREATE ROLE [rol_rrhh] AUTHORIZATION dbo;
END;

IF DATABASE_PRINCIPAL_ID(N'rol_produccion') IS NULL
BEGIN
    CREATE ROLE [rol_produccion] AUTHORIZATION dbo;
END;

IF DATABASE_PRINCIPAL_ID(N'rol_ventas') IS NULL
BEGIN
    CREATE ROLE [rol_ventas] AUTHORIZATION dbo;
END;

-- Asignar las membresías si todavía no existen.
IF IS_ROLEMEMBER(N'db_owner', N'adm_abd') = 0
BEGIN
    ALTER ROLE [db_owner] ADD MEMBER [adm_abd];
END;

IF IS_ROLEMEMBER(N'rol_rrhh', N'usr_rrhh') = 0
BEGIN
    ALTER ROLE [rol_rrhh] ADD MEMBER [usr_rrhh];
END;

IF IS_ROLEMEMBER(N'rol_produccion', N'usr_produccion') = 0
BEGIN
    ALTER ROLE [rol_produccion] ADD MEMBER [usr_produccion];
END;

IF IS_ROLEMEMBER(N'rol_ventas', N'usr_ventas') = 0
BEGIN
    ALTER ROLE [rol_ventas] ADD MEMBER [usr_ventas];
END;

IF IS_ROLEMEMBER(N'db_backupoperator', N'usr_respaldos') = 0
BEGIN
    ALTER ROLE [db_backupoperator] ADD MEMBER [usr_respaldos];
END;

-- Limitar el trabajo de cada área a su esquema.
GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE ON SCHEMA::[HumanResources] TO [rol_rrhh];
DENY VIEW DEFINITION ON SCHEMA::[Production] TO [rol_rrhh];
DENY VIEW DEFINITION ON SCHEMA::[Sales] TO [rol_rrhh];

GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE ON SCHEMA::[Production] TO [rol_produccion];
DENY VIEW DEFINITION ON SCHEMA::[HumanResources] TO [rol_produccion];
DENY VIEW DEFINITION ON SCHEMA::[Sales] TO [rol_produccion];

GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE ON SCHEMA::[Sales] TO [rol_ventas];
DENY VIEW DEFINITION ON SCHEMA::[HumanResources] TO [rol_ventas];
DENY VIEW DEFINITION ON SCHEMA::[Production] TO [rol_ventas];
GO
