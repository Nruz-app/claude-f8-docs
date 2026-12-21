# FCDVT-1 — Plan de formularios VB6

Árbol fuente vivo: **solo** `C:\FALABELLA\F8\FTEPROD\` (el `FTEPROD\FTEPROD\` duplicado y
`FTEPROD\REP\Módulo1.bas` son copias viejas: **no** editar). Ver AGENTS.md.

> No hay VB6 IDE ni compilador en esta máquina: el agente entrega `.frm/.bas/.vbp` **sin compilar** y lo
> dice; el usuario compila y prueba. Un `.frm` nuevo sin su `.frx` no compila (se copia el binario de
> otro). CRLF crítico: no usar `sed -i` (deja LF y rompe los manifiestos).

---

## 1. Resumen de archivos

| # | Archivo | Acción | Detalle |
|---|---|---|---|
| 1 | `FTEPROD\Form177.frm` | **crear** | copia de `Form174.frm`, adaptada a solo Z (ver `04`) |
| 2 | `FTEPROD\Form177.frx` | **crear** | copia binaria de `Form174.frx` (md5 `CC816B30…`) |
| 3 | `FTEPROD\Form175.frm` | **tocar** | rama CHI para leer `VTA_CARGA_Z_LOG` (ver §4) |
| 4 | `FTEPROD\MDIForm1.frm` | **tocar** | permiso 462, submenú `INGZMA` en el botón Z, `Case` que abre Form177 (ver §5) |
| 5 | `FTEPROD\recaudacion.vbp` | **tocar** | agregar `Form=Form177.frm` (ver §6) |
| 6 | `FTEPROD\Módulo1.bas` | **tocar** | subir `Gversion` (ver §7) |
| 7 | `Cambios\*` + manifiestos | **replicar** | copiar a `Cambios\archivos\`, `PROD\`, `diffs\`; regenerar manifiestos (ver §8) |

---

## 2. `Form177.frm` (nuevo)

1. Copiar `Form174.frm` a `Form177.frm` y `Form174.frx` a `Form177.frx`.
2. Renombrar: `Begin VB.Form Form174` → `Form177`; `Attribute VB_Name = "Form174"` → `"Form177"`.
   (El `Object =` de `MSFLXGRD.OCX` y `COMDLG32.OCX` se mantiene.)
3. Aplicar los ajustes de `04_DISENO_FUNCIONAL_PANTALLA.md` §3 y §7:
   - `Caption` → " Ingreso masivo de cierres Z".
   - `EncabezadoCsvY()` → `EncabezadoCsvZ()` (identificación 9 col + conceptos CHI).
   - `PaqueteCargaYZ()`/`PaqueteGrabaYZ()` → apuntar a `PKG_F8_CARGA_MASIVA_Z` /
     `PKG_F8_GRABA_MASIVA_Z` (para CHI).
   - `LimpiaGrilla`/`LlenaGrillaResumen` → 6 columnas, leer `VTA_CARGA_Z_RES`.
   - `Command2_Click` (Exportar Excel) → `TIPO_CARGA` con lista `INGRESAR`/`MODIFICAR`; sin `TIPO` Y/Z
     ni `NRO_Y`.
   - `GlosaColumnaCsv` → glosas de Chile (Q1).
   - Marcas `'---INI---- xintec-nruz <fecha> FCDVT-1: ... ----` / `'---FIN----` (código anterior
     comentado), como en todo el proyecto.
4. **No** tocar `Form174.frm` (FACO/SFCL) ni `Form19.frm`.

> El package se elige por `Flg_Pais$`: como Chile es el único país que usa Form177, `PaqueteCargaZ()` y
> `PaqueteGrabaZ()` devuelven siempre `PKG_F8_CARGA_MASIVA_Z` / `PKG_F8_GRABA_MASIVA_Z`. No hace falta
> lógica multipaís dentro de Form177.

---

## 3. `.frx`

`Form177.frx` = copia binaria de `Form174.frx` (mismo contenido que `Form175.frx`/`Form176.frx`, md5
`CC816B30…`). Copiarlo con `Copy-Item` (binario, sin conversión de fin de línea). Si el usuario reusa
otro `.frx`, verificar el md5 y anotarlo.

---

## 4. `Form175.frm` — rama CHI para el log

`Form175.MuestraLog(carga, fecha, local, terminal, estado, mensaje)` lee hoy
`VTA_<prefijo>CARGA_YZ_LOG` (`Form175.frm:257`, con `PrefijoCargaYZ()`). Para Chile la tabla es
`VTA_CARGA_Z_LOG`, así que agregar una rama:

```vb
' FCDVT-1: en Chile el log de la carga masiva de Z va en VTA_CARGA_Z_LOG (solo Z)
If Flg_Pais$ = "CHI" Then
    ' nombre de tabla = "VTA_CARGA_Z_LOG"
