# -*- coding: utf-8 -*-
"""
Genera FCDVT-37_Datos_Prueba.xlsx (dataset sintetico y resultados esperados).

Requerimiento : FCDVT-37 - Envio Contable de Tottus Chile (SFCL), operacion
                1-Vendedor/Cajero, POR ENVIAR: un paquete por fecha de venta y
                local (COM-VC-<fecha>-<local>) en vez de uno por cajero.
Uso           : py -3 generar_excel_fcdvt37.py
Salida        : FCDVT-37_Datos_Prueba.xlsx, en esta misma carpeta.
Notas         : Datos ficticios (rango 01-07-2026 a 10-07-2026, locales 126,
                210 y 25, sociedad 080, moneda CLP). No son datos reales.
                Las hojas de resultado replican la logica de 00_prechecks.sql
                (Q2, Q3, Q4) y 10_pruebas.sql (P1, P2, P3, P4).
"""

from collections import defaultdict
from datetime import date, datetime
from hashlib import md5
from pathlib import Path

from openpyxl import Workbook
from openpyxl.formatting.rule import CellIsRule
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter
from openpyxl.worksheet.table import Table, TableStyleInfo

BASE = Path(__file__).resolve().parent
OUT = BASE / "FCDVT-37_Datos_Prueba.xlsx"

# ---------------------------------------------------------------------------
# Estilos
# ---------------------------------------------------------------------------
AZUL = "1F4E78"
AZUL_CLARO = "DDEBF7"
VERDE = "C6EFCE"
VERDE_TXT = "006100"
AMBAR = "FFEB9C"
AMBAR_TXT = "9C6500"
NARANJA = "FCE4D6"
NARANJA_TXT = "833C0C"
ROJO = "FFC7CE"
ROJO_TXT = "9C0006"
GRIS = "E7E6E6"
GRIS_TXT = "3F3F3F"
THIN = Side(style="thin", color="BFBFBF")
BORDER = Border(left=THIN, right=THIN, top=THIN, bottom=THIN)
WRAP = Alignment(wrap_text=True, vertical="top")
CENTER = Alignment(horizontal="center", vertical="center")


def d(y, m, dd):
    return date(y, m, dd)


def dt(y, m, dd, hh, mm=0):
    return datetime(y, m, dd, hh, mm)


def ymd(fecha):
    return fecha.strftime("%Y%m%d")


def fmt_clp(n):
    return "{:,}".format(int(n)).replace(",", ".")


# ---------------------------------------------------------------------------
# Escenarios (ficticios, reproducibles)
# ---------------------------------------------------------------------------
# cod, nombre, fecha, local, objetivo, esperado P1 (Form159), esperado P2, consulta
ESCENARIOS = [
    ("E01", "Pendiente puro (varios cajeros)", d(2026, 7, 1), 126,
     "Dia/local sin paquetes en SAP_ENVIADOS2; 5 movimientos de 2 cajeros.",
     "SI sale: COM-VC-20260701-126 | 5 mov | 2 cajeros | 72.500",
     "PENDIENTE (total 72.500)",
     "P1, P2, Q4"),
    ("E02", "Dia ya enviado por cajero (completo)", d(2026, 7, 2), 126,
     "Los 3 movimientos ya salieron en paquetes por cajero (guiones = 4).",
     "NO sale: cada movimiento tiene su paquete por cajero en SAP",
     "OK (total 65.000 = enviado_cajero 65.000)",
     "Q1, P1, P2"),
    ("E03", "Enviado a medias (transicion)", d(2026, 7, 3), 126,
     "1 cajero ya enviado por cajero (50.000) y 2 cajeros pendientes (53.000).",
     "SI sale: COM-VC-20260703-126 SOLO con lo pendiente | 3 mov | 2 cajeros | 53.000",
     "PENDIENTE (total 103.000 = cajero 50.000 + pendiente 53.000)",
     "Q3, P1, P2, Q4"),
    ("E04", "Dia ya enviado agrupado", d(2026, 7, 4), 126,
     "El paquete COM-VC-20260704-126 ya existe en SAP_ENVIADOS2 (ENVIADO).",
     "NO sale: el numero de paquete agrupado ya existe",
     "OK (total 75.000 = enviado_grupo 75.000)",
     "P1, P2"),
    ("E05", "Dia con suma total 0 (HAVING)", d(2026, 7, 5), 126,
     "Un cajero +50.000 y otro -50.000: suma del dia y local = 0.",
     "NO sale: HAVING sum(ven_monto) <> 0 lo excluye",
     "OK (total 0; pendiente 0; no hay paquete)",
     "P1, P2, Q4"),
    ("E06", "Cambios despues del envio agrupado", d(2026, 7, 6), 126,
     "Se envio el grupo por 60.000 y luego se cargo un movimiento de 20.000.",
     "NO sale: el paquete agrupado del dia ya existe en SAP",
     "CAMBIOS DESPUES (total 80.000; enviado_grupo 60.000; pendiente 20.000)",
     "P2 (riesgo documentado)"),
    ("E07", "DUPLICADO: cajero grabado despues del grupo", d(2026, 7, 7), 126,
     "Grupo grabado 10:00; paquete por cajero grabado 12:00 del mismo dia.",
     "NO sale: grupo ya existe y un cajero tiene paquete por cajero",
     "DUPLICADO (cajero_despues_grupo = 1; pendiente -25.000)",
     "P2, Q3"),
    ("E08", "VARIOS PAQUETES (anomalo: grupo duplicado)", d(2026, 7, 8), 126,
     "ANOMALO: dos filas con el mismo COM-VC-20260708-126 (distinto GUID). Solo si la tabla permite el duplicado.",
     "NO sale: el numero de paquete agrupado ya existe",
     "VARIOS PAQUETES (paquetes_grupo = 2)",
     "P2 (defensivo)"),
    ("E09", "Pendiente puro en otro local (mismo dia que E01)", d(2026, 7, 1), 210,
     "Mismo dia 01-07 en el local 210: 5 movimientos de 3 cajeros.",
     "SI sale: COM-VC-20260701-210 | 5 mov | 3 cajeros | 115.000",
     "PENDIENTE (total 115.000)",
     "P1, P2, Q4"),
    ("E10", "Pendiente puro en otro dia y local", d(2026, 7, 2), 210,
     "Mismo dia 02-07 en el local 210 (el 126 ese dia ya fue enviado por cajero).",
     "SI sale: COM-VC-20260702-210 | 2 mov | 2 cajeros | 75.000",
     "PENDIENTE (total 75.000)",
     "P1, P2, Q4"),
    ("E11", "Cajero con neto 0 dentro del grupo", d(2026, 7, 2), 25,
     "Un cajero suma 0 (+10.000 y -10.000) y otro 50.000. Hoy el de neto 0 no genera paquete.",
     "SI sale: COM-VC-20260702-25 | 3 mov | 2 cajeros | 50.000",
     "PENDIENTE (total 50.000)",
     "P1, P2, Q4"),
    ("E12", "Pendiente con RUT de cajero nulo", d(2026, 7, 9), 25,
     "Un movimiento con VEN_RUT nulo. En Oracle '...-'||NULL = NULL y el NOT EXISTS lo deja pasar.",
     "SI sale: COM-VC-20260709-25 | 2 mov | 1 cajero | 45.000",
     "PENDIENTE (total 45.000)",
     "P1, P2, Q4"),
    ("E13", "Paquetes por cajero CON ERROR EN SAP", d(2026, 7, 4), 210,
     "Los 2 cajeros tienen paquete por cajero en estado CON ERROR. No entran al grupo (hallazgo 2: reenvio Tottus no funciona).",
     "NO sale: los paquetes por cajero existen en SAP_ENVIADOS2",
     "OK (total 50.000 = enviado_cajero 50.000; ojo: quedan CON ERROR)",
     "P2, P3, hallazgo 2"),
    ("E14", "Paquete agrupado CON ERROR EN SAP", d(2026, 7, 5), 25,
     "Paquete COM-VC-20260705-25 en estado CON ERROR. No vuelve a POR ENVIAR (hallazgo 2).",
     "NO sale: el numero de paquete agrupado ya existe",
     "OK (total 50.000 = enviado_grupo 50.000; ojo: queda CON ERROR)",
     "P2, P4, hallazgo 2"),
]

