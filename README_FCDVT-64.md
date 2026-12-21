# FCDVT-64 · Cta Bancaria: de selección a ingreso numérico (Falabella CO)

- **Ticket:** FCDVT-64, `[SCCFIN][F8] HU-17 · Cta Bancaria: de selección a ingreso numérico (Falabella CO)`, de la épica FSCC-13183 ("[SCCFIN] Mejoras Legado F8 y Control de Ventas").
- **Estado Jira:** Refining · FCDVT Sprint 5 · 2 SP · prioridad High.
- **Subtarea:** FCDVT-65 (HU-17.1, "Ingresar la cuenta bancaria como número de hasta 20 dígitos").
- **Fuentes:** `Req-FCDVT-64-ach-cta-bancaria/`:
  - `FCDVT-64.doc` (export de Jira);
  - `image-20261126-174630.png` (pedido del negocio: "Giro ACH: … ingreso de números para cuenta bancaria según la longitud numérica del banco, cuenta corriente o ahorros (20 caracteres)", referencia `CRACH`, cuenta SAP 2021410148);
  - `image-20261014-013116.png` (flujo propuesto);
  - dos BPMN del proceso actual.
- **Relacionada:** FCDVT-66 (HU-18, "Casilla Control bancos 01/08"), en la misma pantalla. Ver "Relación con FCDVT-66".
- **País:** solo FACO.
- **Pantalla:** Ingreso/Modificación de Certificados (`Form61`, archivo `FTEPROD/Form61.frm`), tipo de certificado **Giros ACH** (`Combo2.Text = "71"`).
- **Sin** permiso, package ni scripts de base.

Tesorería de Falabella Colombia necesita ingresar el número de cuenta bancaria del cliente en vez de elegirlo de una lista. Así el envío a SAP no lleva un código y no hay que reversar asientos de las devoluciones.

## Estado (15-12-2026)

- **Exe:** implementado en `FTEPROD/Form61.frm`. **Sin compilar ni probar.**
- **Respaldo:** `FTEPROD/Form61.frm.bak_FCDVT-64`, igual al fuente anterior (md5 `1ccfcedb…`), que es el de producción.
- **`docs/Cambios/`:** sincronizado:
  - `archivos/Form61.frm`, `PROD/Form61.frm`, `diffs/Form61.frm.diff` (+76 / −3);
  - README §1 (fila 7), §2.9 y §3;
  - `MANIFIESTO.md5`.
  
  `cambios check` da OK. El `.frx` no cambia.
- **Base:** sin cambios.
- **Revisión:** revisé el diff yo mismo; queda pendiente pasar el agente `f8-revisor` (`/f8-revisar`).
- **Estado congelado:** `docs/MANIFIESTO_FCDVT-64.md5` y `docs/respaldos/FCDVT-64_2026-12-15_cta-bancaria-escritura.zip`.

## Criterios de aceptación (Jira)

1. **Cuenta ingresada como número:** en un Giro ACH nuevo de Falabella Colombia, una cuenta válida de 12 dígitos se graba y se envía a SAP.
2. **Valor inválido:** un valor con letras o con más de 20 dígitos se rechaza al grabar.
3. **Modificación de un certificado:** en un certificado existente, al modificar la cuenta queda actualizada.

| Criterio | Cómo lo cubre el cambio |
|---|---|
| 1 | Se escribe en `Combo12` y se graba con `AgregaMovCartaAviso71` (sin cambios) en `MOV_CTA_BCO`. `PKG_FACO_F8_INT_SAP` lo envía como `<CuentaBancaria>` |
| 2 | `Combo12_KeyPress` no deja escribir letras ni pasar de 20. La validación de `Cmd_grabar_Click` rechaza lo pegado, lo no numérico, lo de más de 20 caracteres y la cuenta vacía |
| 3 | `DetalleMovCartaAviso` carga la cuenta grabada (con `Style 0`, aunque no esté en la lista) y `ModificarMovCartaAvisoCo3` (sin cambios) la actualiza |

## Análisis (código y clon, 15-12-2026)

- **Control:** "Cta Bancaria" es `Combo12`, que era `Style 2` (solo selección). Para FACO lo llena `Combo_12_Faco` con los `vta_ccodigo` de `vta_facoparam` tipos 50217–50218, y `HabilitaSegunPago` (caso "71") dejaba elegido el primero (`ListIndex = 0`; en la captura, "01").
  - En la misma posición hay un `TextBox` `Text_ctacte_co`, oculto y sin uso: fue el diseño original, antes de pasar a lista. No se usa porque se pierde la lista.
