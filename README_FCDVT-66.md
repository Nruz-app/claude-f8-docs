# FCDVT-66 · Casilla Control Bancos 01/08 en Giros ACH (Falabella CO)

- **Ticket:** FCDVT-66, `[SCCFIN][F8] HU-18 · Casilla Control bancos 01/08 (Falabella CO)`, de la épica FSCC-13183 ("[SCCFIN] Mejoras Legado F8 y Control de Ventas").
- **Estado Jira:** Refining · FCDVT Sprint 5 · 3 SP · prioridad High.
- **Subtareas:**
  - FCDVT-67 (HU-18.1, "Seleccionar el tipo de cuenta en el certificado");
  - FCDVT-68 (HU-18.2, "Enviar la «Clave control bancos» a SAP").
- **Fuentes:** `Req-FCDVT-66-ach-control-bancos/`:
  - `FCDVT-66.doc` (export de Jira);
  - `image-20261126-175139.png` y `…175200.png` (pedido del negocio: casilla "Control bancos" con **01 Corriente** y **08 Ahorros**, junto a NIT y Región; debe llegar a SAP como "Clave control bancos");
  - `image-20261014-*.png` (división en historias hijas, flujo propuesto y BPMN del proceso actual).
- **Relacionada:** FCDVT-64 (HU-17, Cta Bancaria con escritura) toca la misma pantalla y el mismo tipo de certificado. `Form61.frm` lleva los dos tickets.
- **País:** solo FACO.
- **Pantalla:** Ingreso/Modificación de Certificados (`Form61`, archivo `FTEPROD/Form61.frm`), tipo **Giros ACH** (`Combo2.Text = "71"`).
- **Base:** columna nueva `VTA_FACOMOVDET.MOV_CONTROL_BANCOS`; registros nuevos en `VTA_FACOPARAM` (tipo 50219); `PKG_FACO_F8_INT_SAP` (`PRC_LOGDET_F8`). Scripts en `docs/sql/FCDVT-66-ach-control-bancos/`.
- **Sin** permiso nuevo.

Tesorería de Falabella Colombia necesita indicar en el Giro ACH si la cuenta del cliente es corriente (01) o de ahorros (08), para que SAP reciba la "Clave control bancos" y se agilice la contabilización de las devoluciones.

## Estado (16-12-2026)

- **Exe:** implementado en `FTEPROD/Form61.frm`. **Sin compilar ni probar.**
- **Respaldo:** `FTEPROD/Form61.frm.bak_FCDVT-66` (md5 `7313ab6b…`) es el estado con solo FCDVT-64. El original de producción sigue siendo `Form61.frm.bak_FCDVT-64` (`docs/Cambios/PROD/Form61.frm`, `1ccfcedb…`).
- **`docs/Cambios/`:** sincronizado:
  - `archivos/Form61.frm` (`1d337acc…`) y `diffs/Form61.frm.diff`, que ahora es FCDVT-64 + FCDVT-66 (+217 / −3);
  - README: párrafo del 16-12, fila 7 de §1, §2.10 y §3;
  - `MANIFIESTO.md5`.
  
  `cambios check` da OK. El `.frx` no cambia.
- **Base:** scripts escritos en `docs/sql/FCDVT-66-ach-control-bancos/`. **Sin ejecutar** en ningún ambiente.
- **Revisión:** revisé el cambio yo mismo; queda pendiente pasar el agente `f8-revisor` (`/f8-revisar FCDVT-66`).

## Criterios de aceptación (Jira)

1. **Tipo de cuenta seleccionado:** en un Giro ACH de Falabella Colombia, si el usuario elige 08 Ahorros y graba, se guarda 08.
2. **Campo obligatorio:** en un Giro ACH sin tipo de cuenta, al grabar el sistema pide el campo.
3. **Clave enviada a SAP:** en un certificado con Control bancos, al enviarlo a SAP, SAP recibe la "Clave control bancos".