# ---------------------------------------------------------------------------
# Movimientos ficticios: (escenario, VEN_FECHA, VEN_LOCAL, VEN_RUT, VEN_MONTO)
# ---------------------------------------------------------------------------
def _movs(esc, fecha, local, items):
    return [(esc, fecha, local, rut, monto) for rut, monto in items]


MOVS = []
MOVS += _movs("E01", d(2026, 7, 1), 126, [
    ("21083779", 20000), ("21083779", 15000), ("21083779", 10000),
    ("21083780", 15000), ("21083780", 12500)])
MOVS += _movs("E02", d(2026, 7, 2), 126, [
    ("21083779", 30000), ("21083779", 10000), ("21083780", 25000)])
MOVS += _movs("E03", d(2026, 7, 3), 126, [
    ("21083779", 40000), ("21083779", 10000),
    ("21083781", 30000), ("21083781", 5000), ("21083782", 18000)])
MOVS += _movs("E04", d(2026, 7, 4), 126, [
    ("21083779", 22000), ("21083779", 18000), ("21083783", 35000)])
MOVS += _movs("E05", d(2026, 7, 5), 126, [
    ("21083783", 50000), ("21083784", -50000)])
MOVS += _movs("E06", d(2026, 7, 6), 126, [
    ("21083779", 60000), ("21083785", 20000)])
MOVS += _movs("E07", d(2026, 7, 7), 126, [
    ("21083779", 10000), ("21083779", 5000), ("21083786", 25000)])
MOVS += _movs("E08", d(2026, 7, 8), 126, [
    ("21083779", 30000), ("21083780", 20000)])
MOVS += _movs("E09", d(2026, 7, 1), 210, [
    ("21083790", 12000), ("21083790", 8000), ("21083791", 45000),
    ("21083792", 17500), ("21083792", 32500)])
MOVS += _movs("E10", d(2026, 7, 2), 210, [
    ("21083790", 60000), ("21083793", 15000)])
MOVS += _movs("E11", d(2026, 7, 2), 25, [
    ("21083800", 10000), ("21083800", -10000), ("21083801", 50000)])
MOVS += _movs("E12", d(2026, 7, 9), 25, [
    ("21083802", 30000), (None, 15000)])
MOVS += _movs("E13", d(2026, 7, 4), 210, [
    ("21083794", 20000), ("21083795", 30000)])
MOVS += _movs("E14", d(2026, 7, 5), 25, [
    ("21083803", 35000), ("21083804", 15000)])

# ---------------------------------------------------------------------------
# Paquetes ya existentes en SAP_ENVIADOS2 (ficticios)
# (escenario, A_NUMERO_PAQUETE, A_ESTADO, N_MONTO, D_FECHA_VENTA, N_MLOCAL, D_FECHA_INSERCION)
# ---------------------------------------------------------------------------
SAPS = [
    ("E02", "COM-VC-20260702-126-21083779", "ENVIADO", 40000, d(2026, 7, 2), 126, dt(2026, 7, 2, 9, 0)),
    ("E02", "COM-VC-20260702-126-21083780", "ENVIADO", 25000, d(2026, 7, 2), 126, dt(2026, 7, 2, 9, 5)),
    ("E03", "COM-VC-20260703-126-21083779", "ENVIADO", 50000, d(2026, 7, 3), 126, dt(2026, 7, 3, 10, 0)),
    ("E04", "COM-VC-20260704-126", "ENVIADO", 75000, d(2026, 7, 4), 126, dt(2026, 7, 4, 18, 0)),
    ("E06", "COM-VC-20260706-126", "ENVIADO", 60000, d(2026, 7, 6), 126, dt(2026, 7, 6, 20, 0)),
    ("E07", "COM-VC-20260707-126", "ENVIADO", 40000, d(2026, 7, 7), 126, dt(2026, 7, 7, 10, 0)),
    ("E07", "COM-VC-20260707-126-21083786", "ENVIADO", 25000, d(2026, 7, 7), 126, dt(2026, 7, 7, 12, 0)),
    ("E08", "COM-VC-20260708-126", "ENVIADO", 30000, d(2026, 7, 8), 126, dt(2026, 7, 8, 10, 0)),
    ("E08", "COM-VC-20260708-126", "ENVIADO", 20000, d(2026, 7, 8), 126, dt(2026, 7, 8, 10, 5)),
    ("E13", "COM-VC-20260704-210-21083794", "CON ERROR", 20000, d(2026, 7, 4), 210, dt(2026, 7, 4, 11, 0)),
    ("E13", "COM-VC-20260704-210-21083795", "CON ERROR", 30000, d(2026, 7, 4), 210, dt(2026, 7, 4, 11, 5)),
    ("E14", "COM-VC-20260705-25", "CON ERROR", 50000, d(2026, 7, 5), 25, dt(2026, 7, 5, 19, 0)),
]

# Rango de los bloques -- EDITAR de 00_prechecks.sql y 10_pruebas.sql
Q_DESDE, Q_HASTA = d(2026, 7, 1), d(2026, 7, 31)
P1_DESDE, P1_HASTA = d(2026, 7, 1), d(2026, 7, 26)

# ---------------------------------------------------------------------------
# Armado de filas y replicas de las consultas
# ---------------------------------------------------------------------------
KEY_ESC = {(e[2], e[3]): e[0] for e in ESCENARIOS}
NOMBRE_ESC = {e[0]: e[1] for e in ESCENARIOS}


def arma_movs():
    movs = []
    for i, (esc, fecha, local, rut, monto) in enumerate(MOVS, 1):
        dia = "COM-VC-{}".format(ymd(fecha) + "-" + str(local))
        cajero = None if rut is None else dia + "-" + rut
        movs.append(dict(
            id="MOV-{:03d}".format(i), esc=esc, fecha=fecha, local=local,
            rut=rut, monto=monto, paq_cajero=cajero, paq_dia=dia))
    return movs


def arma_saps():
    saps = []
    for i, (esc, numero, estado, monto, fv, local, ins) in enumerate(SAPS, 1):
        guiones = numero.count("-")
        formato = ("POR DIA Y LOCAL" if guiones == 3
                   else "POR CAJERO" if guiones == 4 else "OTRO")
        guid = md5("{}|{}|{}".format(numero, ins.isoformat(), i).encode()).hexdigest().upper()
        saps.append(dict(
            esc=esc, numero=numero, formato=formato, guiones=guiones,
            movimiento="VC", estado=estado, monto=monto, fecha_venta=fv,
            local=local, ins=ins, fecha_contable=fv, fecha_documento=fv,
            descripcion=numero.replace("COM-VC-", "COMPENSACION-VC-", 1),
            guid=guid, sociedad="080", moneda="CLP", bp="0", numdeposito=0))
    return saps


def calcula_p1(movs, saps):
    sap_set = {s["numero"] for s in saps}
    grupos = defaultdict(list)
    for m in movs:
        if m["paq_cajero"] not in sap_set:
            grupos[(m["fecha"], m["local"])].append(m)
    out = []
    for (fecha, local), lst in grupos.items():
        monto = sum(x["monto"] for x in lst)
        numero = "COM-VC-{}-{}".format(ymd(fecha), local)
        if monto == 0 or numero in sap_set:
            continue
        out.append(dict(numero=numero, fecha=fecha, local=local,
                        movimientos=len(lst),
                        cajeros=len({x["rut"] for x in lst if x["rut"] is not None}),
                        monto=monto, esc=KEY_ESC[(fecha, local)]))
    out.sort(key=lambda r: (r["local"], r["fecha"]))
    return out


