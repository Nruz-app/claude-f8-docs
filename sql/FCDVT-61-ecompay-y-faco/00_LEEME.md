# FCDVT-61 · Trazar ECOMPAY de la Z a las Y (Falabella CO)

Consultas **de solo lectura** para la investigación HU-16.1 (FCDVT-62). Su objetivo es confirmar en qué paso se pierde el monto ECOMPAY entre la Z y los cierres Y de un terminal FACO. Con el resultado se elige el camino de HU-16.2 (FCDVT-63).

- **Spec:** `docs/specs/FCDVT-61/01-FCDVT-62-investigacion-ecompay.md`, paso 2 (script) y paso 3 (ejecución).
- **Índice del ticket:** `docs/README_FCDVT-61.md`.
- **Base:** test `sgfinperds`, dueño `INTRANETTS` (app `UINTRANETTS`). Si R2 no trae filas en test, se corre el mismo script en **producción** con un usuario de lectura.
- **No crea ni modifica nada.** Por eso no hay `00_prechecks.sql`, `INSTALAR.sql` ni `99_rollback.sql`: `01` y `02` son de lectura. `sql-lint` avisa que faltan; es esperado. La única excepción es la sesión de prueba: `Form174` graba en test, y cada sesion tiene su `pe9_limpiar.sql` (solo test): `prueba_ecompay_s1/` y `prueba_ecompay_s2/`.

## Archivos

| Archivo | Qué hace |
|---|---|
| `01_traza_ecompay_y.sql` | Bloques R1 a R8, solo `SELECT`/`WITH`, ASCII, Oracle 10.2, sin `SET` ni `PROMPT`; corre igual en DBeaver y en SQL*Plus |
| `02_veredicto_app_o_data.sql` | **Veredicto: ¿aplicación o carga de datos?** Bloques V1 (¿la pantalla lee ECOMPAY? y pop_up de Form19Y), V2 (por terminal-día: suma de las Y, origen de las Y y veredicto), V3a (resumen por veredicto) y V3b (conclusión en una fila). Solo lectura, mismas reglas que el 01 |
| `prueba_ecompay_s1/` | **Sesión de prueba en test** (11-12-2026, local 5, T1 a T3): carga con `Form174` una Z y sus Y con ECOMPAY −1.769.800 (el valor del ticket) y se mira en `Form3` y `Form3Y`. Detalle en su `LEEME.md` |
| `prueba_ecompay_s2/` | **Sesion de prueba 2** (26-12-2026, local 5, T1 a T3): replica los tres escenarios de s1 con el mismo exe y ECOMPAY. Disponibilidad validada en test el 27-12-2026 con consultas de solo lectura; falta cargarla por Form174 y completar evidencia |
| `resultados/<test\|prod>_<aaaa-mm-dd>/` | Se crea al ejecutar: un CSV o Excel por bloque (`R1a.csv`, `R2.csv`, `V2.csv`, …) |

## ¿Aplicación o carga de datos? (14-12-2026)

Dos piezas que se complementan:

1. **La sesión `prueba_ecompay_s1/` es el experimento controlado.** Con el mismo exe, solo cambian los datos:
   - T1: la Y se carga con ECOMPAY;
   - T2: la Y se carga sin ECOMPAY, como en el ticket;
   - T3: dos Y que suman la Z.

   Si `Form3Y` muestra el monto en T1 y T3, y 0 en T2, la pantalla dibuja lo que está grabado en `VTA_FACOZZZ.REC_ECOMPAY`. Entonces el problema es **cómo llega la Y**, no el exe.
2. **`02_veredicto_app_o_data.sql` aplica esa regla a las Y reales.** V1 confirma que la pantalla alcanza la columna. V2 y V3 dicen de dónde vienen las Y que llegan sin ECOMPAY:
   - `INTERFAZ`: traen boletas e IVA;
   - `CARGA_MASIVA`: tienen la glosa de `Form174` en la termstaty;
   - `MANUAL_F8`: tienen el patrón de ceros de `Form19Y`.

   La conclusión de V3b sale de eso:

| V3b `conclusion` | Qué significa | Camino de HU-16.2 |
|---|---|---|
| `CARGA_DE_DATA` | Las Y llegan sin ECOMPAY desde la interfaz o el archivo; el exe muestra lo grabado | A (derivar a la interfaz) o B (completar en F8) |
| `APLICACION` (pantalla) | V1 `pantalla_lee_ecompay` = NO: la paint no deja leer la columna | C (exe) o D1 (`VTA_PAINT_Z`) |
| `APLICACION` (Form19Y) | La mayoría son Y manuales y el `pop_up` de ECOMPAY no deja grabarlo | D2 (`pop_up` / `Form19Y`) |
| `OPERATIVO` | Y manuales sin ECOMPAY aunque `Form19Y` lo permitía | Capacitación; sin cambio de código |
| `SIN_CASOS` | No hay Z con ECOMPAY en el periodo | Ampliar el periodo o correr en producción |

Orden recomendado:
1. La sesión en test, con su paso 6, que corre `02` sobre el 11-12-2026 para validar la lógica con datos conocidos.
2. `02` sobre el periodo real en test.
3. Si V3b da `SIN_CASOS`, `02` en producción.
4. Un caso con R4 y R5 de `01` para confirmar.

**Retest s2:** fecha 26-12-2026, local 5, terminales 1 a 3. La consulta en test del 27-12-2026 confirmo disponibilidad y prerrequisitos; repetir `pe0_prechecks.sql` inmediatamente antes de cargar. La carga con Form174, la evidencia de pantalla y la limpieza siguen pendientes.

## Cómo ejecutarlo

