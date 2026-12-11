# Harness del proyecto. Uso: .\abd <comando>   (sin comando muestra la ayuda)
# Solo ASCII: Windows PowerShell 5.1 lee mal los acentos sin BOM.
param(
  [Parameter(Position=0)][string]$Comando = 'ayuda',
  [Parameter(Position=1)][string]$Argumento = '',
  [string]$Usuario = 'sa',
  [string]$Base = '',
  [switch]$Si
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false
$Raiz = Split-Path $PSScriptRoot -Parent
Set-Location $Raiz
$Compose = @('compose','--env-file','.env','-f','harness/docker-compose.yml')
$Claves = @{ sa='MSSQL_SA_PASSWORD'; adm_abd='ABD_PWD_ADMIN'; usr_rrhh='ABD_PWD_RRHH'; usr_produccion='ABD_PWD_PRODUCCION'; usr_ventas='ABD_PWD_VENTAS'; usr_respaldos='ABD_PWD_RESPALDOS' }
$Orden = @(
  '01_restauracion/01_restore_adventureworks.sql','01_restauracion/02_limpieza_objetos.sql','02_seguridad_usuarios/01_logins_y_roles.sql',
  '03_programacion_tsql/00_migracion_creditlimit.sql','03_programacion_tsql/01_funciones_escalares.sql','03_programacion_tsql/02_vistas.sql',
  '03_programacion_tsql/03_spi_employee.sql','03_programacion_tsql/04_spu_employee.sql','03_programacion_tsql/05_spd_employee.sql','03_programacion_tsql/06_sps_employee.sql',
  '03_programacion_tsql/07_spi_product.sql','03_programacion_tsql/08_spu_product.sql','03_programacion_tsql/09_spd_product.sql','03_programacion_tsql/10_sps_product.sql',
  '03_programacion_tsql/11_spi_customer.sql','03_programacion_tsql/12_spu_customer.sql','03_programacion_tsql/13_spd_customer.sql','03_programacion_tsql/14_sps_customer.sql',
  '04_respaldos_recuperacion/01_rutina_respaldos.sql')

function Stop-Con($m) { Write-Host "ERROR: $m" -ForegroundColor Red; exit 1 }
function New-Clave {
  $abc = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789'
  $rng = [Security.Cryptography.RandomNumberGenerator]::Create(); $b = New-Object byte[] 20; $rng.GetBytes($b)
  'Aa9' + (($b | ForEach-Object { $abc[$_ % $abc.Length] }) -join '')
}
function Import-Env {
  if (-not (Test-Path .env)) { Stop-Con 'No existe .env. Corre: .\abd preparar' }
  foreach ($l in Get-Content .env) { if ($l -match '^([A-Z_]+)=(.*)$') { Set-Item "env:$($Matches[1])" $Matches[2] } }
}
function Test-Docker { & docker info --format '{{.ServerVersion}}' | Out-Null; if ($LASTEXITCODE) { Stop-Con 'Docker no responde. Abre Docker Desktop y espera a que diga "running".' } }
function Test-Arriba { $n = & docker ps --filter 'name=^abd-sql$' --format '{{.Names}}'; return ($n -eq 'abd-sql') }
# Ejecuta un archivo .sql del repo dentro del contenedor. -I: QUOTED_IDENTIFIER ON. -b: un error corta con codigo distinto de 0.
function Invoke-Sql([string]$Archivo, [string]$Login = 'sa', [string]$Db = 'master') {
  if (-not $Claves.ContainsKey($Login)) { Stop-Con "Usuario desconocido: $Login. Opciones: $($Claves.Keys -join ', ')" }
  $env:SQLCMDPASSWORD = [Environment]::GetEnvironmentVariable($Claves[$Login])
  $vars = @('-e','SQLCMDPASSWORD'); foreach ($c in $Claves.Values) { if ($c -ne 'MSSQL_SA_PASSWORD') { $vars += @('-e',$c) } }
  $ruta = '/proyecto/' + ($Archivo -replace '\\','/')
  & docker exec @vars abd-sql /opt/mssql-tools18/bin/sqlcmd -C -S localhost -U $Login -d $Db -I -b -r0 -W -i $ruta
}
function Test-Plantilla($f) { return (-not (Test-Path $f)) -or ((Get-Content $f -Raw -Encoding UTF8) -match 'PLANTILLA SIN IMPLEMENTACI') }

switch ($Comando) {
  'preparar' {
    Test-Docker
    if (Test-Path .env) { Write-Host '.env ya existe; no se toca.' }
    else {
      $t = Get-Content .env.example | Where-Object { $_ -notmatch '^#' } | ForEach-Object { if ($_ -match '^([A-Z_]+)=$') { "$($Matches[1])=$(New-Clave)" } else { $_ } }
      [IO.File]::WriteAllLines("$Raiz\.env", [string[]]$t); Write-Host '.env creado con contrasenas aleatorias (no se suben a Git).'
    }
    if (Test-Path .git) { & git config core.hooksPath harness/hooks; Write-Host "Git: $(& git config user.name) <$(& git config user.email)>  <- debe ser TU cuenta" }
    if (Test-Path 01_restauracion/AdventureWorks2014.bak) { Write-Host 'Respaldo base: presente.' } else { Write-Host 'FALTA 01_restauracion/AdventureWorks2014.bak (enlace en README.md).' -ForegroundColor Yellow }
  }
  'levantar' {
    Test-Docker; Import-Env
    & docker @Compose up -d; if ($LASTEXITCODE) { Stop-Con 'No se pudo levantar el contenedor.' }
    New-Item -ItemType Directory -Force harness/.tmp | Out-Null
    [IO.File]::WriteAllText("$Raiz\harness\.tmp\ping.sql", "SET NOCOUNT ON; SELECT 'SQL Server listo: ' + CAST(SERVERPROPERTY('ProductVersion') AS varchar(30));")
    $ok = $false
    foreach ($i in 1..40) { $ErrorActionPreference='Continue'; $r = Invoke-Sql 'harness/.tmp/ping.sql' 2>$null; $ErrorActionPreference='Stop'; if ($LASTEXITCODE -eq 0) { $ok = $true; break }; Start-Sleep 3 }
    if (-not $ok) { Stop-Con 'SQL Server no respondio en 2 minutos. Mira: docker logs abd-sql' }
    $r | Select-Object -Last 1; Write-Host "Conexion desde VS Code: localhost,$env:ABD_PUERTO  (Trust server certificate: si)"
  }
  'detener' { Import-Env; & docker @Compose stop; exit $LASTEXITCODE }
  'reiniciar' {
    if (-not $Si) { Stop-Con 'Esto BORRA la base de laboratorio completa (no los archivos del repo ni respaldos/). Confirma con: .\abd reiniciar -Si' }
    Import-Env; & docker @Compose down -v; exit $LASTEXITCODE
  }
  'sql' {
    Import-Env; if (-not (Test-Path $Argumento -PathType Leaf)) { Stop-Con "No existe el archivo: $Argumento" }
    if (-not (Test-Arriba)) { Stop-Con 'El contenedor esta apagado. Corre: .\abd levantar' }
    if (-not $Base) { $Base = 'master' }; Invoke-Sql $Argumento $Usuario $Base; exit $LASTEXITCODE
  }
  'consulta' {
    Import-Env; if (-not $Argumento) { Stop-Con 'Uso: .\abd consulta "SELECT ..." [-Usuario usr_rrhh] [-Base master]' }
    if (-not (Test-Arriba)) { Stop-Con 'El contenedor esta apagado. Corre: .\abd levantar' }
    New-Item -ItemType Directory -Force harness/.tmp | Out-Null
    [IO.File]::WriteAllText("$Raiz\harness\.tmp\consulta.sql", $Argumento)
    if (-not $Base) { $Base = 'AdventureWorks2014' }; Invoke-Sql 'harness/.tmp/consulta.sql' $Usuario $Base; exit $LASTEXITCODE
  }
  'desplegar' {
    Import-Env; if (-not (Test-Arriba)) { Stop-Con 'El contenedor esta apagado. Corre: .\abd levantar' }
    if (-not $Si) { Stop-Con 'Restaura la base desde cero y vuelve a correr todos los scripts: se pierden los datos de prueba. Confirma con: .\abd desplegar -Si' }
    if (Test-Plantilla $Orden[0]) { Stop-Con 'Falta implementar 01_restore_adventureworks.sql; sin el no hay nada que desplegar.' }
    $pend = @()
    foreach ($f in $Orden) {
      if ($f -match '^04_' -and (Test-Plantilla '02_seguridad_usuarios/01_logins_y_roles.sql')) { $pend += $f; Write-Host "EN ESPERA  $f (necesita los usuarios de la carpeta 02)" -ForegroundColor Yellow; continue }
      if (Test-Plantilla $f) { $pend += $f; Write-Host "PENDIENTE  $f" -ForegroundColor Yellow; continue }
      Write-Host "EJECUTA    $f" -ForegroundColor Cyan; Invoke-Sql $f | Where-Object { $_ -notmatch 'running the upgrade step|percent processed' }
      if ($LASTEXITCODE) { Stop-Con "Fallo $f. Los siguientes no se ejecutaron." }
    }
    Write-Host "Despliegue terminado. Scripts pendientes: $($pend.Count)"
  }
  'revisar' {
    # Argumento: 1, 2 o final. Cada avance incluye los anteriores.
    if ($Argumento -notin '1','2','final') { Stop-Con 'Uso: .\abd revisar 1 | 2 | final' }
    $script:mal = 0
    function Out-Check([bool]$bien, [string]$txt) { if ($bien) { Write-Host "  OK     $txt" -ForegroundColor Green } else { $script:mal++; Write-Host "  FALTA  $txt" -ForegroundColor Red } }
    $req = $Orden | Where-Object { $_ -match '^0[12]_' -or ($Argumento -ne '1' -and $_ -match '^03_') -or $Argumento -eq 'final' }
    Write-Host "Archivos (avance $Argumento)"
    foreach ($f in $req) {
      $bien = -not (Test-Plantilla $f); Out-Check $bien "$f implementado"
      if ($bien) {
        $t = Get-Content $f -Raw -Encoding UTF8; $sin = ($t -replace '(?s)/\*.*?\*/','') -replace '--[^\r\n]*',''
        if ($sin -match "(?i)PASSWORD\s*=\s*N?'(?!\`$\()") { Out-Check $false "$f tiene una contrasena escrita; usa `$(ABD_PWD_...)" }
        if ($sin -match '(?i)SELECT\s+(TOP\s*\(?\d+\)?\s+)?(\w+\.)?\*') { Out-Check $false "$f usa SELECT *" }
        if ($t -cmatch '\bPENDIENTE\b') { Out-Check $false "$f conserva texto PENDIENTE" }
      }
    }
    Out-Check (Test-Path 01_restauracion/AdventureWorks2014.bak) '01_restauracion/AdventureWorks2014.bak presente'
    if ($Argumento -eq 'final') {
      foreach ($n in Get-ChildItem 05_notebooks -Filter *.ipynb) {
        $t = Get-Content $n.FullName -Raw -Encoding UTF8; $j = $t | ConvertFrom-Json
        $cod = @($j.cells | Where-Object { $_.cell_type -eq 'code' }); $vac = @($cod | Where-Object { @($_.outputs).Count -eq 0 })
        Out-Check ($cod.Count -gt 1 -and $vac.Count -eq 0 -and $t -cnotmatch 'PENDIENTE|Sin ejecutar') "$($n.Name) ejecutado (celdas: $($cod.Count), sin salida: $($vac.Count))"
        if ($t -match "(?i)PASSWORD\s*=\s*N?'") { Out-Check $false "$($n.Name) contiene una contrasena" }
      }
      Out-Check (Test-Path 06_entrega_final/reporte-final.pdf) '06_entrega_final/reporte-final.pdf'
      Out-Check ((Get-Content README.md -Raw -Encoding UTF8) -cnotmatch 'PENDIENTE') 'README.md sin datos PENDIENTE'
    }
    if ((Test-Path .env) -and (Test-Path .git)) { $x = & git ls-files .env; Out-Check (-not $x) '.env fuera de Git' }
    Write-Host 'Objetos en la base'
    if ((Test-Path .env) -and (Test-Arriba)) {
      Import-Env
      $ErrorActionPreference = 'Continue'; $sal = Invoke-Sql 'harness/verificar.sql' 'sa' 'AdventureWorks2014' 2>$null; $cod = $LASTEXITCODE; $ErrorActionPreference = 'Stop'
      $sal | ForEach-Object { if ($_ -match '^FALTA') { Write-Host "  $_" -ForegroundColor Red } else { Write-Host "  $_" } }
      $faltas = @($sal | Where-Object { $_ -match '^FALTA' -and ($Argumento -ne '1' -or $_ -match '\[1\]') -and ($Argumento -eq 'final' -or $_ -notmatch '\[final\]') }).Count
      if ($cod) { Out-Check $false 'no se pudo entrar a AdventureWorks2014: falta restaurarla' }; $script:mal += $faltas
    } else { Out-Check $false 'contenedor apagado: no se reviso la base (.\abd levantar)' }
    if ($script:mal) { Write-Host "$($script:mal) puntos por resolver." -ForegroundColor Red; exit 1 }
    Write-Host 'Todo en orden.' -ForegroundColor Green
  }
  default {
    @'
.\abd preparar              Crea .env, activa los hooks de Git y revisa Docker (una vez)
.\abd levantar              Enciende SQL Server 2022 en Docker
.\abd detener               Lo apaga (la base se conserva)
.\abd desplegar -Si         Restaura desde cero y corre todos los scripts en orden
.\abd sql <archivo>         Corre un .sql            [-Usuario adm_abd] [-Base master]
.\abd consulta "SELECT 1"   Corre una consulta       [-Usuario usr_rrhh] [-Base AdventureWorks2014]
.\abd revisar 1|2|final     Compara lo hecho contra la rubrica de ese avance
.\abd reiniciar -Si         Borra el laboratorio para empezar de cero
Usuarios: sa, adm_abd, usr_rrhh, usr_produccion, usr_ventas, usr_respaldos
'@
  }
}
