# FCDVT-66 · Control Bancos 01/08 en Giros ACH (Falabella Colombia)

Scripts de base de FCDVT-66 (HU-18): la casilla **"Control Bancos"** del Giro ACH (`Form61`, tipo 71, solo `FACO`), con **01 Corriente / 08 Ahorros**. Se graba en `VTA_FACOMOVDET` (HU-18.1) y se envía a SAP como "Clave control bancos" (HU-18.2). Índice del requerimiento: `docs/README_FCDVT-66.md`.

Sin prefijo de esquema: se ejecutan conectado como el dueño de las tablas `VTA_*`. Compatibles con Oracle 10.2.

## Archivos y orden

| Paso | Archivo | Qué hace | Cuándo |
|---|---|---|---|
| 00 | `00_prechecks.sql` | Solo lectura. Q1: la columna aún no existe. Q2b: el tipo 50219 de `VTA_FACOPARAM` está libre. **Q3: veredicto sobre si el body de `PKG_FACO_F8_INT_SAP` del ambiente es igual al del clon.** Q5: juego de caracteres. Q6: Giros ACH por estado de envío | En cada ambiente, antes de instalar |
| 01 | `01_alter_vta_facomovdet.sql` | Agrega `MOV_CONTROL_BANCOS VARCHAR2(15)` (nullable, idempotente) y recompila los objetos que dependen de `VTA_FACOMOVDET` y quedaron INVALID (Oracle 10.2 los invalida al agregar la columna) | `INSTALAR.sql` |
| 02 | `02_param_control_bancos.sql` | Inserta `(50219,'01','Corriente')` y `(50219,'08','Ahorros')` en `VTA_FACOPARAM` (idempotente). Falla con ORA-20066 si el tipo 50219 ya se usa con otros códigos | `INSTALAR.sql` |
| 03 | `03_pkg_faco_f8_int_sap_body.sql` | Body completo de `PKG_FACO_F8_INT_SAP` (clon de desa) con el cambio en `PRC_LOGDET_F8`, rama `CRACH`: lee `mov_control_bancos` y agrega `<ClaveControlBancos>` al final del `<Item>` | `INSTALAR_SAP.sql`, cuando SAP confirme el tag |
| 03 (alternativa) | `03_parche_PRC_LOGDET_F8.diff` | Los mismos 4 bloques (+17/−3, cada uno entre `-- INI xintec-nruz 16-12-2026 FCDVT-66` y `-- FIN …`, con la línea anterior comentada como `-- antes:`) como diff, para aplicarlos **a mano** sobre el body del ambiente cuando Q3 dé DISTINTO (en producción, lo más probable) | En lugar del `03` |
| — | `INSTALAR.sql` | Parte 1 (HU-18.1): `@01` y `@02`. **Antes de publicar el exe nuevo** | |
| — | `INSTALAR_SAP.sql` | Parte 2 (HU-18.2): `@03`, con verificación de `user_errors` | |
| 10 | `10_pruebas.sql` | Solo lectura. P1: opciones. P2: Giros ACH de los últimos 7 días con su Control Bancos. P3: envíos CRACH. P4: imprime el XML que arma `PRC_LOGDET_F8` para un GUID (bloque `-- EDITAR`; el procedimiento solo hace SELECT) | Después de probar con el exe |
| 99 | `99_rollback.sql` | Por partes: 1) body anterior; 2) borrar las filas 50219; 3) `DROP COLUMN` (pierde los 01/08 grabados) | Si hay que volver atrás |
| — | `anterior/PKG_FACO_F8_INT_SAP_body_desa_2026-10-26.sql` | Body del clon sin el cambio. Sirve de base del diff y del rollback **solo** en un ambiente igual al clon. No se ejecuta en la instalación | |

## Dependencias y orden de despliegue

