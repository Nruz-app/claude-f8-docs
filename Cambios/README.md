# Cambios para producción: FSCC-12901, FCDVT-14, FCDVT-56, FCDVT-10, FCDVT-259, FCDVT-287, FCDVT-285, FCDVT-27, FCDVT-32, FCDVT-64 y FCDVT-66

Generado el 22-10-2026, comparando la copia de producción `C:\Users\NRUZ\Downloads\FTEPROD` (**PROD**) con `D:\Fala\F8\FTEPROD` (**LOCAL**). Actualizado el 02-11-2026: `Form43.frm`, `Form133.frm` y `Form174.frm` se sincronizaron con LOCAL (cambios del 30-10 y 02-11). Actualizado el 03-11-2026: `Form174.frm` (fecha de prueba de Salir 02-11-2026 y clic en la grilla que abre Form175), `Form175.frm` + `.frx` nuevos y la línea `Form=Form175.frm` del `.vbp`. Más tarde el mismo día, `Form174.frm` con Exportar Excel como plantilla `.xlsx` (§2.4), y `Form174.frm` / `Form175.frm` con el estado CARGADO y el package multipaís. Actualizado el 04-11-2026: `Form174.frm` con el botón **Cargar** (`Command4_Click` → `PKG_F8_GRABA_MASIVA_YZ_FACO.prc_graba`, package propio, estado GRABADO) y `Form175.frm` con el log de la etapa GRABADO. Actualizado el 11-11-2026 (FCDVT-10): `MDIForm1.frm` y `Form174.frm` habilitan la carga masiva también para Tottus Chile (`SFCL`), con sus propios packages `PKG_F8_CARGA_MASIVA_YZ_SFCL` / `PKG_F8_GRABA_MASIVA_YZ_SFCL` (§2.3 y §2.4). Actualizado el 16-11-2026 (FCDVT-14): `Form174.frm` con **local, fecha y Descargar Excel** en la franja superior (antes Exportar Excel abajo), que descarga la Z y las Y grabadas con `PKG_F8_EXPORTA_MASIVA_YZ_FACO` (§2.4). Actualizado el 16-11-2026 (FCDVT-259): ese Descargar Excel **se revirtió** y `Form174.frm` volvió a la versión del 11-11 (`FTEPROD/Form174.frm.bak_FCDVT-14_Descargar`); la exportación pasa a **`Form176.frm` + `.frx`, nuevo** (Exportar Cierres Y y Z a CSV, solo FACO, §2.7), con el submenú `EXPYZ` del botón Y y el permiso 461 en `MDIForm1.frm` (§2.3) y la línea `Form=Form176.frm` del `.vbp` (§2.5). Actualizado el 17-11-2026 (FCDVT-259): `Form176.frm` con la **regla de fechas nueva** — calendarios con ayer por defecto y tope ayer (sin límite hacia atrás, se quitó `MinDate`) y en Exportar un **rango máximo de 3 días incluidos** entre Fecha Inicio y Fecha Fin (se quitó el límite "Fecha Inicio ≥ hoy − 2") —, que restaura el bloque de fechas del servidor que estaba comentado en la copia de `FTEPROD/` (era el motivo del aviso "hoy (30-12-1899)"), §2.7. Actualizado el 18-11-2026 (FCDVT-259): bloque "Resultado de la exportación" de `Form176.frm` reordenado (ruta, formato y conteo en renglones separados, con más alto) para que no se superponga el texto cuando la ruta es larga; sin cambios en `.frx`. Actualizado el 19-11-2026 (FCDVT-10): `Form174.frm` con las **reglas de Colombia también para Tottus** (solo INGRESAR, sin Y1 automática ni MODIFICAR en la plantilla y en el aviso de Cargar), §2.4.

Actualizado el 30-11-2026 (FCDVT-287): `Form176.frm` exporta también los cierres de **Tottus Chile (`SFCL`)** con `PKG_F8_EXPORTA_MASIVA_YZ_SFCL` (montos enteros y falla con ORA-20006 si falta una columna del encabezado), y `MDIForm1.frm` habilita el permiso 461 y el submenú `EXPYZ` para `SFCL` (§2.3 y §2.7). En la misma tarea se **sincronizó esta carpeta completa con `FTEPROD/`**: `Form174.frm` y `Form175.frm` quedaron al día con FCDVT-1 (CHI) y `AjustaTamanoPais`, que estaban solo en el fuente vivo; `Form176.frm` y `MDIForm1.frm`, con FCDVT-287. Los `.frx` no cambian. `Cambios/PROD/` no se toca.

Actualizado el 30-11-2026 (FCDVT-285): `Form176.frm` exporta también los cierres **Z de Falabella Chile (`CHI`)** con `PKG_F8_EXPORTA_MASIVA_Z` (solo Z — sin `TIPO` ni `NRO_Y` —, montos enteros y encabezado de 101 columnas de `PKG_F8_CARGA_MASIVA_Z`), y `MDIForm1.frm` agrega el submenú `EXPZ` del botón Z con el permiso **463** en Chile (§2.3 y §2.7). `Cambios/PROD/` no se toca.

Corrección 30-11-2026 (FCDVT-285): en `Form176.LeeTerminales` la tabla de terminales se arma con `IIf(Flg_Pais$ = "CHI", "", Flg_Pais$)` para que Chile (que puede llegar como `""` o `"CHI"`) lea `VTA_TERMINALES` sin prefijo —antes con `Flg_Pais$ = "CHI"` quedaba `vta_CHIterminales` y el combo caía en "0 (todos)"—. Comentario del encabezado del form corregido (botón Z ▸ EXPZ, permiso 463).

Actualizado el 01-12-2026 (FCDVT-285): el botón **Z** (`Button16`) gana un **primer** `ButtonMenu` `INGZ` "Ingreso de Cierres Z" que abre `Form19` en Chile (`CHI`/`""`). `ZLV`, `INGZMA` y `EXPZ` pasan a ser `ButtonMenus` 2, 3 y 4 (se desplazan). **No requiere permiso ni script nuevo**: se muestra con el propio permiso **16** del botón Z (solo CHI). Respaldo `FTEPROD/MDIForm1.frm.bak_FCDVT-285_ingz`.

Actualizado el 01-12-2026 (FCDVT-27): `Form159.frm` — el botón **Actualiza Fecha** pasa a mostrarse y operar también en el estado **POR ENVIAR** (antes solo `CON ERROR EN SAP`), restringido a los perfiles **ADM (9)** y **CTRCAJACENTRAL (-14)** y sobre las filas marcadas (V); la columna del check se lee según el estado (19 en POR ENVIAR, 21 en CON ERROR EN SAP). Solo compensaciones (`COMPENSA`), con tabla `VTA_CAMBIO_FECHA_CONTABLE` y package nuevo `PKG_F8_CAMBIA_FECHA_CONTABLE`: en `POR ENVIAR` guarda la fecha corregida en la tabla (clave `a_numero_paquete`) y el exe la aplica al enviar; en `CON ERROR EN SAP` actualiza `sap_enviados_fr`; no se implementa período cerrado ni auditoría (§2.8).

Actualizado el 02-12-2026 (FCDVT-32 + revisión de FCDVT-27): `Form159.frm` — **Actualiza Fecha** también para **Falabella Colombia (`FACO`)**, en **todas las operaciones**, en `POR ENVIAR` y `CON ERROR EN SAP`, perfiles ADM (9) y CTRCAJACENTRAL (-14), con el package nuevo `PKG_F8_CAMBIA_FEC_CONT_FACO` y la tabla `VTA_FACOCAMBIO_FECHA_CONTABLE` (`docs/sql/FCDVT-32-cambia-fecha-contable-faco/`). En la operación 22 (`RC.`) cambia "Fech Con." (`N_IDPAREO`) y "Fech Envío" (`D_FECHA_CONTABLE`); en las demás, `D_FECHA_CONTABLE`. En Colombia se habilita además marcar y **reenviar** la operación 22 en `CON ERROR EN SAP` (antes bloqueado en `cmbOpera_Click`, `listarAsociacion`, `Grid1_Click` y `Grid1_DblClick`). En Chile se **restaura** el comportamiento de producción para las operaciones que no son `COMPENSA` en `CON ERROR EN SAP` (`cambiarFechaContable` → `PKG_FR_F8_INT_SAP.PRC_UPDATE_F8_FECHA_CONTABLE`), que el cambio del 01-12 había quitado (§2.8). Respaldo del estado anterior (solo FCDVT-27): `FTEPROD/Form159.frm.bak_FCDVT-32`.

Actualizado el 03-12-2026 (FCDVT-27 + FCDVT-32): `Form159.frm` — **Actualiza Fecha** queda autorizado también para el perfil **DIEZ (10)** (`PERFIL_USER_DIEZ`), en Chile y en Colombia: se agrega a las cuatro ramas de visibilidad de `cmbEstado_Click` y al guard de `btnActFecha_Click` (que es común a ambos países); antes solo ADM (9) y CTRCAJACENTRAL (-14). Es una decisión de negocio: el perfil 10 puede cambiar la fecha contable también en producción (§2.8). Además, `btnBuscar_Click` llama a `cmbEstado_Click` para recalcular la visibilidad del botón al terminar la búsqueda (§2.8).

Actualizado el 09-12-2026 (FCDVT-27 + FCDVT-32): `Form159.frm` y **`Form177.frm`, nuevo** — criterio nuevo de Jira (04-12): la fecha elegida en **Actualiza Fecha** debe estar **dentro del mes actual** (del día 1 al último día, fecha del servidor) y ser **distinta de la fecha de venta** ("Fech Ven." = `D_FECHA_VENTA`) de cada fila que se actualiza; si alguna coincide no se actualiza ninguna. **Solo en POR ENVIAR**; en CON ERROR EN SAP el botón sigue como siempre (calendario sin límite con ayer por defecto, sin comparar con la fecha de venta). `Form177` es el modal de la fecha (reemplaza a `FrmFechaContable` en `Form159`; venía del commit del 09-12 de `docs/` sin documentar y sin estar en `FTEPROD/` ni en el `.vbp`): ahora limita el DTPicker al mes actual. Se agregó `Form=Form177.frm` al `.vbp` (§2.5). Antes de traer a `FTEPROD/` la versión de `archivos/` del 09-12 se respaldó la anterior en `FTEPROD/Form159.frm.bak_FCDVT-27_mes` (§2.8).

Actualizado el 09-12-2026 (FCDVT-32, fecha de venta; **reemplazado el 11-12-2026**, ver el párrafo siguiente): en **Colombia**, en `POR ENVIAR`, **Actualiza Fecha** permite editar dos fechas: **"Fech Ven."** (`D_FECHA_VENTA`) y **"Fech Con."** (`D_FECHA_CONTABLE`; en la 22 además `N_IDPAREO` y "Fech Envío", como antes). `Form177.frm` muestra en ese caso un segundo calendario con una casilla por fecha; `Form159.frm` graba con `PKG_F8_CAMBIA_FEC_CONT_FACO.prc_cambia_fechas` y aplica la venta corregida al enviar. Chile y CON ERROR EN SAP no cambian. Requiere `docs/sql/FCDVT-32-cambia-fecha-contable-faco/ACTUALIZAR_FECHA_VENTA.sql` (columna `D_FECHA_VENTA` + package). Respaldos: `FTEPROD/Form159.frm.bak_FCDVT-32_venta` y `FTEPROD/Form177.frm.bak_FCDVT-32_venta` (§2.8).
Actualizado el 11-12-2026 (FCDVT-32, fecha de envío): en **Colombia**, en `POR ENVIAR` y en la **operación 22 (Recaudaciones)**, **Actualiza Fecha** pasa a editar dos fechas independientes: **Fecha Contable** (col 4 "Fech Con." = `N_IDPAREO`; solo dentro del mes actual) y **Fecha Envío** (col 10 "Fech Envío." = `D_FECHA_CONTABLE`; ayer por defecto, tope hoy). La **fecha de venta deja de editarse**. En las demás operaciones hay un solo calendario (Fecha Contable → col 10) y en CON ERROR EN SAP todo sigue como el 02-12; Chile no cambia. `Form177.frm` cambia `chkVenta`/`DTPfechaventa` por `chkEnvio`/`DTPfechaenvio` y `Form159` `FechaVentaNueva` por `FechaEnvioNueva`; `obtenerFechaVentaFaco` se reemplaza por `obtenerFechaIdPareoFaco` (`fnc_get_fecha_idpareo`). En la base, `docs/sql/FCDVT-32-cambia-fecha-contable-faco/` se rehace: la tabla queda con `D_FECHA_CONTABLE` y `D_FECHA_IDPAREO` (sin `D_FECHA_VENTA`), `prc_cambia_fechas` recibe las dos fechas (`NULL` = no se cambia, ORA-20002 si las dos vienen `NULL`, sin ORA-20003) y una base con la versión del 09-12 se actualiza con `ACTUALIZAR_20261211.sql` (se eliminan `ACTUALIZAR_FECHA_VENTA.sql` y `version_20261202/`). Respaldos: `FTEPROD/Form159.frm.bak_FCDVT-32_fechaenvio` y `FTEPROD/Form177.frm.bak_FCDVT-32_fechaenvio` (§2.8). **Sin compilar.**

Actualizado el 14-12-2026 (FCDVT-32): `FTEPROD/` traía todavía la versión del 09-12 (fecha de venta); se trajo la del 11-12 desde `archivos/` (respaldos `*.bak_FCDVT-32_fechaenvio`) y se corrigió una marca INI/FIN en `btnActFecha_Click` (solo comentario). `docs/sql/FCDVT-32-cambia-fecha-contable-faco/01b_alter_fecha_idpareo.sql` migra las correcciones de la 22 (`REC-`) ya guardadas a `D_FECHA_IDPAREO` (§2.8). Además, **CON ERROR EN SAP vuelve a funcionar como en producción** en Chile y en Colombia (FCDVT-27 y FCDVT-32 quedan solo en POR ENVIAR; se revierte el reenvío de la 22 con error en Colombia) (§2.8). **Sin compilar.**

