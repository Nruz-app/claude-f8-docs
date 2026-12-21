# =====================================================================
# FCDVT-1 - prueba_2026_12_17/arma_sesion.py
# Sesion de prueba de la v2.1 (enfocada en produccion), SOLO INGRESAR:
# genera los 2 CSV de la sesion y verifica_sesion.sql (solo lectura) con
# los valores esperados columna por columna.
#
#   carga 1: T1  Z completa: los 84 conceptos de produccion distintos de 0
#                (montos trazables: la columna n del CSV vale n*1000 + n)
#            T10 Z minima: VTA_MONTOBOL = REC_MEFECTIVOPOS = 300000, resto vacio
#            T12 igual a T1 con +7 en VTA_MONTOBOL -> ERROR "diferencia -7"
#   carga 2: T1  reemplazo: INGRESAR de nuevo con otros montos
#                (n*1000 + 500 + n) y otra identificacion
#
# REC_MEFECTIVOPOS es el monto de ajuste que deja cada Z cuadrada (las 7
# formulas de vta_validadorzzz de produccion: x7 - x6 - ... - x1 = 0).
#
# Uso (desde esta carpeta):
#   py -3 arma_sesion.py
#   py -3 arma_sesion.py --fecha 14-12-2026 --local 9001
#
# No se conecta a la base: usa ../pruebas_cargar/encabezado.txt (93
# columnas = c_encabezado) y ../pruebas_cargar/paint_z_chi.csv (VTA_PAINT_Z
# CHI de produccion). Los esperados se calculan aca, no se copian de los
# packages: totales = filas de Form19 (Grid1_KeyPress, GrabarTerceraZZZ),
# recaudacion = Form19 (filas 58+96 / 59+97), triggers TRG_VTA_ZZZ_I/_U de
# test (clon docs/ddl 26-10-2026). Salida en ASCII y CRLF.
# xintec-nruz 17-12-2026
# =====================================================================
import argparse, datetime, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
PC = os.path.join(HERE, os.pardir, "pruebas_cargar")
MARCA_V21 = "v2.1 xintec-nruz 16-12-2026"
# Columnas de VTA_ZZZ que existen en test pero NO en produccion: la carga no
# las usa (docs/Req-FCDVT-1-carga-masiva-z-chi/VTA_ZZZ_columnas_TEST_PROD_2026-12-16.txt)
SOLO_TEST = ["REC_MPAGOGIFTCORP", "REC_JVALDEZ", "REC_FAZZIL", "REC_RAPPI", "REC_PEDIDOSYA",
             "REC_SODEXO", "REC_UBEREATS", "REC_CORNERSHOP", "REC_APP"]
VEND, CREPO = "93343", "2918"


def leer_paint():
    filas = []
    with open(os.path.join(PC, "paint_z_chi.csv"), encoding="cp1252", newline="") as f:
        next(f)
        for l in f:
            l = l.rstrip("\r\n")
            if not l.strip():
                continue
            p = l.split(";", 5)
            filas.append(dict(orden=int(p[0]), col=p[1].strip().upper(), pop=int(p[2] or 0),
                              val=int(p[3] or 0), signo=p[4].strip(), glosa=p[5].strip()))
    filas.sort(key=lambda d: d["orden"])
    return filas


FILAS = leer_paint()
with open(os.path.join(PC, "encabezado.txt"), encoding="ascii") as f:
    ENCABEZADO = f.read().strip()
IDENT, COLS = ENCABEZADO.split(";")[:9], ENCABEZADO.split(";")[9:]
if len(FILAS) != 100 or len(COLS) != 84:
    sys.exit("paint_z_chi.csv / encabezado.txt no son los de produccion (100 filas, 84 conceptos)")
if COLS != [d["col"] for d in FILAS if d["pop"] == 0 and d["col"]]:
    sys.exit("encabezado.txt no coincide con los conceptos (pop_up 0) de paint_z_chi.csv")
REC_COLS = [c for c in COLS if not c.startswith("VTA_")]
GRUPOS = {}
for d in FILAS:
    if d["pop"] == 0 and d["col"] and 1 <= d["val"] <= 7:
        GRUPOS.setdefault(d["val"], []).append((d["col"], -1 if d["signo"] == "-" else 1))
if sorted(GRUPOS) != list(range(1, 8)):
    sys.exit("paint_z_chi.csv no trae los 7 grupos de vta_validadorzzz")


