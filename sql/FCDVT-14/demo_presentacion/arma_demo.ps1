# =====================================================================
# FCDVT-14 (HU-01) - demo para presentacion (Falabella Colombia, FACO)
# Genera y valida el CSV de la demo de Colombia (FACO):
#   local 5, fecha 24-11-2026, 3 terminales (1 Z + Y por terminal):
#     T1 -> exito con 4 Y y formas de pago mixtas (numeracion automatica)
#     T2 -> exito simple (2 Y)
#     T3 -> ERROR deliberado (Z descuadrada: 550000 vs 500000)
# Validacion de FCDVT-14 = total Z = suma de totales de las Y
#   (total = BOLETAS + N.CREDITO + FACTURA). Solo INGRESAR, 1 Z + >=1 Y.
# xintec-nruz 27-11-2026
# =====================================================================

$ErrorActionPreference = 'Stop'

# --- Encabezado: 11 de identificacion + 45 conceptos (lista fija c_encabezado) ---
$ident = @('FECHA','LOCAL','TERMINAL','NRO_Y','HORA','SECUENCIA','NUM_BOLETA','VENDEDOR','CONT_REPOSICION','TIPO','TIPO_CARGA')
$conceptos = @(
 'VTA_MONTOBOL','VTA_MONTONCR','VTA_MONTOFAC','REC_MEFECTIVO','REC_MRECAUDAEFEC',
 'REC_MCHKDIA','REC_MCHKFECHA','REC_MTARJ','REC_MSODIMAC','REC_MCMR','REC_MTREGALO',
 'REC_MTOTCONVENIO','REC_MTRASPASOTDE','REC_MRENUEVA','REC_MTOTFACXCOB','REC_MDOTACIONES',
 'REC_MRETIROS','REC_MABONOCMR','REC_MAVANCECMR','REC_MTOTPREPRENUEVA','REC_MTRANSFERENCIA',
 'REC_MREVERSATRANS','REC_MRETIROTRANS','REC_MATRFEFEC','REC_MATRFCHK','REC_MATRFCMR',
 'REC_MATRFDEB','REC_MATRFCRE','REC_MREVATOTTRF','REC_MREVATRFEFEC','REC_MREVATRFCMR',
 'REC_MABONOTDE','REC_MTDE','REC_MSELLOSVRD','REC_MTOTRECAUDA','REC_MTOTREVRECAUDA',
 'REC_MCANJEPUNTOS','REC_MREVCANJEPUNTOS','REC_MTOTSIF','REC_MRECTERCERO','REC_MDEVTERCERO',
 'REC_MQUICKPAYCMR','REC_MQUICKPAYBCO','REC_ECOMPAY','REC_MPAGOPUNTOS'
)

if (($ident.Count + $conceptos.Count) -ne 56) { throw "El encabezado no suma 56 columnas (suma $($ident.Count + $conceptos.Count))" }
$header = ($ident + $conceptos) -join ';'

# Conceptos de venta (el total que se compara: BOLETAS + N.CREDITO + FACTURA)
$xventa = @('VTA_MONTOBOL','VTA_MONTONCR','VTA_MONTOFAC')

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

function Total-Venta {
    param([hashtable]$conc)
    $t = 0.0
    foreach ($c in $xventa) { if ($conc.ContainsKey($c)) { $t += [double]$conc[$c] } }
    return $t
}

$FECHA = '24-11-2026'; $LOCAL = '5'

$filas = New-Object System.Collections.Generic.List[object]

# --- T1 (terminal 1): exito con 4 Y, pagos mixtos ---
$id1 = @{FECHA=$FECHA;LOCAL=$LOCAL;TERMINAL='1';NRO_Y='';NUM_BOLETA='6101000';VENDEDOR='71001';CONT_REPOSICION='4101';TIPO_CARGA='INGRESAR'}
$filas.Add([pscustomobject]@{ Linea=(Nueva-Linea (@{HORA='10:15';SECUENCIA='2101';TIPO='Y'} + $id1) @{VTA_MONTOBOL=120000;REC_MEFECTIVO=120000}); Total=(Total-Venta @{VTA_MONTOBOL=120000}); Tipo='Y'; Id='T1' })
$filas.Add([pscustomobject]@{ Linea=(Nueva-Linea (@{HORA='12:30';SECUENCIA='2102';TIPO='Y'} + $id1) @{VTA_MONTOBOL=180000;REC_MEFECTIVO=80000;REC_MTARJ=100000}); Total=(Total-Venta @{VTA_MONTOBOL=180000}); Tipo='Y'; Id='T1' })
$filas.Add([pscustomobject]@{ Linea=(Nueva-Linea (@{HORA='15:45';SECUENCIA='2103';TIPO='Y'} + $id1) @{VTA_MONTOBOL=95000;REC_MEFECTIVO=95000}); Total=(Total-Venta @{VTA_MONTOBOL=95000}); Tipo='Y'; Id='T1' })
$filas.Add([pscustomobject]@{ Linea=(Nueva-Linea (@{HORA='18:20';SECUENCIA='2104';TIPO='Y'} + $id1) @{VTA_MONTOBOL=205000;REC_MEFECTIVO=105000;REC_MCHKDIA=100000}); Total=(Total-Venta @{VTA_MONTOBOL=205000}); Tipo='Y'; Id='T1' })
$filas.Add([pscustomobject]@{ Linea=(Nueva-Linea (@{HORA='21:00';SECUENCIA='2105';TIPO='Z'} + $id1) @{VTA_MONTOBOL=600000;REC_MEFECTIVO=400000;REC_MTARJ=100000;REC_MCHKDIA=100000}); Total=(Total-Venta @{VTA_MONTOBOL=600000}); Tipo='Z'; Id='T1' })