Actualizado el 09-12-2026 (mantenimiento): se regeneraron `diffs/Form174.frm.diff`, `Form175.frm.diff`, `Form176.frm.diff` y `MDIForm1.frm.diff`, que estaban desactualizados (finales de línea CRLF puestos por git, tildes rotas en dos líneas del de `Form174` y encabezados `@@` distintos; sin cambios de contenido). Se corrigieron los conteos y md5 de la tabla §1, y se borraron las copias `* - copia.*` de `archivos/`. También se sacaron de `archivos/` los respaldos `.bak_*` (`Form159.frm.bak_FCDVT-27_pkg`, cuatro de `Form176` y tres de `MDIForm1`): son estados intermedios que no van a producción y siguen en `FTEPROD/`.

Actualizado el 10-12-2026 (FCDVT-285, plantilla de Chile): `Form174.frm` corrige **Exportar Excel** en Falabella Chile (`CHI`). El encabezado no cambia (101 columnas de `PKG_F8_CARGA_MASIVA_Z.fn_encabezado`, iguales a `docs/Req-FCDVT-285-exporta-z-chi/Homologacion_Pantalla_Z_vs_Excel_Carga_CHI.xlsx`: no falta ninguna columna), pero la plantilla usaba la lógica de FACO, corrida 2 columnas porque Chile no tiene `NRO_Y` ni `TIPO`. Ahora: comentarios de cada encabezado propios de Chile (`GlosaColumnaZ` para la identificación y la glosa de `VTA_PAINT_Z` para los montos; antes glosas de FACO y vacíos desde la columna 57), `HORA` como texto en la columna D (antes quedaba con validación de entero y Excel rechazaba "18:05"), enteros en B:C, E:H y J en adelante, hoja Instrucciones y ejemplo de solo Z, y archivo sugerido `plantilla_carga_Z_CHI.xlsx`. FACO y SFCL no cambian. Respaldo previo: `FTEPROD/Form174.frm.bak_FCDVT-285`. El `.frx` no cambia (§2.4).

Actualizado el 15-12-2026 (FCDVT-64): `Form61.frm` — en **Falabella Colombia (`FACO`)**, Giros ACH, la **Cta Bancaria** (`Combo12`) pasa de solo selección a lista + escritura (`Style 0`): solo dígitos, hasta 20, con autocompletado contra la lista; aparece vacía y es obligatoria al grabar. El valor sigue en `Combo12.Text`, así que el grabado no cambia. Perú y sus empresas siguen eligiendo de la lista. Sin scripts de base. Detalle en §2.9.

Actualizado el 16-12-2026 (FCDVT-66): `Form61.frm` — en **Falabella Colombia (`FACO`)**, Giros ACH, nueva casilla **Control Bancos** (`Combo16`, solo selección) con **01 Corriente / 08 Ahorros**, que se leen de `vta_facoparam` tipo **50219** (registros nuevos). Aparece vacía y es obligatoria al grabar; se graba en la columna nueva `VTA_FACOMOVDET.MOV_CONTROL_BANCOS`. El archivo lleva FCDVT-64 + FCDVT-66. **Requiere** `docs/sql/FCDVT-66-ach-control-bancos/INSTALAR.sql` antes del exe; el envío a SAP (`PKG_FACO_F8_INT_SAP`, `<ClaveControlBancos>`) va aparte, en `INSTALAR_SAP.sql`. Detalle en §2.10.

Actualizado el 15-12-2026 (mantenimiento, `Módulo1.bas`):
- El `Módulo1.bas` que llegó el 14-12 con el commit `efe3ed9` es el **de producción**, según confirmó el usuario. Por error había quedado en `archivos/` (lo que se lleva) y por eso `cambios check` fallaba: no tenía diff. Se movió a `PROD/Módulo1.bas` (md5 `74ae3437…`).
- `FTEPROD/Módulo1.bas` es idéntico a ese original, así que **no hay cambio que llevar** hasta que se suba `Gversion` (§3). Entonces se sincroniza con `cambios sync Módulo1.bas`.
- Esa versión de producción contiene:
  - el comentario de FCDVT-1 en `Gversion` (sigue en `"3.4.9"`);
  - la función `CuadraturaZZYY_FACO` y la rama FACO de `ValidarCuadraturaZY`, que hoy no se usan, porque `Form3`, `Form3Y` y `Form43` solo la llaman para Perú;
  - textos y comentarios sin tildes;
  - un texto roto en la línea 1155 (`"...buscando informaciï¿½n de perfiles"`).

**Regla:** esta carpeta siempre refleja `FTEPROD/`. Todo cambio en un fuente de `FTEPROD/` se lleva aquí en la misma tarea (copia en `archivos/`, diff, este README y `MANIFIESTO.md5`). Ver CLAUDE.md §9.

Contenido de esta carpeta:

| Carpeta | Qué contiene |
|---|---|
| `archivos/` | Archivos listos para llevar a producción: copias binarias exactas de `FTEPROD/`, en Windows-1252 con CRLF |
| `archivos/otros/` | `Form172.frm` y `Form173.frm`: tienen cambios que **no** son de estos requerimientos (§4) |
| `PROD/` | Los originales de producción de cada archivo que cambia. Sirven para el rollback y para comparar |
| `diffs/` | Un `diff -u` por archivo, de PROD al nuevo, convertido a UTF-8 para leerlo |
| `MANIFIESTO.md5` | MD5 de todo lo anterior. Se verifica desde esta carpeta con `md5sum -c MANIFIESTO.md5` |

## 1. Resumen: qué archivos se llevan

| # | Archivo | Requerimiento | Tipo | Líneas (+ / −) | MD5 PROD | MD5 nuevo |
|---|---|---|---|---|---|---|
| 1 | `Form133.frm` | FSCC-12901 | Modificado | +120 / −10 | `26eeeb01…` | `ed11df46…` |
| 2 | `Form43.frm` | FSCC-12901 + FCDVT-56 | Modificado | +113 / −27 | `0e1bfd0c…` | `07270ede…` |
| 3 | `MDIForm1.frm` | FCDVT-14 + FCDVT-10 + FCDVT-259 + FCDVT-287 + FCDVT-285 | Modificado | +205 / −56 | `ee06d78d…` | `a7921aa0…` |
| 4 | `Form174.frm` + `Form174.frx` | FCDVT-14 + FCDVT-10 + FCDVT-1 + FCDVT-285 | **Nuevo** | +1205 | — | `f727a34f…` / `cc816b30…` |
| 4b | `Form175.frm` + `Form175.frx` | FCDVT-14 | **Nuevo** | +339 | — | `c3d0ba87…` / `cc816b30…` (el `.frx` es copia de `Form174.frx`) |
| 4c | `Form176.frm` + `Form176.frx` | FCDVT-259 | **Nuevo** | +651 | — | `71ec3156…` / `cc816b30…` (el `.frx` es copia de `Form174.frx`) |
| 5 | `recaudacion.vbp` | FCDVT-14 + FCDVT-259 + FCDVT-27 | Agregar cuatro líneas (`Form174`, `Form175`, `Form176`, `Form177`) | +4 útiles | `d986352f…` | (no se copia, §2.5) |
| 6 | `Form159.frm` + `Form159.frx` | FCDVT-27 + FCDVT-32 | Modificado | +840 / -60 | `2085ea41.` | `525750b8.` / `48b3fc2e.` |
| 6b | `Form177.frm` | FCDVT-27 + FCDVT-32 | **Nuevo** (modal de la fecha contable; en Colombia POR ENVIAR, operación 22, dos calendarios: fecha contable y fecha envío; sin `.frx`) | +255 | - | `c66c7b21.` |
| 7 | `Form61.frm` | FCDVT-64 + FCDVT-66 | Modificado (`Form61.frx` sin cambios) | +217 / −3 | `1ccfcedb…` | `1d337acc…` |
| — | `Módulo1.bas` | Versión | **Falta hacerlo** | — | `74ae3437…` | Subir `Gversion` (§3). El original de producción ya está en `PROD/` |

**No se llevan:**
- `recaudacion.vbw`: son posiciones de ventanas del IDE.
- `Form174.log`: es del 20-10 a las 13:57, de cuando se creó el formulario y hubo un conflicto con el nombre `Form1722`. Está obsoleto.
- `*.bak_*` y `bash.exe.stackdump`: no son fuente.
- `Form133.frx`, `Form43.frx` y `MDIForm1.frx`: tienen fecha reciente en `FTEPROD/` (`MDIForm1.frx` 20-10; `Form133.frx` y `Form43.frx` 30-10) porque el IDE los vuelve a grabar al guardar el formulario, pero estos requerimientos no cambian el diseño de esas pantallas (los diffs de sus `.frm` no tocan offsets `.frx`). Se deja el `.frx` de producción. No se pudieron comparar byte a byte (nota del 16-11-2026): la copia de producción `C:\Users\NRUZ\Downloads\FTEPROD` ya no existe. Si al compilar en producción aparece un error de carga del `.frx`, copiar también el de `FTEPROD/`.

Las copias PROD de `Form43.frm` y `Form133.frm` son idénticas, byte a byte, a los respaldos `FTEPROD/Form43.frm.bak_FSCC-12901` y `Form133.frm.bak_FSCC-12901`. Esto confirma que los cambios se hicieron sobre la versión de producción.

**Cambios cosméticos del IDE** (aparecen en los diffs y no hacen nada):
- mayúsculas en identificadores (`index` → `Index` en `Form43`; `Sql` → `sql` y `cells` → `Cells` en `Form133`);
- el número `Format` de los DTPicker de `Form43`.

VB6 no distingue mayúsculas, así que no cambian el comportamiento.

## 2. Análisis por archivo

### 2.1 `Form133.frm`: carga manual de sobres (FSCC-12901)

En FACO, la carga de sobres registra automáticamente la **DI** (diferencia no imputable) de cada caja cargada. **No cierra la Y**: la caja queda Pendiente y el cierre lo hace el cron diario o "Cerrar Terminal" de CC.

| Bloque (marca `xintec-nruz`) | Dónde | Qué hace |
|---|---|---|
| 19-10 · cajas de la carga | `CargarArchivo`, declaraciones y bucle de inserción | Arma la lista `|local;terminal;fecha;Y|`, sin repetir, de las filas FACO con Y > 0 que se insertaron |
| 19-10 · la carga ya no cierra la Y | `CargarArchivo`, después del mensaje "Se Cargaron N Registros" | Si es FACO y hay cajas, llama a `EjecutaCompensaDIFACO` |
| 19-10 / 20-10 · `EjecutaCompensaDIFACO` (sub nueva) | Antes de `Form_Load` | Por cada caja llama con `ADODB.Command` a `PKG_F8_COMPENSA_DI_CARGA.prc_compensa_caja(Flg_Pais$, fecha, local, terminal, Y, …)`. La versión multipaís del 20-10 pasa el país como primer parámetro. Un error en una caja no corta las demás. **Desde el 30-10 no muestra el resumen final** (cajas con DI, sin DI y detalle): la versión LOCAL ya no tiene ese `MsgBox` ni las líneas comentadas de la llamada anterior sin país |

- **Otros países:** sin cambios, porque todo está condicionado a `Flg_Pais$ = "FACO"`.
- **Prerrequisitos en la base de producción** (`docs/sql/FSCC-12901-compensa-di-co/`, ver su `00_LEEME.md`):
  - `02_log_compensa_di.sql` (log y secuencia);
  - `03_parametros.sql` (1502 `CA_DI_ACTIVO`, `CA_DI_MIN`, `CA_DI_MAX`, `CA_DECIMAL`);
  - `04` y `05` (`PKG_F8_COMPENSA_DI_CARGA` **multipaís**);
  - `06_grants_sinonimos.sql`: `execute` sobre el paquete para el usuario de `[CONNECT]`.

  `01_DESINSTALAR_v2.sql` solo hace falta donde se instaló la v2, es decir, en test. **Si el paquete no está, cada carga FACO muestra un error de Oracle después de grabar los sobres**: los sobres quedan cargados, pero no se registra la DI.
- **Qué probar:** cargar un Excel FACO con una caja cuya Dif. Real esté en [−1.000, +20.000]. Debe registrar la DI y la caja tiene que quedar Pendiente con Dif. Real 0.

### 2.2 `Form43.frm`: Consultas de Cuadratura, CC (FSCC-12901 + FCDVT-56)

| Bloque | Ticket | Dónde | Qué hace |
|---|---|---|---|
| 16-10 · cajas con DR 0 | FSCC-12901 | `SubBuscarOpcion` | La grilla "Terminal" de FACO muestra también las cajas con Diferencia Real 0, como Chile, para poder cerrarlas |
| 20-10 · `0-TODOS` | FSCC-12901 | `LeeLocales` | Agrega `0-TODOS` como primera opción del combo Local. Solo FACO y perfiles 9 y 10 |
| 20-10 · confirmación con TODOS | FSCC-12901 | `Command4_Click` (Cerrar Terminal) | Con `0-TODOS` pide confirmar el número de cajas con DR 0, los locales y el rango de fechas |
| 20-10 · mensaje final | FSCC-12901 | `Command4_Click` | En FACO cuenta las filas "Cerrado" antes y después del cierre. Antes siempre decía "No hay Terminales que Cumplan…" |
| 22-10 · filtro de Terminal | FCDVT-56 | `FuncStrPivote` | En FACO, con la opción Terminal, el combo Terminal filtra cuando es distinto de 0 |
| 22-10 · terminales sin movimiento | FCDVT-56 | `FuncStrPivote` | En FACO, con la opción Terminal y **un local elegido** (no con `0-TODOS`), agrega con un `UNION` los terminales vigentes que tienen la Z pero no libro de ventas Y. Salen con Cierre Y 0 y el estado de la Z. "Cerrar Terminal" ya los cerraba con `CierraTerminal`, que deja la Z en estado 1. El cambio del 28-10, que lo extendía a `0-TODOS`, **no está** en la versión LOCAL del 30-10 |
| 20-10 · nombre de `0-TODOS` | FSCC-12901 | `LeeLocales` | La opción se muestra como "TODOS LOS LOCALES" (la versión del 28-10 decía "TODOS") |

- **Prerrequisitos en la base:** ninguno. Usa tablas existentes.
- **Qué probar:**
  1. CC, FACO, local con un terminal sin venta (por ejemplo local 5, T2): se ve con Cierre Y 0 y "Pendiente"; "Cerrar Terminal" lo pasa a "Cerrado".
  2. Con `0-TODOS LOS LOCALES` (perfil 9 o 10) aparecen las cajas con DR 0 de todos los locales (sin los terminales sin venta), y al cerrar aparece la confirmación.
  3. Otro país: sin cambios.