def fila(n):
    """Concepto de la fila n de la grilla de Form19 (1 = primera fila de VTA_PAINT_Z)."""
    return FILAS[n - 1]["col"]


# Filas fijas de Form19 (rama CHI): total -> (fila del total, filas de sus partes)
F19 = {
    "VTA_TOTALVTA":          (7,  [2, 3, 4, 5, 6]),
    "REC_MTARJ":             (13, [14, 15]),
    "REC_MTICKETRESTAURANT": (24, [25, 26]),
    "REC_MTOTATRF":          (43, [44, 45, 46, 47, 48]),
    "REC_MTOTALREVTRF":      (49, [50, 51, 52]),
    "REC_MTELEFONIA":        (65, [66, 67, 68, 69]),
    "REC_MRECAUDACIONES":    (62, [63, 64, 65, 70, 71, 72, 73, 74]),
    "REC_MREVRECAUDACION":   (75, [76, 77, 78, 79, 80, 81, 82, 83]),
}
for _t, (_ft, _ps) in F19.items():
    if fila(_ft) != _t:
        sys.exit(f"Fila {_ft} de VTA_PAINT_Z no es {_t} (es {fila(_ft)}): no es el de produccion")


def partes_de(tot):
    out = []
    for n in F19[tot][1]:
        c = fila(n)
        out += partes_de(c) if c in F19 else [c]
    return out


# Totales que Form19 graba en VTA_ZZZ: columna -> conceptos que suma
TOTALES = [
    ("REC_MTARJ",             partes_de("REC_MTARJ")),
    ("REC_MTICKETRESTAURANT", partes_de("REC_MTICKETRESTAURANT")),
    ("REC_MTOTATRF",          partes_de("REC_MTOTATRF")),
    ("REC_MTOTALREVTRF",      partes_de("REC_MTOTALREVTRF")),
    ("REC_MTELEFONIA",        partes_de("REC_MTELEFONIA")),
    ("REC_MRECAUDACIONES",    partes_de("REC_MRECAUDACIONES")),
    ("REC_MTOTRECAUDA",       partes_de("REC_MRECAUDACIONES")),
    ("REC_MREVRECAUDACION",   partes_de("REC_MREVRECAUDACION")),
    ("REC_MTOTREVRECAUDA",    partes_de("REC_MREVRECAUDACION")),
]
TOTALVTA = partes_de("VTA_TOTALVTA")
RECAUDA = [fila(58), fila(96)]       # vta_recaudacion
REVRECAUDA = [fila(59), fila(97)]    # vta_revrecauda


def diferencia(m):
    g = {i: sum(s * m.get(c, 0) for c, s in GRUPOS[i]) for i in GRUPOS}
    return g[7] - g[6] - g[5] - g[4] - g[3] - g[2] - g[1]


def montos(base):
    """Los 84 conceptos con base(n) (n = columna del CSV, 10 a 93), cuadrados con REC_MEFECTIVOPOS."""
    m = {c: base(i + 10) for i, c in enumerate(COLS)}
    m["REC_MEFECTIVOPOS"] = 0
    m["REC_MEFECTIVOPOS"] = -diferencia(m)
    if m["REC_MEFECTIVOPOS"] <= 0 or diferencia(m) != 0:
        sys.exit("No se pudo cuadrar la Z con REC_MEFECTIVOPOS > 0")
    return m


T1 = montos(lambda n: n * 1000 + n)
T12 = dict(T1, VTA_MONTOBOL=T1["VTA_MONTOBOL"] + 7)
T10 = dict({c: 0 for c in COLS}, VTA_MONTOBOL=300000, REC_MEFECTIVOPOS=300000)
T1B = montos(lambda n: n * 1000 + 500 + n)
assert diferencia(T12) == -7 and diferencia(T10) == 0

ID1 = {1: ("21:00", "102", "5002"), 10: ("21:00", "102", "5003"), 12: ("21:00", "102", "5004")}
ID2 = {1: ("21:30", "7212", "7212")}


def esperado_zzz(m):
    e = {c: m[c] for c in REC_COLS}
    for t, ps in TOTALES:
        e[t] = sum(m[p] for p in ps)
    e["REC_MDIFERENCIAZ"] = 0
    return e