1. **Conectarse a test** (VPN Fortinet) como el dueño de las tablas `VTA_*` o con `UINTRANETTS`, que tiene los sinónimos.
2. **Correr R1a, R1b, R2, R3a y R3b** con el periodo por defecto, los últimos 24 meses. Para cambiarlo, editar `fdesde` y `fhasta` en los bloques marcados `-- EDITAR`: **R2, R3a, R3b y R7** tienen que tener el mismo periodo.
3. **Elegir uno o dos casos de R2**, de preferencia con clase `SIN_ECOMPAY_EN_Y`: un terminal-día con una sola Y y, si hay, otro con varias.
4. **Poner el caso** (fecha de venta, local y terminal) en los bloques `-- EDITAR` de **R4, R5 y R6**, y correrlos. Vienen con el caso de las capturas del ticket (08-04-2025, local 6, terminal 95), que probablemente solo existe en producción.
5. **Correr R7 y R8** (R8a a R8h).
6. **Exportar cada bloque** a `docs/sql/FCDVT-61-ecompay-y-faco/resultados/test_<aaaa-mm-dd>/R<n>.csv` y avisar. Si algún bloque da error (por ejemplo, falta de permiso sobre una vista `ALL_*`), anotar el mensaje y seguir con el resto.

Si R2 vuelve vacío en test, repetir todo en producción y guardar los resultados en `resultados/prod_<aaaa-mm-dd>/`.

## Qué responde cada bloque

| Bloque | Pregunta | Qué mirar |
|---|---|---|
| R1a | ¿Cómo está armada la pantalla Z/Y de FACO (`VTA_PAINT_Z`)? | Orden, columna (`vta_cmp_asoc`) y `pop_up` de la fila ECOMPAY |
| R1b | ¿El exe alcanza a leer la columna ECOMPAY? | `ecompay_se_lee` = SI. En test se espera 53 filas, 47 columnas y 6 sin columna. Si da NO (sobre todo en producción), apunta a H2 |
| R2 | ¿Qué terminal-días tienen ECOMPAY en la Z y cuánto suman sus Y? | `clase`: `SIN_ECOMPAY_EN_Y` es el reclamo; `IGUAL` indica que hay terminales donde sí llega |
| R3a, R3b | ¿Cuántos casos hay por clase y en qué locales? | Si son "algunas terminales" (DF-SCC, fila 34) o todos |
| R4 | En el caso elegido, ¿la Y trae ECOMPAY? ¿Cuadra venta contra pago? | `ecompay` y `dif_venta_pago` de cada Y; `sin_zzz`; marcas de origen (`vta_tipof8`, `vta_traspaso`, `vta_traspasado_por`, `vta_secuencia_srx`, `vta_fecha`) |
| R5 | ¿El monto quedó en otra columna de la Y? | Comparar en Excel cada columna de la Z con la suma de las Y |
| R6 | ¿Las Y están cerradas? ¿Las notas mencionan ECOMPAY? | `ter_estado` y `ter_notas` |
| R7 | ¿Las Y de esos días vienen de la interfaz o de F8 (`Form19Y` / carga masiva)? | `patron_f8` y `ecompay`, por tipo de registro |
| R8a–h | ¿Quién escribe en `VTA_FACOZZZ` / `VTA_FACOLIBVTA`? | Objetos, código que nombra `REC_ECOMPAY`, triggers, sinónimos, permisos de INSERT/UPDATE, jobs y DB links |

## Cómo se leen contra las hipótesis

| Hipótesis | Señal en los resultados | Camino en la spec 02 |
|---|---|---|
| **H1:** la Y llega de la interfaz sin ECOMPAY | R2 `SIN_ECOMPAY_EN_Y`; en R4 la Y tiene `ecompay` 0 y `dif_venta_pago` ≈ su ECOMPAY esperado; R7 `CON_VALORES` | A (derivar) o B (completar en F8) |
| **H2:** la Y tiene el monto y el exe no lo muestra | R4 con `ecompay` ≠ 0 en la Y, pero la pantalla `Form3Y` muestra 0; R1b `ecompay_se_lee` = NO | C (exe) |
| **H3:** el monto está en otra columna | R5: una columna de la Y suma lo que falta de ECOMPAY; o R1a con ECOMPAY apuntando a otra columna | A (interfaz) o D1 (`VTA_PAINT_Z`) |
| **H4:** la Y se ingresó a mano sin ECOMPAY | R7 `CEROS_COMO_F8` en las Y sin ECOMPAY; R1a con `pop_up` de ECOMPAY distinto de 0 y 3 | D2 (`pop_up` / `Form19Y`) |

Los hallazgos se escriben en `docs/Req-FCDVT-61-ecompay-y-faco/HALLAZGOS_ECOMPAY_Y.md` (paso 4 de la spec).

## Historial

- **14-12-2026:** v1 del script (R1 a R8), escrita offline con el clon `docs/ddl/` (columnas e índices verificados en test). Sin ejecutar.
- **14-12-2026 (tarde):**
  - `02_veredicto_app_o_data.sql` (V1 a V3b, solo lectura);
  - la sesión `prueba_ecompay_s1/`: CSV validado con `valida_formato_carga_yz.py`, con 3 grupos y 0 problemas; `pe0`, `pe2` y `pe9`, `LEEME.md`, el Excel de evidencia y el generador.

  `sql-lint`: 0 errores. Las columnas se verificaron en el clon y, para `VTA_FACOCARGA_YZ_*`, en `FCDVT-14-carga-masiva-yz-faco/02_tablas_carga_yz.sql`. Nada se ejecutó todavía.
- **27-12-2026:** se agrega `prueba_ecompay_s2/` para 26-12-2026 (local 5, terminales 1 a 3). Consulta de solo lectura en test: disponibilidad, packages, columna, paint y permiso 460 verificados. CSV validado; sin carga ni limpieza en la base.
