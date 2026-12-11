/*
Archivo: 04_spu_employee.sql
Autor: Jose Manuel Hernández Pacheco
Propósito y parámetros: Actualiza el empleado activo identificado por BusinessEntityID. Un valor NULL conserva el dato anterior.
Precondiciones: AdventureWorks2014 restaurada.
Resultado: crea o actualiza HumanResources.spu_employee.
@Estado y @Mensaje indican éxito (200), validación (400) o error de ejecución (500).
*/
USE AdventureWorks2014;
GO

CREATE OR ALTER PROCEDURE HumanResources.spu_employee
    @BusinessEntityID INT,
    @JobTitle         NVARCHAR(50) = NULL,
    @BirthDate        DATE = NULL,
    @MaritalStatus    NCHAR(1) = NULL,
    @Gender           NCHAR(1) = NULL,
    @Estado           INT OUTPUT,
    @Mensaje          NVARCHAR(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Estado = NULL;
    SET @Mensaje = NULL;

    IF @BusinessEntityID IS NULL OR @BusinessEntityID <= 0
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'BusinessEntityID debe ser positivo.';
        RETURN;
    END;

    IF TRIM(@JobTitle) = N''
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'JobTitle debe contener texto.';
        RETURN;
    END;

    IF @BirthDate < '19300101' OR @BirthDate > CAST(DATEADD(YEAR, -18, CURRENT_TIMESTAMP) AS DATE)
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'BirthDate está fuera del intervalo permitido.';
        RETURN;
    END;

    IF @MaritalStatus NOT IN (N'M', N'S')
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'MaritalStatus debe ser M o S.';
        RETURN;
    END;

    IF @Gender NOT IN (N'M', N'F')
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'Gender debe ser M o F.';
        RETURN;
    END;

    -- Una validación también puede ocurrir dentro de una transacción del llamador.
    DECLARE @TransaccionesPrevias INT = @@TRANCOUNT;
    BEGIN TRY
        IF @TransaccionesPrevias = 0 BEGIN TRANSACTION;
        ELSE SAVE TRANSACTION ActualizarEmpleado;

        IF NOT EXISTS (
            SELECT 1 FROM HumanResources.Employee WITH (UPDLOCK, HOLDLOCK)
            WHERE BusinessEntityID = @BusinessEntityID AND CurrentFlag = 1
        )
        BEGIN
            IF @TransaccionesPrevias = 0 ROLLBACK TRANSACTION;
            ELSE ROLLBACK TRANSACTION ActualizarEmpleado;
            SET @Estado = 400;
            SET @Mensaje = N'BusinessEntityID no corresponde a un empleado activo.';
            RETURN;
        END;

        UPDATE HumanResources.Employee
        SET JobTitle      = COALESCE(@JobTitle, JobTitle),
            BirthDate     = COALESCE(@BirthDate, BirthDate),
            MaritalStatus = COALESCE(@MaritalStatus, MaritalStatus),
            Gender        = COALESCE(@Gender, Gender),
            ModifiedDate  = CURRENT_TIMESTAMP
        WHERE BusinessEntityID = @BusinessEntityID AND CurrentFlag = 1;

        IF @TransaccionesPrevias = 0 COMMIT TRANSACTION;
        SET @Estado = 200;
        SET @Mensaje = N'Empleado actualizado.';
    END TRY
    BEGIN CATCH
        IF XACT_STATE() = -1 OR (XACT_STATE() = 1 AND @TransaccionesPrevias = 0)
            ROLLBACK TRANSACTION;
        ELSE IF XACT_STATE() = 1
            ROLLBACK TRANSACTION ActualizarEmpleado;
        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH;
END;
GO
