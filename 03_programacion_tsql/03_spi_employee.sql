/*
Archivo: 03_spi_employee.sql
Autor: Jose Manuel Hernández Pacheco
Propósito y parámetros: Registra nombre, identidad laboral, datos personales, contratación, departamento y turno. Devuelve el nuevo BusinessEntityID.
Precondiciones: AdventureWorks2014 restaurada.
Resultado: crea o actualiza HumanResources.spi_employee.
@Estado y @Mensaje indican éxito (200), validación (400) o error de ejecución (500).
*/
USE AdventureWorks2014;
GO

CREATE OR ALTER PROCEDURE HumanResources.spi_employee
    @FirstName        NVARCHAR(50),
    @MiddleName       NVARCHAR(50) = NULL,
    @LastName         NVARCHAR(50),
    @NationalIDNumber NVARCHAR(15),
    @LoginID          NVARCHAR(256),
    @JobTitle         NVARCHAR(50),
    @BirthDate        DATE,
    @MaritalStatus    NCHAR(1),
    @Gender           NCHAR(1),
    @HireDate         DATE,
    @DepartmentID     SMALLINT,
    @ShiftID          TINYINT,
    @BusinessEntityID INT OUTPUT,
    @Estado           INT OUTPUT,
    @Mensaje          NVARCHAR(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Estado = NULL;
    SET @Mensaje = NULL;
    SET @BusinessEntityID = NULL;

    IF NULLIF(TRIM(@FirstName), N'') IS NULL OR NULLIF(TRIM(@LastName), N'') IS NULL
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'FirstName y LastName son obligatorios.';
        RETURN;
    END;

    IF NULLIF(TRIM(@NationalIDNumber), N'') IS NULL OR NULLIF(TRIM(@LoginID), N'') IS NULL
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'NationalIDNumber y LoginID son obligatorios.';
        RETURN;
    END;

    IF NULLIF(TRIM(@JobTitle), N'') IS NULL
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'JobTitle es obligatorio.';
        RETURN;
    END;

    IF @BirthDate IS NULL OR @BirthDate < '19300101' OR @BirthDate > CAST(DATEADD(YEAR, -18, CURRENT_TIMESTAMP) AS DATE)
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'BirthDate debe ser desde 1930 y corresponder a una persona mayor de edad.';
        RETURN;
    END;

    IF @MaritalStatus IS NULL OR @MaritalStatus NOT IN (N'M', N'S')
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'MaritalStatus debe ser M o S.';
        RETURN;
    END;

    IF @Gender IS NULL OR @Gender NOT IN (N'M', N'F')
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'Gender debe ser M o F.';
        RETURN;
    END;

    IF @HireDate IS NULL OR @HireDate < '19960701' OR @HireDate > CAST(DATEADD(DAY, 1, CURRENT_TIMESTAMP) AS DATE)
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'HireDate está fuera del intervalo permitido.';
        RETURN;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM HumanResources.Department WITH (HOLDLOCK) WHERE DepartmentID = @DepartmentID)
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado = 400;
            SET @Mensaje = N'DepartmentID debe identificar un departamento existente.';
            RETURN;
        END;

        IF NOT EXISTS (SELECT 1 FROM HumanResources.Shift WITH (HOLDLOCK) WHERE ShiftID = @ShiftID)
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado = 400;
            SET @Mensaje = N'ShiftID debe identificar un turno existente.';
            RETURN;
        END;

        IF EXISTS (
            SELECT 1
            FROM HumanResources.Employee WITH (UPDLOCK, HOLDLOCK)
            WHERE NationalIDNumber = @NationalIDNumber OR LoginID = @LoginID
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado = 400;
            SET @Mensaje = N'NationalIDNumber o LoginID ya está registrado.';
            RETURN;
        END;

        -- La identidad se genera en BusinessEntity y se comparte con las cuatro tablas.
        INSERT INTO Person.BusinessEntity DEFAULT VALUES;
        SET @BusinessEntityID = CAST(SCOPE_IDENTITY() AS INT);

        INSERT INTO Person.Person (BusinessEntityID, PersonType, FirstName, MiddleName, LastName)
        VALUES (@BusinessEntityID, N'EM', @FirstName, @MiddleName, @LastName);

        INSERT INTO HumanResources.Employee (
            BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate,
            MaritalStatus, Gender, HireDate, VacationHours, SickLeaveHours
        )
        VALUES (
            @BusinessEntityID, @NationalIDNumber, @LoginID, @JobTitle, @BirthDate,
            @MaritalStatus, @Gender, @HireDate, 0, 0
        );

        INSERT INTO HumanResources.EmployeeDepartmentHistory (BusinessEntityID, DepartmentID, ShiftID, StartDate)
        VALUES (@BusinessEntityID, @DepartmentID, @ShiftID, @HireDate);

        COMMIT TRANSACTION;
        SET @Estado = 200;
        SET @Mensaje = N'Empleado registrado.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @BusinessEntityID = NULL;
        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH;
END;
GO