def calcula_p2(movs, saps):
    mov_agg = defaultdict(lambda: [0, 0])
    for m in movs:
        k = (m["fecha"], m["local"])
        mov_agg[k][0] += m["monto"]
        mov_agg[k][1] += 1
    env = defaultdict(lambda: dict(cajero=0, grupo=0, paq=0, ult=None, ins=None))
    for s in saps:
        if s["movimiento"] != "VC" or not s["numero"].startswith("COM-VC-"):
            continue
        if not (Q_DESDE <= s["fecha_venta"] <= Q_HASTA):
            continue
        e = env[(s["fecha_venta"], s["local"])]
        if s["guiones"] == 4:
            e["cajero"] += s["monto"]
            if e["ult"] is None or s["ins"] > e["ult"]:
                e["ult"] = s["ins"]
        elif s["guiones"] == 3:
            e["grupo"] += s["monto"]
            e["paq"] += 1
            if e["ins"] is None or s["ins"] < e["ins"]:
                e["ins"] = s["ins"]
    rows = []
    for (fecha, local), (total, nmov) in mov_agg.items():
        e = env.get((fecha, local), dict(cajero=0, grupo=0, paq=0, ult=None, ins=None))
        pend = total - e["cajero"] - e["grupo"]
        despues = 1 if (e["ult"] and e["ins"] and e["ult"] > e["ins"]) else 0
        if e["paq"] > 1:
            ver = "VARIOS PAQUETES"
        elif despues == 1:
            ver = "DUPLICADO"
        elif pend == 0:
            ver = "OK"
        elif e["paq"] == 0:
            ver = "PENDIENTE"
        else:
            ver = "CAMBIOS DESPUES"
        rows.append(dict(
            esc=KEY_ESC[(fecha, local)], fecha=fecha, local=local,
            total=total, movimientos=nmov, cajero=e["cajero"], grupo=e["grupo"],
            paq=e["paq"], pendiente=pend, ult=e["ult"], ins=e["ins"],
            despues=despues, veredicto=ver))
    rows.sort(key=lambda r: (r["local"], r["fecha"]))
    return rows


def calcula_q3(movs, saps):
    sap_set = {s["numero"] for s in saps}
    grp = defaultdict(int)
    for m in movs:
        if Q_DESDE <= m["fecha"] <= Q_HASTA:
            grp[(m["fecha"], m["local"], m["rut"])] += m["monto"]
    by_day = defaultdict(list)
    for (fecha, local, rut), monto in grp.items():
        by_day[(fecha, local)].append((rut, monto))
    rows = []
    for (fecha, local), lst in sorted(by_day.items()):
        enviados, pend, hay_pend = 0, 0, False
        for rut, monto in lst:
            paq = None if rut is None else "COM-VC-{}-{}-{}".format(ymd(fecha), local, rut)
            if paq is not None and paq in sap_set:
                enviados += 1
            elif monto != 0:
                pend += monto
                hay_pend = True
        if enviados > 0 and hay_pend:
            rows.append(dict(esc=KEY_ESC[(fecha, local)], fecha=fecha, local=local,
                             cajeros=len(lst), enviados=enviados, pendiente=pend))
    return rows


def calcula_q4(movs, saps):
    sap_set = {s["numero"] for s in saps}
    pend = [m for m in movs
            if P1_DESDE <= m["fecha"] <= P1_HASTA and m["paq_cajero"] not in sap_set]
    hoy, agr = defaultdict(int), defaultdict(int)
    for m in pend:
        hoy[m["paq_cajero"]] += m["monto"]
        agr[m["paq_dia"]] += m["monto"]
    hoy = {k: v for k, v in hoy.items() if v != 0}
    agr = {k: v for k, v in agr.items() if v != 0 and k not in sap_set}
    return dict(hoy_filas=len(hoy), hoy_monto=sum(hoy.values()),
                fcdvt_filas=len(agr), fcdvt_monto=sum(agr.values()))


def calcula_q2(saps):
    agg = defaultdict(lambda: [0, 0, None, None])
    for s in saps:
        if s["movimiento"] != "VC" or not s["numero"].startswith("COM-VC-"):
            continue
        a = agg[(s["formato"], s["estado"])]
        a[0] += 1
        a[1] += s["monto"]
        a[2] = s["fecha_venta"] if a[2] is None else min(a[2], s["fecha_venta"])
        a[3] = s["fecha_venta"] if a[3] is None else max(a[3], s["fecha_venta"])
    return [dict(formato=k[0], estado=k[1], paquetes=v[0], monto=v[1],
                 desde=v[2], hasta=v[3]) for k, v in sorted(agg.items())]


