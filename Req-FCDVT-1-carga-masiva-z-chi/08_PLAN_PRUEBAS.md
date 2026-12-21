# FCDVT-1 — Plan de pruebas

Cubre las subtareas del ticket y los criterios de aceptación. Los datos de prueba (local/terminales
vigentes de Chile) salen de `11_SELECTS_VERIFICACION.sql` Q9; el usuario los confirma. Espejo del
enfoque de `sql/FCDVT-14-carga-masiva-yz-faco/pruebas/` y `sql/FCDVT-14-carga-masiva-yz-faco/pruebas_cargar/` (un CSV por caso).

> Buscar **no graba** cierres (solo llena `VTA_CARGA_Z_*` y arma el resumen); Cargar **sí** graba. Los
> casos de grabado se hacen en **test** y se limpian con `98_limpia_prueba.sql`.

---

## 1. Datos de prueba

| Dato | Valor propuesto | Fuente |
|---|---|---|
| País | `CHI` (Falabella Chile) | `03` §2 |
| Local / terminales | un local vigente con 2-3 terminales vigentes y 1 terminal **no** vigente (para rechazo) | Q9 |
| Fecha válida | ayer (anterior a `sysdate`) | regla R-01 |
| Usuario de prueba | `16472091`, perfil `Empresa = CHILE` | `03` §6, Q3 |
| Conceptos | lista `VTA_PAINT_Z` CHI (Q1) | plantilla |

---

## 2. Casos por subtarea

### FCDVT-2 · validar estructura (Buscar, etapa LECTURA)

| # | Caso | Resultado esperado |
|---|---|---|
| 2.1 | CSV con encabezado correcto | se procesa (no hay error de ENCABEZADO) |
| 2.2 | Encabezado distinto / columnas de menos | carga rechazada (log `ENCABEZADO`) |
| 2.3 | Línea con más/menos campos que el encabezado | fila `ERROR` en log (`LINEA`) |
| 2.4 | `FECHA` inválida (`31-02-2026`, formato `dd/mm/yyyy`, o de hoy) | fila `ERROR` (`FECHA`) |
| 2.5 | `HORA` inválida (`25:00`, `9:5`) | fila `ERROR` (`HORA`) |
| 2.6 | Campo entero con texto (`12a00`) o decimal (`12,5`) | fila `ERROR` (campo correspondiente) |
| 2.7 | `VENDEDOR` de más de 10 dígitos | fila `ERROR` (`VENDEDOR`) |
| 2.8 | Monto de más de 12 dígitos | fila `ERROR` (monto) |
| 2.9 | Línea vacía (o solo `;`) | se ignora (no es error) |

### FCDVT-3 · validar cada cierre (Buscar, etapa VALIDACION)

| # | Caso | Resultado esperado |
|---|---|---|
| 3.1 | Local/terminal no vigente a la `FECHA` | fila `ERROR` (`TERMINAL`) |
| 3.2 | Local/terminal vigente | pasa |
| 3.3 | Dos filas con el mismo `FECHA+LOCAL+TERMINAL` (Z duplicada) | la 2ª y siguientes `ERROR` (`Z duplicada`) |
| 3.4 | `TIPO_CARGA` distinto de INGRESAR/MODIFICAR | fila `ERROR` (`TIPO_CARGA`) |

### FCDVT-4 · ingresar masivo (Cargar, INGRESAR)

| # | Caso | Resultado esperado |
|---|---|---|
| 4.1 | 1 Z cuadrada, terminal-día sin Z previa | grupo `CARGADO` → `GRABADO`; se crea `LIBVTA` F8/99 + `ZZZ` + `TERMSTAT` −1 |
| 4.2 | Z cuadrada, terminal-día **con** Z previa | se REEMPLAZA (borra `ZZZ` + `LIBVTA` anteriores, incl. la `ZZZ` huérfana que Form19 dejaría) |
| 4.3 | Varios terminales en un archivo, todos cuadrados | se graban todos; commit por grupo |
| 4.4 | Un grupo ERROR y el resto CARGADO | se graban solo los CARGADO; el ERROR se informa y no se graba |
| 4.5 | Terminal ya cerrado (`TERMSTAT.ter_estado` 1/2) | grupo `ERROR` en Cargar ("Z cerrada"), no se graba |