# --- T2 (terminal 2): exito simple (2 Y) ---
$id2 = @{FECHA=$FECHA;LOCAL=$LOCAL;TERMINAL='2';NRO_Y='';NUM_BOLETA='6102000';VENDEDOR='71002';CONT_REPOSICION='4201';TIPO_CARGA='INGRESAR'}
$filas.Add([pscustomobject]@{ Linea=(Nueva-Linea (@{HORA='11:00';SECUENCIA='2101';TIPO='Y'} + $id2) @{VTA_MONTOBOL=90000;REC_MEFECTIVO=90000}); Total=(Total-Venta @{VTA_MONTOBOL=90000}); Tipo='Y'; Id='T2' })
$filas.Add([pscustomobject]@{ Linea=(Nueva-Linea (@{HORA='16:00';SECUENCIA='2102';TIPO='Y'} + $id2) @{VTA_MONTOBOL=110000;REC_MEFECTIVO=110000}); Total=(Total-Venta @{VTA_MONTOBOL=110000}); Tipo='Y'; Id='T2' })
$filas.Add([pscustomobject]@{ Linea=(Nueva-Linea (@{HORA='21:00';SECUENCIA='2103';TIPO='Z'} + $id2) @{VTA_MONTOBOL=200000;REC_MEFECTIVO=200000}); Total=(Total-Venta @{VTA_MONTOBOL=200000}); Tipo='Z'; Id='T2' })

# --- T3 (terminal 3): ERROR deliberado (Z descuadrada) ---
$id3 = @{FECHA=$FECHA;LOCAL=$LOCAL;TERMINAL='3';NRO_Y='';NUM_BOLETA='6103000';VENDEDOR='71003';CONT_REPOSICION='4301';TIPO_CARGA='INGRESAR'}
$filas.Add([pscustomobject]@{ Linea=(Nueva-Linea (@{HORA='14:00';SECUENCIA='2101';TIPO='Y'} + $id3) @{VTA_MONTOBOL=500000;REC_MEFECTIVO=500000}); Total=(Total-Venta @{VTA_MONTOBOL=500000}); Tipo='Y'; Id='T3' })
$filas.Add([pscustomobject]@{ Linea=(Nueva-Linea (@{HORA='21:00';SECUENCIA='2102';TIPO='Z'} + $id3) @{VTA_MONTOBOL=550000;REC_MEFECTIVO=550000}); Total=(Total-Venta @{VTA_MONTOBOL=550000}); Tipo='Z'; Id='T3' })

# --- Validacion: 56 campos por linea y total Z = suma de las Y ---
foreach ($f in $filas) {
    $n = ($f.Linea -split ';').Count
    if ($n -ne 56) { throw "$($f.Id) tiene $n campos (esperado 56)" }
}
foreach ($g in ($filas | Group-Object Id)) {
    $z = ($g.Group | Where-Object Tipo -eq 'Z' | Select-Object -First 1).Total
    $y = ($g.Group | Where-Object Tipo -eq 'Y' | Measure-Object Total -Sum).Sum
    if ($g.Name -eq 'T3') {
        if ($z -eq $y) { throw "T3 deberia estar descuadrada (Z=$z = sumY=$y)" }
        Write-Output ("T3: Z total $z vs suma Y $y  (ESPERADO: distinto -> ERROR)")
    } else {
        if ($z -ne $y) { throw "$($g.Name) descuadrada (Z=$z vs sumY=$y)" }
        Write-Output ("$($g.Name): Z total $z = suma Y $y  (cuadrada)")
    }
}

# --- Escribir CSV (ASCII, CRLF) ---
$out = Join-Path $PSScriptRoot 'carga_masiva_YZ_FACO_24-11-2026.csv'
$content = (@($header) + ($filas | ForEach-Object { $_.Linea })) -join "`r`n"
$content += "`r`n"
[System.IO.File]::WriteAllText($out, $content, [System.Text.Encoding]::ASCII)

Write-Output ("CSV generado: " + $out)
Write-Output ("Filas de datos: " + $filas.Count + " (esperado 10: T1=5, T2=3, T3=2)")