def esperado_trigger(m):
    """Lo que calculan TRG_VTA_ZZZ_I / TRG_VTA_ZZZ_U (test)."""
    e = esperado_zzz(m)
    t = {"REC_MEFECTIVO": m["REC_MEFECTIVOPOS"] - m["REC_MDOTACIONES"] - m["REC_MATESORAMIENTO"],
         "REC_MGIFTPERCORP": m["REC_MTREGALO"] + e["REC_MTOTATRF"] + e["REC_MTOTALREVTRF"],
         "REC_SUMRECTERCEROLINIO": m["REC_RECTERCEROLINIO"] + m["REC_DEVRECTERCEROLINIO"]}
    if m["REC_MRETIROTRANS"] != 0:
        t["REC_MRETIROTRANSCMP"] = -m["REC_MRETIROTRANS"]
    if m["REC_MTRASPASOTDE"] != 0:
        t["REC_MTRASPASOTDECMP"] = -m["REC_MTRASPASOTDE"]
    return t


def esperado_libvta(m):
    return {"VTA_MONTOBOL": m["VTA_MONTOBOL"], "VTA_MONTONCR": m["VTA_MONTONCR"],
            "VTA_MONTOFAC": m["VTA_MONTOFAC"], "VTA_MONTONDB": m["VTA_MONTONDB"],
            "VTA_MMONTONDB": m["VTA_MONTONDB"], "VTA_MONTOGUIA": m["REC_MTOTALGUIA"],
            "VTA_TOTALVTA": sum(m[c] for c in TOTALVTA),
            "VTA_RECAUDACION": sum(m[c] for c in RECAUDA),
            "VTA_REVRECAUDA": sum(m[c] for c in REVRECAUDA)}


# ------------------------------------------------------------------ CSV
def linea(fecha, local, term, ident, m, vacios=False):
    hora, sec, bol = ident
    vals = [("" if vacios and m[c] == 0 else str(m[c])) for c in COLS]
    return ";".join([fecha, str(local), str(term), hora, sec, bol, VEND, CREPO, "INGRESAR"] + vals)


def escribe_csv(nombre, lineas):
    texto = ENCABEZADO + "\r\n" + "".join(l + "\r\n" for l in lineas)
    for l in lineas:
        if len(l.split(";")) != 93:
            sys.exit(f"{nombre}: una linea no tiene 93 campos")
    with open(os.path.join(HERE, nombre), "wb") as f:
        f.write(texto.encode("ascii"))
    print(f"{nombre}: {len(lineas)} fila(s)")


# ------------------------------------------------------------------ SQL
OUT = []


def w(s=""):
    OUT.append(s)


def comparar(titulo, ctes, items):
    """items: (etiqueta, esperado, subconsulta escalar). Esperado: 0 filas."""
    w(f"prompt === {titulo} (esperado: 0 filas) ===")
    if ctes:
        w("with " + ctes[0])
        for c in ctes[1:]:
            w(", " + c)
    w("select columna, esperado, nvl(real, '(sin fila o nulo)') real")
    w("  from (")
    for i, (et, esp, expr) in enumerate(items):
        sep = " union all" if i < len(items) - 1 else ""
        w(f"        select '{et}' columna, '{esp}' esperado, ({expr}) real from dual{sep}")
    w("       )")
    w(" where real is null or real <> esperado;")
    w()


FEC = "to_date(:v_fecha, 'dd-mm-yyyy')"
CTE_L = ("l as (\n  select l.*\n    from vta_libvta l\n"
         f"   where l.vta_fecha_venta = {FEC}\n     and l.vta_local = :v_local\n"
         "     and l.vta_tiporeg = 'F8' and l.vta_secuencia = 99 and l.vta_estado = 'A')")
CTE_Z = ("zz as (\n  select l.vta_terminal term, z.*\n    from vta_zzz z, vta_libvta l\n"
         "   where l.vta_techkey = z.rec_techkey\n"
         f"     and l.vta_fecha_venta = {FEC}\n     and l.vta_local = :v_local\n"
         "     and l.vta_tiporeg = 'F8' and l.vta_secuencia = 99 and l.vta_estado = 'A')")