### FCDVT-5 · modificar masivo (Cargar, MODIFICAR)

| # | Caso | Resultado esperado |
|---|---|---|
| 5.1 | MODIFICAR de una Z existente con 1-2 montos informados | cambian **solo** esos montos; identificación y resto intactos; techkey se conserva |
| 5.2 | MODIFICAR con identificación (hora/secuencia/boleta/vendedor/cont repo) en el archivo | se **ignoran** (D-05); no cambian |
| 5.3 | MODIFICAR de una Z que **no existe** | fila/grupo `ERROR` ("la Z no existe"; D-06) |
| 5.4 | MODIFICAR deja un monto descuadrado | grupo `ERROR` (no se aplica la modificación; DEC-023) |

### FCDVT-6 · cuadratura (subtarea tachada en el `.doc`, pero el criterio 3 la exige)

| # | Caso | Resultado esperado |
|---|---|---|
| 6.1 | Z cuadrada (diferencia = 0) | pasa |
| 6.2 | Z descuadrada (diferencia ≠ 0) | fila/grupo `ERROR` con el monto de la diferencia; **no se graba** (DEC-023) |
| 6.3 | Tolerancia cero (D-11) | una diferencia de ±1 ya rechaza |

### FCDVT-7 · reporte de errores

| # | Caso | Resultado esperado |
|---|---|---|
| 7.1 | Archivo con filas buenas y malas | la grilla muestra el resumen y el log lista fila, campo, valor y motivo por cada error |

### FCDVT-8 · log de cargas

| # | Caso | Resultado esperado |
|---|---|---|
| 8.1 | Carga completa | `VTA_CARGA_Z_LOG` tiene `INICIO`, `FIN` (y `GRABADO` al cargar) con usuario y fecha/hora |
| 8.2 | Proceso cae a mitad | grupos quedan `PENDIENTE` y el log tiene etapa `ERROR` |

### FCDVT-9 · identificación de la carga

| # | Caso | Resultado esperado |
|---|---|---|
| 9.1 | Carga INGRESAR correcta | `VTA_TERMSTAT.ter_cerradopor = 'C_MASIVA'` (y `VTA_LIBVTA.vta_traspasado_por = 'C_MASIVA'` si D-03) |
| 9.2 | El Informe por Conceptos filtra por `C_MASIVA` | se ven solo los cierres de la carga masiva |

---

## 3. Criterios de aceptación (del ticket) → casos

| Criterio (ticket) | Caso(s) |
|---|---|
| 1. Ingreso masivo de Z que faltan | 4.1, 4.3 |
| 2. Corrección de montos de Z existentes | 5.1, 5.2 |
| 3. Carga con un cierre descuadrado | 6.2, 4.4 |
| 4. Trazabilidad (log + `C_MASIVA`) | 8.1, 9.1 |

---

## 4. Regresión (no tocar)

- **FACO (FCDVT-14)** y **SFCL (FCDVT-10)**: la carga Y/Z sigue funcionando igual. Form174/175 no se
  modifican (salvo la rama CHI aislada de Form175, si se elige esa opción). Verificar que un Buscar/Cargar
  FACO y SFCL sigue OK tras el cambio.
- **Form19 (ingreso manual de Z)**: no se toca. Verificar que sigue grabando una Z manual en Chile.
- **No modificar la llave de pareo de conciliación** (nota de negocio, AGENTS.md).

---

## 5. Cómo probar en test

1. `INSTALAR.sql` (02→03→04→04b→04c) → sin errores de compilación.
2. `01_menu_ingreso_masivo_z.sql` (permiso 462) + exe nuevo.
3. Generar la plantilla con Exportar Excel; armar los CSV de `pruebas/` (un caso por archivo).
4. Buscar cada CSV → revisar la grilla y `VTA_CARGA_Z_LOG` con `06_pruebas.sql`.
5. Cargar los CSV `CARGADO` → revisar lo grabado en `VTA_LIBVTA`/`VTA_ZZZ`/`VTA_TERMSTAT`/`VTA_ESTATUS`.
6. `98_limpia_prueba.sql` para repetir.
