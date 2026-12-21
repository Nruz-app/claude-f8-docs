# Requerimientos de F8 Automático

Índice de los requerimientos vigentes. El detalle de cada uno (estado, artefactos, decisiones, datos verificados en la base, fechas de instalación, pendientes y cómo retomar) está en su `README_<ticket>.md`; esta lista solo dice de qué trata cada ticket y dónde mirar.

## Vigentes

- FSCC-12901: compensación DI y cierre automático en Colombia;
- FSCC-12948: rematch automático de la depositaria Prosegur (`CLAUDE.md` §4.8);
- FCDVT-56 (HU-14.2): cierre automático de los terminales FACO activos sin venta;
- FCDVT-14: carga masiva de cierres Z/Y desde CSV (`Form174`);
- FCDVT-10 (HU-03): la misma carga para Tottus Chile (`SFCL`), con packages `_SFCL` propios y, desde el 19-11-2026, las mismas reglas que FCDVT-14 (solo cambian los campos de concepto);
- FCDVT-1: la misma carga para Falabella Chile (`CHI`), solo cierres Z (`Form174`, packages `PKG_F8_*_MASIVA_Z`); no tiene `README_` propio, el análisis está en `docs/Req-FCDVT-1-carga-masiva-z-chi/`; desde el 15-12-2026 (v2) usa el `VTA_PAINT_Z` CHI de producción (84 conceptos, 93 columnas) y `sql/FCDVT-1-carga-masiva-z-chi/00_homologa_paint_z.sql` deja test igual a producción (corrige el error 13 de `Form19` en test);
- FCDVT-259 (HU02-EXT): exportar a CSV los cierres Y y Z en el formato de la plantilla de carga (`Form176`, FACO, permiso 461, submenú `EXPYZ` del botón Y, `PKG_F8_EXPORTA_MASIVA_YZ`);
- FCDVT-287 (HU04-EXT): la misma exportación para Tottus Chile (`SFCL`, permiso 461, `PKG_F8_EXPORTA_MASIVA_YZ_SFCL`);
- FCDVT-285 (HU03-EXT): la exportación para Falabella Chile, solo Z (`CHI`, permiso 463, submenú `EXPZ` del botón Z, `PKG_F8_EXPORTA_MASIVA_Z`). Además agregó `INGZ` como **primer** `ButtonMenu` del botón Z, lo que desplazó `ZLV`, `INGZMA` y `EXPZ` a los índices 2–4;
- FCDVT-27 (HU-08): cambiar la fecha contable de las compensaciones en estado POR ENVIAR o CON ERROR EN SAP antes del envío (`Form159`, perfiles 9 y −14, `PKG_F8_CAMBIA_FECHA_CONTABLE`);
- FCDVT-32 (HU-09): lo mismo para Falabella Colombia (`FACO`), en todas las operaciones. En la 22 cambia `N_IDPAREO` ("Fech Con.") y `D_FECHA_CONTABLE` ("Fech Envío"), y además habilita el reenvío de la 22 en CON ERROR EN SAP (`Form159`, `PKG_F8_CAMBIA_FEC_CONT_FACO`, tabla `VTA_FACOCAMBIO_FECHA_CONTABLE`);
- FCDVT-288: despliegue en producción (sin desarrollo nuevo) de la carga masiva Y/Z (FCDVT-14) y la exportación a CSV (FCDVT-259) de Colombia. Su inventario cubre los 13 objetos por país de FACO, CHI y SFCL (39 en total) con el script de origen de cada uno: `docs/Req-FCDVT-288-despliegue-inventario/FCDVT-288_inventario_objetos_por_pais.xlsx`, que se regenera con `genera_inventario_objetos.py` (valida los nombres contra los `.sql`). No tiene carpeta en `docs/sql/`: reutiliza los scripts de los tickets de origen;
- FCDVT-61 (HU-16): ECOMPAY no queda en la Y de Falabella Colombia (`FACO`, `Form3Y`). Está en investigación (HU-16.1, FCDVT-62): el exe muestra igual la Z y la Y, y la causa probable es que la Y llega sin `VTA_FACOZZZ.REC_ECOMPAY`. Specs en `docs/specs/FCDVT-61/` (no están en disco al 14-12). En `docs/sql/FCDVT-61-ecompay-y-faco/` hay dos scripts de solo lectura: la traza (`01`) y el veredicto aplicación/datos (`02`). También está la sesión de prueba `prueba_ecompay_s1/` (test, 11-12-2026), que carga ECOMPAY con `Form174`. Por ahora no tiene permiso ni package;
- FCDVT-64 (HU-17, subtarea FCDVT-65): en Giros ACH de Falabella Colombia (`FACO`), la "Cta Bancaria" de Ingreso/Modificación de Certificados (`Form61`, `Combo12`) pasa de solo selección a lista + escritura: solo dígitos, hasta 20 (el tope de `CTA_BANCO` en `PKG_FACO_F8_INT_SAP`), con autocompletado; aparece vacía y es obligatoria. Se graba en `VTA_FACOMOVDET.MOV_CTA_BCO`. Sin permiso, package ni scripts nuevos.
- FCDVT-66 (HU-18, subtareas FCDVT-67 y FCDVT-68): en el mismo Giro ACH de Colombia (`Form61`), casilla **Control Bancos** (`Combo16`, 01 Corriente / 08 Ahorros), obligatoria. Las opciones son registros nuevos de `vta_facoparam` (tipo 50219); se graba en la columna nueva `VTA_FACOMOVDET.MOV_CONTROL_BANCOS` y `PKG_FACO_F8_INT_SAP` (`PRC_LOGDET_F8`, CRACH) la envía a SAP como `<ClaveControlBancos>` (tag provisional). Scripts en `docs/sql/FCDVT-66-ach-control-bancos/`; sin permiso nuevo.
- FCDVT-37 (HU-10, subtareas FCDVT-38 a FCDVT-41): en Envío Contable (`Form159`, operación 1-Vendedor/Cajero), Tottus Chile (`SFCL`) pasa de un paquete por cajero (`COM-VC-<fecha>-<local>-<rut>`) a uno por fecha de venta y local (`COM-VC-<fecha>-<local>`, texto del asiento sin el cajero), como Falabella Chile. Colombia agrupa VC por cajero, así que no sirve de modelo. Solo cambia `PKG_F8_INT_SAP.PRC_INS_SEL_DOC_CONTAB7`, con un `NOT EXISTS` para no volver a enviar lo que ya salió por cajero; el exe no cambia y no hay permiso nuevo. HU-10.3 (ver el detalle del paquete) quedó fuera de alcance. Hallazgo documentado: el reenvío CON ERROR EN SAP de Tottus llama a `PKG_FR_F8_INT_SAP.PRC_UPDATE_F8` y no hace nada. Scripts en `docs/sql/FCDVT-37-envio-contable-sfcl/`.

## Dónde está cada cosa

- Índice del ticket: `docs/README_<ticket>.md`.
- Specs (`/spec`): `docs/specs/<ticket>/`, con su `README.md` de índice (desde FCDVT-61).
- Fuentes originales (`.doc`, `.xlsx`, BPMN, capturas): `docs/Req-<ticket>-<slug>/` (p. ej. `docs/Req-FCDVT-1-carga-masiva-z-chi/`); las de FSCC-12901, en `docs/Req-FSCC-12901-compensa-di-cierre-diario-co/`.
- Scripts Oracle: `docs/sql/<ticket>-<slug>/` (misma cola que la carpeta `Req-...`; p. ej. `docs/sql/FCDVT-1-carga-masiva-z-chi/`; vigencia de carpetas en `docs/sql/CLAUDE.md`).
- Cambios del exe y qué tickets incluyen: `docs/Cambios/README.md`.
- Notas de traspaso entre sesiones: `docs/SESION_<aaaa-mm-dd>.md`.

Al abrir un ticket nuevo, agregar aquí una línea con su tema, pantalla, país, permiso y package principal.