- **Riesgo:** con un local grande la consulta tarda más, porque cada fila hace unas 10 consultas.

### 2.3 `MDIForm1.frm`: submenús de los botones Y (FCDVT-14) y Z (FCDVT-1 / FCDVT-285)

| Bloque | Dónde | Qué hace |
|---|---|---|
| Diseño | `Toolbar1`, `Button15` | `ButtonMenus` ocultos: `INGY` "Ingreso del YYY", `INGYMA` "Ingreso del YYY Masivo" y, desde el 16-11 (FCDVT-259), `EXPYZ` "Exportar Cierres Y y Z" (el tercero, al final: no desplaza índices) |
| 20-10 · permiso 460 | `SubBuscarOpcionMenu` | En FACO, con el permiso 460, el botón 15 pasa a dropdown y muestra `INGYMA` |
| 20-10 · botón Y a submenú | `SubBuscarOpcionMenu` | En FACO, el permiso 15 muestra `INGY` dentro del dropdown |
| 20-10 · sin permiso 15 | `Toolbar1_ButtonClick` (`YYYY`) | En FACO, si solo tiene el masivo, pide usar la flecha en vez de abrir `Form19Y` |
| 20-10 · `INGY` / `INGYMA` | `Toolbar1_ButtonMenuClick` | `INGY` abre `Form19Y`; `INGYMA` abre `Form174` (solo FACO). Después refresca la F8 activa |
| 16-11 · permiso 461 (FCDVT-259) | `SubBuscarOpcionMenu` | Solo FACO: con el permiso 461 el botón 15 pasa a dropdown y muestra `EXPYZ` (`ButtonMenus(3)`) |
| 30-11 → permiso 461 SFCL (FCDVT-287) | `SubBuscarOpcionMenu` | FACO **y SFCL**: con el permiso 461 el botón 15 pasa a dropdown y muestra `EXPYZ` (`ButtonMenus(3)`) |
| 16-11 · `EXPYZ` (FCDVT-259) | `Toolbar1_ButtonMenuClick` | Abre `Form176` (solo FACO). No refresca la F8: Form176 no graba |

- **Prerrequisitos en la base:** `docs/sql/FCDVT-14-carga-masiva-yz-faco/01_menu_ingreso_masivo_y.sql`, que crea el menú 460 para los perfiles 10 y 11. **Hay que ejecutarlo en producción solo junto con el exe nuevo.** Un exe anterior no ignora las filas 460: corta la carga de los permisos siguientes (ver `docs/sql/FCDVT-14-carga-masiva-yz-faco/00_LEEME.md`).
- **Dependencia:** `Form174` tiene que estar en el proyecto (§2.4 y §2.5). Si no, no compila.
- **Qué probar:** en FACO el botón Y muestra la flecha, con "Ingreso" (permiso 15) y "Masivo" (permiso 460). En otro país el botón Y no cambia.
- **FCDVT-10 (11-11-2026):** los cuatro bloques de FACO (permiso 460, botón Y a submenú, botón Y sin permiso 15 e `INGYMA` → `Form174`) valen también para **Tottus Chile (`SFCL`)**: cada condición `Flg_Pais$ = "FACO"` pasa a `FACO Or SFCL`, con la línea anterior comentada. Prerrequisito en la base de SFCL: `docs/sql/FCDVT-10-carga-masiva-yz-sfcl/01_menu_ingreso_masivo_y_sfcl.sql` (permiso 460 en `VTA_SFCLMENU` / `VTA_SFCLRELPERMEN`; `INSERT` explícitos como el de FACO: 1 fila de menú + 1 fila por perfil, hoy 9, 10 y 12, y el resto comentado), **solo junto con este exe**, por la misma razón que en FACO. Qué probar: en SFCL el botón Y muestra la flecha con "Ingreso" y "Masivo"; "Ingreso" sigue abriendo `Form19Y`. Respaldo: `FTEPROD/MDIForm1.frm.bak_FCDVT-10`.
- **FCDVT-259 (16-11-2026):** permiso 461 y submenú `EXPYZ` → `Form176`, **solo FACO** (en SFCL no se agrega). Un perfil con 461 y sin 15 ve el botón Y como menú; al hacer clic en el botón (no en la flecha) recibe el aviso "Use la flecha del botón…" del bloque `YYYY`, que no cambia. Prerrequisito en la base: `docs/sql/FCDVT-259-exporta-yz-faco/01_menu_exporta_yz.sql` (perfiles 10 y 11), **solo junto con este exe** (mismo motivo que el 460). Dependencia: `Form176` en el proyecto (§2.5 y §2.7). Qué probar: en FACO el botón Y muestra "Exportar Cierres Y y Z" a los perfiles con 461 y abre Form176; en SFCL y otros países no aparece. Respaldo: `FTEPROD/MDIForm1.frm.bak_FCDVT-259`.
- **FCDVT-287 (30-11-2026):** el permiso 461 y el submenú `EXPYZ` → `Form176` valen también para **Tottus Chile (`SFCL`)**: la condición pasa a `(FACO Or SFCL) And numero = 461` y `Case "EXPYZ"` abre Form176 en los dos países, con la línea anterior comentada. Prerrequisito en la base de SFCL: `docs/sql/FCDVT-287-exporta-yz-sfcl/01_menu_exporta_yz_sfcl.sql` (perfiles 9, 10 y 12), **solo junto con este exe**. Dependencia: `Form176` (ya en el proyecto, §2.5 y §2.7). Qué probar: en SFCL el botón Y muestra "Exportar Cierres Y y Z" y abre Form176; FACO sigue igual. Respaldo: `FTEPROD/MDIForm1.frm.bak_FCDVT-287`.
- **FCDVT-285 (30-11-2026, Falabella Chile):** el botón **Z** (`Button16`) gana un `ButtonMenu` `EXPZ` "Exportar Cierres Z" (junto a `ZLV` e `INGZMA` de FCDVT-1). La rama `ElseIf ((Flg_Pais$ = "CHI" Or Flg_Pais$ = "") And numero = 463)` muestra `ButtonMenus(4)` (antes 3) y `Case "EXPZ"` abre Form176 (solo CHI). Prerrequisito en la base: `docs/sql/FCDVT-285-exporta-z-chi/01_menu_exporta_z.sql` (permiso 463 en `VTA_MENU`/`VTA_RELPERMEN` sin prefijo; los mismos perfiles que el 462), **solo junto con este exe** (mismo motivo que el 462/461). Dependencia: `Form176` (ya en el proyecto). Qué probar: en Chile el botón Z muestra "Exportar Cierres Z" y abre Form176; en FACO/SFCL el botón Z no cambia. Respaldo: `FTEPROD/MDIForm1.frm.bak_FCDVT-285`.
- **FCDVT-285 (01-12-2026, Falabella Chile):** el botón **Z** gana un **primer** `ButtonMenu` `INGZ` "Ingreso de Cierres Z" que abre `Form19` (el ingreso de cierre de terminal Z que hasta ahora se abría con un clic directo en el botón Z). Como el botón ya pasaba a dropdown con los permisos 462/463, ese clic directo dejaba de ser accesible; el ítem lo recupera de forma explícita. `NumButtonMenus` pasa de 3 a 4 y `ZLV`/`INGZMA`/`EXPZ` se desplazan a `ButtonMenus` 2/3/4 (se actualizaron las ramas 462→`ButtonMenus(3)`, 463→`ButtonMenus(4)` y el `ZLV` de MAPE/MPAM/SPOR→`ButtonMenus(2)`). En `SubBuscarOpcionMenu`, dentro del `If numero = 16` del `Else` común, una rama `If (Flg_Pais$ = "CHI" Or Flg_Pais$ = "") And valor` pone el botón en dropdown y muestra `ButtonMenus(1)`; `Case "INGZ"` abre Form19 (solo CHI) y refresca la F8 activa. **No requiere permiso ni script nuevo**: usa el permiso 16 del propio botón Z, así que lo ve exactamente quien hoy puede abrir Form19. Qué probar: en Chile el menú Z muestra "Ingreso de Cierres Z" primero y abre Form19; con 462/463 muestra además "Ingreso Z Masivo" y "Exportar Cierres Z". FACO/SFCL/ARG y MAPE/MPAM/SPOR no cambian. Respaldo: `FTEPROD/MDIForm1.frm.bak_FCDVT-285_ingz`.

### 2.4 `Form174.frm` + `Form174.frx`: Ingreso de Cierres de Terminal Y Masivo (FCDVT-14), nuevo

| Control o rutina | Estado | Qué hace |
|---|---|---|
| Buscar (`Command1`) | Programado | Elige el CSV de cierres **Y y Z** y lo valida en la base (30-10 / 02-11): `PKG_F8_CARGA_MASIVA_YZ_FACO.prc_inicia` abre la carga, `prc_inserta_linea` envía cada línea con su número y `prc_procesa` valida y arma el resumen. La grilla (`LlenaGrillaResumen`) muestra el resumen por terminal-día desde `vta_<pfx>carga_yz_res`: Local, Terminal, Fecha, Cant. Y, Monto Total Y, Monto Total Z y Estado (ERROR en rojo, PENDIENTE en amarillo). Un clic en una fila abre **`Form175`** con el log del grupo (desde el 03-11; antes un `MsgBox` con doble clic, que queda comentado), ver §2.6. Al final avisa grupos cargados, grupos y líneas con error; el detalle queda en `VTA_<pfx>CARGA_YZ_LOG`. **Desde el 03-11:** el estado correcto de un grupo es **CARGADO** (antes PROCESADO) y las llamadas pasan `Flg_Pais$` como primer parámetro a `prc_inserta_linea` y `prc_procesa` (package multipaís). Las tablas se arman con `PrefijoCargaYZ()`, que usa el prefijo del país y deja a Chile sin prefijo |
| Exportar Excel (`Command2`) | Programado (03-11) | Desde el 03-11 guarda una **plantilla Excel `.xlsx` con formato** (antes un CSV, que queda comentado). Tiene tres hojas: **Carga**, **Instrucciones** (pasos y un ejemplo de Z + 2 Y que no se carga) y **Listas**, oculta. En la hoja Carga:<br>• encabezado de 56 columnas (`EncabezadoCsvY`, igual a `PKG_F8_CARGA_MASIVA_YZ_FACO.c_encabezado`), con la glosa de Form19Y en un comentario;<br>• FECHA y HORA con formato texto;<br>• validación de número entero en las identificaciones y los montos;<br>• listas en TIPO (Y/Z) y TIPO_CARGA (INGRESAR);<br>• fila 1 y columnas A:C inmovilizadas.<br>El usuario la completa y la guarda como "CSV (delimitado por comas)" para elegirla en Buscar, que no cambia. Usa Excel por automatización (`CreateObject`, como `Form171`), así que **requiere Excel 2007 o posterior** en el equipo |
| Cargar (`Command4`) | Programado (04-11) | Solo se habilita después de un Buscar con grupos CARGADO. Pide confirmación (avisa que **reemplaza** la Z y las Y que el terminal-día ya tenga) y llama a `PKG_F8_GRABA_MASIVA_YZ_FACO.prc_graba(Flg_Pais$, mCarga, LOGINUSER, ok, error)`, un package propio separado del de Buscar desde el 04-11. El package graba cada grupo CARGADO como Form19 (Z: libvta `'F8'`/99 + zzz, termstat −1 si falta) y Form19Y (Y: libvta `'Y'` + zzz + termstaty −1), con los campos en su columna, commit por grupo y estado **GRABADO** (verde en la grilla). Un grupo con la Z o alguna Y cerrada, o que falla, queda en ERROR con el motivo y sin cambios. Detalle en `docs/README_FCDVT-14.md` §5.9 |
| Salir (`Command3`) | Producción (18-11) | `Unload Me` (sin llamada a la base). El bloque de prueba `EjecutaCierreDiario` del 02-11 ya no está en el fuente vivo desde el rediseño del 17-11; ver el bloque del 18-11 |

- **Descargar Excel (16-11), revertido:** el 16-11 se agregó arriba un local, una fecha y el botón Descargar Excel (`PKG_F8_EXPORTA_MASIVA_YZ_FACO`). Ese mismo día, a pedido del usuario, se revirtió: `Form174.frm` volvió **byte a byte** a `FTEPROD/Form174.frm.bak_FCDVT-14_Descargar` (11-11, con FCDVT-10) y la versión con Descargar quedó en `Form174.frm.bak_FCDVT-259_Descargar`. La exportación pasó a `Form176` (§2.7).
- **OCX:** `COMDLG32.OCX` y `MSFLXGRD.OCX`, que ya están en el `.vbp` de producción.
- **Prerrequisitos en la base:**
  - Buscar y Cargar: `docs/sql/FCDVT-14-carga-masiva-yz-faco/` 02, 03, 04, 04b, 04c y 05 (tablas `VTA_FACOCARGA_YZ_*`, `PKG_F8_CARGA_MASIVA_YZ_FACO` para Buscar, `PKG_F8_GRABA_MASIVA_YZ_FACO` para Cargar y grants; o `INSTALAR.sql`), en su versión **del 04-11**. Sin `PKG_F8_GRABA_MASIVA_YZ_FACO`, Buscar funciona pero Cargar da error de Oracle. Si el package no está, Buscar muestra el error de Oracle. **Este Form174 necesita el package multipaís**, porque llama a las firmas con país. Con el package anterior (`anterior_2026-11-03/`), Buscar da "número o tipos de argumentos erróneos". Al revés sí funciona: el package nuevo mantiene las firmas anteriores, así que acepta también el exe anterior.
  - Salir: `PKG_F8_CIERRE_DIARIO` (`docs/sql/FSCC-12901-cierre-diario-co/`).