def items_libvta(term, m, ident, fecha):
    hora, sec, bol = ident
    q = lambda col: f"select to_char({col}) from l where vta_terminal = {term}"
    it = [(f"T{term} filas F8 en libvta", "1",
           "select to_char(count(*)) from vta_libvta where vta_fecha_venta = "
           f"{FEC} and vta_local = :v_local and vta_terminal = {term} and vta_tiporeg = 'F8'")]
    it += [(f"T{term} {c}", str(v), q(c)) for c, v in esperado_libvta(m).items()]
    it += [(f"T{term} VTA_FECHA", fecha, f"select to_char(vta_fecha, 'dd-mm-yyyy') from l where vta_terminal = {term}"),
           (f"T{term} VTA_HORA", str(int(hora.replace(":", ""))), q("vta_hora")),
           (f"T{term} VTA_SECUENCIA_SRX", sec, q("vta_secuencia_srx")),
           (f"T{term} VTA_BOLFINAL", bol, q("vta_bolfinal")),
           (f"T{term} VTA_VENDEDOR", VEND, q("vta_vendedor")),
           (f"T{term} VTA_CREPO_INICIAL", CREPO, q("vta_crepo_inicial")),
           (f"T{term} VTA_CREPO_FINAL", CREPO, q("vta_crepo_final")),
           (f"T{term} VTA_TIPOF8", "N", q("vta_tipof8")),
           (f"T{term} VTA_TRASPASADO_POR", "C_MASIVA", q("vta_traspasado_por"))]
    return it


def items_zzz(term, m, fecha):
    q = lambda col: f"select to_char({col}) from zz where term = {term}"
    it = [(f"T{term} {c}", str(v), q(c)) for c, v in esperado_zzz(m).items()]
    it.append((f"T{term} REC_FECHAPROCESO", fecha,
               f"select to_char(rec_fechaproceso, 'dd-mm-yyyy') from zz where term = {term}"))
    return it


def items_trigger(term, m):
    q = lambda col: f"select to_char({col}) from zz where term = {term}"
    return [(f"T{term} {c}", str(v), q(c)) for c, v in esperado_trigger(m).items()]


def items_tarj_movdet(term, m):
    t = f"from vta_tarj where vta_fecha = {FEC} and vta_local = :v_local and vta_terminal = {term}"
    md = (f"from vta_movdet where mov_fecha = {FEC} and mov_local = :v_local "
          f"and mov_terminal = {term} and mov_tipomov = 'AL'")
    return [(f"T{term} TARJ cod 2 filas", "1", f"select to_char(count(*)) {t} and vta_cod_tarj = 2"),
            (f"T{term} TARJ cod 2 MONTO_Z (TRANSBANK)", str(m["REC_MTRANSBANK"]), f"select to_char(max(vta_monto_z)) {t} and vta_cod_tarj = 2"),
            (f"T{term} TARJ cod 2 MONTO_INF", str(m["REC_MTRANSBANK"]), f"select to_char(max(vta_monto_inf)) {t} and vta_cod_tarj = 2"),
            (f"T{term} TARJ cod 1 filas", "1", f"select to_char(count(*)) {t} and vta_cod_tarj = 1"),
            (f"T{term} TARJ cod 1 MONTO_Z (3CSI)", str(m["REC_MAEXPRESS"]), f"select to_char(max(vta_monto_z)) {t} and vta_cod_tarj = 1"),
            (f"T{term} MOVDET AL filas", "1", f"select to_char(count(*)) {md}"),
            (f"T{term} MOVDET AL MONTO (TOTALPESO)", str(m["REC_MTOTALPESO"]), f"select to_char(max(mov_monto)) {md}")]


def items_termstat(term):
    t = f"from vta_termstat where ter_fecha = {FEC} and ter_local = :v_local and ter_terminal = {term}"
    return [(f"T{term} TERMSTAT filas", "1", f"select to_char(count(*)) {t}"),
            (f"T{term} TERMSTAT TER_ESTADO", "-1", f"select to_char(max(ter_estado)) {t}"),
            (f"T{term} TERMSTAT TER_CERRADOPOR", "C_MASIVA", f"select max(ter_cerradopor) {t}")]


def items_res(carga, term, estado, mensaje, total):
    r = (f"from vta_carga_z_res where res_carga = {carga} and res_fecha = {FEC} "
         f"and res_local = :v_local and res_terminal = {term}")
    return [(f"T{term} RES_ESTADO", estado, f"select max(res_estado) {r}"),
            (f"T{term} RES_MENSAJE", mensaje, f"select max(res_mensaje) {r}"),
            (f"T{term} RES_CANT_Z", "1", f"select to_char(max(res_cant_z)) {r}"),
            (f"T{term} RES_TOTAL_Z", str(total), f"select to_char(max(res_total_z)) {r}")]