| Criterio | Cómo lo cubre el cambio |
|---|---|
| 1 | `Combo16` lista "01 Corriente" / "08 Ahorros" desde `vta_facoparam` 50219. `AgregaMovCartaAviso71` y `ModificarMovCartaAvisoCo3` graban el código (`CodCtrlBancos()`) en `MOV_CONTROL_BANCOS` |
| 2 | La casilla aparece vacía y `Cmd_grabar_Click` (FACO + 71) rechaza el grabado sin selección: " seleccione (Control Bancos)". Vale para el alta y la modificación |
| 3 | `PKG_FACO_F8_INT_SAP.PRC_LOGDET_F8` (CRACH) lee `mov_control_bancos` y lo envía como `<ClaveControlBancos>` (tag **provisional**). Se instala con `INSTALAR_SAP.sql` cuando SAP confirme el tag |

## Análisis (código y clon, 16-12-2026)

- **Listas FACO de `Form61`:** cada una sale de `vta_facoparam` por rango de `vta_ccodtipo` (una fila por tipo):
  - bancos 50152–50174 (`Combo_6_Faco`);
  - NIT 50175–50183 (`Combo_8_Faco`);
  - Región 50184–50216 (`Combo_10_Faco`);
  - Cta Bancaria 50217–50218 (`Combo_12_Faco`).
  
  Perú usa en `vta_<pfx>param` un tipo con varios códigos (50217 cuentas, 50219 forma de pago). Para Control Bancos se eligió **un tipo nuevo con dos códigos** (decisión del usuario): `50219 / '01' / 'Corriente'` y `50219 / '08' / 'Ahorros'`. Otro tipo de cuenta se agrega con un insert, sin recompilar.
  - Ningún filtro de rango abierto en el exe ni en los packages del clon toma el 50219.
  - Que esté libre en cada ambiente lo confirma `00_prechecks` Q2b.
- **Grabado FACO 71:**
  - alta: `Cmd_grabar_Click` → `AgregaMovCartaAviso71` (columnas FACO + 71);
  - modificación: `ModificarMovCartaAvisoCo3` (solo FACO);
  - carga al modificar: `DetalleMovCartaAviso`, campos 0–27 en FACO; Perú usa 28–30 en su propia rama.
  
  Al modificar, `DetalleMovCartaAviso` → `Combo1_Click` → `HabilitaSegunPago("71")` carga las listas antes de asignar los valores.
- **Tabla:** `VTA_FACOMOVDET` no tiene una columna para esto. Se agrega `MOV_CONTROL_BANCOS VARCHAR2(15)` (el largo de `vta_ccodigo`), nullable.
  - Es seguro: ningún INSERT sin lista de columnas ni `select *` hacia la tabla, ni en el exe ni en los packages.
  - En Oracle 10.2 el `ALTER TABLE` invalida los dependientes (`PKG_FACO_F8_INT_SAP`, `PKG_F8_FACO_CIERRE_TER_PM_AP`): el `01` los recompila.
- **SAP:** `PKG_FACO_F8_INT_SAP.PRC_LOGDET_F8` arma el `<Item>` del XML. En el movimiento `CRACH` lee el Giro ACH **directo de `vta_facomovdet`** (`MOV_NUMNC = 71 AND MOV_LLAVE_SAP = A_TIPOGROUP_SAP`).
  - Por eso **no hace falta** el "nuevo campo" de `VTA_ENVIOCONTAB_FACO` que nombra el requerimiento, y `Form159` (Envío Contable) no cambia.
  - `PRC_LOGDET_F8` solo hace SELECT y nadie lo llama dentro del package: lo invoca la integración.
- **Body del package:** el clon solo tiene el de **desa** (test no trae bodies; producción no está en el clon).
  - El body tiene literales no ASCII en `COLUMNA_REEMPLAZAR`, entre ellos un U+009F: la base es WE8ISO8859P1. Por eso el `03` va en ISO-8859-1 y no en ASCII.
  - Junto al `03` va un parche ASCII (`03_parche_PRC_LOGDET_F8.diff`) para aplicarlo sobre el body real del ambiente.
