# FCDVT-1 — País, prefijo de tablas y perfiles

Todo lo de aquí está verificado en el fuente; lo único que **no** se pudo verificar es el valor real de
`VTA_PARAMETROS.VTA_PREFIJO` en la base (sin conexión). Se resuelve con
`11_SELECTS_VERIFICACION.sql` (Q1).

---

## 1. Las dos variables globales

| Variable | De dónde sale | Para qué se usa |
|---|---|---|
| `PAIS$` | `vta_users.vta_localiz` (login `Form1.frm:325`; perfil elegido `Form87.frm:176`) | `vta_parametros where vta_localiz = PAIS$` (versión del exe, `LeeParametros`), y filtros `VTA_PAINT_Z.vta_localiz` en SOAR/SOUY |
| `Flg_Pais$` | Login: `vta_users.vta_localiz` (`Form1.frm:326`). Perfil elegido en `Form87`: **`vta_parametros.vta_prefijo`** (`Form87.frm:130`, `:178`) | Prefijo de **todas** las tablas: `vta_<Flg_Pais$>libvta`, `vta_<Flg_Pais$>zzz`, … |

Ambas se definen en `Módulo1.bas:110` y `:183`.

## 2. Chile: `CHI`, sin prefijo

- El código escribe literalmente `Flg_Pais$ = "CHI"` o `Flg_Pais$ = ""` para Chile, y **siempre** limpia el
  prefijo al armar el nombre de la tabla:

| Lugar | Expresión |
|---|---|
| `Form87.frm:126` y `:131` | `IIf(Flg_Pais$ = "CHI", "", IIf(Flg_Pais$ = "HTOR", "HTPE", Flg_Pais$))` |
| `Form1.frm:638` y `:643` | `IIf(Flg_Pais$ = "CHI", "", Flg_Pais$)` |
| `Form174.frm:871` (`PrefijoCargaYZ`) | `UCase(IIf(Flg_Pais$ = "CHI", "", Flg_Pais$))` |
| `Form175.frm:257` | igual |
| `Módulo1.bas:513` | `IIf(Flg_Pais$ = "" Or Flg_Pais$ = "CHI", "", Flg_Pais$)` |
| `Form19.frm:1634` | `vta_localiz = IIf(Trim(Flg_Pais$) = "", "CHI", Flg_Pais$)` |
| `sql/SOPORTE_Permiso85_CambiarY/01_revision_permiso_85.sql:23` | *“Chile ('CHI' o vacio): VTA_MENU / VTA_RELPERMEN / VTA_PERFILES, es decir VTA_”* |

**Conclusión:** `Flg_Pais$` de Falabella Chile vale `"CHI"` (o `""` en instalaciones antiguas) y **el
prefijo de tabla es la cadena vacía**. En los scripts SQL y en el código nuevo hay que tratar **ambos**
valores como Chile:

```sql
-- Chile si :p_pais in ('CHI','')  ->  prefijo ''
v_prefijo := case when p_pais is null then ''
                  when upper(trim(p_pais)) in ('CHI','') then ''
                  else upper(trim(p_pais)) end;
```

- Consecuencia práctica: las tablas de Chile **no llevan sufijo** → `VTA_LIBVTA`, `VTA_ZZZ`, `VTA_TERMSTAT`,
  `VTA_ESTATUS`, `VTA_TERMINALES`, `VTA_LOCALES`, `VTA_PERFILES`, `VTA_MENU`, `VTA_RELPERMEN`,
  `VTA_PARAMETROS`, `VTA_TEC_SEC`.
- `VTA_PAINT_Z` es **una sola** tabla para todos los negocios y se filtra por `vta_localiz`:
  `'CHI'` = Falabella Chile, `'SFCL'` = Tottus Chile, `'FACO'` = Falabella Colombia
  (`Req-FCDVT-14-carga-masiva-yz-faco/CLAUDE.md` §5.2).
- **No existe** `VTA_CHIPAINT_Z` ni `VTA_CHILIBVTA`.

## 3. Tablas de Chile que usa esta carga

| Concepto | Tabla | Notas |
|---|---|---|
| Terminales | `VTA_TERMINALES` | `ter_local`, `ter_terminal`, `ter_fechabaja` |
| Estado terminal/día | `VTA_TERMSTAT` | `ter_estado`: `1`/`2` cerrado (bloquea), `-1` ingreso manual |
| Cierres | `VTA_LIBVTA` | Z = `vta_tiporeg='F8'`, `vta_secuencia=99` |
| Montos por concepto | `VTA_ZZZ` | `rec_techkey` ↔ `vta_techkey` |
| Estado del local/día | `VTA_ESTATUS` | `vta_strecauda` (1 cuadra / 0 no) |
| Conceptos | `VTA_PAINT_Z` | `vta_localiz='CHI'` |
| Secuencia techkey | `VTA_TEC_SEC` | `nextval` |
| Locales | `VTA_LOCALES` | `vta_cod_local`, `vta_alias` |
| Menú / permisos | `VTA_MENU`, `VTA_RELPERMEN`, `VTA_PERFILES` | para el permiso nuevo |
| Parámetros / versión | `VTA_PARAMETROS` | `vta_localiz`, `vta_prefijo`, `vta_ultversion` |
| Log de ZLV (existente) | `VTA_LOG_ING_ZLV` | solo lo escribe `Form19_2.frm:628` |

**No hay** `VTA_TERMSTATY` para Chile: no se debe crear ni usar.

## 4. Siglas de los otros países (para no confundirse)

Confirmadas en el código y en `Req-FCDVT-14-carga-masiva-yz-faco/CLAUDE.md` §5.2:

