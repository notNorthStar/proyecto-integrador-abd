# 03 · Contratos y decisiones

`.\abd revisar` compara la base contra este documento. Solo Sosa lo cambia, y junto con `harness/verificar.sql`.

## Decisiones

- **D-1 · `CreditLimit`.** Se agrega `Sales.Customer.CreditLimit money NULL`, con `CHECK (CreditLimit >= 0)`, en `00_migracion_creditlimit.sql`. Los valores iniciales son **datos de demostración** calculados con una regla fija, no aleatoria. *Por acordar con el maestro.*
- **D-2 · Baja de empleados.** El trigger `HumanResources.dEmployee` impide el `DELETE`. `spd_employee` hace baja lógica: `CurrentFlag = 0` y cierre del departamento vigente. `sps_employee` devuelve solo empleados activos. *Por acordar con el maestro.*
- **D-3 · Esquemas.** Cada SP vive en el esquema de su tabla, así `GRANT EXECUTE ON SCHEMA::Sales` alcanza solo a esa área. Funciones y vistas viven en `dbo`.
- **D-4 · Productos y clientes** se borran físicamente. Si tienen registros relacionados se responde 400 y no se borra en cascada.
- **D-5 · Tarjetas.** `vw_DirectorioPersonasFinanzas` muestra tipo, vencimiento y últimos 4 dígitos; nunca el número completo.
- **D-6 · Recuperación** en una base aparte (`AdventureWorks2014_Recuperada`), para comparar sin arriesgar la original.

## Respuesta de los 12 SPs

| `@Estado` | Cuándo |
|:-:|---|
| 200 | Operación completa |
| 400 | Dato obligatorio faltante o inválido, duplicado, registro inexistente, o dependencias que impiden borrar |
| 500 | Cualquier error que llegue al `CATCH`; `@Mensaje` incluye `ERROR_MESSAGE()` |

- `@Estado int OUTPUT` y `@Mensaje nvarchar(4000) OUTPUT` van siempre al final.
- Las validaciones previsibles responden 400; no dejes que una llave foránea las convierta en 500.
- Los `sps_` también llevan `TRY/CATCH` y transacción, porque el enunciado lo exige en todos. Sin ID devuelven todos, con `WHERE Id = ISNULL(@Id, Id)`. Un ID inexistente responde 400.
- En `spu_`, un parámetro `NULL` significa "no cambiar".
- Todo cambio actualiza `ModifiedDate`.

## Firmas (orden exacto; `>` = OUTPUT; `=` es opcional)

**Empleados (`HumanResources`)**

| SP | Parámetros |
|---|---|
| `spi_employee` | `@FirstName, @MiddleName = NULL, @LastName, @NationalIDNumber, @LoginID, @JobTitle, @BirthDate, @MaritalStatus, @Gender, @HireDate, @DepartmentID, @ShiftID, @BusinessEntityID>, @Estado>, @Mensaje>` |
| `spu_employee` | `@BusinessEntityID, @JobTitle = NULL, @BirthDate = NULL, @MaritalStatus = NULL, @Gender = NULL, @Estado>, @Mensaje>` |
| `spd_employee` | `@BusinessEntityID, @Estado>, @Mensaje>` |
| `sps_employee` | `@BusinessEntityID = NULL, @Estado>, @Mensaje>` |

`spi_employee` inserta, en una sola transacción: `Person.BusinessEntity` (genera el ID) → `Person.Person` (`PersonType = 'EM'`) → `HumanResources.Employee` → `HumanResources.EmployeeDepartmentHistory`.
`sps_employee` devuelve `Id, FirstName, MiddleName, JobTitle, BirthDate, MaritalStatus, Gender, Edad`.

**Productos (`Production`)**