- **Otros países:** Perú y sus empresas (`PER`, `FAOR`, `HTPE`, `MAPE`, `MPAM`, `SPOR`) también usan el tipo 71. Para ellos los controles nuevos quedan ocultos y el SQL nuevo está en ramas FACO.

## Decisiones

| Fecha | Decisión | Quién |
|---|---|---|
| 16-12-2026 | Las opciones se crean como registros nuevos en `vta_facoparam` | Usuario |
| 16-12-2026 | Un tipo nuevo con 2 códigos (50219: `'01'` Corriente, `'08'` Ahorros), no un tipo por opción | Usuario |
| 16-12-2026 | Alcance: HU-18.1 (pantalla, columna, parámetros) **y** HU-18.2 (package SAP) | Usuario |
| 16-12-2026 | Tag XML provisional `ClaveControlBancos`, al final del `<Item>` (después de `PersonaFisica`), hasta que SAP lo confirme | Usuario (propuesto por Claude) |
| 16-12-2026 | En un alta la casilla aparece **vacía** y es **obligatoria** | Usuario |
| 16-12-2026 | Controles nuevos (`Combo16` + `Label_ctrl_bancos`) en lugar de reutilizar los de "Forma Pago" de Perú, para no tocar su flujo | Claude |
| 16-12-2026 | Se muestra "01 Corriente" en un solo combo, como la captura; el código va en un arreglo paralelo (`mCodCtrlBancos`) | Claude |
| 16-12-2026 | El package va en un instalador aparte (`INSTALAR_SAP.sql`), para no enviar el tag antes de que SAP lo reciba | Claude |
| 16-12-2026 | La columna nueva en `VTA_FACOMOVDET` sí va a producción: la pide el requerimiento. Es una excepción a la regla de no tocar producción, que se aplica a las homologaciones | Usuario (al elegir el alcance) |

## Cambios en `FTEPROD/Form61.frm` (marca `xintec-nruz 16-12-2026 FCDVT-66`)

| Dónde | Qué hace |
|---|---|
| Diseño, dentro de `Frame2` | `Combo16` (`Style 2`, Left 7440, Top 1080, Width 1695, TabIndex 72) y `Label_ctrl_bancos` ("Control Bancos", Left 6000, Top 1200, TabIndex 73), invisibles. En diseño coinciden con "Forma Pago" de Perú, que nunca se ve en FACO |
| Declaraciones | `Private mCodCtrlBancos() As String` |
| `Combo_16_Faco` (nueva) | Lee `vta_facoparam` tipo 50219 ordenado por código; agrega `cod & " " & glosa` y guarda el código. Error → `SystemMsg` + `frmLogOraError` |
| `CodCtrlBancos()` (nueva) | Código elegido, o "" sin selección |
| `SelCtrlBancos(cod)` (nueva) | Deja elegido el código; si viene vacío o no está, queda sin selección (sin error 383) |
| `HabilitaSegunPago` | Al inicio oculta los dos controles (todos los tipos); en el caso "71" de FACO los muestra, llama a `Combo_16_Faco` y deja `ListIndex = -1` |
| `limpiarObjetos71` | Oculta los controles y deja `ListIndex = -1` |
| `Cmd_grabar_Click` | FACO + "71": sin selección, " seleccione (Control Bancos)" + `SetFocus` + `Exit Sub` (dentro del bloque de validación de FCDVT-64) |
| `AgregaMovCartaAviso71` | `mov_control_bancos` en las columnas y `CodCtrlBancos()` en los valores del bloque FACO + 71 |
| `ModificarMovCartaAvisoCo3` | `m.mov_control_bancos = CodCtrlBancos()` |
| `DetalleMovCartaAviso` | En FACO agrega `trim(m.mov_control_bancos)` como campo 28 y lo deja elegido con `SelCtrlBancos`, antes de asignar la región |

