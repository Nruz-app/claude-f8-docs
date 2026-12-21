# =====================================================================
# FCDVT-1 (HU-02) - sesion de prueba del 01-12-2026 (Falabella Chile, CHI)
# Genera y valida el CSV de la demo: local 9001, 3 terminales (1 Z cada uno):
#     T1  -> exito con formas de pago mixtas (cuadrada)
#     T10 -> exito simple (cuadrada)
#     T12 -> ERROR deliberado (descuadrada: diferencia -50000)
# Validacion de FCDVT-1 = cuadratura (7 formulas vta_validadorzzz):
#   diferencia = x7 - x6 - x5 - x4 - x3 - x2 - x1  (solo Z, sin Y).
# La fecha debe ser ANTERIOR a hoy: fn_fecha lo rechaza si no
# (04_pkg_carga_masiva_z_body.sql:173).
#
# Uso:  powershell -NoProfile -ExecutionPolicy Bypass -File .\arma_demo.ps1
#       powershell -NoProfile -ExecutionPolicy Bypass -File .\arma_demo.ps1 -Fecha 29-11-2026
# xintec-nruz 01-12-2026
# =====================================================================

param([string]$Fecha = '30-11-2026')

$ErrorActionPreference = 'Stop'

# --- Fecha: formato dd-mm-yyyy y anterior a hoy ---
if ($Fecha -notmatch '^[0-9]{2}-[0-9]{2}-[0-9]{4}$') {
    throw "Fecha '$Fecha' con formato distinto de dd-mm-yyyy"
}
try {
    $f = [datetime]::ParseExact($Fecha, 'dd-MM-yyyy', [System.Globalization.CultureInfo]::InvariantCulture)
} catch {
    throw "Fecha '$Fecha' inexistente"
}
if ($f -ge (Get-Date).Date) {
    throw "La fecha $Fecha no es anterior a hoy: PKG_F8_CARGA_MASIVA_Z la rechaza (fn_fecha)"
}

# --- Encabezado: 9 de identificacion + 92 conceptos (lista fija c_encabezado) ---
$ident = @('FECHA','LOCAL','TERMINAL','HORA','SECUENCIA','NUM_BOLETA','VENDEDOR','CONT_REPOSICION','TIPO_CARGA')
$conceptos = @(
 'VTA_MONTOBOL','VTA_MONTONCR','VTA_MONTOFAC','VTA_MONTONDB','REC_MTOTALGUIA',
 'REC_MEFECTIVOPOS','REC_MCHKDIA','REC_MCHKFECHA','REC_MTRANSBANK','REC_MAEXPRESS',
 'REC_MSODIMAC','REC_MCMR','REC_MCHKFALA','REC_MTREGALO','REC_MTOTCONVENIO',
 'REC_MGIFTGEXT','REC_MTOTFACXCOB','REC_MTDE','REC_MTICKETRESTAURANT','REC_MTICKETEDENRED',
 'REC_MTICKETSODEXO','REC_MGUIACANJEPUNTOS','REC_MDOTACIONES','REC_MRETIROS','REC_MATESORAMIENTO',
 'REC_MABONOCMR','REC_MTOTSIF','REC_MPAGOGIFTCORP','REC_MTOTPAGOBANCO','REC_MRECAUDACION',
 'REC_MAVANCECMR','REC_MTRANSFERENCIA','REC_MREVERSATRANS','REC_MRETIROTRANS','REC_MTRANSFERENCIAINT',
 'REC_MREVERSATRANSINT','REC_MRETIROTRANSINT','REC_MATRFEFEC','REC_MATRFCHK','REC_MATRFCMR',
 'REC_MATRFCRE','REC_MATRFDEB','REC_MTOTALREVTRF','REC_MREVATRFEFEC','REC_MREVATRFCMR',
 'REC_MREVATRFCHK','REC_MREVABONOTDE','REC_MABONOTDE','REC_MTRASPASOTDE','REC_MSELLOSVRD',
 'REC_MEMPRELACION','REC_MENTRADAS','REC_MMOVISTAR','REC_MENTEL','REC_MCLARO','REC_MBLUETEL',
 'REC_MWPLANNER','REC_MDEVTDENOVIOS','REC_MPATENTES','REC_MSERVICIOS','REC_MDONACIONESVUELTO',
 'REC_MREVEMPRELACION','REC_MREVENTRADAS','REC_MREVWPLANNER','REC_MREVDEVTDENOV','REC_MREVELITDENOV',
 'REC_MREVPATENTES','REC_MREVSERVICIOS','REC_MREVDONACVUELTO','REC_MCANJEPUNTOS','REC_MREVCANJEPUNTOS',
 'REC_MCANJEPUNTOSPESOS','REC_MREVCANJEPUNTOSPESOS','REC_MRECTERCERO','REC_RECTERCEROLINIO','REC_ECOM',
 'REC_DEVRECTERCEROLINIO','REC_MRECTERCEROCONNECT','REC_MTICKETREGNOV','REC_MREVTICKETREGNOV',
 'REC_MQUICKPAYCMR','REC_MQUICKPAYBCO','REC_MTOTALPESO','REC_FPAY','REC_APP','REC_JVALDEZ',
 'REC_FAZZIL','REC_RAPPI','REC_PEDIDOSYA','REC_SODEXO','REC_UBEREATS','REC_CORNERSHOP'
)

if (($ident.Count + $conceptos.Count) -ne 101) { throw "El encabezado no suma 101 columnas (suma $($ident.Count + $conceptos.Count))" }
$header = ($ident + $conceptos) -join ';'

