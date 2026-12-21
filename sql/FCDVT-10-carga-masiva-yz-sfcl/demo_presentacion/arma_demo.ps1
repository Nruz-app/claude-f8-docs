# =====================================================================
# FCDVT-10 (HU-03) - demo para presentacion
# Genera y valida el CSV de la demo de Tottus Chile (SFCL):
#   parametros: -Fecha (dd-mm-yyyy), -Local y -OutDir. Por defecto usa la
#   carpeta del script, el local 116 y el 24-11-2026 (la demo original).
#   3 terminales:
#     T1 -> exito con 4 Y y formas de pago mixtas (numeracion automatica)
#     T2 -> exito simple (2 Y)
#     T3 -> ERROR deliberado (Z descuadrada: 550000 vs 500000)
# Reglas de Colombia (19-11-2026): solo INGRESAR, 1 Z + al menos 1 Y,
# Z = suma de las Y concepto a concepto. La FECHA debe ser anterior a hoy.
# Ejemplo: -Fecha 29-11-2026 -OutDir ..\prueba_2026_12_01
# xintec-nruz 26-11-2026 / 01-12-2026 (parametrizado)
# =====================================================================

param(
    [string]$Fecha = '24-11-2026',   # fecha de la carga, debe ser anterior a hoy
    [string]$Local = '116',          # local de Tottus Chile
    [string]$OutDir = $PSScriptRoot  # carpeta donde se escribe el CSV
)

$ErrorActionPreference = 'Stop'

if ($Fecha -notmatch '^\d{2}-\d{2}-\d{4}$') { throw "Fecha invalida: $Fecha (esperado dd-mm-yyyy)" }

# --- Encabezado: 11 de identificacion + 63 conceptos (lista fija c_encabezado) ---
$ident = @('FECHA','LOCAL','TERMINAL','NRO_Y','HORA','SECUENCIA','NUM_BOLETA','VENDEDOR','CONT_REPOSICION','TIPO','TIPO_CARGA')
$conceptos = @(
 'VTA_MONTOBOL','VTA_MONTONCR','VTA_MONTOFAC','VTA_MMONTONDB','VTA_MONTOGUIA',
 'REC_MEFECTIVO','REC_MCHKDIA','REC_MCHKFECHA','REC_MTRANSBANK','REC_MSODIMAC','REC_MCMR',
 'REC_MTREGALO','REC_MTOTCONVENIO','REC_MCHKFALA','REC_MTOTFACXCOB','REC_MNCREDITO','REC_MTDE',
 'REC_TARJEDENRED','REC_TARJAMIPASS','REC_TARJSODEXO','REC_MCANJEPUNTOS','MTOTGIFTCORP','REC_MFPAY',
 'REC_MDOTACIONES','REC_MRETIROS','REC_MATESORAMIENTO','REC_MABONOCMR','REC_MTOTSIF','REC_MAVANCECMR',
 'REC_MINTERESES','REC_MTRANSFERENCIA','REC_MRETIROTRANS','REC_MTRANSFERENCIAINT','REC_MREVERSATRANSINT',
 'REC_MRETIROTRANSINT','REC_MTOTATRF','REC_MTOTALREVTRF','REC_MABONOTDE','REC_MREVABONOTDE',
 'REC_MSELLOSVRD','REC_MTOTRECAUDA','R_RECTELEFONO','R_RECINTERNET','R_RECARGABIP','R_JUEGOSAZAR',
 'R_PAGOSERVICIOS','R_SEGUROS','REC_MTOTREVRECAUDA','REV_RECTELEFONO','REV_RECINTERNET','REV_RECARGABIP',
 'REV_JUEGOSAZAR','REV_PAGOSERVICIOS','REV_SEGUROS','REC_MREVCANJEPUNTOS','MQUICKPAY','QUICKPAYDEBIDTOBF',
 'REC_MTOTALPESO','REC_LINIO','REC_ECOM','REC_PLUXEE_JUNAEB','REC_EDENRED_JUNAEB','REC_EDENRED_PRIVADO'
)

if (($ident.Count + $conceptos.Count) -ne 74) { throw "El encabezado no suma 74 columnas" }
$header = ($ident + $conceptos) -join ';'

function Nueva-Linea {
    param($id, [hashtable]$conc)
    $vals = @()
    foreach ($c in $conceptos) {
        if ($conc.ContainsKey($c)) { $vals += [string]$conc[$c] }
        else { $vals += '0' }
    }
    $idvals = @($id.FECHA, $id.LOCAL, $id.TERMINAL, $id.NRO_Y, $id.HORA,
                $id.SECUENCIA, $id.NUM_BOLETA, $id.VENDEDOR, $id.CONT_REPOSICION,
                $id.TIPO, $id.TIPO_CARGA)
    return (($idvals + $vals) -join ';')
}

$FECHA = $Fecha; $LOCAL = $Local; $VEND = '71001'; $CR = '4101'
$filas = New-Object System.Collections.Generic.List[string]

