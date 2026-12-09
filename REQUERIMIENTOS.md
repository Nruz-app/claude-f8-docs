# Requerimientos de F8 Automático

Índice de los requerimientos vigentes. El detalle de cada uno (estado, artefactos, decisiones, datos verificados en la base, fechas de instalación, pendientes y cómo retomar) está en su `README_<ticket>.md`; esta lista solo dice de qué trata cada ticket y dónde mirar.

## Vigentes

- FSCC-12901: compensación DI y cierre automático en Colombia;
- FSCC-12948: rematch automático de la depositaria Prosegur (`CLAUDE.md` §4.8);
- FCDVT-56 (HU-14.2): cierre automático de los terminales FACO activos sin venta;
- FCDVT-14: carga masiva de cierres Z/Y desde CSV (`Form174`);
- FCDVT-10 (HU-03): la misma carga para Tottus Chile (`SFCL`), con packages `_SFCL` propios y, desde el 19-11-2026, las mismas reglas que FCDVT-14 (solo cambian los campos de concepto);
- FCDVT-1: la misma carga para Falabella Chile (`CHI`), solo cierres Z (`Form174`, packages `PKG_F8_*_MASIVA_Z`); no tiene `README_` propio, el análisis está en `docs/Requerimiento-FCDVT-1/`;
- FCDVT-259 (HU02-EXT): exportar a CSV los cierres Y y Z en el formato de la plantilla de carga (`Form176`, FACO, permiso 461, submenú `EXPYZ` del botón Y, `PKG_F8_EXPORTA_MASIVA_YZ`);
- FCDVT-287 (HU04-EXT): la misma exportación para Tottus Chile (`SFCL`, permiso 461, `PKG_F8_EXPORTA_MASIVA_YZ_SFCL`);
- FCDVT-285 (HU03-EXT): la exportación para Falabella Chile, solo Z (`CHI`, permiso 463, submenú `EXPZ` del botón Z, `PKG_F8_EXPORTA_MASIVA_Z`). Además agregó `INGZ` como **primer** `ButtonMenu` del botón Z, lo que desplazó `ZLV`, `INGZMA` y `EXPZ` a los índices 2–4;
- FCDVT-27 (HU-08): cambiar la fecha contable de las compensaciones en estado POR ENVIAR o CON ERROR EN SAP antes del envío (`Form159`, perfiles 9 y −14, `PKG_F8_CAMBIA_FECHA_CONTABLE`);
- FCDVT-32 (HU-09): lo mismo para Falabella Colombia (`FACO`), en todas las operaciones. En la 22 cambia `N_IDPAREO` ("Fech Con.") y `D_FECHA_CONTABLE` ("Fech Envío"), y además habilita el reenvío de la 22 en CON ERROR EN SAP (`Form159`, `PKG_F8_CAMBIA_FEC_CONT_FACO`, tabla `VTA_FACOCAMBIO_FECHA_CONTABLE`);
- FCDVT-288: despliegue en producción (sin desarrollo nuevo) de la carga masiva Y/Z (FCDVT-14) y la exportación a CSV (FCDVT-259) de Colombia. Su inventario cubre los 13 objetos por país de FACO, CHI y SFCL (39 en total) con el script de origen de cada uno: `docs/Requerimiento-FCDVT-288/FCDVT-288_inventario_objetos_por_pais.xlsx`, que se regenera con `genera_inventario_objetos.py` (valida los nombres contra los `.sql`). No tiene carpeta en `docs/sql/`: reutiliza los scripts de los tickets de origen.

## Dónde está cada cosa

- Índice del ticket: `docs/README_<ticket>.md`.
- Fuentes originales (`.doc`, `.xlsx`, BPMN, capturas): `docs/Requerimiento-<ticket>/`; las de FSCC-12901, en `docs/Requeriemintos-FSCC-12901/` (el nombre mal escrito es el real).
- Scripts Oracle: `docs/sql/<ticket>/` (vigencia de carpetas en `docs/sql/CLAUDE.md`).
- Cambios del exe y qué tickets incluyen: `docs/Cambios/README.md`.
- Notas de traspaso entre sesiones: `docs/SESION_<aaaa-mm-dd>.md`.

Al abrir un ticket nuevo, agregar aquí una línea con su tema, pantalla, país, permiso y package principal.