- **Grabado:** el valor de `Trim(Combo12.Text)` se graba en `VTA_FACOMOVDET.MOV_CTA_BCO` (`VARCHAR2(30)`).
  - Alta: `Cmd_grabar_Click` → `AgregaMovCartaAviso71`.
  - Modificación: `ModificarMovCartaAvisoCo3`.
  - Carga al modificar: `DetalleMovCartaAviso`, campo 23.
- **SAP:** `PKG_FACO_F8_INT_SAP` (movimiento `CRACH`) lee `t.mov_cta_bco` en `CTA_BANCO VARCHAR2(20)` y lo envía como `<CuentaBancaria>`, sin cruzarlo con parámetros. Por eso:
  - el código elegido de la lista ("01") llegaba a SAP como si fuera la cuenta;
  - el tope de 20 dígitos del requerimiento coincide con esa variable: con más de 20, el package fallaría con ORA-06502.
  
  El body revisado es el de desa (`docs/ddl/desa_2026-10-26`); test no tiene bodies en el clon.
- **Otros países:** `MOV_CTA_BCO` solo lo usa `Form61` en el exe. Perú y sus empresas (`PER`, `FAOR`, `HTPE`, `MAPE`, `MPAM`, `SPOR`) también ven `Combo12` en el tipo 71 (`AgregaMovCartaAviso71per`, `ModificarMovCartaAvisoPe`). Para ellos el campo sigue siendo solo selección.
- **Sin cambios:** Form159 (Envío Contable), `VTA_ENVIOCONTAB_FACO` y los packages.
- **Error que había en la modificación:** con `Style 2`, `Combo12.Text = <valor que no está en la lista>` da el error 383. `DetalleMovCartaAviso` salía entonces por `oraerror:` sin cargar el N° de identificación, la clave de banco, el NIT ni la región.
- **Qué permite VB6:** el `ComboBox` no tiene `AutoComplete` ni `MaxLength`.
  - Con `Style 0 'Dropdown Combo` se tiene lista + escritura, y lo escrito queda en `Combo12.Text`.
  - El autocompletado se programa en `KeyPress`, sin API.

## Relación con FCDVT-66 (HU-18)

FCDVT-66 llegó en el mismo commit que este ticket (`efe3ed9`, 14-12-2026). Pide agregar en Giros ACH de Colombia un campo **"Control Bancos"** con **01 Corriente / 08 Ahorros**, obligatorio, que se envía a SAP como "Clave control bancos". Las capturas `Req-FCDVT-66-ach-control-bancos/image-20261126-175139.png` y `…175200.png` lo muestran junto a NIT y Región, mientras "Cta Bancaria" sigue mostrando "01".

- **Implicancia:** es muy probable que la lista actual de "Cta Bancaria" (`vta_facoparam` 50217–50218, "01"…) sea en realidad ese **tipo de cuenta**. Cuando exista "Control Bancos", mantener esa lista en Cta Bancaria tiene poco sentido.
- **Para decidir con FCDVT-66:**
  - confirmar el contenido de la lista con la consulta de "Pendientes";
  - si son 01/08, evaluar si Cta Bancaria queda solo como texto (sin lista) y "Control Bancos" usa esos códigos.
  
  Hoy se respeta la decisión del usuario de mantener la lista.

**Resuelto el 16-12-2026 (FCDVT-66):** Control Bancos es una casilla aparte (`Combo16`) con un tipo nuevo de `vta_facoparam`, **50219** (`'01'` Corriente, `'08'` Ahorros), y se graba en `MOV_CONTROL_BANCOS`. La lista de Cta Bancaria (50217–50218) **no cambia**. `docs/sql/FCDVT-66-ach-control-bancos/00_prechecks.sql` Q2b muestra el contenido de 50217–50218, que cubre el pendiente 1. `Form61.frm` lleva los dos tickets; ver `README_FCDVT-66.md`.

## Decisiones

| Fecha | Decisión | Quién |
|---|---|---|
| 15-12-2026 | Se cambia el mismo `Combo12` (`Style 0`); el valor sigue en `Combo12.Text` para no tocar el grabado | Usuario |
| 15-12-2026 | Solo Colombia: en los demás países sigue siendo solo selección (se bloquea el teclado) | Usuario |
| 15-12-2026 | Un Giro ACH nuevo en FACO empieza con la cuenta **vacía** (antes, el primer ítem de la lista) | Usuario |
| 15-12-2026 | Con **autocompletado** contra la lista | Usuario |
| 15-12-2026 | La cuenta es **obligatoria**: si está vacía, Grabar la rechaza | Usuario |
| 15-12-2026 | Sin largo mínimo: con el mínimo, elegir un código corto de la lista dejaría de funcionar | Claude (de la tabla del negocio: "hasta 20") |