- **Salir ya no ejecuta el cierre diario (18-11-2026):** el `FTEPROD/Form174.frm` vivo (rediseñado el 17-11) quedó con `Command3_Click` solo `Unload Me`, sin `EjecutaCierreDiario`, y esta carpeta se sincronizó con él. Por lo tanto el exe **ya no depende** de `PKG_F8_CIERRE_DIARIO` para cerrar la pantalla y desaparece el riesgo anterior (cada Salir de FACO ejecutaba el cierre de la fecha fija 02-11-2026).
- **Riesgo de Cargar:** reemplaza las Y **abiertas** del terminal-día (las cerradas lo bloquean). Si alguna tenía compensaciones (`movdet` con `mov_cierrey`), quedan apuntando al número de Y del archivo. Probar en test con un caso así antes de producción.
- **Qué probar (Cargar):** Buscar con `docs/sql/FCDVT-14-carga-masiva-yz-faco/ejemplo_carga_Y_FACO_20.csv` → 3 CARGADO → Cargar → 3 GRABADO; revisar con `06_pruebas.sql` (consultas 6 a 9) y limpiar con `98_limpia_prueba.sql`.
- **FCDVT-10 (11-11-2026), Tottus Chile (`SFCL`):** respaldo previo `FTEPROD/Form174.frm.bak_FCDVT-10`.

  | Bloque | Qué hace |
  |---|---|
  | `PaqueteCargaYZ()` / `PaqueteGrabaYZ()` (nuevas) | Devuelven el package del país: en SFCL `PKG_F8_CARGA_MASIVA_YZ_SFCL` / `PKG_F8_GRABA_MASIVA_YZ_SFCL` y en el resto los de FACO. Buscar (`prc_inicia`, `prc_inserta_linea`, `prc_procesa`), Cargar (`prc_graba`) y sus `SystemMsg` los usan en vez del nombre fijo. Las firmas son las mismas |
  | `EncabezadoCsvY` + `EncabezadoBase()` (nueva) | En SFCL el encabezado se lee de la base (`fn_encabezado`, conceptos de `VTA_PAINT_Z`); en FACO sigue fijo |
  | Exportar Excel | Nombre `plantilla_carga_YZ_<pfx>.xlsx`; rangos hasta la última columna del país (`ColumnaExcel`, antes `BD` fijo); en SFCL la glosa de cada monto sale de `VTA_PAINT_Z` (`GlosaPaintZ`), la lista TIPO_CARGA agrega MODIFICAR, los textos de Instrucciones explican la cuadratura de Tottus, la Y1 automática y MODIFICAR, y el ejemplo usa sus columnas (`EjemploSFCL`) |
  | Cargar | El aviso de confirmación en SFCL explica INGRESAR (reemplaza; sin Y crea la Y1) y MODIFICAR (solo los montos informados) |
  | Salir | Con el rediseño del 17-11 el form quedó solo con `Unload Me` (sin `EjecutaCierreDiario`); la condición `FACO` del 11-11 deja de aplicar |

  FACO no cambia de comportamiento: todas las ramas nuevas están condicionadas a `Flg_Pais$ = "SFCL"` y las funciones nuevas devuelven para FACO lo mismo que antes.
  - **Prerrequisitos en la base de SFCL:** `docs/sql/FCDVT-10-carga-masiva-yz-sfcl/` (`INSTALAR.sql`: 02, 03, 04, 04b y 04c; `05` si corresponde; `01` junto con el exe).
  - **Qué probar:** en SFCL, Exportar Excel genera la plantilla con las 74 columnas de Tottus; Buscar y Cargar con los casos de `docs/sql/FCDVT-10-carga-masiva-yz-sfcl/pruebas_cargar/LEEME.md`. Regresión FACO: Exportar, Buscar y Cargar con `docs/sql/FCDVT-14-carga-masiva-yz-faco/pruebas_cargar/c01_ok.csv` dan lo mismo que antes.
- **FCDVT-10 (19-11-2026), Tottus con las reglas de Colombia:** a pedido del usuario la carga de Tottus quedó igual a la de FACO y solo cambian los campos de concepto (packages `_SFCL` reescritos en `docs/sql/FCDVT-10-carga-masiva-yz-sfcl/`, lista fija de 63 conceptos). En `Form174` (marcas `19-11-2026 FCDVT-10`, código anterior comentado; respaldo `FTEPROD/Form174.frm.bak_FCDVT-10_ReglasFACO`):

  | Bloque | Antes (11-11) | Ahora |
  |---|---|---|
  | Lista TIPO_CARGA de la plantilla | SFCL: INGRESAR y MODIFICAR | Todos: solo INGRESAR |
  | Comentario de los montos (SFCL) | INGRESAR: vacío = 0. MODIFICAR: vacío = no cambia | Vacío = 0 |
  | Mensaje de validación y glosa de TIPO_CARGA | SFCL: INGRESAR o MODIFICAR | "Debe ser INGRESAR." / "TIPO_CARGA. INGRESAR." |
  | Instrucciones (SFCL) | Y1 automática y MODIFICAR | 1 Z y al menos 1 Y; total Z (5 conceptos de venta) = suma de las Y; puntos 4 y 5 iguales a FACO |
  | Aviso de Cargar | SFCL: INGRESAR (con Y1) y MODIFICAR | El mismo de FACO |

  Sin cambio: `PaqueteCargaYZ` / `PaqueteGrabaYZ`, `EncabezadoBase` (ahora `fn_encabezado` devuelve la lista fija), `GlosaPaintZ`, `ColumnaExcel`, `EjemploSFCL`. FACO no cambia de comportamiento (los textos que se unificaron ya eran los de FACO).
  - **Prerrequisitos en la base de SFCL:** los packages `_SFCL` del 19-11 (`docs/sql/FCDVT-10-carga-masiva-yz-sfcl/`; en test, `07_migra_det_ancha.sql` + 03, 04, 04b y 04c). Con los packages del 11-11 el exe también funciona (mismas firmas), pero la base seguiría aceptando MODIFICAR y la Z sin Y.
  - **Qué probar:** `docs/sql/FCDVT-10-carga-masiva-yz-sfcl/pruebas_cargar/LEEME.md` (s01–s06 GRABADO; s07, s08 y s09 con MODIFICAR o sin Y en ERROR; s03 T6 y s10 rechazados en Cargar).
- **18-11-2026, resincronización con el form vivo:** `FTEPROD/Form174.frm` se rediseñó el 17-11 (form de 9015 a 7200, `Picture1`/`Image1`/`Image2` reubicados, `Grid1` más chico, `Grid1.Row`/`.Col` con mayúscula) y en ese rediseño **se perdió todo el bloque FCDVT-10 de SFCL**: el form volvió a llamar a los packages fijos de FACO y a la plantilla de 56 columnas. El 18-11 se volvió a aplicar el bloque sobre la versión viva (marcas `11-11-2026 FCDVT-10`): `PaqueteCargaYZ()`, `PaqueteGrabaYZ()`, `EncabezadoBase()`, `GlosaPaintZ()`, `ColumnaExcel()`, `EjemploSFCL()`, la rama SFCL de `EncabezadoCsvY`, los rangos hasta la última columna del país en Exportar Excel, la lista MODIFICAR, los textos de Instrucciones y los avisos de Cargar. También se restauraron los **46 caracteres acentuados** que el rediseño había dejado como U+FFFD (`extensi?n`, `N?mero`, `vac?o`, `d?a`, …): el archivo vuelve a ser Windows-1252 con CRLF (46 bytes altos, sin U+FFFD). Estado previo del disco: 43746 bytes, md5 `1941950c782174ac60031f9e36ad66fa`; no se guardó `.bak` porque no había otra copia en disco. Después de este cambio `archivos/Form174.frm` es **idéntica** a `FTEPROD/Form174.frm`.
- **FCDVT-285 (10-12-2026), plantilla de Chile:** el negocio reportó que a la plantilla de Exportar Excel de Chile le faltaba una columna. Revisado: las 101 columnas calzan una a una con la homologación del negocio. Lo que estaba mal era el armado de la hoja para Chile, que reutilizaba FACO: comentarios corridos (p. ej. `HORA` decía "N° de cierre de Y" y `VTA_MONTOBOL` decía "TIPO"), `HORA` (D) con validación de entero, formato de texto en E (`SECUENCIA`) y unas instrucciones con `TIPO`/`NRO_Y`. Se corrigió solo la rama `CHI` de `Command2_Click`, más `GlosaPaintZ` (con `Flg_Pais$` vacío busca `vta_localiz = 'CHI'`) y dos funciones nuevas, `GlosaColumnaZ` y `EjemploCHI`. **Qué probar:** con un usuario CHI, Exportar Excel → la hoja Carga tiene 101 columnas (A a CW), el comentario de cada encabezado es su concepto, `HORA` acepta "18:05", un monto con decimales se rechaza, `TIPO_CARGA` ofrece INGRESAR/MODIFICAR e Instrucciones no menciona TIPO ni NRO_Y; guardar como CSV → Buscar sin error de encabezado. Regresión: la plantilla de FACO y la de SFCL quedan iguales.
- **`Form175.frm`:** la copia viva también se rediseñó el 17-11 y difiere en diseño de `archivos/Form175.frm`, pero el código es el mismo (lee `vta_<pfx>carga_yz_log` y `..._det`, sin rama SFCL). No se tocó: si se quiere llevar el diseño nuevo a producción, copiar `FTEPROD/Form175.frm`.

### 2.5 `recaudacion.vbp`

Las únicas diferencias útiles son **cuatro líneas nuevas**, `Form=Form174.frm`, `Form=Form175.frm` (desde el 03-11), `Form=Form176.frm` (desde el 16-11, FCDVT-259) y `Form=Form177.frm` (desde el 09-12, FCDVT-27/FCDVT-32). En LOCAL van después de `Form=Form173.frm` (ver `diffs/recaudacion.vbp.diff`). Respaldos: antes de la de Form176, `FTEPROD/recaudacion.vbp.bak_FCDVT-259`; antes de la de Form177, `FTEPROD/recaudacion.vbp.bak_FCDVT-27_mes`.

Las demás diferencias son de ambiente y **no se llevan**:
- las rutas relativas de las 4 `Reference` (`..\Windows` contra `..\..\..\WINDOWS`);
- `MSCOMCTL.OCX` en minúsculas.

Por eso el `.vbp` no se copia entero: **en producción hay que agregar solo esas cuatro líneas**. También se pueden agregar los formularios desde el IDE con Proyecto → Agregar formulario.

### 2.6 `Form175.frm` + `Form175.frx`: Detalle del Log de la Carga Masiva de Y y Z (FCDVT-14), nuevo

Se abre con un clic en una fila de la grilla de `Form174` (`Grid1_Click`; el clic en el encabezado no abre nada), que llama a `Form175.MuestraLog(carga, fecha, local, terminal, estado, mensaje)`. Es modal y tiene el mismo aspecto que Form174: el `.frx` es una copia binaria de `Form174.frx` (mismas imágenes y offsets).

| Control o rutina | Qué hace |
|---|---|
| `lblGrupo` / `lblMensaje` | Carga, fecha, local, terminal y estado del grupo, y su `res_mensaje` |
| `Grid1` (`LlenaGrillaLog`) | Todo el log del grupo, desde `vta_<pfx>carga_yz_log`. Muestra las líneas del archivo que forman el grupo (según `vta_<pfx>carga_yz_det`) y los mensajes RESUMEN y, desde el 04-11, GRABADO (resultado de Cargar) del grupo, que no tienen línea. Columnas: Línea, Tipo (Y/Z), N° Y, Etapa, Campo, Valor y Motivo; con motivos largos la fila se hace más alta. Si el grupo no tiene log (CARGADO), lo indica en una fila. Desde el 03-11 las tablas se arman con `PrefijoCargaYZ()` (multipaís; Chile sin prefijo) |
| Salir (`Command3`) | `Unload Me` |

- **OCX:** `MSFLXGRD.OCX`, que ya está en el `.vbp`.
- **Prerrequisitos en la base:** los mismos de Buscar (§2.4). Solo lee, con el patrón de Recordset de solo lectura.
- **No muestra** las líneas que no pertenecen a ningún grupo (fecha, local o terminal ilegibles, o número de campos distinto de 56), porque no tienen fila en la grilla de Form174. Se ven en `VTA_FACOCARGA_YZ_LOG` (consulta 3 de `docs/sql/FCDVT-14-carga-masiva-yz-faco/06_pruebas.sql`).
- **Qué probar:** Buscar con `docs/sql/FCDVT-14-carga-masiva-yz-faco/pruebas/p01_campos_malos.csv`, clic en 02-10 T2: línea 6, LECTURA, HORA, `25:00`, "Hora fuera de rango". En 09-10 T2: la línea del TIPO vacío y la fila RESUMEN. En 01-10 T1 (CARGADO): "Sin errores registrados para este grupo".

### 2.7 `Form176.frm` + `Form176.frx`: Exportar Cierres Y y Z (plantilla de carga) (FCDVT-259; Tottus desde FCDVT-287), nuevo

Se abre desde el botón Y ▸ "Exportar Cierres Y y Z" (`EXPYZ`, permiso 461, §2.3). FACO y SFCL (Tottus Chile desde FCDVT-287): en otro país avisa y deja Exportar deshabilitado. Mismo aspecto que Form174: el `.frx` es una copia binaria de `Form174.frx` (mismas imágenes y offsets). Tiene `Option Explicit`.

| Control o rutina | Qué hace |
|---|---|
| `Frame1` "Criterio" | `Combo1` Local (llenado con `ProLeeLocales` según el perfil; si ve más de un local, "0-TODOS LOS LOCALES" al comienzo, como Form43), `Combo3` Terminal (`LeeTerminales`: 0 + los vigentes del local a la Fecha Inicio; con local 0 solo 0), `DTPicker1` Fecha Inicio y `DTPicker2` Fecha Fin, y la ayuda "Local 0 = todos… · Terminal 0 = todos…" |
| Fechas | Hoy = fecha del servidor (`LeeFechaServidor`; si falla, la del equipo). Por defecto **ayer** en las dos. Los calendarios no dejan elegir después de ayer (`MaxDate`); **sin límite hacia atrás** (17-11-2026: se quitó el `MinDate = hoy − 2` anterior) |
| Exportar (`Command1`) | Valida: local elegido; Fecha Fin ≥ Fecha Inicio ("La Fecha Fin no puede ser anterior a la Fecha Inicio"); Fecha Fin ≤ ayer ("La Fecha Fin debe ser anterior a hoy": Buscar no acepta cierres del día); **rango Fecha Fin − Fecha Inicio ≤ 2 días, es decir hasta 3 días incluidos** ("El rango entre Fecha Inicio y Fecha Fin no puede superar 3 dias (dias incluidos)"; 17-11-2026: reemplaza el "Fecha Inicio ≥ hoy − 2" anterior y **no hay límite hacia atrás**). Lee `PKG_F8_EXPORTA_MASIVA_YZ_FACO.fn_encabezado` y `fn_lineas(local, terminal, inicio, fin, grupo)` (`grupo` = `LOCALUSER` solo si el local es 0 y el perfil es de grupo, 1 o 5). Sin líneas: «No existen cierres Y/Z para los filtros seleccionados» y no pide ruta. Con líneas: "Guardar como" con `carga_Y_compensa_<ddmmyyyy>_<ddmmyyyy>.csv`, escribe el encabezado y una línea por cierre (`;`, CRLF) y muestra en `Frame2` el archivo y "N filas (T terminales · Y Y y Z Z)" |
| Salir (`Command3`) | `Unload Me` |