# --- T1: exito con 4 Y, pagos mixtos (numeracion automatica) ---
$filas.Add((Nueva-Linea @{FECHA=$FECHA;LOCAL=$LOCAL;TERMINAL='1';NRO_Y='';HORA='21:00';SECUENCIA='2105';NUM_BOLETA='6101001';VENDEDOR=$VEND;CONT_REPOSICION=$CR;TIPO='Z';TIPO_CARGA='INGRESAR'} @{VTA_MONTOBOL=600000;REC_MEFECTIVO=400000;REC_MTRANSBANK=100000;REC_MCHKDIA=100000}))
$filas.Add((Nueva-Linea @{FECHA=$FECHA;LOCAL=$LOCAL;TERMINAL='1';NRO_Y='';HORA='10:15';SECUENCIA='2101';NUM_BOLETA='6101001';VENDEDOR=$VEND;CONT_REPOSICION=$CR;TIPO='Y';TIPO_CARGA='INGRESAR'} @{VTA_MONTOBOL=120000;REC_MEFECTIVO=120000}))
$filas.Add((Nueva-Linea @{FECHA=$FECHA;LOCAL=$LOCAL;TERMINAL='1';NRO_Y='';HORA='12:30';SECUENCIA='2102';NUM_BOLETA='6101001';VENDEDOR=$VEND;CONT_REPOSICION=$CR;TIPO='Y';TIPO_CARGA='INGRESAR'} @{VTA_MONTOBOL=180000;REC_MEFECTIVO=80000;REC_MTRANSBANK=100000}))
$filas.Add((Nueva-Linea @{FECHA=$FECHA;LOCAL=$LOCAL;TERMINAL='1';NRO_Y='';HORA='15:45';SECUENCIA='2103';NUM_BOLETA='6101001';VENDEDOR=$VEND;CONT_REPOSICION=$CR;TIPO='Y';TIPO_CARGA='INGRESAR'} @{VTA_MONTOBOL=95000;REC_MEFECTIVO=95000}))
$filas.Add((Nueva-Linea @{FECHA=$FECHA;LOCAL=$LOCAL;TERMINAL='1';NRO_Y='';HORA='18:20';SECUENCIA='2104';NUM_BOLETA='6101001';VENDEDOR=$VEND;CONT_REPOSICION=$CR;TIPO='Y';TIPO_CARGA='INGRESAR'} @{VTA_MONTOBOL=205000;REC_MEFECTIVO=105000;REC_MCHKDIA=100000}))

# --- T2: exito simple (2 Y) ---
$filas.Add((Nueva-Linea @{FECHA=$FECHA;LOCAL=$LOCAL;TERMINAL='2';NRO_Y='';HORA='21:00';SECUENCIA='2103';NUM_BOLETA='6101002';VENDEDOR=$VEND;CONT_REPOSICION=$CR;TIPO='Z';TIPO_CARGA='INGRESAR'} @{VTA_MONTOBOL=200000;REC_MEFECTIVO=200000}))
$filas.Add((Nueva-Linea @{FECHA=$FECHA;LOCAL=$LOCAL;TERMINAL='2';NRO_Y='';HORA='11:00';SECUENCIA='2101';NUM_BOLETA='6101002';VENDEDOR=$VEND;CONT_REPOSICION=$CR;TIPO='Y';TIPO_CARGA='INGRESAR'} @{VTA_MONTOBOL=90000;REC_MEFECTIVO=90000}))
$filas.Add((Nueva-Linea @{FECHA=$FECHA;LOCAL=$LOCAL;TERMINAL='2';NRO_Y='';HORA='16:00';SECUENCIA='2102';NUM_BOLETA='6101002';VENDEDOR=$VEND;CONT_REPOSICION=$CR;TIPO='Y';TIPO_CARGA='INGRESAR'} @{VTA_MONTOBOL=110000;REC_MEFECTIVO=110000}))

# --- T3: ERROR deliberado (Z descuadrada) ---
$filas.Add((Nueva-Linea @{FECHA=$FECHA;LOCAL=$LOCAL;TERMINAL='3';NRO_Y='';HORA='21:00';SECUENCIA='2102';NUM_BOLETA='6101003';VENDEDOR=$VEND;CONT_REPOSICION=$CR;TIPO='Z';TIPO_CARGA='INGRESAR'} @{VTA_MONTOBOL=550000;REC_MEFECTIVO=550000}))
$filas.Add((Nueva-Linea @{FECHA=$FECHA;LOCAL=$LOCAL;TERMINAL='3';NRO_Y='';HORA='14:00';SECUENCIA='2101';NUM_BOLETA='6101003';VENDEDOR=$VEND;CONT_REPOSICION=$CR;TIPO='Y';TIPO_CARGA='INGRESAR'} @{VTA_MONTOBOL=500000;REC_MEFECTIVO=500000}))

# --- Validacion: 74 campos por linea ---
for ($i = 0; $i -lt $filas.Count; $i++) {
    $n = ($filas[$i] -split ';').Count
    if ($n -ne 74) { throw "Linea $($i+2) tiene $n campos (esperado 74)" }
}

# --- Escribir CSV (ASCII, CRLF) ---
if (-not (Test-Path $OutDir)) { New-Item -ItemType Directory -Path $OutDir | Out-Null }
$out = Join-Path $OutDir ("carga_masiva_YZ_SFCL_{0}.csv" -f $Fecha)
$content = (@($header) + $filas) -join "`r`n"
$content += "`r`n"
[System.IO.File]::WriteAllText($out, $content, [System.Text.Encoding]::ASCII)

Write-Output ("CSV generado: " + $out)
Write-Output ("Filas de datos: " + $filas.Count + " (esperado 10: T1=5, T2=3, T3=2)")
Write-Output ("Campos por linea: 74 (11 + 63)")
