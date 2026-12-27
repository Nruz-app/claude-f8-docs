# FCDVT-61: sesión de prueba 2 — ECOMPAY en la Z y en las Y (test)

Armada el 27-12-2026 sobre la fecha de venta **26-12-2026**, **local 5**, **terminales 1 a 3**. Ninguna otra sesión usa esa fecha: las de FCDVT-14 llegan hasta el 27-11. No se probó todavía la carga en Form174; consultas de solo lectura del 27-12-2026 confirman que el día esté libre.

**Validacion de disponibilidad (27-12-2026):** local 5 en estado V; terminales 1, 2 y 3 vigentes, tipo 0; 0 filas de carga para el local/fecha, 0 TERMSTATY, 0 LIBVTA F8/Y y 0 Z cerradas. Las especificaciones visibles de los paquetes de FCDVT-14 estan VALID (los bodies no son visibles con UINTRANETTS), existe `REC_ECOMPAY`, `pantalla_lee_ecompay = SI` y los perfiles 10 y 11 tienen el permiso 460 en estado -1. Repetir `pe0_prechecks.sql` inmediatamente antes de cargar. No se ha ejecutado Form174, `pe2_resultados.sql` ni `pe9_limpiar.sql`.

## Para qué sirve

Separa las dos causas posibles de FCDVT-61 (la Y muestra ECOMPAY en 0 aunque la Z lo trae) con un experimento controlado: **el mismo exe, y solo cambian los datos**. Se cargan con la carga masiva (`Form174`, FCDVT-14) la Z y las Y de 3 cajas, unas con ECOMPAY y otras sin él, y se mira la fila ECOMPAY en `Form3` (Z) y `Form3Y` (Y).

- Si la Y cargada **con** ECOMPAY lo muestra en `Form3Y` (T1 y T3) y la cargada **sin** él muestra 0 (T2, igual que la captura del ticket), la pantalla dibuja lo que está grabado en `VTA_FACOZZZ.REC_ECOMPAY`. Entonces el error es de **carga de datos**: cómo llega la Y.
- Si T1 muestra 0 en `Form3Y` teniendo el monto grabado (`pe2` A4 = OK), el error es de **aplicación**.

Con eso, `../02_veredicto_app_o_data.sql` aplica la misma regla a las Y reales (test o producción) y dice de dónde vienen las que llegan sin ECOMPAY.

## Datos (26-12-2026, local 5)

El valor de ECOMPAY es el del ticket: **−1.769.800** (local 6, terminal 95, 08-04-2025). Se graba negativo porque la pantalla no aplica `vta_signo` (en la captura la Z muestra −1.769.800). En las filas correctas la venta es igual al pago (BOLETAS = EFECTIVO + ECOMPAY). Así, en T2 la diferencia venta − pago de la Y es exactamente el ECOMPAY que falta, la misma señal de H1 en R4 de `01_traza_ecompay_y.sql`.

| Caja | Escenario | Fila | BOLETAS | EFECTIVO | ECOMPAY | Pantalla esperada |
|---|---|---|---|---|---|---|
| T1 | `DATOS_CORRECTOS`: la Y trae ECOMPAY | Z | 1.000.000 | 2.769.800 | −1.769.800 | `Form3`: **−1.769.800** |
| | | Y 1 | 1.000.000 | 2.769.800 | −1.769.800 | `Form3Y`: **−1.769.800** |
| T2 | `REPRODUCE_TICKET`: la Y llega sin ECOMPAY | Z | 1.000.000 | 2.769.800 | −1.769.800 | `Form3`: **−1.769.800** |
| | | Y 1 | 1.000.000 | 2.769.800 | 0 | `Form3Y`: **0** (como la captura de Jira) |
| T3 | `VARIAS_Y`: dos Y suman la Z (criterio 2 del Jira) | Z | 1.000.000 | 2.769.800 | −1.769.800 | `Form3`: **−1.769.800** |
| | | Y 1 | 600.000 | 1.600.000 | −1.000.000 | `Form3Y`: **−1.000.000** |
| | | Y 2 | 400.000 | 1.169.800 | −769.800 | `Form3Y`: **−769.800** |

El resto de los montos va en 0. Las Y quedan **Pendientes** (−1). No hay sobres, DI ni cierres en esta sesión.

## Requisitos

- En test, `PKG_F8_CARGA_MASIVA_YZ_FACO` y `PKG_F8_GRABA_MASIVA_YZ_FACO` (FCDVT-14) en estado VALID y sus tablas `VTA_FACOCARGA_YZ_*`. Estaban instalados el 01-12-2026 (sesión 10 de FCDVT-14).
- Permiso **460** (Ingreso del YYY Masivo) para el perfil del usuario de prueba. El exe ya trae `Form174`/`Form175`: no hay que recompilar.
- **No presionar Salir en `Form174`**: sigue con la fecha fija `vFechaPrueba = "20261102"`.
- **No ejecutar el cron de cierre diario** (FSCC-12901) sobre el 26-12-2026 durante la prueba.

## Orden

