/*
Archivo: 06_sps_employee.sql
Autor: Jose Manuel Hernández Pacheco
Propósito y parámetros: Consulta empleados activos con su edad. BusinessEntityID selecciona uno y NULL selecciona todos.
Precondiciones: AdventureWorks2014 restaurada y dbo.fn_CalcularEdad disponible.
Resultado: crea o actualiza HumanResources.sps_employee.
@Estado y @Mensaje indican éxito (200), validación (400) o error de ejecución (500).
*/
USE AdventureWorks2014;
GO

CREATE OR ALTER PROCEDURE HumanResources.sps_employee
    @BusinessEntityID INT = NULL,
    @Estado           INT OUTPUT,
    @Mensaje          NVARCHAR(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Estado = NULL;
    SET @Mensaje = NULL;

    IF @BusinessEntityID <= 0
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'BusinessEntityID debe ser positivo.';
        RETURN;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @BusinessEntityID IS NOT NULL AND NOT EXISTS (
            SELECT 1 FROM HumanResources.Employee WITH (HOLDLOCK)
            WHERE BusinessEntityID = @BusinessEntityID AND CurrentFlag = 1
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado = 400;
            SET @Mensaje = N'BusinessEntityID no corresponde a un empleado activo.';
            RETURN;
        END;

        SELECT e.BusinessEntityID AS Id, p.FirstName, p.MiddleName, e.JobTitle,
               e.BirthDate, e.MaritalStatus, e.Gender, dbo.fn_CalcularEdad(e.BirthDate) AS Edad
        FROM HumanResources.Employee AS e
        INNER JOIN Person.Person AS p ON p.BusinessEntityID = e.BusinessEntityID
        WHERE e.CurrentFlag = 1
          AND e.BusinessEntityID = ISNULL(@BusinessEntityID, e.BusinessEntityID)
        ORDER BY e.BusinessEntityID;

        COMMIT TRANSACTION;
        SET @Estado = 200;
        SET @Mensaje = N'Consulta de empleados completada.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH;
END;
GO
