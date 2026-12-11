# 05 · Estilo SQL (obligatorio)

Todo el código del equipo se escribe como en los laboratorios del curso (LAB-02 a LAB-06) y la refactorización ANSI de la Clase 3. Si tu forma habitual de escribir T-SQL es distinta, **usa esta**.

## Reglas

1. **Palabras reservadas, tipos y funciones en MAYÚSCULAS:** `SELECT`, `INT`, `NVARCHAR(50)`, `COALESCE`. Nada de `int` o `nvarchar`.
2. **`CREATE OR ALTER`** para procedimientos, funciones y vistas. `GO` entre objetos.
3. **Parámetros con el mismo nombre que la columna** (`@ProductNumber`), uno por línea, 4 espacios y tipos alineados. Los de salida al final: `@Estado INT OUTPUT`, `@Mensaje NVARCHAR(4000) OUTPUT`.
4. **Primero ANSI:**

   | Usa | En vez de |
   |---|---|
   | `COALESCE(a, b)` | `ISNULL(a, b)` |
   | `CURRENT_TIMESTAMP` | `GETDATE()` |
   | `CAST(x AS tipo)` | `CONVERT(tipo, x)` |
   | `<>` | `!=` |
   | `CASE WHEN … END` | `IIF(…)` |
   | `INNER JOIN … ON`, `LEFT JOIN … ON` | Tablas separadas por comas o `*=` |
   | `OFFSET … FETCH` | `TOP` |

   Excepciones: en los `sps_` el filtro opcional usa `ISNULL`, porque el enunciado lo pide por nombre. Donde ANSI no alcanza (`TRY/CATCH`, `SCOPE_IDENTITY()`, `ERROR_MESSAGE()`) se usa T-SQL.
5. **Columnas explícitas**, tablas con `Esquema.Tabla`, alias cortos en minúsculas (`e`, `p`, `c`) y `AS` en los alias de columna.
6. **Textos con `N'…'`**. Mensajes en español, claros y con el dato: `N'No existe un producto con ProductID 5.'`
7. **Comentarios breves en español** antes de cada paso: `-- Validación de existencia`. No comentes lo evidente.
8. **Punto y coma** al final de cada instrucción.
9. **Simple:** un `IF` por validación, con su `BEGIN … END`. Sin SQL dinámico, sin cursores y sin trucos, salvo donde ya los hay.

## Plantilla de procedimiento

```sql
CREATE OR ALTER PROCEDURE Esquema.spu_entidad
    @EntidadID INT,
    @Nombre    NVARCHAR(50) = NULL,
    @Estado    INT            OUTPUT,
    @Mensaje   NVARCHAR(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Estado  = NULL;
    SET @Mensaje = NULL;

    -- Validación de parámetros
    IF @EntidadID IS NULL OR @EntidadID <= 0
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'EntidadID es obligatorio y debe ser mayor a 0.';
        RETURN;
    END

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Validación de existencia
        IF NOT EXISTS (
            SELECT 1
            FROM Esquema.Entidad WITH (UPDLOCK, HOLDLOCK)
            WHERE EntidadID = @EntidadID
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado  = 400;
            SET @Mensaje = N'No existe un registro con EntidadID ' + CAST(@EntidadID AS NVARCHAR(10)) + N'.';
            RETURN;
        END

        -- Actualización (la PK solo va en el WHERE)
        UPDATE Esquema.Entidad
        SET Nombre       = COALESCE(@Nombre, Nombre),
            ModifiedDate = CURRENT_TIMESTAMP
        WHERE EntidadID = @EntidadID;

        COMMIT TRANSACTION;

        SET @Estado  = 200;
        SET @Mensaje = N'Registro ' + CAST(@EntidadID AS NVARCHAR(10)) + N' actualizado correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        SET @Estado  = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO
```

- Los datos que no dependen de la base se validan **antes** del `TRY`; existencia, duplicados y llaves foráneas, **dentro** de la transacción.
- En `spi_`, el ID de salida empieza en `NULL`, se llena con `SCOPE_IDENTITY()` y vuelve a `NULL` en el `CATCH`.
- En `sps_`, el filtro es `WHERE p.ProductID = ISNULL(@ProductID, p.ProductID)`.

## Plantilla de prueba (notebooks)

```sql
DECLARE @out_estado INT;
DECLARE @out_mensaje NVARCHAR(4000);
EXEC Production.spd_product
    @ProductID = 999999,
    @Estado    = @out_estado  OUTPUT,
    @Mensaje   = @out_mensaje OUTPUT;
SELECT @out_estado AS Estado, @out_mensaje AS Mensaje;
```