- **OCX:** `mscomct2.ocx` (DTPicker) y `COMDLG32.OCX`, que ya están en el `.vbp`. No usa Excel.
- **Prerrequisitos en la base:** `docs/sql/FCDVT-259-exporta-yz-faco/INSTALAR.sql` (02/03 `PKG_F8_EXPORTA_MASIVA_YZ_FACO` solo FACO), `04` si el exe usa otro usuario y `01` (menú 461) junto con el exe. El package usa `PKG_F8_CARGA_MASIVA_YZ_FACO.c_encabezado` (FCDVT-14). Sin el package, Exportar muestra el error de Oracle.
- **Qué probar:** `docs/sql/FCDVT-259-exporta-yz-faco/pruebas/README.md` (graba un día con Form174, exporta, Z armada, filtros sin cierres, validaciones de fechas y recarga del CSV en Form174 ▸ Buscar sin cambios: grupos CARGADO).
- **Límites:** un terminal-día FACO con Y y sin Z en libvta sale con una **Z armada** con la suma de sus Y (identificación de la última Y), para que el CSV se pueda volver a cargar. Montos con decimales o identificación nula en libvta salen tal cual y Buscar los rechaza. Form176 no exporta cierres de hoy (Fecha Fin hasta ayer), porque Buscar rechaza las fechas de hoy. Desde el 17-11-2026 el rango exportable es de hasta **3 días incluidos** terminando ayer.
- **FCDVT-287 (30-11-2026, Tottus Chile):** el formulario y los filtros son los mismos; en `SFCL` Exportar usa `PKG_F8_EXPORTA_MASIVA_YZ_SFCL` (`docs/sql/FCDVT-287-exporta-yz-sfcl/02` y `03`) mediante `PaqueteExportaYZ()`, que elige el package por `Flg_Pais$`. Ese package devuelve el encabezado de 74 columnas de Tottus (`PKG_F8_CARGA_MASIVA_YZ_SFCL.c_encabezado`), los montos **truncados a entero** (la plantilla solo acepta `^-?[0-9]{1,15}$`) y falla con **ORA-20006** si una columna del encabezado no existe en `VTA_SFCLLIBVTA` ni en `VTA_SFCLZZZ` (en FACO salía 0 en silencio). La Z armada se mantiene. Prerrequisitos: `docs/sql/FCDVT-287-exporta-yz-sfcl/INSTALAR.sql` (después de FCDVT-10), `04` si el exe usa otro usuario y `01_menu_exporta_yz_sfcl.sql` junto con el exe. Pruebas: `docs/sql/FCDVT-287-exporta-yz-sfcl/pruebas/LEEME.md`. Respaldo: `FTEPROD/Form176.frm.bak_FCDVT-287`.
- **FCDVT-285 (30-11-2026, Falabella Chile):** el formulario y los filtros son los mismos; en `CHI` (o `Flg_Pais$ = ""`) `PaqueteExportaYZ()` devuelve `PKG_F8_EXPORTA_MASIVA_Z` (`docs/sql/FCDVT-285-exporta-z-chi/02` y `03`), `mHabilitado` pasa a `(FACO Or SFCL Or CHI Or "")` y un helper `EsSoloZ()` adapta los textos y el conteo a "solo Z". Ese package devuelve el encabezado de **101 columnas** de Chile (`PKG_F8_CARGA_MASIVA_Z.c_encabezado`, sin `TIPO` ni `NRO_Y`), devuelve solo `vta_tiporeg = 'F8'` (sin Y ni Z armada), los montos **truncados a entero** y falla con **ORA-20006** si falta una columna. El mensaje sin cierres es «No existen cierres Z para los filtros seleccionados» y el nombre de archivo `carga_Z_compensa_<ddmmyyyy>_<ddmmyyyy>.csv`. Prerrequisitos: `docs/sql/FCDVT-285-exporta-z-chi/INSTALAR.sql` (después de FCDVT-1), `04` si el exe usa otro usuario y `01_menu_exporta_z.sql` junto con el exe. Pruebas: `docs/sql/FCDVT-285-exporta-z-chi/pruebas/LEEME.md`. Respaldo: `FTEPROD/Form176.frm.bak_FCDVT-285`.
- **17-11-2026 (regla de fechas):** los calendarios quedan con **ayer por defecto** y tope ayer, **sin `MinDate`** (se eliminó el límite "hoy − 2"), y Exportar valida un **rango máximo de 3 días incluidos** entre Fecha Inicio y Fecha Fin (`DateDiff("d", vIni, vFin) > 2`). El mismo día se detectó que la copia de `FTEPROD/Form176.frm` en disco tenía **todo el bloque de fechas comentado** (prueba local: sin `mHoy`, el aviso de Exportar mostraba "hoy (30-12-1899)" y no dejaba exportar nada); el cambio lo restaura junto con la regla nueva. Estado previo: `FTEPROD/Form176.frm.bak_FCDVT-259_fechas` (md5 `822c2761…`). Nota: la copia congelada del 16-11 (`6d52d22b…`) tenía el bloque activo, así que ese comentado era un desvío posterior del disco.
- **18-11-2026 (bloque "Resultado de la exportación"):** `Frame2` pasa de 1815 a 2490 twips y el form de 5520 a 6180; `lblArchivo` (615 de alto) queda solo con la ruta, la frase de formato se separó en `lblFormato` (nuevo, gris, TabIndex 19), `lblCierres` bajó a 1530, `lblNota` a 1950 y los botones a 5460. Antes la ruta con el texto de formato se partía en 3 líneas y la tercera quedaba tapada por "Cierres exportados" (`lblArchivo` terminaba en 1095 y `lblCierres` empezaba en 1080). La ruta completa queda además en el `ToolTipText` de `lblArchivo`. Sin cambios en `.frx`.

### 2.8 `Form159.frm`: Envío Contable, cambiar la fecha contable antes del envío (FCDVT-27 Chile, FCDVT-32 Colombia)

`Form159` ya tenía el botón **Actualiza Fecha** (`btnActFecha`), el cuadro oculto `Txtfechacontable` y el modal `FrmFechaContable` (DTPicker). Hasta ahora el botón solo aparecía y operaba en el estado **CON ERROR EN SAP** (corregir después del rechazo de SAP), con `cambiarFechaContable` → `PKG_FR_F8_INT_SAP.PRC_UPDATE_F8_FECHA_CONTABLE` (que actualiza `sap_enviados_fr`). FCDVT-27 pasa a una función nueva `cambiarFechaContableNueva` → package nuevo `PKG_F8_CAMBIA_FECHA_CONTABLE` (solo Chile, `Flg_Pais$ = ""`), **solo compensaciones** (`a_operacion = 'COMPENSA'`): en `CON ERROR EN SAP` actualiza `sap_enviados_fr.d_fecha_contable` (por `a_id_guid` + `a_numero_paquete`); en `POR ENVIAR` guarda la fecha en `VTA_CAMBIO_FECHA_CONTABLE` (clave `a_numero_paquete`) y `btnEnviar_Click` la aplica con `obtenerFechaContable` antes de enviar.

| Bloque (marca `xintec-nruz 01-12-2026`) | Dónde | Qué hace |
|---|---|---|
| Perfil autorizado | `btnActFecha_Click` | Solo `PERFIL_USER_ADM` (9) y `PERFIL_USER_CTRCAJACENTRAL` (-14); desde el 03-12-2026 también `PERFIL_USER_DIEZ` (10); el resto recibe "Acceso denegado" |
| Visibilidad | `cmbEstado_Click` (dos ramas) | `btnActFecha` se muestra en `POR ENVIAR` y `CON ERROR EN SAP`, solo Chile y solo a los perfiles autorizados |
| Visibilidad tras buscar | `btnBuscar_Click` (03-12-2026) | al terminar `listarAsociacion("", 1)` llama a `cmbEstado_Click` para recalcular la visibilidad; antes el botón solo se reevaluaba al tocar el combo Estado y en `POR ENVIAR` no aparecía tras "Buscar" |
| Columna del check | `btnActFecha_Click` | `marcado` se lee de la columna 21 en `CON ERROR EN SAP` y de la 19 en `POR ENVIAR` (igual que `btnEnviar_Click`) |
| Solo compensaciones | `btnActFecha_Click` | Solo procesa filas con `operacion = "COMPENSA"`; fecha en `yyyymmdd` |
| Bucle de actualización | `btnActFecha_Click` | `CON ERROR EN SAP`: filas `estado = "CON ERROR EN SAP"` marcadas. `POR ENVIAR`: filas no `ENVIADO` marcadas, refresca `Grid1` en memoria. Avisa la cantidad |
| Sin re-búsqueda | `btnActFecha_Click` | En `POR ENVIAR` **no** re-busca (la re-búsqueda recalcula `sysdate` y perdería la corrección); en `CON ERROR EN SAP` sí |
| Override al enviar | `btnEnviar_Click` | Para `COMPENSA` en `POR ENVIAR`, `obtenerFechaContable(paquete, fechCont)` reemplaza `fechCont` con la fecha corregida de `VTA_CAMBIO_FECHA_CONTABLE` antes de `enviarSap` |

- **Alcance:** solo Falabella Chile (`Flg_Pais$ = ""`). Sin cambios para SFCL/FACO/otros. También se actualizó el `ToolTipText` del botón (antes decía "Actualiza Fecha Contable Error SAP").
- **Límites:** la corrección es **por paquete** (`a_numero_paquete`): un paquete puede tener varias filas y todas las que se envíen toman la fecha corregida. Volver a `Buscar` recalcula la fecha contable en la grilla (`trunc(sysdate)`) aunque el override siga guardado y se aplique al enviar (por eso "Actualiza Fecha" no re-busca). La tabla no se limpia sola: Q7 de `docs/sql/FCDVT-27-cambia-fecha-contable-chi/05_pruebas.sql` lista los overrides de paquetes ya enviados para purgarlos a mano.
- **Fuera de esta tarea (por decisión):** no se valida período contable cerrado (HU-08.3) y no hay auditoría/log (HU-08.4): solo se actualiza `d_fecha_contable`.
- **Prerrequisitos en la base:** `docs/sql/FCDVT-27-cambia-fecha-contable-chi/INSTALAR.sql` (01 tabla `VTA_CAMBIO_FECHA_CONTABLE` + 02 spec + 03 body de `PKG_F8_CAMBIA_FECHA_CONTABLE`) y `04_grants_sinonimos.sql` aparte (grant execute al usuario app, en test `UINTRANETTS`). Sin el package, cada "Actualiza Fecha" muestra un error de Oracle y la fecha no cambia. No se toca `PKG_FR_F8_INT_SAP`.
- **Qué probar:** con un perfil ADM en Chile, filtrar Envío Contable por estado `POR ENVIAR`, marcar filas y actualizar la fecha: el aviso debe informar la cantidad y la grilla refrescar con la fecha nueva. Con `CON ERROR EN SAP` se mantiene el comportamiento anterior. Un perfil sin permiso no ve el botón; si lo invoca, recibe "Acceso denegado". En SFCL/FACO el botón no aparece.

**Revisión del 02-12-2026 (FCDVT-27):** en producción, en `CON ERROR EN SAP`, el botón también procesaba las operaciones que **no** son `COMPENSA` con `cambiarFechaContable` → `PKG_FR_F8_INT_SAP.PRC_UPDATE_F8_FECHA_CONTABLE` (fecha en `yyyymmdd`, que ese procedimiento graba en `N_IDPAREO`). El cambio del 01-12 lo había limitado a `COMPENSA`; se restaura tal cual (marca `xintec-nruz 02-12-2026 FCDVT-27`). En Chile la operación 22 en `CON ERROR EN SAP` sigue sin poder marcarse (`Grid1_Click`/`DblClick`, como en producción), así que en la práctica afecta a las demás operaciones no `COMPENSA`.

**Perfil DIEZ (10), 03-12-2026 (FCDVT-27 + FCDVT-32):** se agrega `PERFIL_USER_DIEZ` (10, `Módulo1.bas:174`) a la condición de perfil en los cinco puntos donde se evalúa (marcas `xintec-nruz 03-12-2026 FCDVT-27` en las ramas de Chile y `FCDVT-32` en las de Colombia): el guard de `btnActFecha_Click` (común a ambos países) y las cuatro ramas de visibilidad de `cmbEstado_Click` (Chile y FACO, con y sin operación elegida). Motivo: habilitar la prueba y el uso del botón con el perfil 10. No hay cambios en la base (el control de perfil es solo del exe) ni en `FrmFechaContable`. La regla de negocio pasa a ser 9 / -14 / 10.

**Visibilidad tras "Buscar", 03-12-2026 (FCDVT-27):** `btnBuscar_Click` llama a `cmbEstado_Click` después de `listarAsociacion("", 1)` (marca `xintec-nruz 03-12-2026 FCDVT-27`). Motivo: la visibilidad de `btnActFecha` solo se recalculaba en `cmbEstado_Click`, así que al entrar, elegir `POR ENVIAR` y pulsar "Buscar" el botón quedaba como estaba; ahora se recalcula solo. También deja `btnEnviar.Enabled` coherente con el estado elegido.

**Fecha dentro del mes y distinta de la fecha de venta, 09-12-2026 (FCDVT-27 + FCDVT-32):** criterio nuevo de los dos tickets ("solo puedo seleccionar una fecha dentro del mes actual, hasta fin de mes, y la fecha contable debe ser distinta a la fecha de venta"). Marcas `xintec-nruz 09-12-2026 FCDVT-27/FCDVT-32`. Solo exe; sin cambios en la base.

