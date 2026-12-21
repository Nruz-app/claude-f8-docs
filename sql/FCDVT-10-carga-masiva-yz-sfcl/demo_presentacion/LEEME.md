# FCDVT-10: demo para presentación — Tottus Chile (SFCL), local 116

Carga masiva de cierres **Y/Z** de Tottus Chile pensada para **mostrar en una presentación**:
una sola pasada (un Buscar + un Cargar) que exhibe éxito, numeración automática, formas de pago
mixtas y la validación en vivo, sin riesgo de ensuciar el test.

- **Archivo:** `carga_masiva_YZ_SFCL_24-11-2026.csv` — local **116 (HUECHURABA)**, fecha **24-11-2026**,
  3 terminales, 10 filas de datos.
- **Formato:** 74 columnas (11 de identificación + 63 conceptos), separador `;`, ASCII, CRLF.
  Encabezado = `PKG_F8_CARGA_MASIVA_YZ_SFCL.c_encabezado` (idéntico al de las demás pruebas).
- **Reglas vigentes (19-11-2026, las de Colombia):** solo INGRESAR, 1 Z y al menos 1 Y por
  terminal-día, Z = suma de las Y concepto a concepto.

## Qué se ve en la demo

| Terminal | Contenido | Buscar | Cargar |
|---|---|---|---|
| 1 | Z + 4 Y (efectivo + transbank + cheque día), `NRO_Y` vacío | CARGADO | GRABADO — "Grabado: Z + 4 Y (numeros 1 a 4)" |
| 2 | Z + 2 Y (solo efectivo) | CARGADO | GRABADO — "Grabado: Z + 2 Y (numeros 1 a 2)" |
| 3 | Z descuadrada (550.000 vs 500.000) | ERROR — "Total Z (550000) distinto de la suma de las Y (500000)" | No se toca (no está CARGADO) |

La fila de **ERROR no graba nada**, así que la demo deja la base con solo 2 terminal-días grabados
(los dos correctos) y se puede repetir o limpiar sin problema.

### Montos (solo las columnas con valor; el resto de conceptos va en 0)

**T1 — numeración automática + pagos mixtos:**

| Fila | TIPO | HORA | BOLETAS | EFECTIVO | TRANSBANK | CHEQUE DÍA |
|---|---|---|---|---|---|---|
| Z | Z | 21:00 | 600.000 | 400.000 | 100.000 | 100.000 |
| Y1 | Y | 10:15 | 120.000 | 120.000 | — | — |
| Y2 | Y | 12:30 | 180.000 | 80.000 | 100.000 | — |
| Y3 | Y | 15:45 | 95.000 | 95.000 | — | — |
| Y4 | Y | 18:20 | 205.000 | 105.000 | — | 100.000 |

**T2 — simple:**

| Fila | TIPO | HORA | BOLETAS | EFECTIVO |
|---|---|---|---|---|
| Z | Z | 21:00 | 200.000 | 200.000 |
| Y1 | Y | 11:00 | 90.000 | 90.000 |
| Y2 | Y | 16:00 | 110.000 | 110.000 |

**T3 — error deliberado:**

| Fila | TIPO | HORA | BOLETAS | EFECTIVO |
|---|---|---|---|---|
| Z | Z | 21:00 | 550.000 | 550.000 |
| Y1 | Y | 14:00 | 500.000 | 500.000 |

## Antes de cargar

1. Confirmar en test que los **terminales 1, 2 y 3 del local 116 estén libres en la fecha del CSV**
   (sin `VTA_SFCLLIBVTA` ni `termstat`/`termstaty` de ese día). Consulta rápida con
   `00_disponibilidad.sql` (EDITAR fecha y local); el detalle queda en `../06_pruebas.sql`.
2. `INSTALAR.sql` y `01_menu_ingreso_masivo_y_sfcl.sql` ejecutados; exe nuevo compilado (permiso 460).
3. Entrar a F8 con un usuario de Tottus (SFCL), **local 116**, **fecha del CSV** (24-11-2026 en esta
   carpeta; 29-11-2026 en `../prueba_2026_12_01/`).

## Cómo mostrarlo

1. Botón **Y** ▸ "Ingreso del YYY Masivo" ▸ **Buscar** → elegir el CSV.
   - Grilla: **2 grupos CARGADO** (T1 con 4 Y, T2 con 2 Y) y **1 grupo ERROR** (T3), con el mensaje
     de la Z descuadrada.
2. Clic en la fila del ERROR → `Form175` muestra el log con el motivo.
3. **Cargar** → **2 grupos GRABADO**, mensajes "Grabado: Z + 4 Y (numeros 1 a 4)" y
   "Grabado: Z + 2 Y (numeros 1 a 2)". El ERROR sigue ahí sin tocar la base.

## Regenerar o cambiar local / fecha / montos

`arma_demo.ps1` genera el CSV y valida 74 campos por línea antes de escribirlo. Recibe `-Fecha`
(`dd-mm-yyyy`), `-Local` y `-OutDir`; sin argumentos reproduce el CSV del 24-11-2026 en esta carpeta:

```
powershell -NoProfile -ExecutionPolicy Bypass -File .\arma_demo.ps1 -Fecha 29-11-2026 -OutDir ..\prueba_2026_12_01
```

Antes de cambiar fecha o local, correr `00_disponibilidad.sql` (solo lectura) y confirmar que la
fecha esté libre y los terminales vigentes; recuerde que la FECHA de la carga debe ser anterior a
hoy. La cuadratura se verifica a mano (T1 y T2 cuadran; T3 descuadra a propósito).

La sesión del 01-12-2026 reutiliza este guion con fecha 29-11-2026: ver `../prueba_2026_12_01/`.
La sesión del 17-12-2026 lo reutiliza con fecha 16-12-2026: ver `../prueba_2026_12_17/`.

## Limpieza

`../98_limpia_prueba.sql` con el número de carga que informó Cargar: primero `v_ejecutar = 'N'`
(solo cuenta) y después `'S'` (borra y hace commit). Deja los dos grupos GRABADO en CARGADO.