1. `00_prechecks.sql` en el ambiente.
2. `INSTALAR.sql` (columna + parámetros). **El exe nuevo necesita los dos**: sin la columna, el alta, la modificación y la consulta de un Giro ACH de Colombia dan ORA-00904; sin las filas 50219, la lista sale vacía y Grabar no deja continuar.
3. Publicar el exe (`docs/Cambios/`, `Form61.frm`).
4. Cuando **SAP confirme** el nombre y la posición del tag (hoy `ClaveControlBancos` es provisional, al final del `<Item>`): `INSTALAR_SAP.sql`, o el parche a mano. Si la interfaz de SAP valida el XML contra un esquema que no conoce el tag, los envíos CRACH podrían rechazarse. Por eso va aparte.

## Por qué el `03` no es ASCII

La regla de la carpeta es `.sql` en ASCII, pero el body de `PKG_FACO_F8_INT_SAP` tiene literales con tildes y símbolos en `COLUMNA_REEMPLAZAR` (líneas 80 a 125, aprox.). Uno de ellos es un U+009F, que delata una base **WE8ISO8859P1**. Pasarlos a ASCII cambiaría lo que limpia esa función.

- Por eso `03_…sql` y `anterior/…sql` van en **ISO-8859-1**, byte a byte iguales al clon (salvo el cambio).
- **SQL\*Plus:** `set NLS_LANG=AMERICAN_AMERICA.WE8ISO8859P1` antes de ejecutar. Confirmar el juego de caracteres con Q5.
- **DBeaver:** abrir el archivo con codificación ISO-8859-1.
- `f8.py sql-lint` marca esos dos archivos con error de "no ASCII". Es esperado.

El parche `03_parche_PRC_LOGDET_F8.diff` sí es ASCII: las líneas que toca no tienen tildes.

## Body de producción

El clon solo tiene el body de **desa** (test no trae bodies y producción no está en el clon). Antes de instalar el `03` en un ambiente:

- Q3 de `00_prechecks.sql` compara la cantidad de líneas (6760), el largo (429077 a 429079 caracteres) y 6 líneas de referencia de `PRC_LOGDET_F8`.
- **IGUAL** → se puede usar `INSTALAR_SAP.sql`.
- **DISTINTO** → no usar el `03`. Respaldar el body del ambiente (Toad/DBeaver/SQL Developer: "Save source" de `PKG_FACO_F8_INT_SAP` body) y aplicarle los 4 bloques del `.diff`:
  1. variable `CTRL_BANCOS VARCHAR2(15)`;
  2. `t.mov_control_bancos` / `CTRL_BANCOS` en el `SELECT … INTO` del CRACH;
  3. `CTRL_BANCOS := ''` en la rama `ELSE` (`Tipogroup = '0'`);
  4. `XMLElement("ClaveControlBancos",CTRL_BANCOS)` después de `PersonaFisica`.
  
  Después, compilar.
- En los dos casos, **guardar el body vigente antes de instalar**: es el rollback real de ese ambiente.

## Notas

- `VTA_ENVIOCONTAB_FACO` **no cambia**, aunque el requerimiento la nombra: `PRC_LOGDET_F8` lee el Giro ACH directo de `VTA_FACOMOVDET` por `MOV_LLAVE_SAP = A_TIPOGROUP_SAP`. `Form159` tampoco cambia.
- Los Giros ACH creados antes del cambio quedan con `MOV_CONTROL_BANCOS` nulo. Si se envían sin modificarlos, el tag va vacío. Al modificarlos en `Form61`, el campo se exige.
- El número 50219 está en dos lugares: `02_param_control_bancos.sql` (bloque `-- EDITAR`) y `Form61.Combo_16_Faco`. Si Q2b lo muestra ocupado, cambiar los dos.

## Estado

| Fecha | Hito |
|---|---|
| 16-12-2026 | Scripts escritos. **Sin ejecutar** en ningún ambiente |
| 16-12-2026 | En el `03` cada cambio queda entre `-- INI` / `-- FIN xintec-nruz 16-12-2026 FCDVT-66` y la línea reemplazada se deja comentada (`-- antes:`). Bloques en el archivo: 5759–5761, 5789–5800, 5819–5821 y 5859–5863 (en el editor de la base: 5740–5742, 5770–5781, 5800–5802 y 5840–5844) |