| Bloque | Dónde | Qué hace |
|---|---|---|
| Modal | `Form177.frm` (`Form_Load`, `CmdAceptar_Click`, `FechaServidorMes`) | Solo si `Form159.cmbEstado` = `POR ENVIAR` (`mSoloMes`); en otro estado deja `Date - 1` sin límites, como antes. En POR ENVIAR toma la fecha del servidor (`LeeFechaServidor`) y limita el DTPicker con `MinDate` = día 1 y `MaxDate` = último día del mes. Por defecto propone ayer, o el día 1 si ayer cae en el mes anterior. Aceptar vuelve a validar el rango |
| Validación | `Form159.btnActFecha_Click` → `validaFechaContableNueva` (función nueva) | Solo en `POR ENVIAR`, después del modal y antes de la confirmación: (1) rango del mes actual; (2) recorre las filas que el bucle va a actualizar (marcadas en col 19, no `ENVIADO`, y en Chile solo `COMPENSA`) y compara su "Fech Ven." (col 9, `D_FECHA_VENTA`) con la fecha nueva. Si alguna coincide avisa con los paquetes (hasta 10) y **no actualiza ninguna** |

- `Form177` sustituye a `FrmFechaContable` en `Form159` desde el commit del 09-12 (estaba en `archivos/` pero no en `FTEPROD/` ni en el `.vbp`). `FrmFechaContable` sigue en el proyecto y desde el 14-12-2026 vuelve a usarse en CON ERROR EN SAP (`actFechaConErrorProd`, copia literal de producción).
- **CON ERROR EN SAP no cambia** (aclaración del usuario, 09-12-2026: la tarea es solo para POR ENVIAR): calendario sin límite, ayer por defecto, sin validar contra la fecha de venta; mismo flujo de actualización y re-búsqueda que antes.
- **Qué probar:** en CON ERROR EN SAP (Chile y Colombia) se puede elegir cualquier fecha, incluida la de venta o una del mes anterior, y actualiza como antes. En POR ENVIAR: el calendario no deja salir del mes en curso; una fecha igual a la "Fech Ven." de una fila marcada bloquea todo y lista el paquete; una fecha válida actualiza igual que antes (Chile compensaciones, Colombia 22 y compensaciones); el día 1 del mes la fecha propuesta queda dentro del rango.

**FCDVT-32 (Colombia, `Flg_Pais$ = "FACO"`), marcas `xintec-nruz 02-12-2026 FCDVT-32`:**

| Bloque | Dónde | Qué hace |
|---|---|---|
| Visibilidad | `cmbEstado_Click` (rama `ElseIf FACO` nueva y rama sin operación) | `btnActFecha` en `POR ENVIAR` y `CON ERROR EN SAP` para los perfiles 9 / -14 / 10; con operación elegida deja `btnEnviar` habilitado |
| Actualizar | `btnActFecha_Click` | Todas las operaciones. `CON ERROR EN SAP`: filas marcadas (col 21) en ese estado. `POR ENVIAR`: filas marcadas (col 19) no `ENVIADO`; refresca la grilla en memoria (col 10 y, en `RC.`, col 4) sin re-buscar. Solo cuenta las que se grabaron bien |
| Override al enviar | `btnEnviar_Click` | En `POR ENVIAR`, para las filas que se envían, `obtenerFechaContableFaco(paquete)`: si hay corrección reemplaza `fechCont` y, en `RC.`, `pareo` (`yyyymmdd`) antes de `enviarSap`. Si falla la lectura muestra el error (no lo oculta) y envía con la fecha de la grilla |
| Reenvío de la 22 | `cmbOpera_Click`, `listarAsociacion`, `Grid1_Click`, `Grid1_DblClick` | En FACO ya no se bloquea Enviar ni la marca de filas para la operación 22 en `CON ERROR EN SAP`. El reenvío es el existente: `cambiarEstado` → `PKG_FACO_F8_INT_SAP.PRC_UPDATE_F8` (pasa a `POR ENVIAR A SAP`). Perú y los demás países siguen igual |
| Funciones nuevas | `cambiarFechaContableFaco`, `obtenerFechaContableFaco` | Llaman a `PKG_F8_CAMBIA_FEC_CONT_FACO.prc_cambia_fecha_contable` / `fnc_get_fecha_contable` |

- **Prerrequisitos en la base (Colombia):** `docs/sql/FCDVT-32-cambia-fecha-contable-faco/INSTALAR.sql` (01 tabla `VTA_FACOCAMBIO_FECHA_CONTABLE` + 02 spec + 03 body de `PKG_F8_CAMBIA_FEC_CONT_FACO`) y `04_grants_sinonimos.sql` aparte. Sin el package, "Actualiza Fecha" en Colombia muestra un error de Oracle, y al enviar en `POR ENVIAR` sale un aviso por fila marcada (se envía con la fecha de la grilla). No se toca `PKG_FACO_F8_INT_SAP`.
- **Límites (iguales a Chile):** la corrección es por paquete; volver a `Buscar` muestra la fecha recalculada aunque el override siga guardado; la tabla no se limpia sola. En `CON ERROR EN SAP` la fecha cambia en `SAP_ENVIADOS_FACO` al confirmar, antes de reenviar. No hay validación de período cerrado (el BPMN la menciona; queda pendiente igual que HU-08.3).
- **Qué probar (Colombia):** perfil ADM, operación 22, `POR ENVIAR`: marcar, Actualiza Fecha (cambian "Fech Con." y "Fech Envío"), Enviar → en `SAP_ENVIADOS_FACO` `D_FECHA_CONTABLE` y `N_IDPAREO` con la fecha nueva (Q4 de `docs/sql/FCDVT-32-cambia-fecha-contable-faco/05_pruebas.sql`). Una operación de compensación (p. ej. 8) solo cambia `D_FECHA_CONTABLE`. Operación 22 `CON ERROR EN SAP`: se puede marcar, Actualiza Fecha y Enviar → pasa a `POR ENVIAR A SAP` con la fecha nueva. Perfil sin permiso: no ve el botón. Perú/Tottus sin cambios.
- **Qué probar (Chile, regresión):** una operación no `COMPENSA` en `CON ERROR EN SAP`, marcada: Actualiza Fecha vuelve a llamar a `PRC_UPDATE_F8_FECHA_CONTABLE`, como en producción.

**Fecha de venta y fecha contable editables en Colombia, 09-12-2026 (FCDVT-32) - reemplazado el 11-12-2026, ver el bloque del final de esta sección -, marcas `xintec-nruz 09-12-2026 FCDVT-32`:** la captura del ticket (actualizada el 09-12) marca las columnas **"Fech Ven."** y **"Fech Con."**. Decisiones del usuario: dos calendarios con una casilla cada uno; la regla del mes actual solo para la contable; la venta, hasta hoy; la contable final distinta de la venta final de cada fila; en la 22 se agrega la venta y se mantiene lo de antes; **solo POR ENVIAR** (en CON ERROR EN SAP sigue cambiándose solo la contable). Chile no cambia.

| Bloque | Dónde | Qué hace |
|---|---|---|
| Modal | `Form177.frm`: controles nuevos `chkContable`, `chkVenta`, `DTPfechaventa` (ocultos en el diseño); `Form_Load`, `CmdAceptar_Click`, `CmdCancelar_Click`, `chkContable_Click`, `chkVenta_Click` | Solo si `Flg_Pais$ = "FACO"` y estado `POR ENVIAR` (`mDosFechas`): muestra las dos casillas y el segundo calendario (venta: ayer por defecto, tope hoy), agranda el formulario y baja los botones. Aceptar exige al menos una casilla y devuelve `Form159.Txtfechacontable` y `Form159.FechaVentaNueva` (`""` = esa fecha no cambia). En los demás casos el modal queda igual que antes |
| Variable | `Form159`, declaraciones | `Public FechaVentaNueva As String`, se limpia antes de abrir el modal |
| Validación | `btnActFecha_Click` → `validaFechasFaco` (nueva) | En Colombia POR ENVIAR reemplaza a `validaFechaContableNueva`: contable dentro del mes actual; venta no posterior a hoy (servidor); en cada fila a actualizar, la contable final (la nueva o la de la grilla: col 4 en `RC.`, col 10 en las demás) distinta de la venta final (la nueva o la col 9). Si alguna coincide avisa con los paquetes y no actualiza ninguna. Confirmación con las dos fechas |
| Actualizar | `btnActFecha_Click`, rama FACO POR ENVIAR | `cambiarFechasFaco(paquete, contable, venta)` → `PKG_F8_CAMBIA_FEC_CONT_FACO.prc_cambia_fechas` (antes `cambiarFechaContableFaco`, que sigue para CON ERROR). Refresca en memoria col 10 / col 4 si cambió la contable y col 9 si cambió la venta |
| Enviar | `btnEnviar_Click` | Además de la contable, `obtenerFechaVentaFaco(paquete)`: si hay venta corregida reemplaza `fechaVen` antes de `enviarSap` (`PRC_INS_SAP_ENVIADOS` la graba en `SAP_ENVIADOS_FACO.D_FECHA_VENTA`) |
| Funciones nuevas | `cambiarFechasFaco`, `obtenerFechaVentaFaco`, `validaFechasFaco` | La segunda muestra el error si falla y envía con la fecha de la grilla |

- **Prerrequisito en la base:** en una base que ya tiene la versión del 02-12 (test), `docs/sql/FCDVT-32-cambia-fecha-contable-faco/ACTUALIZAR_FECHA_VENTA.sql` (`01b`: `D_FECHA_VENTA` nueva y `D_FECHA_CONTABLE` acepta NULL; `02`/`03`: `prc_cambia_fechas` y `fnc_get_fecha_venta`). En una base nueva, `INSTALAR.sql` ya incluye el `01b`. Grants y sinónimo no cambian. Sin esto, en Colombia POR ENVIAR "Actualiza Fecha" da error de Oracle (PLS-00302) y no graba.
- **Límites:** una fecha ya corregida no se puede "des-corregir" desde la pantalla (dejar la casilla sin marcar conserva lo guardado). Volver a `Buscar` muestra las fechas originales aunque la corrección siga guardada y se aplique al enviar; la validación de "contable ≠ venta" usa lo que se ve en la grilla.
**Revisión `f8-revisor` del 09-12-2026 (FCDVT-32, fecha de venta), marcas `xintec-nruz 09-12-2026 FCDVT-32 (revision)`, respaldo `FTEPROD/Form159.frm.bak_FCDVT-32_rev`:**

| Hallazgo | Corrección |
|---|---|
| La regla "contable ≠ venta" no veía las correcciones ya guardadas (la búsqueda muestra las fechas originales), así que se podía terminar con las dos iguales cambiando una y después la otra | `validaFechasFaco`: la fecha que no se cambia se toma primero de la corrección guardada (`obtenerFechaContableFaco` / `obtenerFechaVentaFaco`) y solo si no hay, de la grilla. Además `prc_cambia_fechas` rechaza con **ORA-20003** que las dos fechas guardadas queden iguales (no graba) |
| Si fallaba la lectura de la corrección al enviar, el paquete se enviaba igual con la fecha original | `obtenerFechaContableFaco` y `obtenerFechaVentaFaco` tienen un parámetro opcional `hayError` (Boolean, ByRef). En `btnEnviar_Click` la fila con error **no se envía** (`saltarFila`) y al final se avisa cuántas quedaron. Esto cambia la decisión D-07 del 02-12 (antes se enviaba con la fecha de la grilla) |
| Al cerrar `Form177` con la X quedaba la fecha contable de la actualización anterior y se podía volver a aplicar | `btnActFecha_Click` limpia `Txtfechacontable` antes de abrir el modal (todos los países) |
| `99_rollback.sql` parte 4 pedía la versión del 02-12, que no estaba guardada | Spec y body del 02-12 en `docs/sql/FCDVT-32-cambia-fecha-contable-faco/version_20261202/`; la parte 4 queda como **opcional** (el exe anterior funciona con el package nuevo) |
| `00_LEEME.md` desactualizado | Pasos con `01b` y `ACTUALIZAR_FECHA_VENTA.sql`, fila del `03` con las funciones nuevas, rollback parte 4 |

- `errLectura` (en `btnEnviar_Click`) y `kErr` (en `validaFechasFaco`) se declaran `As Boolean`: se pasan ByRef a un parámetro Boolean y, sin `Dim`, serían Variant y VB6 no compilaría ("ByRef argument type mismatch").
- No se corrigieron: las marcas anidadas de `INI/FIN` al final de `Form159` (solo es cosmético y ya venía así) y el posible ORA-00001 si dos usuarios corrigen a la vez un paquete que todavía no tiene corrección (el exe lo muestra y no lo cuenta).
- **Qué probar además:** cambiar solo la venta de un paquete, volver a Buscar y cambiar solo la contable a la misma fecha: debe bloquear. Instalar el exe sin `ACTUALIZAR_FECHA_VENTA.sql` y pulsar Enviar con filas marcadas: aparece el error y esas filas no se envían (aviso final).

- **Qué probar (Colombia, POR ENVIAR):** (1) compensación 8: marcar, cambiar solo la venta → col 9 cambia, col 10 no; Enviar → Q4 de `05_pruebas.sql` con `OK = S` y `d_venta_sap` = override. (2) Cambiar las dos fechas a valores distintos → ambas columnas cambian. (3) Elegir la misma fecha en las dos, o una venta igual a la "Fech Con." de una fila → bloquea y lista el paquete. (4) Contable fuera del mes → no deja; venta futura → no deja. (5) Ninguna casilla → pide marcar una. (6) Operación 22: la venta cambia col 9; la contable cambia col 4 y col 10 como antes. (7) CON ERROR EN SAP y Chile: el modal muestra un solo calendario, como antes.