## Cambios en `FTEPROD/Form61.frm` (marca `xintec-nruz 15-12-2026 FCDVT-64`)

| Dónde | Qué hace |
|---|---|
| Diseño de `Combo12` | `Style = 2 'Dropdown List` → `Style = 0 'Dropdown Combo` |
| `HabilitaSegunPago`, caso "71" | En FACO `ListIndex = -1` y `Text = ""`; en los demás países, `ListIndex = 0` como antes (la línea anterior queda comentada) |
| `Combo12_KeyPress` (nuevo) | En FACO acepta dígitos, Backspace y Ctrl+C/X/V, hasta 20, y autocompleta con el primer ítem que empieza con lo escrito (el resto queda seleccionado). En los demás países, `KeyAscii = 0` |
| `Combo12_KeyDown` (nuevo) | Fuera de FACO anula Supr y Shift+Insert |
| `Cmd_grabar_Click` | FACO + "71": vacía → " ingrese (cuenta bancaria)"; algo que no es dígito o más de 20 → " La Cta Bancaria debe ser numérica, de hasta 20 dígitos". Va antes de `Select Case SobreMOD$`, así que cubre el alta y la modificación |
| `DetalleMovCartaAviso` | `Combo12.Text = "" & Fields(23)`, para que un nulo no corte la carga |

Diff: `docs/Cambios/diffs/Form61.frm.diff` (+76 / −3). El `.frx` no cambia: `Combo12` no tiene `List` en el `.frx`.

**Límite conocido:** fuera de FACO, con clic derecho → Pegar se puede pegar texto en `Combo12`. No hay validación nueva para esos países.

## Pendientes

1. **Antes de probar**, revisar qué hay en la lista (solo lectura; la ejecuta el usuario):
   `select vta_ccodtipo, vta_ccodigo, vta_xglosa from vta_facoparam where vta_ccodtipo between 50217 and 50218 order by 1, 2`.
   Un código no numérico se rechazaría al grabar. Si son 01/08, ver "Relación con FCDVT-66".
2. Pasar `f8-revisor` sobre el cambio (`/f8-revisar FCDVT-64`).
3. Compilar y probar en test con un usuario FACO. Los puntos están en `docs/Cambios/README.md` §2.9:
   - vacío;
   - 12 dígitos;
   - letras;
   - más de 20;
   - selección de la lista;
   - autocompletado;
   - modificación;
   - XML de `CRACH` en Form159;
   - regresión en Perú.
4. Subir `Gversion` cuando se arme la entrega (`docs/Cambios/README.md` §3; el original de producción de `Módulo1.bas` ya está en `Cambios/PROD/`).
5. Coordinar con FCDVT-66 antes de pasar a producción: los dos tocan `Form61` en Giros ACH de Colombia.

## Cómo retomar

- Ver el cambio: `python -I .claude/tools/f8.py ver FTEPROD/Form61.frm --proc Combo12_KeyPress` (o `--proc Cmd_grabar_Click`, `--proc HabilitaSegunPago`).
- Comparar con el original: `docs/Cambios/diffs/Form61.frm.diff`.
- Verificar el estado congelado (desde `D:\Fala\F8`, Git Bash): `grep -v '^#' docs/MANIFIESTO_FCDVT-64.md5 | md5sum -c`.
- Si se vuelve a editar `Form61.frm`:
  1. `python -I .claude/tools/f8.py editar FTEPROD/Form61.frm --ticket FCDVT-64 …` (conserva el respaldo existente);
  2. `cambios sync Form61.frm --nota "…"`;
  3. actualizar §2.9 del README de Cambios;
  4. `cambios manifiesto` y `cambios check`.
- Traspaso de la sesión: `docs/SESION_2026-12-15.md`.

## Historial

| Fecha | Hito |
|---|---|
| 15-12-2026 | Análisis, decisiones del usuario, implementación en `Form61.frm` y sincronización de `docs/Cambios/` |
| 15-12-2026 | Se detecta la relación con FCDVT-66 (Control Bancos 01/08) |
| 15-12-2026 | Estado congelado: `MANIFIESTO_FCDVT-64.md5` y `respaldos/FCDVT-64_2026-12-15_cta-bancaria-escritura.zip` |
| 16-12-2026 | FCDVT-66 se implementa sobre este cambio en `Form61.frm` (respaldo `Form61.frm.bak_FCDVT-66` = estado de FCDVT-64). El manifiesto de FCDVT-64 ya no coincide con `FTEPROD/Form61.frm` |