| `Flg_Pais$` | Negocio | Prefijo de tablas |
|---|---|---|
| `CHI` o `""` | **Falabella Chile** ← este ticket | *(ninguno)* |
| `SFCL` | Tottus Chile (la ventana del DF dice “HTCL”) | `VTA_SFCL…` |
| `FACO` | Falabella Colombia | `VTA_FACO…` |
| `ARG` / `SOAR` / `SOUY` | Falabella Argentina / Sodimac Argentina / Sodimac Uruguay | `VTA_ARG…`, `VTA_SOAR…`, `VTA_SOUY…` |
| `PER` / `SOPE` / `HTPE` / `MAPE` / `MPAM` / `SPOR` | Perú: Falabella / Saga / Hiperbodega Tottus / Maestro… | `VTA_<sigla>…` |

Las siglas de Perú no se verificaron contra la base; no se necesitan para este ticket.

## 5. “Perfiles asociados al usuario” (`Form87`)

La pantalla de la captura es **`Form87.frm`**, no `Form1`. SQL (`Form87.frm:112-151`):

```sql
select distinct e.per_descripción                                  -- Perfil
     , (select r.vta_xglosa from vta_param r
         where r.vta_ccodtipo = 20 and r.vta_ccodigo = u.vta_localiz) -- Empresa
     , nvl((select l.vta_alias from vta_<pfx>locales l
             where l.vta_cod_local = u.vta_uslocal), 'N° '||u.vta_uslocal) -- Local
     , u.vta_perfil, u.vta_localiz, u.vta_uslocal, u.vta_localiz
     , a.vta_prefijo                                                -- Flg_Pais$ (columna 7)
from   vta_users u, vis_adm_personas p, vta_<pfx>perfiles e, vta_parametros a
where  u.vta_loginname = :usuario
and    u.vta_loginname = p.a_numdocu
and    to_number(u.vta_perfil) = e.per_codigo
and    a.vta_localiz = u.vta_localiz
```

Al hacer doble clic (`Form87.frm:170-207`) se fijan `PERFILUSER`, `LOCALUSER`, `PAIS$` (columna 6) y
`Flg_Pais$` (columna 7) y se llama `Validacliente_infor PAIS$`.

Por eso:

- **“Empresa = CHILE”** son las filas de Falabella Chile (`vta_localiz = 'CHI'`).
- **“Empresa = TOTTUS CHILE”** es `SFCL` → si el usuario entra con esa fila, el exe **no** está en Chile y
  FCDVT-1 no aplica.

## 6. Usuario de prueba disponible (captura del 23-11-2026)

El usuario `16472091` **sí tiene perfiles de Falabella Chile**:

| Perfil | Empresa | Local |
|---|---|---|
| Super Administrador | **CHILE** | SODIMAC |
| Tesorero Supervisor | **CHILE** | DAMAS |
| Tesorero Grupal | **CHILE** | MALL ALTO LAS CONDES |

También tiene `TOTTUS CHILE` (N° 104), `COLOMBIA`, `SODIMAC ARG.`, `PERU SAGA`, etc., que **no** sirven para
este ticket.

Para probar FCDVT-1 hay que entrar con una fila **`Empresa = CHILE`** (por ejemplo la de
`Super Administrador`), y el permiso nuevo tiene que estar en **el perfil de esa fila** (`u.vta_perfil`),
porque el menú se arma por perfil (`SubBuscarOpcionMenu`, `MDIForm1.frm:1443-1537`).

**El número de perfil no se ve en la captura**; sale de `11_SELECTS_VERIFICACION.sql` Q1 (columna
`VTA_PERFIL`). Es el dato que hay que pedirle al usuario antes de escribir `01_menu_*.sql`.

## 7. Cómo entra la pantalla nueva en el menú (estado actual)

`MDIForm1.frm`:

| Elemento | Línea | Estado |
|---|---|---|
| `Button15` = botón **Y** (“YYYY”), `ButtonMenus` 1 `INGY`, 2 `INGYMA`, 3 `EXPYZ` | `:522-549` | `INGYMA` (FCDVT-14) y `EXPYZ` (FCDVT-259) solo visibles con permiso 460/461 y país FACO/SFCL |
| `Button16` = botón **Z** (“zz”), `NumButtonMenus = 1`, `ButtonMenu1` = `ZLV` | `:550-566` | `ZLV` solo visible para MAPE/MPAM/SPOR (`:1503-1510`) |
| `SubBuscarOpcionMenu`, permiso 460 | `:1475` | `FACO Or SFCL` |
| `SubBuscarOpcionMenu`, permiso 461 | `:1483` | solo `FACO` |
| `SubBuscarOpcionMenu`, rama genérica | `:1498-1499` | `Buttons(numero).Visible = valor` ← **si el código de menú no tiene rama propia, se usa como índice de botón y revienta** |
| `Toolbar1_ButtonMenuClick`, `Case "INGYMA"` | `:1945-1954` | abre `Form174` solo si `FACO Or SFCL` |
| `Toolbar1_ButtonMenuClick`, `Case "EXPYZ"` | `:1957-1960` | abre `Form176` solo si `FACO` |

**Implicación:** el permiso nuevo (propuesto **462**) **debe** tener su `ElseIf` explícito en
`SubBuscarOpcionMenu` **antes** del `Else`, o se rompe la carga de los permisos siguientes
(`SubBuscarOpcionMenu` cae en `:1499`, revienta el índice del botón y salta a `salir` en `:1544`).
Y la fila del menú **solo se instala junto con el exe nuevo**.