Else
    ' nombre de tabla = "VTA_" & PrefijoCargaYZ() & "CARGA_YZ_LOG"
End If
```

Alternativa (evita tocar Form175): llamar a la tabla de log de Chile `VTA_CARGA_YZ_LOG` (prefijo vacío)
en vez de `VTA_CARGA_Z_LOG`. **Decisión a tomar** (consistente con `05` §1): si se prefiere no tocar
Form175, usar el nombre `VTA_CARGA_YZ_LOG` para la tabla de log de Chile y ajustar `05`/`06` en
consecuencia. Con la propuesta actual (`VTA_CARGA_Z_*`), el cambio en Form175 es de 3-4 líneas.

---

## 5. `MDIForm1.frm` — tres cambios

### 5.1 Botón Z (`Button16`): agregar el submenú `INGZMA`

Hoy (`MDIForm1.frm:550-564`) `Button16` (Key `"zz"`) tiene `NumButtonMenus = 1` con `ButtonMenu1` =
`ZLV` ("Ingreso Z LV", solo MAPE/MPAM/SPOR). Agregar un `ButtonMenu2`:

```
NumButtonMenus  =   2
BeginProperty ButtonMenu2 ...
   Key  = "INGZMA"
   Tag  = "INGZMA"
   Text = "Ingreso Z Masivo"
EndProperty
```

### 5.2 `SubBuscarOpcionMenu`: `ElseIf` explícito para el permiso 462

Antes del `Else` (`:1498`), a continuación del bloque FCDVT-259 (`:1482-1489`), agregar:

```vb
'---INI---- xintec-nruz <fecha> FCDVT-1: permiso 462 Ingreso de Z masivo (submenu del boton Z, solo CHI) ----
ElseIf ((Flg_Pais$ = "CHI" Or Flg_Pais$ = "") And numero = 462) Then
     If valor Then
        Me.Toolbar1.Buttons(16).Visible = True
        Me.Toolbar1.Buttons(16).Style = tbrDropdown
        Me.Toolbar1.Buttons(16).ButtonMenus(2).Visible = True
     End If
'---FIN----
```

> **Crítico (AGENTS.md + `03` §7):** si el `ElseIf` del 462 **no** existe, el exe anterior (o una fila
> 462 sin rama) cae en el `Else` (`:1499`) → `Buttons(462).Visible` revienta el índice y salta a
> `salir` (`:1544`), cortando los permisos siguientes. El `ElseIf` debe estar **antes** del `Else`. Y la
> fila del menú **solo se instala junto con el exe nuevo**.

### 5.3 `Toolbar1_ButtonMenuClick`: `Case "INGZMA"`

Junto a `Case "INGYMA"` (`:1945`) y `Case "EXPYZ"` (`:1957`), agregar:

```vb
'---INI---- xintec-nruz <fecha> FCDVT-1: submenu INGZMA del boton Z -> Form177 (solo CHI) ----
Case "INGZMA"
      If Flg_Pais$ = "CHI" Or Flg_Pais$ = "" Then
         Form177.Show 1
      End If