**Disposición del modal, 10-12-2026 (FCDVT-27 + FCDVT-32):** el `Form177.frm` de `FTEPROD/` había quedado con el cliente agrandado a **4890 × 2040** twips conservando las coordenadas del diseño chico, así que en Falabella Chile se veían 825 twips entre "Fecha Contable" y el calendario, márgenes desiguales (360/915), la etiqueta 60 twips más abajo que el calendario y los botones separados y desalineados. Se volvió al cliente **4140 × 1275** con márgenes simétricos de 240 twips: `Label1`, `chkContable` y el segundo check (`chkVenta`, hoy `chkEnvio`) en `Left 240`, ancho 1620 y `Top 300`/`780` (centro vertical 427, el mismo del DTPicker); los dos calendarios en `Left 2085`, ancho 1815; `CmdAceptar` y `CmdCancelar` iguales de 1455, en `Left 465`/`2220` y `Top 720`. En Colombia, con el segundo calendario, los botones pasan a `Top 1260` y el cliente a **1815** (`Me.Height + 540`, antes +480 y botones a 1200). Solo diseño: no cambia ninguna validación ni el flujo de fechas. Respaldo del estado anterior: `FTEPROD/Form177.frm.bak_FCDVT-27_disposicion`. Los respaldos de `Form177` que citaban las entradas del 09-12 (`…bak_FCDVT-32_venta`, `…bak_FCDVT-27_mes`) no estaban en el disco y el `MANIFIESTO_FCDVT-27.md5` apuntaba a un hash que tampoco correspondía; ambos quedan corregidos. Sin `.frx` (el formulario no tiene controles con recursos) y **sin compilar**.

**Fecha de envío en vez de la fecha de venta, 11-12-2026 (FCDVT-32, Colombia), marcas `xintec-nruz 11-12-2026 FCDVT-32`, respaldos `FTEPROD/Form159.frm.bak_FCDVT-32_fechaenvio` y `FTEPROD/Form177.frm.bak_FCDVT-32_fechaenvio`:** el criterio del 09-12 (corregir la fecha de venta) **se reemplaza**: la fecha de venta no se edita. En **POR ENVIAR**, **operación 22 (Recaudaciones)**, "Actualiza Fecha" muestra **dos calendarios independientes**:

- **Fecha Contable** → col 4 "Fech Con." (`N_IDPAREO`, `yyyymmdd`). Solo dentro del mes actual (sin cambios respecto del 09-12).
- **Fecha Envío** → col 10 "Fech Envío." (`D_FECHA_CONTABLE`). Ayer por defecto, tope hoy, sin límite de mes.

En las demás operaciones hay un solo calendario (Fecha Contable → col 10). En CON ERROR EN SAP todo sigue como el 02-12 y Chile no cambia.

| Bloque | Dónde | Qué hace |
|---|---|---|
| Modal | `Form177.frm`: `chkEnvio` y `DTPfechaenvio` (antes `chkVenta` y `DTPfechaventa`), `CmdAceptar_Click`, `CmdCancelar_Click`, `chkEnvio_Click`, `Form_Load` | `mDosFechas` pasa a `Flg_Pais$ = "FACO"` **y** operación 22 (`Split(Form159.cmbOpera.Text, "-")(0)`); en las demás operaciones de Colombia y en Chile el modal queda con un solo calendario. Devuelve `Form159.Txtfechacontable` y `Form159.FechaEnvioNueva` (`""` = no se cambia). Al envío se le pone `MaxDate` = hoy y ningún `MinDate` |
| Variable | `Form159`, declaraciones | `Public FechaVentaNueva` → `Public FechaEnvioNueva` |
| Validación | `validaFechasFaco(sContable, sEnvio)` (reescrita) | Mes actual solo para la contable; tope hoy para el envío; en cada fila a actualizar la contable final se compara con la "Fech Ven." (col 9): la corrección ya guardada (`obtenerFechaIdPareoFaco` en `RC.`, `obtenerFechaContableFaco` en las demás) o la de la grilla (col 4 / col 10). El envío no se compara. La validación corre antes de confirmar |
| Actualizar | `btnActFecha_Click`, rama FACO POR ENVIAR | `cambiarFechasFaco(paquete, D_FECHA_CONTABLE, D_FECHA_IDPAREO)` → `prc_cambia_fechas`: en la 22 la Fecha Envío va a `D_FECHA_CONTABLE` y la Fecha Contable a `D_FECHA_IDPAREO`; en las demás solo la contable a `D_FECHA_CONTABLE`. Refresca col 10 y col 4; la col 9 no se toca |
| Enviar | `btnEnviar_Click` | Se quita la fecha de venta (`obtenerFechaVentaFaco`, `fechaVen`); en `RC.` `obtenerFechaIdPareoFaco` → `fnc_get_fecha_idpareo` reemplaza `pareo` (`yyyymmdd`). La contable sigue con `obtenerFechaContableFaco` (col 10) |
| Funciones | `cambiarFechasFaco`, `obtenerFechaIdPareoFaco` y `validaFechasFaco` | `obtenerFechaVentaFaco` se elimina |

- **Base:** `docs/sql/FCDVT-32-cambia-fecha-contable-faco/01` crea la tabla con `D_FECHA_CONTABLE` y `D_FECHA_IDPAREO` (las dos con `NULL`) y sin `D_FECHA_VENTA`; `prc_cambia_fechas(p_numero_paquete, p_fecha_contable, p_fecha_idpareo)` recibe `yyyymmdd` o `NULL`, conserva lo guardado con `NVL` y solo falla con **ORA-20002** si las dos vienen `NULL` (se quita el ORA-20003: la comparación con la venta la hace el exe). `fnc_get_fecha_venta` se reemplaza por `fnc_get_fecha_idpareo`. Una base con la versión del 09-12 (test) se actualiza con `docs/sql/FCDVT-32-cambia-fecha-contable-faco/ACTUALIZAR_20261211.sql` (`01b` + `02` + `03`): agrega la columna, **borra las correcciones de solo fecha de venta** guardadas en test (no se pueden aplicar) y quita `D_FECHA_VENTA`. `INSTALAR.sql` queda `01` → `02` → `03`; se eliminan `ACTUALIZAR_FECHA_VENTA.sql` y `version_20261202/`. Grants y sinónimo no cambian.
- **Límite:** una fecha ya corregida no se puede "des-corregir" (dejar la casilla sin marcar conserva lo guardado por `NVL`), igual que en Chile.
- **Qué probar (Colombia, POR ENVIAR):** (1) operación 22: cambiar solo Fecha Contable y Enviar → `N_IDPAREO` con la fecha nueva y `D_FECHA_CONTABLE` sin tocar (Q4 de `05_pruebas.sql` con `OK = S`). (2) Cambiar solo Fecha Envío → al revés. (3) Las dos → las dos columnas. (4) Una compensación: un solo calendario, cambia col 10. (5) Contable fuera del mes → no deja; envío futuro → no deja; contable igual a la "Fech Ven." de una fila marcada → bloquea y lista el paquete. (6) Ninguna casilla → pide marcar una. (7) CON ERROR EN SAP y Chile: igual que antes.

**Sin compilar.** Los respaldos que citaba el diseño del 09-12 (`Form159.frm.bak_FCDVT-32_rev`, `Form177.frm.bak_FCDVT-32_venta`) no estaban en el disco: los respaldos vigentes son `_fechaenvio` (estado con FCDVT-27 y FCDVT-32 del 09-12-2026).

**14-12-2026:** `FTEPROD/Form159.frm` y `FTEPROD/Form177.frm` se alinean con `archivos/` (estaban con la versión del 09-12); los respaldos `*.bak_FCDVT-32_fechaenvio` se crean ahora. En la base, `01b_alter_fecha_idpareo.sql` copia `D_FECHA_CONTABLE` a `D_FECHA_IDPAREO` en los paquetes `REC-` ya corregidos (en la versión anterior esa corrección cambiaba col 10 y `N_IDPAREO`), solo la primera vez que agrega la columna.

**14-12-2026, CON ERROR EN SAP como producción (FCDVT-27 + FCDVT-32, aclaración del usuario):** el cambio de fecha aplica **solo en POR ENVIAR**. En `CON ERROR EN SAP` Chile y Colombia vuelven a funcionar exactamente como en producción: `btnActFecha_Click` deriva ese estado, antes del control de perfil, a `actFechaConErrorProd`, una copia literal del `btnActFecha_Click` de `PROD/` (modal `FrmFechaContable`, en Chile `cambiarFechaContable` → `PKG_FR_F8_INT_SAP` y re-búsqueda; en Colombia no actualiza nada). Las ramas CON ERROR del bucle nuevo (Chile COMPENSA con `cambiarFechaContableNueva`, la restauración no-COMPENSA del 02-12 y FACO con `cambiarFechaContableFaco`) quedan comentadas. `cmbEstado_Click`: en Chile el botón se ve en CON ERROR para todos los perfiles (como producción) y en POR ENVIAR solo ADM/CTRCAJACENTRAL/DIEZ; en Colombia solo en POR ENVIAR, y se comenta el `btnEnviar.Enabled = True` de la rama FACO. Se revierte el reenvío de la 22 con error en Colombia (HU-09.3, D-03): `cmbOpera_Click`, `listarAsociacion`, `Grid1_Click` y `Grid1_DblClick` vuelven a la condición de producción. `Form177` (que ahora solo se abre en POR ENVIAR) reinicia `mDosFechas` en `Form_Load`. Respaldos `FTEPROD/Form159.frm.bak_FCDVT-32_conerror` y `FTEPROD/Form177.frm.bak_FCDVT-32_conerror`. Base: sin cambios; la rama CON ERROR de `prc_cambia_fecha_contable` (FCDVT-27 y FCDVT-32) ya no la llama el exe. Qué probar: Chile y Colombia en CON ERROR EN SAP igual que producción (Chile: botón para cualquier perfil, `FrmFechaContable`, actualiza y re-busca; Colombia: sin botón, la 22 no se marca con doble clic y Enviar queda desactivado); POR ENVIAR sin cambios. Revisión con `f8-revisor` (14-12-2026): `btnBuscar_Click`, que desde el 03-12 llama a `cmbEstado_Click`, ahora guarda y repone `btnEnviar.Enabled`, porque `cmbEstado_Click` dejaba Enviar desactivado en Chile, 22, CON ERROR EN SAP tras Buscar (producción lo deja activo, `GSCFIN-2993`) y cambiaba Enviar cuando la búsqueda volvía vacía. Igual que producción: en la 22 CON ERROR la cabecera "Todos" sí marca filas, y cerrar `FrmFechaContable` con la X puede proponer la fecha anterior. Nota sobre respaldos: en esta copia sí existen `Form159.frm.bak_FCDVT-32_rev`, `Form177.frm.bak_FCDVT-32_venta` y `…bak_FCDVT-27_mes`, y no existe `Form177.frm.bak_FCDVT-27_disposicion`. **Sin compilar.**

### 2.9 `Form61.frm`: Ingreso/Modificación de Certificados, Cta Bancaria del Giro ACH (FCDVT-64, Falabella Colombia)

En Giros ACH (`Combo2.Text = "71"`), "Cta Bancaria" (`Combo12`) era solo selección (`Style 2`) de los códigos de `vta_facoparam` 50217–50218, con el primero ya elegido. Ese código se graba en `VTA_FACOMOVDET.MOV_CTA_BCO`, y `PKG_FACO_F8_INT_SAP` (movimiento `CRACH`) lo envía tal cual como `<CuentaBancaria>`, en la variable `CTA_BANCO VARCHAR2(20)`, sin cruzarlo con parámetros. Ahora, en Colombia, se escribe el número de cuenta. El valor sigue en `Combo12.Text`, así que `AgregaMovCartaAviso71` y `ModificarMovCartaAvisoCo3` no cambian.

| Bloque (marca `xintec-nruz 15-12-2026`) | Dónde | Qué hace |
|---|---|---|
| Diseño | Bloque `Begin VB.ComboBox Combo12` | `Style = 2 'Dropdown List` → `Style = 0 'Dropdown Combo` (lista + escritura). Sin marca, porque el diseñador no admite comentarios. El `.frx` no cambia: `Combo12` no tiene `List` en el `.frx` |
| Valor inicial | `HabilitaSegunPago`, caso "71" | En FACO el campo parte vacío (`ListIndex = -1`, `Text = ""`). Los demás países siguen con `ListIndex = 0` |
| Escritura y autocompletado | `Combo12_KeyPress` (nuevo) | En FACO acepta solo dígitos, Backspace y Ctrl+C/X/V, hasta 20. Si se escribe al final, completa con el primer ítem de la lista que empieza con lo escrito y deja seleccionado el resto. En los demás países, `KeyAscii = 0` (solo selección) |
| Solo selección fuera de FACO | `Combo12_KeyDown` (nuevo) | Fuera de FACO anula Supr y Shift+Insert |
| Validación | `Cmd_grabar_Click`, después de las validaciones del tipo 71 | FACO + "71": si está vacía, " ingrese (cuenta bancaria)"; si tiene algo que no es dígito o pasa de 20, " La Cta Bancaria debe ser numérica, de hasta 20 dígitos". Cubre el alta y la modificación, y atrapa lo pegado |
| Carga al modificar | `DetalleMovCartaAviso` | `Combo12.Text = "" & Fields(23)`: un `MOV_CTA_BCO` nulo ya no corta la carga (error 94). Con `Style 0`, una cuenta que no está en la lista se carga. Antes daba el error 383 y la función salía por `oraerror:` sin cargar el N° de identificación, la clave de banco, el NIT ni la región |

- **Base:** sin cambios. `MOV_CTA_BCO` es `VARCHAR2(30)`; el tope de 20 es el de `CTA_BANCO` en `PKG_FACO_F8_INT_SAP`.
- **Perú y sus empresas** (`PER`, `FAOR`, `HTPE`, `MAPE`, `MPAM`, `SPOR`), que también ven `Combo12` en el tipo 71, siguen eligiendo de la lista.
  - Límite conocido: con clic derecho → Pegar se puede pegar un texto, y para ellos no hay validación nueva.
  - Efecto lateral favorable: al modificar, una cuenta que no está en la lista se carga sin el error 383.
- **Qué probar (FACO, F8 Y → Certificados → Giros ACH):**
  1. El campo aparece vacío; Grabar sin cuenta lo rechaza.
  2. Con 12 dígitos graba, y `mov_cta_bco` queda con el número.
  3. Letras: el teclado no las deja escribir; si se pegan, Grabar las rechaza.
  4. Más de 20: no deja escribir el dígito 21; si se pega, Grabar lo rechaza.
  5. Elegir de la lista sigue funcionando.
  6. Autocompletado: escribir el inicio de un ítem sugiere el resto, seleccionado.
  7. Modificar un certificado: carga la cuenta; se cambia y queda actualizada.
  8. Envío Contable (Form159) de un `CRACH`: `<CuentaBancaria>` lleva el número.
  9. Perú, tipo 71: no se puede escribir; seleccionar y grabar funciona igual que antes.