def genera_sql(fecha, local):
    tv = lambda m: esperado_libvta(m)["VTA_TOTALVTA"]
    w("-- =====================================================================")
    w("-- FCDVT-1 - prueba_2026_12_17/verifica_sesion.sql  (SOLO LECTURA)")
    w("-- Sesion de prueba de la v2.1 (enfocada en produccion), solo INGRESAR.")
    w("-- GENERADO por arma_sesion.py: no editar a mano (salvo el bloque EDITAR).")
    w("-- Ejecutar en TEST como dueno de VTA_* (INTRANETTS), por bloques:")
    w("--   A: antes de Buscar/Cargar.  B: despues de Cargar la carga 1.")
    w("--   C: despues de Cargar la carga 2 (reemplazo de T1).")
    w("-- Las consultas \"esperado: 0 filas\" listan solo las diferencias (columna,")
    w("-- esperado, real); \"(sin fila o nulo)\" = no se grabo. Si se corre el")
    w("-- script entero antes de cargar, B y C muestran diferencias: es normal.")
    w("-- En DBeaver pide el valor de :v_fecha, :v_local, :v_carga1 y :v_carga2.")
    w("-- xintec-nruz 17-12-2026")
    w("-- =====================================================================")
    w("set linesize 250 pagesize 1000 feedback on serveroutput on")
    w("column columna format a40")
    w("column esperado format a20")
    w("column real format a20")
    w()
    w("variable v_fecha  varchar2(10)")
    w("variable v_local  number")
    w("variable v_carga1 number")
    w("variable v_carga2 number")
    w("-- EDITAR: fecha y local de la prueba; numero de carga 1 y 2 que informa Cargar")
    w(f"exec :v_fecha := '{fecha}'; :v_local := {local}; :v_carga1 := 0; :v_carga2 := 0;")
    w()
    w("prompt ============================================================")
    w("prompt === BLOQUE A: ANTES DE BUSCAR / CARGAR ===")
    w("prompt ============================================================")
    w()
    w("prompt === A1. Fecha de la base (la fecha de la prueba debe ser ANTERIOR a hoy: fn_fecha) ===")
    w("select to_char(sysdate, 'dd-mm-yyyy hh24:mi') hoy,")
    w(f"       case when {FEC} < trunc(sysdate) then 'OK' else 'ERROR: la fecha no es anterior a hoy' end fecha_prueba")
    w("  from dual;")
    w()
    w("prompt === A2. Objetos de la carga (esperado: todos VALID) ===")
    w("select object_name, object_type, status")
    w("  from user_objects")
    w(" where object_name in ('PKG_F8_CARGA_MASIVA_Z', 'PKG_F8_GRABA_MASIVA_Z',")
    w("                       'VTA_CARGA_Z_DET', 'VTA_CARGA_Z_RES', 'VTA_CARGA_Z_LOG')")
    w(" order by object_name, object_type;")
    w()
    w("prompt === A3. Body de Cargar instalado = v2.1 (esperado: OK) ===")
    w("select case when count(*) > 0 then 'OK: PKG_F8_GRABA_MASIVA_Z es la v2.1'")
    w("            else 'FALTA: instalar ../04c_pkg_f8_graba_masiva_z_body.sql (v2.1)' end version")
    w("  from user_source")
    w(" where name = 'PKG_F8_GRABA_MASIVA_Z' and type = 'PACKAGE BODY'")
    w(f"   and text like '%{MARCA_V21}%';")
    w()
    w("prompt === A4. Los packages NO usan columnas de VTA_ZZZ que solo existen en test (esperado: 0 filas) ===")
    w("prompt === (si nombran una, en produccion no compilarian: ORA-00904) ===")
    w("select name, type, line, trim(text) texto")
    w("  from user_source")
    w(" where name in ('PKG_F8_CARGA_MASIVA_Z', 'PKG_F8_GRABA_MASIVA_Z')")
    w("   and ltrim(text) not like '--%'")
    w("   and regexp_like(upper(text),")
    w("       '(^|[^A-Z0-9_#$])(" + "|".join(SOLO_TEST) + ")([^A-Z0-9_#$]|$)')")
    w(" order by name, type, line;")
    w()
    w("prompt === A5. Encabezado del package = encabezado de los CSV de la sesion (esperado: OK) ===")
    w("select case when PKG_F8_CARGA_MASIVA_Z.fn_encabezado('CHI') =")
    partes = ENCABEZADO.split(";")
    trozos = [";".join(partes[i:i + 8]) for i in range(0, len(partes), 8)]
    for i, t in enumerate(trozos):
        fin = "" if i == len(trozos) - 1 else ";"
        op = " ||" if i < len(trozos) - 1 else ""
        w(f"         '{t}{fin}'{op}")
    w("       then 'OK' else 'DISTINTO: el package no es el de 93 columnas' end encabezado")
    w("  from dual;")
    w()
    w("prompt === A6. VTA_PAINT_Z CHI = produccion (esperado: 100 filas, 84 conceptos, 9 totales) ===")
    w("prompt === (detalle completo: ../00_prechecks.sql secciones 11 a 15) ===")
    w("select count(*) filas,")
    w("       sum(case when vta_pop_up = 0 and vta_cmp_asoc is not null then 1 else 0 end) conceptos,")
    w("       sum(case when vta_pop_up = 3 then 1 else 0 end) totales")
    w("  from vta_paint_z")
    w(" where vta_localiz = 'CHI';")
    w()
    w("prompt === A7. Terminales 1, 10 y 12 vigentes en la fecha (esperado: 3 filas) ===")
    w("select t.ter_local, t.ter_terminal, t.ter_estado,")
    w("       to_char(t.ter_fechalta, 'dd-mm-yyyy') alta, to_char(t.ter_fechabaja, 'dd-mm-yyyy') baja")
    w("  from vta_terminales t")
    w(" where t.ter_local = :v_local")
    w("   and t.ter_terminal in (1, 10, 12)")
    w(f"   and (t.ter_fechabaja >= {FEC} or t.ter_fechabaja is null)")
    w(" order by t.ter_terminal;")
    w()
    w("prompt === A8. TERMSTAT del terminal-dia (esperado: 0 filas en la primera pasada; nunca estado 1 o 2) ===")
    w("select ter_local, ter_terminal, ter_estado, ter_cerradopor")
    w("  from vta_termstat")
    w(f" where ter_fecha = {FEC} and ter_local = :v_local and ter_terminal in (1, 10, 12)")
    w(" order by ter_terminal;")
    w()
    w("prompt === A9. Z (F8) ya existentes ese dia (esperado: 0 filas; Cargar las reemplaza) ===")
    w("select vta_terminal, vta_secuencia, vta_techkey, vta_totalvta, vta_traspasado_por")
    w("  from vta_libvta")
    w(f" where vta_fecha_venta = {FEC} and vta_local = :v_local")
    w("   and vta_terminal in (1, 10, 12) and vta_tiporeg = 'F8'")
    w(" order by vta_terminal, vta_secuencia;")
    w()
    w("prompt === A10. VTA_TARJ y VTA_MOVDET 'AL' del terminal-dia (informativo: 0 en la primera pasada; ===")
    w("prompt === si se repite la sesion quedan los de la anterior y los triggers los actualizan) ===")
    w("select 'TARJ' tabla, vta_terminal terminal, vta_cod_tarj codigo, vta_monto_z monto")
    w("  from vta_tarj")
    w(f" where vta_fecha = {FEC} and vta_local = :v_local and vta_terminal in (1, 10, 12)")
    w("union all")
    w("select 'MOVDET AL', mov_terminal, mov_secuencia, mov_monto")
    w("  from vta_movdet")
    w(f" where mov_fecha = {FEC} and mov_local = :v_local and mov_terminal in (1, 10, 12)")
    w("   and mov_tipomov = 'AL'")
    w(" order by 1, 2, 3;")
    w()
    w("prompt ============================================================")
    w("prompt === BLOQUE B: DESPUES DE CARGAR LA CARGA 1 (:v_carga1) ===")
    w("prompt ============================================================")
    w()
    tot12 = tv(T12)
    comparar("B1. Resumen de la carga 1: T1 y T10 GRABADO, T12 ERROR por descuadre", [],
             [("grupos de la carga", "3", "select to_char(count(*)) from vta_carga_z_res where res_carga = :v_carga1")]
             + items_res(":v_carga1", 1, "GRABADO", "Grabado: Z", tv(T1))
             + items_res(":v_carga1", 10, "GRABADO", "Grabado: Z", tv(T10))
             + items_res(":v_carga1", 12, "ERROR", "Z descuadrada: diferencia -7.", tot12))
    w("prompt === B2. Log de la carga 1 (informativo: INICIO, RESUMEN del T12, GRABADO, FIN) ===")
    w("select log_linea, log_etapa, log_campo, log_valor, log_motivo")
    w("  from vta_carga_z_log")
    w(" where log_carga = :v_carga1")
    w(" order by log_id;")
    w()
    comparar("B3. VTA_LIBVTA de T1 (Z completa) y T10 (Z minima)", [CTE_L],
             items_libvta(1, T1, ID1[1], FECHA) + items_libvta(10, T10, ID1[10], FECHA))
    comparar("B4. VTA_ZZZ de T1: 80 conceptos de produccion, 9 totales de Form19 y diferencia 0", [CTE_Z],
             items_zzz(1, T1, FECHA))
    comparar("B5. VTA_ZZZ de T1: columnas que calculan los triggers TRG_VTA_ZZZ_I/_U", [CTE_Z],
             items_trigger(1, T1))
    comparar("B6. VTA_ZZZ de T10 (Z minima): todo en 0 salvo el efectivo; triggers", [CTE_Z],
             items_zzz(10, T10, FECHA) + items_trigger(10, T10))
    comparar("B7. VTA_TARJ (TRANSBANK / 3CSI) y VTA_MOVDET 'AL' (REC_MTOTALPESO) que dejan los triggers", [],
             items_tarj_movdet(1, T1) + items_tarj_movdet(10, T10))
    t12 = f"vta_fecha_venta = {FEC} and vta_local = :v_local and vta_terminal = 12"
    comparar("B8. TERMSTAT de T1 y T10 en -1 con C_MASIVA; T12 (ERROR) sin nada grabado", [],
             items_termstat(1) + items_termstat(10)
             + [("T12 filas F8 en libvta", "0", f"select to_char(count(*)) from vta_libvta where {t12} and vta_tiporeg = 'F8'"),
                ("T12 TERMSTAT filas", "0", f"select to_char(count(*)) from vta_termstat where ter_fecha = {FEC} and ter_local = :v_local and ter_terminal = 12")])
    w("prompt === B9. Columnas de VTA_ZZZ que solo existen en test, en la Z de T1 (informativo) ===")
    w("prompt === (la carga no las escribe: quedan con su default; en produccion no existen) ===")
    w("declare")
    w("  type t_cols is table of varchar2(30);")
    w("  v_cols t_cols := t_cols(" + ", ".join(f"'{c}'" for c in SOLO_TEST[:5]) + ",")
    w("                          " + ", ".join(f"'{c}'" for c in SOLO_TEST[5:]) + ");")
    w("  v_tk   number;")
    w("  v_n    number;")
    w("  v_val  varchar2(100);")
    w("begin")
    w("  select max(vta_techkey) into v_tk")
    w("    from vta_libvta")
    w(f"   where vta_fecha_venta = {FEC} and vta_local = :v_local and vta_terminal = 1")
    w("     and vta_tiporeg = 'F8' and vta_secuencia = 99 and vta_estado = 'A';")
    w("  if v_tk is null then")
    w("    dbms_output.put_line('T1 no tiene Z cargada (correr despues de Cargar).');")
    w("    return;")
    w("  end if;")
    w("  for i in 1 .. v_cols.count loop")
    w("    select count(*) into v_n from user_tab_columns")
    w("     where table_name = 'VTA_ZZZ' and column_name = v_cols(i);")
    w("    if v_n = 0 then")
    w("      dbms_output.put_line(rpad(v_cols(i), 20) || 'no existe en este ambiente (como en produccion)');")
    w("    else")
    w("      execute immediate 'select to_char(' || v_cols(i) || ') from vta_zzz where rec_techkey = :1'")
    w("        into v_val using v_tk;")
    w("      dbms_output.put_line(rpad(v_cols(i), 20) || nvl(v_val, '(nulo)'));")
    w("    end if;")
    w("  end loop;")
    w("end;")
    w("/")
    w()
    w("prompt === B10. Estado de recaudacion del local (informativo; Cargar lo recalcula como Form19) ===")
    w("select to_char(vta_stfecha, 'dd-mm-yyyy') fecha, vta_stlocal, vta_strecauda")
    w("  from vta_estatus")
    w(f" where vta_stfecha = {FEC} and vta_stlocal = :v_local;")
    w()
    w("prompt ============================================================")
    w("prompt === BLOQUE C: DESPUES DE CARGAR LA CARGA 2 (:v_carga2, reemplazo de T1) ===")
    w("prompt ============================================================")
    w()
    comparar("C1. Resumen de la carga 2: T1 GRABADO", [],
             [("grupos de la carga", "1", "select to_char(count(*)) from vta_carga_z_res where res_carga = :v_carga2")]
             + items_res(":v_carga2", 1, "GRABADO", "Grabado: Z", tv(T1B)))
    comparar("C2. VTA_LIBVTA de T1: una sola Z, con los montos y la identificacion nuevos", [CTE_L],
             items_libvta(1, T1B, ID2[1], FECHA))
    huella = " and ".join(f"{c} = {T1[c]}" for c in ("REC_MCHKDIA", "REC_MTRANSBANK", "REC_FPAY"))
    comparar("C3. VTA_ZZZ de T1 con los valores nuevos; sin ZZZ huerfana de la carga 1", [CTE_Z],
             items_zzz(1, T1B, FECHA) + items_trigger(1, T1B)
             + [("ZZZ con la huella de la carga 1", "0", f"select to_char(count(*)) from vta_zzz where {huella}")])
    comparar("C4. VTA_TARJ y VTA_MOVDET 'AL' de T1 actualizados (una fila cada uno); TERMSTAT sin duplicar", [],
             items_tarj_movdet(1, T1B) + items_termstat(1))
    comparar("C5. T10 no cambia con la carga 2", [CTE_Z],
             [("T10 filas F8 en libvta", "1",
               f"select to_char(count(*)) from vta_libvta where vta_fecha_venta = {FEC} and vta_local = :v_local and vta_terminal = 10 and vta_tiporeg = 'F8'"),
              ("T10 REC_MEFECTIVOPOS", "300000", "select to_char(rec_mefectivopos) from zz where term = 10")])
    w("prompt === Limpieza: ../98_limpia_prueba.sql con :v_carga2 y despues con :v_carga1 (ver LEEME.md) ===")