'---FIN----
```

> `Button16` usa `Key = "zz"`; el `Case` es sobre el `Key` del `ButtonMenu` (como `"INGYMA"`), no sobre
> el del botón.

---

## 6. `recaudacion.vbp`

Agregar `Form=Form177.frm` en la sección de formularios (el `.vbp` hoy tiene 175 `Form=` + 5 `Module=`,
`recaudacion.vbp`). **En el `.vbp` de producción se agregan solo las líneas `Form=FormN.frm`** (las
rutas de `Reference` y las mayúsculas de `MSCOMCTL.OCX` difieren por ambiente: AGENTS.md).

---

## 7. `Gversion` y versión del exe

El exe cambia, así que hay que **subir `Gversion`** (`Módulo1.bas:203`, hoy `"3.4.9"`) y el
`vta_parametros.vta_ultversion` de **todos** los países (comparación en `LeeParametros`,
`Módulo1.bas:771/791`; si difiere lanza `actuf8.exe`). Ver `Cambios\README.md` §3.

**PROPUESTA:** `Gversion` → `"3.4.10"` y `UPDATE vta_parametros SET vta_ultversion = '3.4.10'` para
todas las `vta_localiz`. El valor final lo confirma el usuario; este punto queda pendiente hasta el
momento de compilar (D-13).

---

## 8. `Cambios\`, manifiestos y respaldos

Cada cambio en `FTEPROD\` se replica el mismo día en `Cambios\` y se actualizan los manifiestos
(AGENTS.md "Cambios y documentación"):

1. `Cambios\archivos\<Archivo>` = copia CP1252 lista para producción (la que se entrega).
2. `Cambios\PROD\<Archivo>` = original para rollback (respaldar `Form175.frm` y `MDIForm1.frm`
   **antes** de tocarlos, con nombre `*.bak_FCDVT-1(_motivo)`).
3. `Cambios\diffs\<Archivo>.diff` = diff UTF-8.
4. `Cambios\README.md` y `Cambios\MANIFIESTO.md5` actualizados.
5. Manifiesto por ticket `MANIFIESTO_FCDVT-1.md5` (raíz del repo doc) regenerado.
6. `README_FCDVT-1.md` (sección Historial) anotado con el motivo.

**Importante (AGENTS.md):** el `Form174.frm` de `FTEPROD\` está desfasado con `Cambios\archivos\`
(ver "Estado real al 20-11-2026"). Para FCDVT-1 **no** se toca `Form174.frm`; solo se lee como
plantilla. Al crear `Form177`, partir de la versión de `Cambios\archivos\Form174.frm` (la que tiene las
reglas del 19-11) **o** de `FTEPROD\Form174.frm` — confirmar con el usuario cuál es la buena antes de
copiar (aplica igual: FCDVT-1 no modifica Form174, solo lo usa de molde; la elección del molde solo
afecta comentarios/estructura inicial).

---

## 9. Orden de trabajo

1. Confirmar con el usuario el molde de `Form174` (FTEPROD vs Cambios\archivos) y el nombre definitivo
   (`Form177`).
2. Crear `Form177.frm/.frx` (desde el molde) con los ajustes de `04`.
3. `Form175.frm`: rama CHI del log (o decidir reutilizar `VTA_CARGA_YZ_LOG`).
4. `MDIForm1.frm`: los 3 cambios de §5.
5. `recaudacion.vbp`: `Form=Form177.frm`.
6. `Módulo1.bas`: `Gversion`.
7. Replicar a `Cambios\`, regenerar manifiestos, respaldar `.bak_FCDVT-1`.
8. Entregar sin compilar; el usuario compila y prueba junto con los scripts de `sql/FCDVT-1-carga-masiva-z-chi/` y el
   permiso 462.