- **Antes de probar**, ver qué hay en la lista: `select vta_ccodtipo, vta_ccodigo, vta_xglosa from vta_facoparam where vta_ccodtipo between 50217 and 50218 order by 1, 2`. Un código no numérico se rechazaría al grabar.

`PROD/Form61.frm` es `FTEPROD/Form61.frm.bak_FCDVT-64`: el fuente de agosto de 2025, sin cambios de otros tickets. La copia de producción `C:\Users\NRUZ\Downloads\FTEPROD` ya no existe para compararla byte a byte. **Sin compilar.**

Desde el 16-12-2026 el archivo lleva también FCDVT-66 (§2.10). `FTEPROD/Form61.frm.bak_FCDVT-66` es el estado con solo FCDVT-64 (md5 `7313ab6b…`).

### 2.10 `Form61.frm`: Ingreso/Modificación de Certificados, Control Bancos del Giro ACH (FCDVT-66, Falabella Colombia)

En Giros ACH (`Combo2.Text = "71"`) de Colombia se agrega la casilla **"Control Bancos"** (HU-18.1), junto a NIT y Región, con las opciones **01 Corriente** y **08 Ahorros**. Las opciones son registros nuevos de `vta_facoparam`: un tipo nuevo, **50219**, con dos códigos (`'01'` Corriente, `'08'` Ahorros). El código elegido se graba en la columna nueva `VTA_FACOMOVDET.MOV_CONTROL_BANCOS` y `PKG_FACO_F8_INT_SAP` lo envía a SAP como `<ClaveControlBancos>` (HU-18.2). Índice: `docs/README_FCDVT-66.md`.

| Bloque (marca `xintec-nruz 16-12-2026 FCDVT-66`) | Dónde | Qué hace |
|---|---|---|
| Diseño | Dentro de `Frame2`, antes de `Combo15` | `Combo16` (`Style 2`, Left 7440, Top 1080, TabIndex 72) y `Label_ctrl_bancos` ("Control Bancos", Left 6000, Top 1200, TabIndex 73), invisibles. Sin marca, porque el diseñador no admite comentarios. Sin `List`: el `.frx` no cambia |
| Declaraciones | Encabezado del módulo | `Private mCodCtrlBancos() As String`: los códigos, en el orden de la lista |
| Carga | `Combo_16_Faco` (nueva) | `select vta_ccodigo, trim(vta_xglosa) from vta_facoparam where vta_ccodtipo = 50219 order by vta_ccodigo`; muestra "01 Corriente" y guarda "01" en `mCodCtrlBancos` |
| Ayudas | `CodCtrlBancos()` y `SelCtrlBancos(cod)` (nuevas) | Devuelve el código elegido ("" sin selección) / deja elegido un código recorriendo la lista (si no está, queda sin selección: sin error 383) |
| Visibilidad | `HabilitaSegunPago` | Al inicio oculta los dos controles para todos los tipos; en el caso "71" de FACO los muestra, carga la lista y deja `ListIndex = -1` (vacío) |
| Limpieza | `limpiarObjetos71` | Oculta los dos controles y deja `ListIndex = -1` |
| Validación | `Cmd_grabar_Click`, bloque FACO + "71" de FCDVT-64 | Sin selección: " seleccione (Control Bancos)" y no graba. Cubre el alta y la modificación |
| Alta | `AgregaMovCartaAviso71` | Agrega `mov_control_bancos` = `CodCtrlBancos()` en el INSERT de FACO + 71 (la firma no cambia) |
| Modificación | `ModificarMovCartaAvisoCo3` | `m.mov_control_bancos = CodCtrlBancos()` |
| Carga al modificar | `DetalleMovCartaAviso` | En FACO lee `trim(m.mov_control_bancos)` (campo 28) y lo deja elegido con `SelCtrlBancos`, antes de la región |

- **Base (`docs/sql/FCDVT-66-ach-control-bancos/`):** `INSTALAR.sql` (`01` columna `MOV_CONTROL_BANCOS VARCHAR2(15)` + recompilación de dependientes; `02` filas 50219) **antes** de publicar el exe: sin la columna, el Giro ACH de Colombia da ORA-00904; sin las filas, la lista sale vacía y no se puede grabar. `INSTALAR_SAP.sql` (`03`, `PKG_FACO_F8_INT_SAP`) cuando SAP confirme el tag; si el body del ambiente no es el del clon (`00_prechecks` Q3), se aplica `03_parche_PRC_LOGDET_F8.diff` a mano.
- **Perú y sus empresas:** sin cambios. Los controles nuevos quedan ocultos y el SQL nuevo está dentro de ramas `FACO`.
- **Giros ACH anteriores:** quedan con `MOV_CONTROL_BANCOS` nulo; al modificarlos, el campo aparece vacío y se exige.
- **`Form159` (Envío Contable) y `VTA_ENVIOCONTAB_FACO`:** sin cambios. El package lee el Giro ACH directo de `VTA_FACOMOVDET`.
- **Qué probar (FACO, F8 Y → Certificados → Giros ACH):**
  1. La casilla aparece vacía, con "01 Corriente" y "08 Ahorros".
  2. Grabar sin elegirla: " seleccione (Control Bancos)" y no graba.
  3. Elegir 08 Ahorros y grabar: `mov_control_bancos = '08'` (`10_pruebas.sql` P2).
  4. Modificar ese certificado: carga 08; cambiar a 01 y grabar: queda 01.
  5. Modificar un Giro ACH anterior al cambio: la casilla aparece vacía y se exige.
  6. Otro tipo de certificado: la casilla no aparece.
  7. Perú, tipo 71: la casilla no aparece y el alta funciona igual que antes.
  8. Con `INSTALAR_SAP.sql`: el XML del `CRACH` lleva `<ClaveControlBancos>08</ClaveControlBancos>` (`10_pruebas.sql` P4).

## 3. Pasos sugeridos para el paso a producción

1. **Base de producción, antes del exe:**
   - FSCC-12901: `docs/sql/FSCC-12901-compensa-di-co/` (02 a 06). Lo requiere `Form133`.
   - FCDVT-14: `docs/sql/FCDVT-14-carga-masiva-yz-faco/01_menu_ingreso_masivo_y.sql`. Va **junto con** el exe nuevo; o se posterga, ver §2.4. Además 02, 03, 04, 04b, 04c y 05 (carga Y/Z, versión del 04-11: `PKG_F8_CARGA_MASIVA_YZ_FACO` y `PKG_F8_GRABA_MASIVA_YZ_FACO`), que los usan Buscar y Cargar de `Form174`. Para FACO, `02` no crea nada si las tablas ya existen.
   - FCDVT-259 (FACO): `docs/sql/FCDVT-259-exporta-yz-faco/INSTALAR.sql` (02 y 03, `PKG_F8_EXPORTA_MASIVA_YZ_FACO`), después de FCDVT-14, y `04` si el exe usa otro usuario. Lo usa `Form176`. Aparte, **junto con** el exe nuevo, `01_menu_exporta_yz.sql` (permiso 461).
   - FCDVT-10 (Tottus Chile, base de SFCL): `docs/sql/FCDVT-10-carga-masiva-yz-sfcl/INSTALAR.sql` (02, 03, 04, 04b y 04c, versión del 19-11-2026 con las reglas de Colombia), `05` si el exe usa otro usuario y `01_menu_ingreso_masivo_y_sfcl.sql` **junto con** el exe nuevo.
   - FCDVT-287 (Tottus Chile): `docs/sql/FCDVT-287-exporta-yz-sfcl/INSTALAR.sql` (02 y 03, `PKG_F8_EXPORTA_MASIVA_YZ_SFCL`), después de FCDVT-10, y `04` si el exe usa otro usuario. Lo usa `Form176` para SFCL. Aparte, **junto con** el exe nuevo, `01_menu_exporta_yz_sfcl.sql` (permiso 461 de SFCL).
   - FCDVT-27 (Falabella Chile): `docs/sql/FCDVT-27-cambia-fecha-contable-chi/INSTALAR.sql` y `04` (grant y **sinónimo** del usuario del exe). Lo usa `Form159`.
   - FCDVT-32 (Falabella Colombia): `docs/sql/FCDVT-32-cambia-fecha-contable-faco/INSTALAR.sql` (`01` tabla + `02` spec + `03` body) y `04` (grant y **sinónimo** del usuario del exe). En una base con la versión del 09-12-2026 (test), `ACTUALIZAR_20261211.sql` en su lugar (agrega `D_FECHA_IDPAREO`, borra las correcciones de solo fecha de venta y quita `D_FECHA_VENTA`). Lo usa `Form159` en FACO. Es independiente de FCDVT-27.
   - FCDVT-285 (Falabella Chile): `docs/sql/FCDVT-285-exporta-z-chi/INSTALAR.sql` (02 y 03, `PKG_F8_EXPORTA_MASIVA_Z`), después de FCDVT-1, y `04` si el exe usa otro usuario. Lo usa `Form176` para CHI. Aparte, **junto con** el exe nuevo, `01_menu_exporta_z.sql` (permiso 463 de Chile).
   - FCDVT-64 (Falabella Colombia): **sin scripts**. `Form61` no requiere cambios de base.
   - FCDVT-66 (Falabella Colombia): `docs/sql/FCDVT-66-ach-control-bancos/00_prechecks.sql` y `INSTALAR.sql` (`01` columna `VTA_FACOMOVDET.MOV_CONTROL_BANCOS` + `02` `vta_facoparam` 50219) **antes** del exe: `Form61` los usa en los Giros ACH de Colombia. Aparte, cuando SAP confirme el tag `<ClaveControlBancos>`, `INSTALAR_SAP.sql` (`PKG_FACO_F8_INT_SAP`) o el parche a mano si `00_prechecks` Q3 da DISTINTO; respaldar antes el body de producción.
   - El cron de cierre diario (`docs/sql/FSCC-12901-cierre-diario-co/`, que con FCDVT-56 incluye la etapa sin venta). Desde el 18-11 `Form174` ya no lo llama desde Salir (§2.4), así que el exe **no** depende de él; el cron se programa aparte (nhal1).
2. **Fuentes:** copiar desde `archivos/` a la carpeta del proyecto de producción `Form133.frm`, `Form43.frm`, `MDIForm1.frm`, `Form174.frm`, `Form174.frx`, `Form175.frm`, `Form175.frx`, `Form176.frm`, `Form176.frx`, `Form159.frm`, `Form159.frx`, `Form177.frm` y `Form61.frm` (FCDVT-64 + FCDVT-66; su `.frx` no cambia), y agregar `Form=Form174.frm`, `Form=Form175.frm`, `Form=Form176.frm` y `Form=Form177.frm` al `.vbp`. No convertir la codificación: los archivos van en Windows-1252 con CRLF.
3. **Versión:** subir `Global Const Gversion` en `Módulo1.bas` (hoy `"3.4.9"`) y `vta_parametros.vta_ultversion` de cada país (CLAUDE.md §2). Después, `cambios sync Módulo1.bas`: el original ya está en `PROD/Módulo1.bas`. Si no se hace, el exe no arranca o se autoactualiza a otra versión.
4. **Compilar** `f8a.exe`. El IDE no debe generar ningún `Form*.log`.
5. **Probar en producción:** los puntos "Qué probar" de §2.1 a §2.4, §2.7, §2.8 y §2.9.
6. **Rollback:**
   - volver a copiar los archivos de `PROD/`;
   - quitar `Form174`, `Form175`, `Form176` y `Form177` del `.vbp`;
   - recompilar, o usar el exe anterior (`f8a <fecha>.exe`);
   - en la base, los `99_rollback.sql` de cada carpeta.

## 4. Otros cambios, sin marca: `Form172.frm` y `Form173.frm`

Pantallas de la cuadratura de efectivo de la depositaria API contra la cartola (Prosegur, botón `CECB`).
- **No tienen marcas `xintec-nruz` ni respaldos.** `docs/README_FSCC-12948.md` dice que esas pantallas **no** cambian en FSCC-12948.
- **Fechas en LOCAL:** `Form172` es del 20-10 a las 14:06 y `Form173` del 09-10 a las 11:46.
- Se incluyen **aparte** (`archivos/otros/`, `PROD/otros/`, `diffs/otros/`) para decidir si van en este paso.

**`Form172.frm`** (+119 / −73):
- **Diseño:** algunas grillas pasan de 10575 a 10695 de ancho, y cambia el número de formato de los DTPicker.
- **Al consultar:** calcula la diferencia depositaria − banco a partir de la consulta. Antes la leía de `BuscarProsegurTransSum`. La graba con `GrabarProsegurTransSum`.
- **Edición del monto de banco** (`txtEdit`):
  - valida que el monto sea numérico y avisa;
  - quita los separadores de miles;
  - recalcula la diferencia y la graba;
  - corrige el nombre de la variable "Despitaria".
- **`GrabarProsegurTransSum`:** el `MERGE INTO PROSEGUR_TRANS_SUM` cruza por `ID_PRO_TRANS_SUM`, antes por `SERVICE_POINT_CODE` + `ACCOUNTING_DATE`. Usa `TO_DATE(…,'YYYYMMDD')` en vez de `TO_TIMESTAMP` y actualiza también el local y la fecha.
- **Exportar a Excel:** la fecha va como fecha y los montos como números.

**`Form173.frm`** (+271 / −120):
- **Diseño:** etiqueta nueva "V 0.2" (`Label2(0)`).
- **Rematch** (`txtEdit`): repone `mEjecutando = False` al empezar y al terminar `ExisteVtaTempEsc`. Así corrige el defecto conocido, que salteaba en silencio las llamadas después de un error (CLAUDE.md §4.8). Si sale bien, avisa con el código de barra, el local, el terminal y la fecha.
- **Exportar a Excel:** reescrito con dos secciones, DEPOSITADOS y NO DEPOSITADOS, con formato de fecha y montos. Función nueva `ConvertirFechaExcel`.
- **Prerrequisitos en la base:** `Form172` usa la columna `ID_PRO_TRANS_SUM` de `PROSEGUR_TRANS_SUM` como clave del `MERGE`. Hay que confirmar que en producción exista y sea única.