Diff: `docs/Cambios/diffs/Form61.frm.diff` (contra producción, FCDVT-64 + FCDVT-66). Solo FCDVT-66: comparar `FTEPROD/Form61.frm.bak_FCDVT-66` con `FTEPROD/Form61.frm` (+141 líneas).

## Scripts (`docs/sql/FCDVT-66-ach-control-bancos/`, detalle en su `00_LEEME.md`)

| Archivo | Qué hace |
|---|---|
| `00_prechecks.sql` | Solo lectura. Columna, tipo 50219 libre, **veredicto sobre el body del package** (Q3), charset, Giros ACH por estado |
| `INSTALAR.sql` | `01` columna + recompilación de dependientes; `02` filas 50219. **Antes del exe** |
| `INSTALAR_SAP.sql` | `03` body de `PKG_FACO_F8_INT_SAP` con `<ClaveControlBancos>`. Cuando SAP confirme el tag y Q3 dé IGUAL |
| `03_parche_PRC_LOGDET_F8.diff` | Los 4 bloques del package (+17/−3), para aplicarlos a mano si Q3 da DISTINTO |
| `10_pruebas.sql` | Solo lectura: opciones, Giros ACH con su Control Bancos y XML de un envío CRACH |
| `99_rollback.sql` | Por partes: body anterior, filas 50219, columna |

## Pendientes

1. **SAP:** confirmar el nombre y la posición del tag (hoy `ClaveControlBancos`, al final del `<Item>`). Preguntar también si los demás movimientos (`CRGT`, `CRCA`…) deben llevarlo vacío. Si cambia, ajustar el `03` y el `.diff` (marca `FCDVT-66`).
2. **Antes de instalar**, en test y en producción: `00_prechecks.sql`.
   - Q2b: el tipo 50219 está libre. Además muestra el contenido de 50217–50218, el pendiente de FCDVT-64.
   - Q3: veredicto sobre el body.
   - Q5: charset.
3. Respaldar el body vigente de `PKG_FACO_F8_INT_SAP` en cada ambiente antes del `03`: es su rollback real.
4. Pasar `f8-revisor` (`/f8-revisar FCDVT-66`).
5. Compilar y probar en test con un usuario FACO (lista en `docs/Cambios/README.md` §2.10).
6. Subir `Gversion` cuando se arme la entrega (`docs/Cambios/README.md` §3).

## Cómo retomar

- Ver el cambio: `python -I .claude/tools/f8.py ver FTEPROD/Form61.frm --proc Combo_16_Faco` (o `--proc HabilitaSegunPago`, `--proc DetalleMovCartaAviso`, `--proc Cmd_grabar_Click`).
- Buscar todas las referencias: `python -I .claude/tools/f8.py buscar 'Combo16|CtrlBancos|ctrl_bancos|mov_control_bancos'`.
- Si se vuelve a editar `Form61.frm`:
  1. `python -I .claude/tools/f8.py editar FTEPROD/Form61.frm --ticket FCDVT-66 …` (conserva el respaldo existente);
  2. `cambios sync Form61.frm --nota "…"`;
  3. actualizar §2.10 del README de Cambios;
  4. `cambios manifiesto` y `cambios check`.
- Si cambia el package: regenerarlo desde `anterior/PKG_FACO_F8_INT_SAP_body_desa_2026-10-26.sql` (ISO-8859-1, CRLF) sin convertirlo a UTF-8 ni a ASCII, y rehacer el `.diff`.

## Historial

| Fecha | Hito |
|---|---|
| 16-12-2026 | Análisis, decisiones del usuario, implementación en `Form61.frm`, scripts `docs/sql/FCDVT-66-ach-control-bancos/` y sincronización de `docs/Cambios/` |
| 16-12-2026 | Pedido del usuario: en el `03` cada cambio de `PRC_LOGDET_F8` queda entre `-- INI` / `-- FIN xintec-nruz 16-12-2026 FCDVT-66`, con la línea anterior comentada (`-- antes:`). Bloques del archivo: 5759–5761 (variable), 5789–5800 (SELECT … INTO), 5819–5821 (ELSE) y 5859–5863 (XML) |
