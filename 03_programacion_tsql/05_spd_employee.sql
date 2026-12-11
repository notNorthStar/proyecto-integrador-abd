/*
Archivo: 05_spd_employee.sql
Autor: Jose Manuel Hernández Pacheco
Propósito y parámetros: Desactiva al empleado indicado por BusinessEntityID y cierra su asignación vigente.
Precondiciones: AdventureWorks2014 restaurada.
Resultado: crea o actualiza HumanResources.spd_employee.
@Estado y @Mensaje indican éxito (200), validación (400) o error de ejecución (500).
*/
USE AdventureWorks2014;
GO

CREATE OR ALTER PROCEDURE HumanResources.spd_employee
    @BusinessEntityID INT,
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

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (
            SELECT 1 FROM HumanResources.Employee WITH (UPDLOCK, HOLDLOCK)
            WHERE BusinessEntityID = @BusinessEntityID AND CurrentFlag = 1
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado = 400;
            SET @Mensaje = N'BusinessEntityID no corresponde a un empleado activo.';
            RETURN;
        END;

        DECLARE @Hoy DATE = CAST(CURRENT_TIMESTAMP AS DATE);

        IF EXISTS (
            SELECT 1 FROM HumanResources.EmployeeDepartmentHistory WITH (UPDLOCK, HOLDLOCK)
            WHERE BusinessEntityID = @BusinessEntityID AND EndDate IS NULL AND StartDate > @Hoy
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado = 400;
            SET @Mensaje = N'La asignación empieza después de la fecha de baja.';
            RETURN;
        END;

        UPDATE HumanResources.Employee
        SET CurrentFlag = 0, ModifiedDate = CURRENT_TIMESTAMP
        WHERE BusinessEntityID = @BusinessEntityID;

        -- Solo se cierran las asignaciones abiertas.
        UPDATE HumanResources.EmployeeDepartmentHistory
        SET EndDate = @Hoy, ModifiedDate = CURRENT_TIMESTAMP
        WHERE BusinessEntityID = @BusinessEntityID AND EndDate IS NULL;

        COMMIT TRANSACTION;
        SET @Estado = 200;
        SET @Mensaje = N'Baja del empleado registrada.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH;
END;
GO