# ---------------------------------------------------------------------------
# Utilidades de escritura Excel
# ---------------------------------------------------------------------------
def escribe_tabla(ws, titulo, subtitulo, headers, rows, table_name,
                  style="TableStyleMedium2", widths=None, money_cols=(),
                  date_cols=(), dt_cols=(), wrap_cols=(), tab_color=None,
                  header_height=32):
    ws.sheet_view.showGridLines = False
    if tab_color:
        ws.sheet_properties.tabColor = tab_color
    ncol = len(headers)
    ws["A1"] = titulo
    ws["A1"].font = Font(bold=True, size=14, color="FFFFFF")
    ws["A1"].fill = PatternFill("solid", fgColor=AZUL)
    ws["A1"].alignment = Alignment(vertical="center", horizontal="left", indent=1)
    ws.merge_cells(start_row=1, start_column=1, end_row=1, end_column=ncol)
    ws.row_dimensions[1].height = 26
    if subtitulo:
        ws["A2"] = subtitulo
        ws["A2"].font = Font(italic=True, size=10, color=GRIS_TXT)
        ws["A2"].alignment = Alignment(wrap_text=True, vertical="top")
        ws.merge_cells(start_row=2, start_column=1, end_row=2, end_column=ncol)
        ws.row_dimensions[2].height = 16 * max(1, -(-len(subtitulo) // 145)) + 4
    hr = 4
    for j, h in enumerate(headers, 1):
        c = ws.cell(row=hr, column=j, value=h)
        c.font = Font(bold=True, color="FFFFFF", size=10)
        c.fill = PatternFill("solid", fgColor=AZUL)
        c.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
        c.border = BORDER
    ws.row_dimensions[hr].height = header_height
    for i, row in enumerate(rows):
        for j, val in enumerate(row, 1):
            c = ws.cell(row=hr + 1 + i, column=j, value=val)
            c.border = BORDER
            c.alignment = WRAP if (j - 1) in wrap_cols else Alignment(vertical="top")
            idx = j - 1
            if idx in money_cols:
                c.number_format = "#,##0;[Red]-#,##0"
            elif idx in date_cols:
                c.number_format = "dd-mm-yyyy"
            elif idx in dt_cols:
                c.number_format = "dd-mm-yyyy hh:mm"
    last = hr + len(rows)
    ref = "A{}:{}{}".format(hr, get_column_letter(ncol), max(last, hr + 1))
    tab = Table(displayName=table_name, ref=ref)
    tab.tableStyleInfo = TableStyleInfo(name=style, showFirstColumn=False,
                                        showLastColumn=False, showRowStripes=True,
                                        showColumnStripes=False)
    ws.add_table(tab)
    ws.freeze_panes = "A{}".format(hr + 1)
    for j, h in enumerate(headers, 1):
        if widths:
            w = widths[j - 1]
        else:
            vals = [str(r[j - 1]) for r in rows if r[j - 1] is not None]
            w = max([len(str(h))] + [len(v) for v in vals]) + 2
            w = min(max(w, 10), 42)
        ws.column_dimensions[get_column_letter(j)].width = w
    return hr, last


def pinta_igual(ws, rango, mapa):
    for texto, (fondo, color) in mapa.items():
        ws.conditional_formatting.add(rango, CellIsRule(
            operator="equal", formula=['"{}"'.format(texto)],
            fill=PatternFill(bgColor=fondo), font=Font(color=color, bold=True)))


def pinta_contiene(ws, col, fila_ini, fila_fin, mapa):
    from openpyxl.formatting.rule import FormulaRule
    rango = "{}{}:{}{}".format(col, fila_ini, col, fila_fin)
    for texto, (fondo, color) in mapa.items():
        ws.conditional_formatting.add(rango, FormulaRule(
            formula=['ISNUMBER(SEARCH("{}",{}{}))'.format(texto, col, fila_ini)],
            fill=PatternFill(bgColor=fondo), font=Font(color=color, bold=True)))


def escribir_leeme(ws, wb, p1, p2, res_q2, res_q3, res_q4, p3):
    ws.sheet_view.showGridLines = False
    ws.sheet_properties.tabColor = AZUL
    anchos = [30, 78, 48]
    for i, w in enumerate(anchos, 1):
        ws.column_dimensions[get_column_letter(i)].width = w
    ws.merge_cells("A1:C1")
    ws["A1"] = "FCDVT-37 - Datos de prueba: Vendedor/Cajero de Tottus Chile (SFCL) por fecha de venta y local"
    ws["A1"].font = Font(bold=True, size=15, color="FFFFFF")
    ws["A1"].fill = PatternFill("solid", fgColor=AZUL)
    ws["A1"].alignment = Alignment(vertical="center", wrap_text=True)
    ws.row_dimensions[1].height = 44
    ws.merge_cells("A2:C2")
    ws["A2"] = ("Carpeta: docs/sql/FCDVT-37-envio-contable-sfcl/prueba_datos  |  "
                "Datos ficticios (no reales)  |  Rango: 01-07-2026 a 10-07-2026  |  "
                "Locales: 126, 210 y 25  |  Sociedad 080 - Moneda CLP")
    ws["A2"].font = Font(italic=True, size=10, color=GRIS_TXT)
    ws["A2"].alignment = Alignment(wrap_text=True, vertical="center")
    ws.row_dimensions[2].height = 30

    def bloque(fila, titulo, lineas):
        ws.cell(row=fila, column=1, value=titulo).font = Font(bold=True, size=12, color=AZUL)
        fila += 1
        for texto in lineas:
            ws.merge_cells(start_row=fila, start_column=1, end_row=fila, end_column=3)
            c = ws.cell(row=fila, column=1, value=texto)
            c.font = Font(size=10)
            c.alignment = Alignment(wrap_text=True, vertical="top")
            ws.row_dimensions[fila].height = 15 * max(1, -(-len(texto) // 150)) + 3
            fila += 1
        return fila + 1

    f = 4
    f = bloque(f, "Que contiene este libro", [
        "Set de datos sinteticos y resultados esperados para probar FCDVT-37: en Envio Contable (Form159), "
        "operacion 1-Vendedor/Cajero de Tottus Chile (SFCL), estado POR ENVIAR, un paquete por fecha de venta y "
        "local (COM-VC-<fecha>-<local>) en vez de uno por cajero, con descripcion COMPENSACION-VC-<fecha>-<local> "
        "sin RUT y transicion contra paquetes por cajero ya enviados.",
        "Cada hoja de datos es una Tabla de Excel con autofiltro (flechas en el encabezado), fila de encabezado fija "
        "y formato de moneda/fecha. Para buscar use la lupa del filtro de la columna o Ctrl+F / Ctrl+B. "
        "Las hojas de resultado replican la logica de 00_prechecks.sql (Q2, Q3, Q4) y 10_pruebas.sql (P1, P2, P3, P4).",
    ])
    f = bloque(f, "Como usarlo en la prueba", [
        "1) Use los datos de las hojas Movimientos y SAP_ENVIADOS2 como referencia de los movimientos (VTA_SFCLDIFVEND) "
        "y paquetes ya enviados (SAP_ENVIADOS2). No hay script de carga a base de datos: el libro es de consulta y "
        "diseno de escenarios (el agente no ejecuta DDL/DML).",
        "2) En el exe: Envio Contable -> 1-Vendedor/Cajero -> Fecha Venta -> POR ENVIAR -> rango 01-07-2026 a "
        "26-07-2026 (o 31-07-2026) -> local TODOS. Debe mostrar exactamente las filas de la hoja P1_POR_ENVIAR "
        "(mismos N. Paquete, cantidad y monto).",
        "3) Tras Enviar, cada fila queda en SAP_ENVIADOS2; al volver a buscar POR ENVIAR ya no aparece. "
        "La hoja P3_AGRUPADOS_SAP lista los paquetes agrupados preexistentes para sacar A_ID_GUID en P4.",
        "4) 10_pruebas.sql P2 debe dar los veredictos de la hoja P2_CUADRATURA; Q3 los dias a medias de la hoja "
        "Q3_A_MEDIAS y Q4 la comparativa de la hoja Q4_COMPARATIVA.",
        "5) La hoja P4_XML_EJEMPLO muestra el XML esperado por SAP (Cabecera y Detalle) para un paquete agrupado: "
        "un solo <item> con <TextoPosicion>COMPENSACION-VC-<fecha>-<local></TextoPosicion> (sin RUT).",
    ])
    indice = [
        ("LEEME", "Esta portada: alcance, uso e indice.", "-"),
        ("Escenarios", "Los 14 escenarios (E01 a E14): que datos tienen, que debe mostrar Form159 y que veredicto da P2.",
         "Q2, Q3, Q4, P1, P2"),
        ("Movimientos", "Dataset de entrada: simula VTA_SFCLDIFVEND. Una fila por movimiento (fecha, local, cajero/RUT, monto). "
         "Incluye paquete de cajero y paquete de dia/local calculados.", "Base de P1, P2, Q3, Q4"),
        ("SAP_ENVIADOS2", "Paquetes ya existentes (por cajero y agrupados, ENVIADO y CON ERROR) con GUID para P4.",
         "Q1, Q2, P1, P2, P3"),
        ("P1_POR_ENVIAR", "Resultado esperado de Form159 (10_pruebas P1): paquetes agrupados que deben salir POR ENVIAR, "
         "con cantidad de movimientos, cajeros y monto.", "P1"),
        ("P2_CUADRATURA", "Resultado esperado de P2 por dia y local: total, enviado por cajero, enviado agrupado, "
         "pendiente y veredicto (OK, PENDIENTE, CAMBIOS DESPUES, DUPLICADO, VARIOS PAQUETES).", "P2"),
        ("Q3_A_MEDIAS", "Dias y locales enviados a medias (transicion): cajeros, enviados y monto pendiente.", "Q3"),
        ("Q4_COMPARATIVA", "Comparativa de filas y monto total POR ENVIAR: HOY (por cajero) vs FCDVT-37 (por dia y local).", "Q4"),
        ("Q2_RESUMEN_SAP", "Resumen de paquetes VC en SAP_ENVIADOS2 por formato y estado.", "Q2"),
        ("P3_AGRUPADOS_SAP", "Paquetes agrupados ya grabados en SAP_ENVIADOS2 (A_ID_GUID para P4). La consulta real "
         "filtra por sysdate - 7; aqui se listan todos los del dataset.", "P3"),
        ("P4_XML_EJEMPLO", "XML de ejemplo que arma el package para un paquete agrupado (PRC_LOGCAB_F8 / PRC_LOGDET_F8).", "P4"),
    ]
    ws.cell(row=f, column=1, value="Hojas del libro").font = Font(bold=True, size=12, color=AZUL)
    f += 1
    hr = f
    for j, h in enumerate(["Hoja", "Que contiene", "Consulta que valida / uso"], 1):
        c = ws.cell(row=hr, column=j, value=h)
        c.font = Font(bold=True, color="FFFFFF")
        c.fill = PatternFill("solid", fgColor=AZUL)
        c.alignment = Alignment(horizontal="center", vertical="center")
        c.border = BORDER
    for i, row in enumerate(indice):
        for j, val in enumerate(row, 1):
            c = ws.cell(row=hr + 1 + i, column=j, value=val)
            c.border = BORDER
            c.alignment = Alignment(wrap_text=True, vertical="top")
            c.font = Font(size=10, bold=(j == 1))
        ws.row_dimensions[hr + 1 + i].height = 28
    ws.row_dimensions[hr].height = 22
    end = hr + len(indice)
    tab = Table(displayName="tblLeemeIndice", ref="A{}:C{}".format(hr, end))
    tab.tableStyleInfo = TableStyleInfo(name="TableStyleMedium2", showRowStripes=True)
    ws.add_table(tab)
    f = end + 2
    f = bloque(f, "Notas y limites", [
        "Los datos son ficticios y solo cubren la rama que cambia: operacion 1-Vendedor/Cajero, POR ENVIAR, SFCL. "
        "No simulan otras empresas, otras operaciones ni el envio real a SAP.",
        "Sociedad 080, moneda CLP. El BP de A_BP se muestra como 0: en la base lo calcula OBTIENE_RUTBP(local, 1).",
        "E08 (VARIOS PAQUETES) es un caso anomalo: dos filas con el mismo numero de paquete agrupado. En una tabla "
        "con restriccion de unicidad por numero de paquete no podria darse; sirve para validar la rama defensiva de P2.",
        "E13 y E14 reproducen el hallazgo 2: Tottus no reenvia paquetes CON ERROR (Form159 llama a PKG_FR_F8_INT_SAP). "
        "P2 los cuenta como enviados; quedan documentados, no corregidos.",
        "En Q4 la fila FCDVT-37 con 0 paquetes mostraria monto NULL en Oracle; aqui se resume como 0. "
        "El rango usado es el de las consultas: Q3 01-07 a 31-07-2026; Q4 y P1 01-07 a 26-07-2026; local TODOS (0).",
        "Requisitos del ticket: docs/sql/FCDVT-37-envio-contable-sfcl/00_LEEME.md y docs/README_FCDVT-37.md.",
    ])


# ---------------------------------------------------------------------------
# Escritura de hojas
# ---------------------------------------------------------------------------
def hoja_escenarios(wb):
    ws = wb.create_sheet("Escenarios")
    headers = ["COD", "ESCENARIO", "FECHA VENTA", "LOCAL", "OBJETIVO / DATOS",
               "RESULTADO ESPERADO EN FORM159 (P1)", "RESULTADO ESPERADO EN P2", "CONSULTAS QUE LO VALIDAN"]
    rows = [[e[0], e[1], e[2], e[3], e[4], e[5], e[6], e[7]] for e in ESCENARIOS]
    hr, last = escribe_tabla(
        ws, "Escenarios de prueba FCDVT-37",
        "Cada fila resume un escenario (E01 a E14). Filtre por COD o LOCAL; los mismos COD se repiten en las hojas de resultados.",
        headers, rows, "tblEscenarios", widths=[7, 34, 13, 8, 55, 55, 40, 18],
        date_cols=(2,), wrap_cols=(1, 4, 5, 6, 7), tab_color="C55A11")
    for r in range(hr + 1, last + 1):
        ws.row_dimensions[r].height = 45
    pinta_contiene(ws, "B", hr + 1, last, {
        "Pendiente puro": ("E2EFDA", "375623"),
        "DUPLICADO": (ROJO, ROJO_TXT),
        "CAMBIOS DESPUES": (NARANJA, NARANJA_TXT),
        "CON ERROR": (ROJO, ROJO_TXT),
    })
    return ws


def hoja_movimientos(wb, movs, sap_set):
    ws = wb.create_sheet("Movimientos")
    headers = ["ID", "ESCENARIO", "VEN_FECHA", "VEN_LOCAL", "VEN_RUT",
               "VEN_MONTO", "PAQUETE_CAJERO (COM-VC-fecha-local-rut)",
               "PAQUETE_DIA (COM-VC-fecha-local)", "CAJERO_YA_EN_SAP",
               "GRUPO_YA_EN_SAP", "NOTA"]
    rows = []
    for m in movs:
        ruts = m["rut"] if m["rut"] is not None else "(NULO)"
        pc = m["paq_cajero"] if m["paq_cajero"] is not None else "COM-VC-{}-{}-(NULO)".format(ymd(m["fecha"]), m["local"])
        caj_sap = "SI" if (m["paq_cajero"] is not None and m["paq_cajero"] in sap_set) else "NO"
        grp_sap = "SI" if m["paq_dia"] in sap_set else "NO"
        nota = ""
        if m["esc"] == "E12":
            nota = "VEN_RUT nulo: en Oracle el paquete por cajero queda NULL (no coincide con SAP_ENVIADOS2)."
        elif m["esc"] == "E11" and m["rut"] == "21083800":
            nota = "El cajero suma 0 (10.000 - 10.000); entra igual en el grupo del dia/local."
        elif m["esc"] == "E05":
            nota = "Dia con suma total 0: excluido por HAVING sum(ven_monto) <> 0."
        elif m["esc"] == "E06" and m["rut"] == "21083785":
            nota = "Movimiento cargado DESPUES del envio agrupado: no vuelve a salir (riesgo)."
        elif m["esc"] == "E07" and m["rut"] == "21083779":
            nota = "Pendiente, pero el numero de paquete agrupado ya existe: no sale."
        elif m["esc"] == "E08":
            nota = "Anomalo: paquete agrupado duplicado en SAP (ver LEEME)."
        elif m["esc"] in ("E13", "E14"):
            nota = "Paquete CON ERROR: no se reenvia (hallazgo 2)."
        rows.append([m["id"], "{} - {}".format(m["esc"], NOMBRE_ESC[m["esc"]]), m["fecha"],
                     m["local"], ruts, m["monto"], pc, m["paq_dia"], caj_sap, grp_sap, nota])
    hr, last = escribe_tabla(
        ws, "Movimientos - dataset de entrada (simula VTA_SFCLDIFVEND)",
        "Una fila por movimiento: VEN_FECHA, VEN_LOCAL, VEN_RUT (cajero) y VEN_MONTO. "
        "PAQUETE_CAJERO y PAQUETE_DIA se calculan como en PKG_F8_INT_SAP.PRC_INS_SEL_DOC_CONTAB7 (operacion 1). "
        "CAJERO_YA_EN_SAP / GRUPO_YA_EN_SAP indican si el numero de paquete ya existe en SAP_ENVIADOS2 (cualquier estado).",
        headers, rows, "tblMovimientos",
        widths=[9, 44, 12, 10, 12, 12, 38, 32, 16, 15, 52],
        money_cols=(5,), date_cols=(2,), wrap_cols=(1, 6, 10), tab_color="2E75B6")
    for r in range(hr + 1, last + 1):
        ws.row_dimensions[r].height = 30
    si = (VERDE, VERDE_TXT)
    pinta_igual(ws, "I{}:J{}".format(hr + 1, last), {"SI": si, "NO": (GRIS, GRIS_TXT)})
    ws.conditional_formatting.add("F{}:F{}".format(hr + 1, last), CellIsRule(
        operator="lessThan", formula=["0"], fill=PatternFill(bgColor=ROJO), font=Font(color=ROJO_TXT, bold=True)))
    return ws


def hoja_sap(wb, saps):
    ws = wb.create_sheet("SAP_ENVIADOS2")
    headers = ["A_NUMERO_PAQUETE", "FORMATO", "ESCENARIO", "A_MOVIMIENTO", "A_ESTADO",
               "N_MONTO", "D_FECHA_VENTA", "D_FECHA_CONTABLE", "D_FECHA_DOCUMENTO",
               "N_MLOCAL", "D_FECHA_INSERCION", "A_DESCRIPCION", "A_ID_GUID",
               "A_SOCIEDAD", "A_MONEDA", "A_BP", "N_NUMDEPOSITO"]
    rows = []
    for s in saps:
        rows.append([s["numero"], s["formato"], s["esc"], s["movimiento"], s["estado"],
                     s["monto"], s["fecha_venta"], s["fecha_contable"], s["fecha_documento"],
                     s["local"], s["ins"], s["descripcion"], s["guid"], s["sociedad"],
                     s["moneda"], s["bp"], s["numdeposito"]])
    hr, last = escribe_tabla(
        ws, "SAP_ENVIADOS2 - paquetes VC ya existentes",
        "Paquetes por cajero (COM-VC-<fecha>-<local>-<rut>, 4 guiones) y agrupados (COM-VC-<fecha>-<local>, 3 guiones). "
        "A_MOVIMIENTO = VC, A_SOCIEDAD = 080, A_MONEDA = CLP. A_ID_GUID sirve para el bloque P4 de 10_pruebas.sql. "
        "A_BP se muestra 0 (en la base lo calcula PKG_F8_INT_SAP.OBTIENE_RUTBP(local, 1)).",
        headers, rows, "tblSapEnviados2",
        widths=[34, 15, 8, 11, 11, 12, 13, 14, 14, 9, 18, 44, 34, 9, 9, 7, 14],
        money_cols=(5,), date_cols=(6, 7, 8), dt_cols=(10,), wrap_cols=(11,), tab_color="2E75B6")
    for r in range(hr + 1, last + 1):
        ws.row_dimensions[r].height = 26
    pinta_igual(ws, "E{}:E{}".format(hr + 1, last), {
        "ENVIADO": (VERDE, VERDE_TXT), "CON ERROR": (ROJO, ROJO_TXT)})
    pinta_igual(ws, "B{}:B{}".format(hr + 1, last), {
        "POR CAJERO": (AZUL_CLARO, "1F4E78"), "POR DIA Y LOCAL": (AMBAR, AMBAR_TXT)})
    return ws


def fila_total(ws, hr, last, etiqueta, cols_suma):
    r = last + 2
    c = ws.cell(row=r, column=1, value=etiqueta)
    c.font = Font(bold=True, color=AZUL)
    for col in cols_suma:
        c = ws.cell(row=r, column=col,
                    value="=SUBTOTAL(109,{}{}:{}{})".format(
                        get_column_letter(col), hr + 1, get_column_letter(col), last))
        c.font = Font(bold=True)
        c.fill = PatternFill("solid", fgColor=AZUL_CLARO)
        c.number_format = "#,##0;[Red]-#,##0"
        c.border = BORDER
    return r


def nota(ws, fila, texto, ncols=6):
    ws.merge_cells(start_row=fila, start_column=1, end_row=fila, end_column=ncols)
    c = ws.cell(row=fila, column=1, value=texto)
    c.font = Font(italic=True, size=9, color=GRIS_TXT)
    c.alignment = Alignment(wrap_text=True, vertical="top")
    ws.row_dimensions[fila].height = 14 * max(1, -(-len(texto) // 160)) + 4


def hoja_p1(wb, p1):
    ws = wb.create_sheet("P1_POR_ENVIAR")
    headers = ["NUMERO_PAQUETE", "ESCENARIO", "VEN_FECHA", "VEN_LOCAL",
               "MOVIMIENTOS", "CAJEROS", "MONTO"]
    rows = [["{}".format(r["numero"]), "{} - {}".format(r["esc"], NOMBRE_ESC[r["esc"]]),
             r["fecha"], r["local"], r["movimientos"], r["cajeros"], r["monto"]] for r in p1]
    hr, last = escribe_tabla(
        ws, "P1 - Paquetes que debe mostrar Form159 POR ENVIAR (uno por dia y local)",
        "Resultado esperado de 10_pruebas.sql P1 y de la grilla de Form159: operacion 1-Vendedor/Cajero, POR ENVIAR, "
        "rango 01-07-2026 a 26-07-2026, local TODOS. Ordenado por local y fecha. "
        "Filtre por ESCENARIO, NUMERO_PAQUETE o VEN_LOCAL; la fila TOTAL VISIBLE usa SUBTOTAL(109) y se recalcula con el filtro.",
        headers, rows, "tblP1", widths=[26, 46, 12, 10, 13, 10, 14],
        money_cols=(6,), date_cols=(2,), wrap_cols=(1,), tab_color="70AD47")
    for r in range(hr + 1, last + 1):
        ws.row_dimensions[r].height = 24
    fila_total(ws, hr, last, "TOTAL VISIBLE (segun filtro)", (5, 6, 7))
    nota(ws, last + 4,
         "Esperado: {} paquetes. El monto de cada paquete es sum(ven_monto) de los movimientos que NO tienen paquete por "
         "cajero en SAP_ENVIADOS2 y cuyo total por dia/local es distinto de 0. Los dias ya enviados agrupados (E04) o con "
         "cambios despues (E06) no salen. La fila FCDVT-37 de Q4 debe coincidir con este total.".format(len(p1)), 7)
    return ws


def hoja_p2(wb, p2):
    ws = wb.create_sheet("P2_CUADRATURA")
    headers = ["ESCENARIO", "VEN_FECHA", "VEN_LOCAL", "TOTAL_MOV", "ENVIADO_CAJERO",
               "ENVIADO_GRUPO", "PAQUETES_GRUPO", "PENDIENTE", "ULT_INS_CAJERO",
               "INS_GRUPO", "CAJERO_DESPUES_GRUPO", "VEREDICTO"]
    rows = []
    for r in p2:
        rows.append(["{} - {}".format(r["esc"], NOMBRE_ESC[r["esc"]]), r["fecha"], r["local"],
                     r["total"], r["cajero"], r["grupo"], r["paq"], r["pendiente"],
                     r["ult"], r["ins"], r["despues"], r["veredicto"]])
    hr, last = escribe_tabla(
        ws, "P2 - Cuadratura por dia y local (10_pruebas.sql)",
        "TOTAL_MOV = ENVIADO_CAJERO (paquetes por cajero) + ENVIADO_GRUPO (paquetes agrupados) + PENDIENTE. "
        "Ver hojas OK / PENDIENTE / CAMBIOS DESPUES / DUPLICADO / VARIOS PAQUETES en VEREDICTO y el detalle de cada regla en LEEME. "
        "Los montos de envio no filtran A_ESTADO: cuentan tambien los paquetes CON ERROR (E13, E14).",
        headers, rows, "tblP2", widths=[44, 12, 9, 12, 14, 14, 12, 12, 17, 17, 15, 18],
        money_cols=(3, 4, 5, 7), date_cols=(1,), dt_cols=(8, 9), wrap_cols=(0,),
        tab_color="70AD47")
    for r in range(hr + 1, last + 1):
        ws.row_dimensions[r].height = 30
    pinta_igual(ws, "L{}:L{}".format(hr + 1, last), {
        "OK": (VERDE, VERDE_TXT),
        "PENDIENTE": (AMBAR, AMBAR_TXT),
        "CAMBIOS DESPUES": (NARANJA, NARANJA_TXT),
        "DUPLICADO": (ROJO, ROJO_TXT),
        "VARIOS PAQUETES": ("E4DFEC", "5B2C6F"),
    })
    pinta_igual(ws, "K{}:K{}".format(hr + 1, last), {1: (ROJO, ROJO_TXT)})
    fila_total(ws, hr, last, "TOTAL VISIBLE (segun filtro)", (4, 5, 6, 8))
    nota(ws, last + 4,
         "Reglas del CASE (10_pruebas.sql P2), en orden: PAQUETES_GRUPO > 1 -> VARIOS PAQUETES; CAJERO_DESPUES_GRUPO = 1 -> "
         "DUPLICADO; PENDIENTE = 0 -> OK; PAQUETES_GRUPO = 0 -> PENDIENTE; si no -> CAMBIOS DESPUES. "
         "Solo se comparan fechas: D_FECHA_INSERCION es un dia y el max/min de cada grupo toma el extremo. "
         "E08 requiere dos filas del mismo paquete agrupado (anomalo).", 12)
    return ws


def hoja_q3(wb, q3):
    ws = wb.create_sheet("Q3_A_MEDIAS")
    headers = ["ESCENARIO", "VEN_FECHA", "VEN_LOCAL", "CAJEROS", "CAJEROS_ENVIADOS", "MONTO_PENDIENTE"]
    rows = [["{} - {}".format(r["esc"], NOMBRE_ESC[r["esc"]]), r["fecha"], r["local"],
             r["cajeros"], r["enviados"], r["pendiente"]] for r in q3]
    hr, last = escribe_tabla(
        ws, "Q3 - Dias y locales enviados a medias (00_prechecks.sql)",
        "Dias donde algunos cajeros ya tienen su paquete por cajero en SAP_ENVIADOS2 y otros siguen pendientes. "
        "Con FCDVT-37 esos dias salen en un solo paquete agrupado SOLO con lo pendiente (rango 01-07-2026 a 31-07-2026). "
        "E07 tambien aparece: tiene 1 cajero enviado por cajero y otro pendiente, aunque su grupo ya exista (ver P2 DUPLICADO).",
        headers, rows, "tblQ3", widths=[46, 12, 10, 10, 16, 16],
        money_cols=(5,), date_cols=(1,), wrap_cols=(0,), tab_color="FFC000")
    for r in range(hr + 1, last + 1):
        ws.row_dimensions[r].height = 24
    return ws


def hoja_q4(wb, q4):
    ws = wb.create_sheet("Q4_COMPARATIVA")
    headers = ["VISTA", "FILAS", "MONTO_TOTAL", "OBSERVACION"]
    rows = [
        ["HOY (por cajero)", q4["hoy_filas"], q4["hoy_monto"],
         "Comportamiento actual: un paquete por cajero (guiones = 4). Incluye el grupo de RUT nulo como una fila."],
        ["FCDVT-37 (por dia y local)", q4["fcdvt_filas"], q4["fcdvt_monto"],
         "Comportamiento nuevo: un paquete por fecha de venta y local (guiones = 3). Debe igualar el total de P1_POR_ENVIAR."],
    ]
    hr, last = escribe_tabla(
        ws, "Q4 - Filas y monto total POR ENVIAR: hoy vs FCDVT-37 (00_prechecks.sql)",
        "Rango de venta 01-07-2026 a 26-07-2026, local TODOS (0). "
        "Si la fila FCDVT-37 no tiene paquetes, en Oracle el monto seria NULL; en el libro se muestra 0. "
        "Diferencia esperada en filas (se agrupa por dia y local) y mismo monto total.",
        headers, rows, "tblQ4", widths=[30, 10, 16, 80],
        money_cols=(2,), wrap_cols=(3,), tab_color="FFC000")
    for r in range(hr + 1, last + 1):
        ws.row_dimensions[r].height = 32
    nota(ws, last + 3,
         "Filas HOY = cajeros con paquete por cajero y neto distinto de 0 (mas un grupo si hay RUT nulo). "
         "Filas FCDVT-37 = dias y locales con neto distinto de 0 cuyo numero COM-VC-<fecha>-<local> no existe en "
         "SAP_ENVIADOS2. En este dataset FCDVT-37 excluye E04, E06, E07, E13, E14 y los dias sin pendientes.", 4)
    return ws


def hoja_q2(wb, q2):
    ws = wb.create_sheet("Q2_RESUMEN_SAP")
    headers = ["FORMATO", "A_ESTADO", "PAQUETES", "MONTO", "FECHA_VENTA_DESDE", "FECHA_VENTA_HASTA"]
    rows = [[r["formato"], r["estado"], r["paquetes"], r["monto"], r["desde"], r["hasta"]] for r in q2]
    hr, last = escribe_tabla(
        ws, "Q2 - Paquetes VC de Tottus en SAP_ENVIADOS2 por formato y estado",
        "Resumen de la hoja SAP_ENVIADOS2: POR CAJERO = COM-VC-<fecha>-<local>-<rut> (4 guiones); "
        "POR DIA Y LOCAL = COM-VC-<fecha>-<local> (3 guiones, formato FCDVT-37). Antes de instalar no deberia haber "
        "ninguno POR DIA Y LOCAL; los CON ERROR por cajero quedan como estan (hallazgo 2).",
        headers, rows, "tblQ2", widths=[18, 12, 11, 14, 17, 17],
        money_cols=(3,), date_cols=(4, 5), tab_color="A5A5A5")
    for r in range(hr + 1, last + 1):
        ws.row_dimensions[r].height = 22
    pinta_igual(ws, "B{}:B{}".format(hr + 1, last), {
        "ENVIADO": (VERDE, VERDE_TXT), "CON ERROR": (ROJO, ROJO_TXT)})
    return ws


def hoja_p3(wb, p3):
    ws = wb.create_sheet("P3_AGRUPADOS_SAP")
    headers = ["A_NUMERO_PAQUETE", "A_ID_GUID", "A_ESTADO", "N_MONTO", "D_FECHA_VENTA",
               "D_FECHA_CONTABLE", "A_DESCRIPCION", "ESCENARIO"]
    rows = [[s["numero"], s["guid"], s["estado"], s["monto"], s["fecha_venta"],
             s["fecha_contable"], s["descripcion"], s["esc"]] for s in p3]
    hr, last = escribe_tabla(
        ws, "P3 - Paquetes VC agrupados en SAP_ENVIADOS2 (A_ID_GUID para P4)",
        "Paquetes con formato COM-VC-<fecha>-<local> (3 guiones) existentes en el dataset. "
        "10_pruebas.sql P3 ademas filtra d_fecha_insercion >= trunc(sysdate) - 7 y ordena por fecha de insercion descendente; "
        "aqui se listan todos para referencia y para copiar A_ID_GUID en el bloque P4.",
        headers, rows, "tblP3", widths=[24, 34, 11, 13, 13, 14, 42, 8],
        money_cols=(3,), date_cols=(4, 5), wrap_cols=(6,), tab_color="A5A5A5")
    for r in range(hr + 1, last + 1):
        ws.row_dimensions[r].height = 24
    pinta_igual(ws, "C{}:C{}".format(hr + 1, last), {
        "ENVIADO": (VERDE, VERDE_TXT), "CON ERROR": (ROJO, ROJO_TXT)})
    return ws


def hoja_p4(wb, saps):
    ws = wb.create_sheet("P4_XML_EJEMPLO")
    s = next(x for x in saps if x["numero"] == "COM-VC-20260704-126" and x["formato"] == "POR DIA Y LOCAL")
    cab = (
        "<Cabecera>"
        "<GUID>{guid}</GUID>"
        "<NormaPresentacionCuentas>NA</NormaPresentacionCuentas>"
        "<TextoCabecera>{local}/COMPENSA VC</TextoCabecera>"
        "<ClaseDocumento>NA</ClaseDocumento>"
        "<FechaDocumento>{fdoc}</FechaDocumento>"
        "<FechaContDocumento>{fcont}</FechaContDocumento>"
        "<Sociedad>{soc}</Sociedad>"
        "<Ejercicio>{ejer}</Ejercicio>"
        "<MesContable>{mes}</MesContable>"
        "<NombreUsuario>NA</NombreUsuario>"
        "<NumeroDocumento>NA</NumeroDocumento>"
        "<TipoCambio>NA</TipoCambio>"
        "<ClaveMoneda>{mon}</ClaveMoneda>"
        "</Cabecera>"
    ).format(guid=s["guid"], local=s["local"], fdoc=s["fecha_documento"].strftime("%Y-%m-%d"),
             fcont=s["fecha_contable"].strftime("%Y-%m-%d"), soc=s["sociedad"],
             ejer=s["fecha_documento"].strftime("%Y"), mes=s["fecha_documento"].strftime("%m"),
             mon=s["moneda"])
    det = (
        "<Detalle>"
        "<item>"
        "<ImporteMonedaDoc>{monto}</ImporteMonedaDoc>"
        "<CentroCosto>{local}</CentroCosto>"
        "<NumeroPosicionFI>1</NumeroPosicionFI>"
        "<TextoPosicion>{desc}</TextoPosicion>"
        "<NumeroDeudor>{bp}</NumeroDeudor>"
        "</item>"
        "</Detalle>"
    ).format(monto=s["monto"], local=s["local"], desc=s["descripcion"], bp=s["bp"])
    rows = [
        ["Cabecera (PRC_LOGCAB_F8)", cab],
        ["Detalle (PRC_LOGDET_F8)", det],
    ]
    hr, last = escribe_tabla(
        ws, "P4 - XML esperado para un paquete agrupado",
        "Ejemplo con el paquete {} de la hoja SAP_ENVIADOS2 (ya grabado, GUID {}). "
        "En 10_pruebas.sql P4 se pega el A_ID_GUID de un paquete enviado y se llaman PRC_LOGCAB_F8 y PRC_LOGDET_F8 "
        "(solo lectura). El XML se muestra en una linea para copiar; en Oracle sale con el formato de XMLElement.".format(
            s["numero"], s["guid"]),
        ["SECCION", "XML"], rows, "tblP4Xml", widths=[26, 130], wrap_cols=(1,), tab_color="7030A0")
    ws.row_dimensions[hr + 1].height = 95
    ws.row_dimensions[hr + 2].height = 55
    r = last + 2
    ws.cell(row=r, column=1, value="Claves esperadas").font = Font(bold=True, size=11, color=AZUL)
    claves = [
        ("<TextoCabecera>", "{} / COMPENSA VC  (N_MLOCAL || '/' || A_OPERACION || ' ' || A_MOVIMIENTO)".format(s["local"])),
        ("<TextoPosicion>", "{}  (A_DESCRIPCION; sin '-' || ven_rut: sin el cajero)".format(s["descripcion"])),
        ("<item>", "Un solo item por documento: el paquete agrupado es una fila en SAP_ENVIADOS2 con N_MONTO = suma del dia/local."),
        ("<GUID>", s["guid"]),
        ("<Sociedad> / <ClaveMoneda>", "080 / CLP"),
        ("<FechaDocumento> / <FechaContDocumento>", "Fecha de venta (dia) / fecha contable del envio."),
    ]
    for i, (k, v) in enumerate(claves, 1):
        a = ws.cell(row=r + i, column=1, value=k)
        a.font = Font(bold=True, size=10)
        a.border = BORDER
        b = ws.cell(row=r + i, column=2, value=v)
        b.alignment = Alignment(wrap_text=True, vertical="top")
        b.border = BORDER
        ws.row_dimensions[r + i].height = 20
    return ws


def normaliza_zip(ruta):
    """Fija fechas del ZIP y de las propiedades para que el .xlsx sea reproducible byte a byte."""
    import re
    import zipfile
    tmp = ruta.with_suffix(".tmp")
    fijo = (2026, 12, 18, 0, 0, 0)
    with zipfile.ZipFile(ruta, "r") as zin, zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as zout:
        for item in zin.infolist():
            data = zin.read(item.filename)
            if item.filename == "docProps/core.xml":
                texto = data.decode("utf-8")
                texto = re.sub(r"(<dcterms:modified[^>]*>)[^<]*(</dcterms:modified>)",
                               r"\g<1>2026-12-18T00:00:00Z\g<2>", texto)
                data = texto.encode("utf-8")
            zi = zipfile.ZipInfo(item.filename, date_time=fijo)
            zi.compress_type = zipfile.ZIP_DEFLATED
            zi.external_attr = item.external_attr
            zi.internal_attr = item.internal_attr
            zi.create_system = item.create_system
            zout.writestr(zi, data)
    tmp.replace(ruta)


def main():
    movs = arma_movs()
    saps = arma_saps()
    sap_set = {s["numero"] for s in saps}
    p1 = calcula_p1(movs, saps)
    p2 = calcula_p2(movs, saps)
    q3 = calcula_q3(movs, saps)
    q4 = calcula_q4(movs, saps)
    q2 = calcula_q2(saps)
    p3 = sorted([s for s in saps if s["guiones"] == 3], key=lambda s: s["ins"], reverse=True)

    wb = Workbook()
    wb.properties.creator = "FCDVT-37 prueba_datos"
    wb.properties.title = "FCDVT-37 - Datos de prueba (Tottus Chile, SFCL)"
    wb.properties.created = datetime(2026, 12, 18, 0, 0, 0)
    wb.properties.modified = datetime(2026, 12, 18, 0, 0, 0)
    wb.properties.lastModifiedBy = "generar_excel_fcdvt37.py"
    wb.remove(wb.active)
    escribir_leeme(wb.create_sheet("LEEME"), wb, p1, p2, q2, q3, q4, p3)
    hoja_escenarios(wb)
    hoja_movimientos(wb, movs, sap_set)
    hoja_sap(wb, saps)
    hoja_p1(wb, p1)
    hoja_p2(wb, p2)
    hoja_q3(wb, q3)
    hoja_q4(wb, q4)
    hoja_q2(wb, q2)
    hoja_p3(wb, p3)
    hoja_p4(wb, saps)
    wb.save(OUT)
    normaliza_zip(OUT)

    print("OK ->", OUT)
    print("Movimientos: {} | Paquetes SAP_ENVIADOS2: {}".format(len(movs), len(saps)))
    print("P1 esperado ({} paquetes):".format(len(p1)))
    for r in p1:
        print("  {} | {} | {} mov | {} cajeros | {}".format(
            r["numero"], r["esc"], r["movimientos"], r["cajeros"], fmt_clp(r["monto"])))
    print("P2 veredictos:", ", ".join("{}:{}".format(r["local"], r["veredicto"]) for r in p2))
    print("Q3 dias a medias:", [(r["fecha"].isoformat(), r["local"], r["pendiente"]) for r in q3])
    print("Q4 hoy: {} filas / {} | FCDVT-37: {} filas / {}".format(
        q4["hoy_filas"], fmt_clp(q4["hoy_monto"]), q4["fcdvt_filas"], fmt_clp(q4["fcdvt_monto"])))
    print("Q2:", [(r["formato"], r["estado"], r["paquetes"], fmt_clp(r["monto"])) for r in q2])
    print("P3 agrupados en SAP: {}".format(len(p3)))


if __name__ == "__main__":
    main()