1. **`pe0_prechecks.sql`** (solo lectura). La 1 y la 2 con los objetos VALID y la columna `REC_ECOMPAY`; la 3 con el permiso 460; la 4 con `pantalla_lee_ecompay = SI` (si da NO, seguir igual: es la prueba de que el problema es de aplicación); de la 5 a la 7 sin filas; la 8 con las terminales 1 a 3 vigentes y de tipo 0. Si una terminal no sirve, la 9 lista las libres: cambiarla en `arma_sesion.py` (`CAJAS`), regenerar y cambiar el `IN` de `pe2` y `pe9`.
2. **F8**: local **5**, fecha **26-12-2026**. Dejarla abierta: `Form174` trabaja con la fecha de la pantalla principal.
3. **Carga**: botón Y ▸ "Ingreso del YYY Masivo" (`Form174`) ▸ **Buscar** `carga_ecompay_26122026.csv` ▸ 3 grupos `CARGADO` (T1, T2 y T3, cada uno con total 1.000.000; T3 con 2 Y) ▸ **Cargar** ▸ 3 grupos `GRABADO`. Mensajes: T1 y T2 `Grabado: Z + 1 Y (numeros 1 a 1)`; T3 `Grabado: Z + 2 Y (numeros 1 a 2)`. Clic en un grupo: `Form175` muestra el log GRABADO. Anotar el **número de carga**.
4. **`pe2_resultados.sql`**:
   - A1 y A2: la carga, con 3 grupos GRABADO;
   - A3 y A3b: libvta y termstat(y) con la glosa de la carga;
   - **A4: el ECOMPAY que va a dibujar cada pantalla**, con las 7 filas en `OK`;
   - A5: venta − pago (T2 Y 1 = −1.769.800) y la clase por caja (T1 `OK`, T2 `DATA_CARGA_MASIVA`, T3 `OK`).
5. **En pantalla**, completando la hoja "Esperado en pantalla" de `Prueba-ECOMPAY_Resumen.xlsx` (columnas amarillas):
   - **`Form3`** (F8 por terminal) de T1, T2 y T3: en el panel derecho, la fila **ECOMPAY** (la última, bajo QUICKPAYDEBITO) muestra −1.769.800 en las tres.
   - **`Form3Y`** (botón Y): T1 Y 1 = **−1.769.800**; T2 Y 1 = **0**; T3 Y 1 = **−1.000.000** e Y 2 = **−769.800**.
6. **`../02_veredicto_app_o_data.sql`** en test, con el periodo `fdesde = fhasta = 26-12-2026` (bloques `-- EDITAR` de V2, V3a y V3b). Esperado:
   - V2: T1 `OK`, T2 `DATA_CARGA_MASIVA`, T3 `OK`;
   - V3b: `CARGA_DE_DATA`.

   Así se comprueba la lógica del veredicto con datos conocidos antes de correrlo sobre el periodo real o en producción.
7. Para repetir: **`pe9_limpiar.sql`**, primero con `v_ejecutar = 'N'` (solo cuenta) y después con `'S'` (borra y hace commit).

## Cómo se lee el resultado

| Lo que se ve | Conclusión | Camino de HU-16.2 |
|---|---|---|
| T1 y T3 muestran ECOMPAY en `Form3Y` y T2 muestra 0 | El exe dibuja lo grabado. **Es de carga de datos**: la Y real llega sin `REC_ECOMPAY`. `02` en producción dice si viene de la interfaz (`DATA_INTERFAZ`) o de Y manuales (`APP_FORM19Y` / `OPERATIVO_MANUAL`) | A (derivar a la interfaz) o B (completar en F8) |
| T1 muestra 0 en `Form3Y` y `pe2` A4 da `OK` | El monto está grabado y la pantalla no lo dibuja. **Es de aplicación** | C (exe) |
| T1 muestra 0 también en `Form3` | La pantalla no alcanza la columna (`pe0` 4 = NO) | C o D1 (`VTA_PAINT_Z`) |

## Archivos

| Archivo | Qué es |
|---|---|
| `carga_ecompay_26122026.csv` | Carga masiva (56 columnas, `;`, ASCII, CRLF): 3 Z + 4 Y de las cajas 5/1 a 5/3 del 26-12-2026. Pasa `../../FCDVT-14-carga-masiva-yz-faco/valida_formato_carga_yz.py` (7 líneas, 3 grupos, 0 problemas) |
| `Prueba-ECOMPAY_Resumen.xlsx` | Hoja "Esperado en pantalla" (una fila por Z/Y, con el ECOMPAY esperado y columnas amarillas para anotar lo visto) y hoja "Pasos" |
| `pe0_prechecks.sql` | Verificaciones previas (solo lectura): objetos, columna, permiso 460, si la pantalla lee ECOMPAY, día libre, terminales |
| `pe2_resultados.sql` | Resultados (solo lectura): carga, libvta, glosas, **ECOMPAY por pantalla contra el esperado** y venta − pago |
| `pe9_limpiar.sql` | Deshacer la prueba (modifica datos, commit al final; solo test). Deja los grupos en `CARGADO` |
| `arma_sesion.py` | Generador: arma el CSV y el Excel y valida el CSV (`py -3 arma_sesion.py`, necesita `openpyxl`). No se ejecuta en la prueba |

## Si algo falla

- **Buscar marca un grupo en ERROR:** ver el motivo en `Form175` o en `pe2` A2. Lo más probable es una terminal no vigente (`pe0` 8) o una fecha que no es anterior a hoy.
- **Cargar da ERROR "tiene cierre(s) Y cerrado(s)" o "La Z del terminal esta cerrada":** el día no estaba libre (`pe0` 6 y 7). Cambiar de terminal o de fecha.
- **`pe2` A4 da `FALTA`:** ese grupo no se grabó; revisar A1 y A2.
- **`Form3Y` no muestra la Y 2 de T3:** elegir "Cierre de Y = 2" en el combo de la pantalla; cada Y se mira por separado.
- **`Form3` muestra en ECOMPAY la suma de varias Z:** en ese terminal-día hay otra fila `F8` además de la de la carga (`pe2` A3). La prueba necesita cajas limpias.
- **`02` no da los veredictos esperados en el paso 6:** revisar que el periodo de los tres bloques sea el 26-12-2026 y que `pe2` A3b muestre la glosa `CARGA MASIVA DE CIERRE Y - CARGA <n>` en las termstaty.