def main():
    global FECHA
    ap = argparse.ArgumentParser()
    ap.add_argument("--fecha", default="16-12-2026")
    ap.add_argument("--local", type=int, default=9001)
    a = ap.parse_args()
    try:
        f = datetime.datetime.strptime(a.fecha, "%d-%m-%Y").date()
    except ValueError:
        sys.exit(f"Fecha {a.fecha} invalida (dd-mm-yyyy)")
    if f >= datetime.date.today():
        print(f"AVISO: {a.fecha} no es anterior a hoy; Buscar la rechaza (fn_fecha)")
    FECHA, L = a.fecha, a.local
    escribe_csv(f"carga1_ingresar_{FECHA}.csv",
                [linea(FECHA, L, 1, ID1[1], T1),
                 linea(FECHA, L, 10, ID1[10], T10, vacios=True),
                 linea(FECHA, L, 12, ID1[12], T12)])
    escribe_csv(f"carga2_reemplazo_{FECHA}.csv", [linea(FECHA, L, 1, ID2[1], T1B)])
    genera_sql(FECHA, L)
    sql = ("\n".join(OUT) + "\n").replace("\r\n", "\n").replace("\n", "\r\n")
    with open(os.path.join(HERE, "verifica_sesion.sql"), "wb") as f:
        f.write(sql.encode("ascii"))
    print(f"verifica_sesion.sql: {len(OUT)} lineas")
    print(f"T1 carga 1: REC_MEFECTIVOPOS (ajuste) = {T1['REC_MEFECTIVOPOS']}, total venta = {esperado_libvta(T1)['VTA_TOTALVTA']}")
    print(f"T1 carga 2: REC_MEFECTIVOPOS (ajuste) = {T1B['REC_MEFECTIVOPOS']}, total venta = {esperado_libvta(T1B)['VTA_TOTALVTA']}")
    print("Listo: 93 columnas (9 + 84), cuadraturas OK (T12 = -7).")


FECHA = None
if __name__ == "__main__":
    main()