| SP | Parámetros |
|---|---|
| `spi_product` | `@Name, @ProductNumber, @StandardCost, @ListPrice, @SafetyStockLevel, @ReorderPoint, @DaysToManufacture, @SellStartDate, @ProductSubcategoryID = NULL, @Color = NULL, @ProductID>, @Estado>, @Mensaje>` |
| `spu_product` | `@ProductID, @Name = NULL, @StandardCost = NULL, @ListPrice = NULL, @SellEndDate = NULL, @Estado>, @Mensaje>` |
| `spd_product` | `@ProductID, @Estado>, @Mensaje>` |
| `sps_product` | `@ProductID = NULL, @Estado>, @Mensaje>` |

`sps_product` devuelve `Id, Name, ProductNumber, PrecioConIVA`.

**Clientes (`Sales`)**

| SP | Parámetros |
|---|---|
| `spi_customer` | `@PersonID = NULL, @StoreID = NULL, @TerritoryID = NULL, @CreditLimit = NULL, @CustomerID>, @Estado>, @Mensaje>` |
| `spu_customer` | `@CustomerID, @TerritoryID = NULL, @CreditLimit = NULL, @Estado>, @Mensaje>` |
| `spd_customer` | `@CustomerID, @Estado>, @Mensaje>` |
| `sps_customer` | `@CustomerID = NULL, @Estado>, @Mensaje>` |

`spi_customer` exige `@PersonID` o `@StoreID`; la misma combinación ya registrada es duplicado.
`sps_customer` devuelve `Id, FirstName, MiddleName, AccountNumber, CreditLimit, EstatusCredito`.

## Funciones

| Función | Regla |
|---|---|
| `dbo.fn_CalcularEdad(@BirthDate date) → int` | Años cumplidos. `NULL` o fecha futura → `NULL` |
| `dbo.fn_CalcularPrecioConIVA(@ListPrice money) → decimal(19,2)` | `× 1.16`, redondeado a 2 decimales. `NULL` → `NULL` |
| `dbo.fn_EvaluarCredito(@CreditLimit money) → varchar(12)` | `>= 7500` → `'Aprobado'`; menor o `NULL` → `'No aprobado'` |

Las tres `WITH SCHEMABINDING`.

## Vistas (`dbo`, `WITH SCHEMABINDING`)

| Vista | Puntos clave |
|---|---|
| `vw_EmpleadosDepartamento` | Solo el departamento vigente (`EndDate IS NULL`) |
| `vw_DirectorioPersonasFinanzas` | `LEFT JOIN` a correo, teléfono, tipo y tarjeta: no todos tienen todo |
| `vw_ClientesTerritorios` | `LEFT JOIN` a persona, tienda y territorio |

El permiso `SELECT` de cada vista se otorga al final de `02_vistas.sql` (protegido con `IF DATABASE_PRINCIPAL_ID(...) IS NOT NULL`), porque la seguridad se despliega antes: empleados a `rol_rrhh`; directorio y clientes a `rol_ventas`.

## Seguridad

| Login y usuario | Rol | Alcance | Contraseña en `.env` |
|---|---|---|---|
| `adm_abd` | `db_owner` | Toda la base | `ABD_PWD_ADMIN` |
| `usr_rrhh` | `rol_rrhh` | CRUD y `EXECUTE` en `HumanResources` | `ABD_PWD_RRHH` |
| `usr_produccion` | `rol_produccion` | CRUD y `EXECUTE` en `Production` | `ABD_PWD_PRODUCCION` |
| `usr_ventas` | `rol_ventas` | CRUD y `EXECUTE` en `Sales` | `ABD_PWD_VENTAS` |
| `usr_respaldos` | `db_backupoperator` | Solo respaldar | `ABD_PWD_RESPALDOS` |

Cada rol de área lleva `DENY VIEW DEFINITION` sobre los esquemas de las otras dos. Logins con `CHECK_POLICY = ON`.

## Respaldos

`/respaldos/AdventureWorks2014_{FULL|DIFF|LOG}_AAAAMMDD_HHMMSS.{bak|trn}`. Propuesta: completo diario, diferencial cada 6 horas, log cada 15 minutos, con jobs de SQL Server Agent propiedad de `usr_respaldos`.