# Grupos de la formula de cuadratura (fn_diferencia_det), para validar
$x1 = @('VTA_MONTOBOL','VTA_MONTONCR','VTA_MONTOFAC','VTA_MONTONDB')  # venta
$x7 = @('REC_MEFECTIVOPOS','REC_MCHKDIA','REC_MCHKFECHA','REC_MTRANSBANK','REC_MAEXPRESS','REC_MSODIMAC',
        'REC_MCMR','REC_MTREGALO','REC_MTOTCONVENIO','REC_MGIFTGEXT','REC_MTOTFACXCOB','REC_MTDE',
        'REC_MRECTERCERO','REC_RECTERCEROLINIO','REC_ECOM','REC_DEVRECTERCEROLINIO','REC_MTICKETREGNOV',
        'REC_MREVTICKETREGNOV','REC_FPAY','REC_APP','REC_JVALDEZ','REC_FAZZIL','REC_RAPPI','REC_PEDIDOSYA',
        'REC_SODEXO','REC_UBEREATS','REC_CORNERSHOP')

function Nueva-Linea {
    param($id, [hashtable]$conc)
    $vals = @()
    foreach ($c in $conceptos) {
        if ($conc.ContainsKey($c)) { $vals += [string]$conc[$c] }
        else { $vals += '0' }
    }
    $idvals = @($id.FECHA, $id.LOCAL, $id.TERMINAL, $id.HORA,
                $id.SECUENCIA, $id.NUM_BOLETA, $id.VENDEDOR, $id.CONT_REPOSICION,
                $id.TIPO_CARGA)
    return (($idvals + $vals) -join ';')
}

function Dif-Cuadratura {
    param([hashtable]$conc)
    $v1 = 0.0; foreach ($c in $x1) { if ($conc.ContainsKey($c)) { $v1 += [double]$conc[$c] } }
    $v7 = 0.0; foreach ($c in $x7) { if ($conc.ContainsKey($c)) { $v7 += [double]$conc[$c] } }
    # x2..x6 estan en 0 en esta demo (no se usan esas columnas)
    return ($v7 - $v1)
}

$FECHA = $Fecha; $LOCAL = '9001'; $HORA = '21:00'; $SEC = '102'; $VEND = '93343'; $CR = '2918'

$filas = New-Object System.Collections.Generic.List[object]

# --- T1 (terminal 1): exito con pagos mixtos ---
$f1 = @{FECHA=$FECHA;LOCAL=$LOCAL;TERMINAL='1';HORA=$HORA;SECUENCIA=$SEC;NUM_BOLETA='5002';VENDEDOR=$VEND;CONT_REPOSICION=$CR;TIPO_CARGA='INGRESAR'}
$c1 = @{VTA_MONTOBOL=600000;REC_MEFECTIVOPOS=400000;REC_MTRANSBANK=100000;REC_MCHKDIA=100000}
$filas.Add([pscustomobject]@{ Linea=(Nueva-Linea $f1 $c1); Dif=(Dif-Cuadratura $c1); Id='T1' })

# --- T2 (terminal 10): exito simple ---
$f2 = @{FECHA=$FECHA;LOCAL=$LOCAL;TERMINAL='10';HORA=$HORA;SECUENCIA=$SEC;NUM_BOLETA='5003';VENDEDOR=$VEND;CONT_REPOSICION=$CR;TIPO_CARGA='INGRESAR'}
$c2 = @{VTA_MONTOBOL=200000;REC_MEFECTIVOPOS=200000}
$filas.Add([pscustomobject]@{ Linea=(Nueva-Linea $f2 $c2); Dif=(Dif-Cuadratura $c2); Id='T10' })

# --- T3 (terminal 12): ERROR deliberado (descuadrada) ---
$f3 = @{FECHA=$FECHA;LOCAL=$LOCAL;TERMINAL='12';HORA=$HORA;SECUENCIA=$SEC;NUM_BOLETA='5004';VENDEDOR=$VEND;CONT_REPOSICION=$CR;TIPO_CARGA='INGRESAR'}
$c3 = @{VTA_MONTOBOL=550000;REC_MEFECTIVOPOS=500000}
$filas.Add([pscustomobject]@{ Linea=(Nueva-Linea $f3 $c3); Dif=(Dif-Cuadratura $c3); Id='T12' })

# --- Validacion: 101 campos por linea y cuadratura esperada ---
foreach ($f in $filas) {
    $n = ($f.Linea -split ';').Count
    if ($n -ne 101) { throw "$($f.Id) tiene $n campos (esperado 101)" }
    if ($f.Id -eq 'T12') {
        if ($f.Dif -eq 0) { throw "T12 deberia estar descuadrada (diferencia 0)" }
        Write-Output ("$($f.Id): descuadrada, diferencia $($f.Dif)  (ESPERADO: -50000)")
    } else {
        if ($f.Dif -ne 0) { throw "$($f.Id) deberia cuadrar (diferencia $($f.Dif))" }
        Write-Output ("$($f.Id): cuadrada (diferencia 0)")
    }
}

# --- Escribir CSV (ASCII, CRLF) ---
$out = Join-Path $PSScriptRoot ("carga_masiva_Z_CHI_" + $FECHA + ".csv")
$content = (@($header) + ($filas | ForEach-Object { $_.Linea })) -join "`r`n"
$content += "`r`n"
[System.IO.File]::WriteAllText($out, $content, [System.Text.Encoding]::ASCII)

Write-Output ("Fecha de la carga: " + $FECHA + " (local " + $LOCAL + ", debe ser anterior a hoy)")
Write-Output ("CSV generado: " + $out)
Write-Output ("Filas de datos: " + $filas.Count + " (esperado 3: T1, T10, T12)")
