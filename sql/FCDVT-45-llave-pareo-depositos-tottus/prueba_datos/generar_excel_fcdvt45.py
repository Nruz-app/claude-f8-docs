# -*- coding: utf-8 -*-
"""FCDVT-45: genera FCDVT-45_Datos_Prueba.xlsx (py -3 generar_excel_fcdvt45.py, requiere openpyxl).

Los datos y lo esperado se leen de ../prueba_s1/ps1_carga.sql y ps2_verifica.sql: si cambia un caso ahí,
basta volver a generar el libro. No se conecta a ninguna base."""
import re
import sys
from datetime import date, timedelta
from pathlib import Path

from openpyxl import Workbook
from openpyxl.formatting.rule import CellIsRule, FormulaRule
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter as L
from openpyxl.worksheet.datavalidation import DataValidation
from openpyxl.worksheet.table import Table, TableStyleInfo

AQUI = Path(__file__).resolve().parent
PS = AQUI.parent / "prueba_s1"
SALIDA = AQUI / "FCDVT-45_Datos_Prueba.xlsx"
# Valores de ejemplo tomados de la captura de Form83 del ticket. En test, ps1_carga.sql elige los reales.
SUCURSAL, LOCAL1, SUCURSAL2, LOCAL2 = 223, 302, 140, 502
AZUL, GRIS = "1F4E78", "595959"
VERDE, ROJO, AMBAR, PLOMO = ("E2EFDA", "375623"), ("FFC7CE", "9C0006"), ("FFEB9C", "7F6000"), ("EDEDED", "595959")
LADO = Side(style="thin", color="D9D9D9")
BORDE = Border(left=LADO, right=LADO, top=LADO, bottom=LADO)


TILDES = {"dias": "días", "dia": "día", "despues": "después", "digitos": "dígitos", "numero": "número", "Numero": "Número",
          "deposito": "depósito", "depositos": "depósitos"}  # los .sql van en ASCII


def lee_casos():
    ps1 = (PS / "ps1_carga.sql").read_text(encoding="ascii")
    ps2 = (PS / "ps2_verifica.sql").read_text(encoding="ascii")
    casos = [dict(cod=c, esp=e, txt=re.sub(r"\w+", lambda m: TILDES.get(m[0], m[0]), t)) for c, e, t in
             re.findall(r"select '(\w+)' as caso, '(\w+)' as esperado, '([^']+)' as texto", ps2)]
    dia = lambda n: date(2001, 1, 1) + timedelta(int(n) - 1)
    deps = [dict(id="D%02d" % i, cod=m[0], fecha=dia(m[1]), forma=m[2], num=int(m[3]), monto=int(m[4]))
            for i, m in enumerate(re.findall(r"^  dep\('(\w+)', (\d+), '(\w)', (\d+), (\d+)\);", ps1, re.M), 1)]
    recs = [dict(id="R%02d" % i, cod=m[0], fecha=dia(m[1]), tipo=int(m[2]), num=m[3], monto=int(m[4]),
                 local=LOCAL1 if m[5] == "1" else LOCAL2, guia=m[6])
            for i, m in enumerate(re.findall(
                r"^  rec\('(\w+)', (\d+), (\d), '(\d+)', (\d+), v_local(\d), (\d+)\);", ps1, re.M), 1)]
    assert (len(casos), len(deps), len(recs)) == (16, 17, 16), (len(casos), len(deps), len(recs))
    return casos, deps, recs


def suc(r):
    return SUCURSAL if r["local"] == LOCAL1 else SUCURSAL2


def regla_nueva(deps, recs):
    """Devuelve {id depósito: (resultado, id recuento)}: L1, L2, DUPLICADO o PENDIENTE."""
    def cand(dias, ld, lr):
        return [(d["id"], r["id"]) for d in ld for r in lr
                if abs((d["fecha"] - r["fecha"]).days) <= dias and d["monto"] == r["monto"] > 0
                and suc(r) == SUCURSAL and (d["forma"], r["tipo"]) in (("E", 1), ("D", 2))
                and d["num"] and r["num"].strip("0") and ("0000%d" % d["num"])[-4:] == ("0000" + r["num"])[-4:]]
    res, usados = {}, set()
    for llave, dias in (("L1", 0), ("L2", 2)):
        c = cand(dias, [d for d in deps if d["id"] not in res], [r for r in recs if r["id"] not in usados])
        for a, b in c:
            if sum(x == a for x, _ in c) == 1 and sum(y == b for _, y in c) == 1:
                res[a] = (llave, b)
                usados.add(b)
    resto = {a for a, _ in cand(2, [d for d in deps if d["id"] not in res],
                                [r for r in recs if r["id"] not in usados])}
    for d in deps:
        res.setdefault(d["id"], ("DUPLICADO" if d["id"] in resto else "PENDIENTE", None))
    return res


def regla_antigua(deps, recs):
    """Las 4 búsquedas del procedimiento anterior: {id depósito: (pasada, id recuento) o None}."""
    res, usados = {}, set()
    for d in deps:
        res[d["id"]] = None
        n = d["num"] % 10000
        for pasada in (1, 2, 3, 4):
            for r in recs:
                z = r["num"].rjust(10, "0")
                igual = {k: int(z[-k:]) == n for k in (4, 3, 2)}
                dias = abs((d["fecha"] - r["fecha"]).days)
                ok = {1: dias == 0 and any(igual.values()), 2: dias <= 2 and (igual[4] or igual[3]),
                      3: igual[4] or igual[3], 4: dias == 0}[pasada]
                if (ok and r["id"] not in usados and r["monto"] == d["monto"] and suc(r) == SUCURSAL
                        and r["tipo"] in ((1, 2, 5) if pasada == 4 else (1, 2))):
                    res[d["id"]] = (pasada, r["id"])
                    usados.add(r["id"])
                    break
            if res[d["id"]]:
                break
    return res


def hoja(wb, nombre, titulo, sub, heads, filas, anchos, tabla, color, fechas=(), montos=(), texto=(), alto=None):
    ws = wb.create_sheet(nombre)
    ws.sheet_view.showGridLines = False
    ws.sheet_properties.tabColor = color
    ws["A1"], ws["A2"] = titulo, sub
    ws["A1"].font, ws["A1"].alignment = Font(bold=True, size=14, color=AZUL), Alignment(vertical="center")
    ws["A2"].font = Font(italic=True, size=10, color=GRIS)
    ws["A2"].alignment = Alignment(wrap_text=True, vertical="top")
    ws.merge_cells(start_row=2, start_column=1, end_row=2, end_column=len(heads))
    ws.row_dimensions[1].height = 26
    ws.row_dimensions[2].height = 15 * (1 + len(sub) // int(sum(anchos) * 0.95)) + 4
    for f, fila in enumerate([heads] + filas, 4):
        for c, v in enumerate(fila, 1):
            x = ws.cell(f, c, v)
            x.border = BORDE
            if f == 4:
                x.font, x.fill = Font(bold=True, color="FFFFFF"), PatternFill("solid", fgColor=AZUL)
                x.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
                continue
            x.alignment = Alignment(vertical="center", wrap_text=c in texto,
                                    horizontal="right" if c in montos else "left" if c in texto else "center")
            if c in fechas:
                x.number_format = "dd-mm-yyyy"
            if c in montos:
                x.number_format = "#,##0"
        if f > 4 and alto:
            ws.row_dimensions[f].height = alto
    ws.row_dimensions[4].height = 34
    fin = 4 + len(filas)
    t = Table(displayName=tabla, ref="A4:%s%d" % (L(len(heads)), fin))
    t.tableStyleInfo = TableStyleInfo(name="TableStyleLight1", showRowStripes=False)
    ws.add_table(t)
    ws.freeze_panes = "B5"
    for i, a in enumerate(anchos, 1):
        ws.column_dimensions[L(i)].width = a
    ws.page_setup.orientation, ws.page_setup.fitToHeight = "landscape", 0
    ws.sheet_properties.pageSetUpPr.fitToPage = True
    ws.print_title_rows = "4:4"
    return ws, fin


def pinta(ws, rango, mapa):
    for v, (fondo, letra) in mapa.items():
        ws.conditional_formatting.add(rango, CellIsRule(operator="equal", formula=['"%s"' % v],
                                      fill=PatternFill(bgColor=fondo), font=Font(color=letra, bold=True)))


COLORES = {"L1": VERDE, "L2": VERDE, "DUPLICADO": AMBAR, "PENDIENTE": PLOMO}
OKERR = {"OK": VERDE, "ERROR": ROJO, "SIN PROBAR": PLOMO, "REVISAR": ROJO}
POR_QUE = {
    "E01": "Coinciden los 5 campos.", "E02": "Coinciden los 5 campos (cheque: D con tipo 2).",
    "E03": "Coincide todo; el recuento es 2 días anterior.", "E04": "Coincide todo; el recuento es 2 días posterior.",
    "E05": "3 días de diferencia: fuera del rango de la llave 2.", "E06": "El banco dice efectivo y el recuento, cheque.",
    "E07": "1166 contra 2166: solo coinciden 3 dígitos.", "E08": "1111 contra 2222: el número es otro.",
    "E09": "Los cheques de Form96 no traen número de depósito: van a pareo manual.",
    "E10": "Dos recuentos calzan con el mismo depósito: no se elige uno al azar.",
    "E11": "Dos depósitos calzan con el mismo recuento: no se elige uno al azar.",
    "E12": "153 se compara como 0153 y calza con 8420153.", "E13": "0153 contra 8153: solo coinciden 3 dígitos.",
    "E14A": "Su único recuento corresponde a E14B por la llave 1.",
    "E14B": "La llave 1 se resuelve completa antes que la 2; E14A no le quita el recuento.",
    "E15": "El recuento es de un local de otra sucursal."}


def main():
    casos, deps, recs = lee_casos()
    nueva, antigua = regla_nueva(deps, recs), regla_antigua(deps, recs)
    caso = {c["cod"]: c for c in casos}
    for d in deps:
        assert nueva[d["id"]][0] == caso[d["cod"]]["esp"], (d, nueva[d["id"]])
    wb = Workbook()
    lee = wb.active
    lee.title = "LEEME"

    # ---- Escenarios
    filas = []
    for c in casos:
        ids = [d["id"] for d in deps if d["cod"] == c["cod"]]
        ant = " / ".join("Pasada %d con %s" % antigua[i] if antigua[i] else "No pareaba" for i in ids)
        filas.append([c["cod"], c["txt"], c["esp"], POR_QUE[c["cod"]], ant])
    ws, fin = hoja(wb, "Escenarios", "Escenarios de prueba", "Un caso por fila: qué se prueba, qué debe hacer la regla "
                   "nueva y qué hacía la anterior (4 pasadas) con los mismos datos.",
                   ["CASO", "QUÉ SE PRUEBA", "ESPERADO", "POR QUÉ", "REGLA ANTERIOR"], filas,
                   [9, 42, 14, 66, 34], "tblEscenarios", "C55A11", texto=(2, 4, 5), alto=22)
    pinta(ws, "C5:C%d" % fin, COLORES)

    # ---- Datos de entrada
    ws, fd = hoja(wb, "Depositos_Banco", "Depósitos del banco (VTA_SFCLDEPBANCO)", "Lo que carga ps1_carga.sql. El número "
                  "de depósito está en DEP_MMONTORECARGOS, a pesar del nombre. La sucursal es de ejemplo.",
                  ["ID", "CASO", "DEP_DFECHAPAGO", "VTA_LOCAL (sucursal)", "DEP_MMONTORECAUD", "DEP_FORMAPAGO",
                   "DEP_MMONTORECARGOS (n° depósito)", "TIPO"],
                  [[d["id"], d["cod"], d["fecha"], SUCURSAL, d["monto"], d["forma"], d["num"],
                    {"E": "Efectivo", "D": "Cheque"}[d["forma"]]] for d in deps],
                  [8, 9, 18, 16, 20, 17, 24, 13], "tblDepositos", "2E75B6", fechas=(3,), montos=(5,))
    ws, fr = hoja(wb, "Recuentos", "Recuentos de tienda (VTA_SFCLRECUENTOTESOR)", "Lo que carga ps1_carga.sql, con "
                  "fecha de venta 05-01-2001 y usuario FCDVT45. Los locales son de ejemplo.",
                  ["ID", "CASO", "VTA_DFECHADEPOSITO", "VTA_CLOCAL", "VTA_MONTO", "VTA_CTIPOPAGO",
                   "VTA_CNUMDEPOSITO", "VTA_CNUMGUIA", "TIPO"],
                  [[r["id"], r["cod"], r["fecha"], r["local"], r["monto"], r["tipo"], r["num"], r["guia"],
                    {1: "Efectivo", 2: "Cheque", 5: "Cheque depositado (Form96)"}[r["tipo"]]] for r in recs],
                  [8, 9, 22, 14, 16, 17, 21, 16, 28], "tblRecuentos", "2E75B6", fechas=(3,), montos=(5,))
    ws, fs = hoja(wb, "Sucursales", "Local y sucursal (VTA_SFCLCODPROSEGUR)", "Traduce el local del recuento a la "
                  "sucursal del banco. Valores de ejemplo: en test, ps1_carga.sql informa los que usó.",
                  ["VTA_LOCALSRX (local)", "VTA_CLIENTESIF (sucursal)", "USO"],
                  [[LOCAL1, SUCURSAL, "Todos los casos menos E15"], [LOCAL2, SUCURSAL2, "E15: otra sucursal"]],
                  [24, 28, 34], "tblSucursales", "2E75B6", texto=(3,))

    # ---- Simulador: todos los depósitos contra todos los recuentos
    pares = [(d, r) for d in deps for r in recs]
    pares.sort(key=lambda p: (p[0]["monto"] != p[1]["monto"],))
    n = 4 + len(pares)
    col = lambda c: "$%s$5:$%s$%d" % (c, c, n)
    dep = lambda c, f: "INDEX(Depositos_Banco!$%s$5:$%s$%d,MATCH($A%d,Depositos_Banco!$A$5:$A$%d,0))" % (c, c, fd, f, fd)
    rec = lambda c, f: "INDEX(Recuentos!$%s$5:$%s$%d,MATCH($B%d,Recuentos!$A$5:$A$%d,0))" % (c, c, fr, f, fr)
    si = lambda x: '=IF(%s,"SI","NO")' % x
    filas = []
    for f, (d, r) in enumerate(pares, 5):
        filas.append([
            d["id"], r["id"], "=" + dep("B", f), "=ABS(%s-%s)" % (rec("C", f), dep("C", f)),
            si("IFERROR(INDEX(Sucursales!$B$5:$B$%d,MATCH(%s,Sucursales!$A$5:$A$%d,0)),-1)=%s"
               % (fs, rec("D", f), fs, dep("D", f))),
            si("AND(%s=%s,%s>0)" % (rec("E", f), dep("E", f), dep("E", f))),
            si('OR(AND({0}="E",{1}=1),AND({0}="D",{1}=2))'.format(dep("F", f), rec("F", f))),
            '=RIGHT("0000"&%s,4)' % dep("G", f), '=RIGHT("0000"&%s,4)' % rec("G", f),
            si("AND(H{0}=I{0},{1}<>0,VALUE({2})<>0)".format(f, dep("G", f), rec("G", f))),
            '=IF(AND(E{0}="SI",F{0}="SI",G{0}="SI",J{0}="SI"),IF(D{0}=0,"LLAVE 1",IF(D{0}<=2,"LLAVE 2","NO")),"NO")'.format(f),
            si('AND(K{0}="LLAVE 1",COUNTIFS({1},A{0},{3},"LLAVE 1")=1,COUNTIFS({2},B{0},{3},"LLAVE 1")=1)'
               .format(f, col("A"), col("B"), col("K"))),
            si('AND(K{0}<>"NO",COUNTIFS({1},A{0},{3},"SI")=0,COUNTIFS({2},B{0},{3},"SI")=0)'
               .format(f, col("A"), col("B"), col("L"))),
            '=IF(L{0}="SI","L1",IF(M{0}="NO","-",IF(AND(COUNTIFS({1},A{0},{3},"SI")=1,COUNTIFS({2},B{0},{3},"SI")=1),'
            '"L2","DUPLICADO")))'.format(f, col("A"), col("B"), col("M"))])
    ws, _ = hoja(wb, "Simulador", "Simulador de la regla nueva", "Compara cada depósito con cada recuento (272 "
                 "combinaciones) con fórmulas. Arriba están las del mismo monto. Si cambia un dato en Depositos_Banco, "
                 "Recuentos o Sucursales, el resultado se recalcula.",
                 ["DEPÓSITO", "RECUENTO", "CASO", "DÍAS DE DIFERENCIA", "MISMA SUCURSAL", "MISMO MONTO", "MISMO TIPO",
                  "4 DÍG. BANCO", "4 DÍG. RECUENTO", "MISMOS 4 DÍGITOS", "LLAVE QUE CUMPLE", "ÚNICO EN LLAVE 1",
                  "PASA A LLAVE 2", "RESULTADO DEL PAR"], filas,
                 [12, 12, 9, 13, 12, 11, 10, 11, 13, 12, 13, 13, 12, 16], "tblSimulador", "7030A0")
    ws.freeze_panes = "D5"
    for r in ("E5:G%d" % n, "J5:J%d" % n):
        pinta(ws, r, {"SI": VERDE, "NO": ROJO})
    pinta(ws, "K5:K%d" % n, {"LLAVE 1": VERDE, "LLAVE 2": VERDE})
    pinta(ws, "N5:N%d" % n, COLORES)

    # ---- Resultados
    filas = []
    sim = lambda c: "Simulador!" + col(c)
    for f, d in enumerate(deps, 5):
        r, ri = nueva[d["id"]]
        x = '=IF(COUNTIFS({0},A{2},{1},"L1")>0,"L1",IF(COUNTIFS({0},A{2},{1},"L2")>0,"L2",IF(COUNTIFS({0},A{2},{1},"DUPLICADO")>0,"DUPLICADO","PENDIENTE")))'
        filas.append([d["id"], d["cod"], caso[d["cod"]]["txt"], r, ri or "-", x.format(sim("A"), sim("N"), f),
                      '=IF(D{0}=F{0},"OK","REVISAR")'.format(f), None,
                      '=IF(H{0}="","SIN PROBAR",IF(H{0}=IF(D{0}="DUPLICADO","PENDIENTE",D{0}),"OK","ERROR"))'.format(f), None])
    ws, fe = hoja(wb, "Resultados", "Resultados: esperado, simulado y obtenido en test", "Anote en OBTENIDO EN TEST la "
                  "columna RESULTADO de ps2_verifica.sql. Los duplicados aparecen ahí como PENDIENTE; el veredicto ya lo "
                  "considera.",
                  ["DEPÓSITO", "CASO", "QUÉ SE PRUEBA", "ESPERADO", "RECUENTO ESPERADO", "SIMULADO", "SIMULADOR VS ESPERADO",
                   "OBTENIDO EN TEST", "VEREDICTO", "OBSERVACIÓN"], filas,
                  [11, 9, 40, 14, 14, 14, 16, 16, 14, 40], "tblResultados", "548235", texto=(3, 10), alto=20)
    dv = DataValidation(type="list", formula1='"L1,L2,PENDIENTE"', allow_blank=True, showErrorMessage=True,
                        errorTitle="Valor no válido", error="Use L1, L2 o PENDIENTE")
    ws.add_data_validation(dv)
    dv.add("H5:H%d" % fe)
    for f in range(5, fe + 1):
        for c in "HJ":
            ws["%s%d" % (c, f)].fill = PatternFill("solid", fgColor="FFF9E5")
    pinta(ws, "D5:D%d" % fe, COLORES)
    pinta(ws, "F5:F%d" % fe, COLORES)
    pinta(ws, "G5:G%d" % fe, OKERR)
    pinta(ws, "I5:I%d" % fe, OKERR)

    # ---- Resumen
    esp = lambda k: sum(v[0] == k for v in nueva.values())
    cta = lambda *k: "=" + "+".join('COUNTIF(Resultados!$F$5:$F$%d,"%s")' % (fe, x) for x in k)
    ant = [antigua[d["id"]] for d in deps]
    # Pares de la regla anterior que la nueva no hace: casos que hoy obligan a desparear.
    malos = sum(a is not None and (nueva[d["id"]][1] != a[1]) for d, a in zip(deps, ant))
    filas = [["Total pareado", esp("L1") + esp("L2"), cta("L1", "L2"), sum(a is not None for a in ant), None],
             ["Llave 1 (misma fecha)", esp("L1"), cta("L1"), None, None],
             ["Llave 2 (+/- 2 días)", esp("L2"), cta("L2"), None, None],
             ["Pendientes por coincidencia duplicada", esp("DUPLICADO"), cta("DUPLICADO"), None, None],
             ["Otros pendientes para pareo manual", esp("PENDIENTE"), cta("PENDIENTE"), None, None],
             ["Pares que la regla nueva no hace", 0, 0, malos, None]]
    ws, fz = hoja(wb, "Resumen", "Resumen: lo que debe mostrar Form85", "Compare las 4 primeras filas con el mensaje de "
                  "la Pantalla de proceso de pareo, con fecha de proceso 20-01-2001. En una segunda corrida debe mostrar "
                  "0, 0, 0 y 3.",
                  ["RESULTADO", "ESPERADO", "SIMULADO", "REGLA ANTERIOR", "OBTENIDO EN FORM85"], filas,
                  [42, 14, 14, 18, 22], "tblResumen", "548235", texto=(1,), alto=20)
    for f in range(5, 9):
        ws["E%d" % f].fill = PatternFill("solid", fgColor="FFF9E5")

    # ---- LEEME
    lee.sheet_view.showGridLines = False
    lee.sheet_properties.tabColor = AZUL
    lee.column_dimensions["A"].width, lee.column_dimensions["B"].width = 24, 100
    lineas = [("t", "FCDVT-45 · Datos de prueba", ""),
              ("n", "Llave de pareo de depósitos banco contra tienda, Tottus Chile. Datos ficticios.", ""),
              ("s", "Las llaves", ""),
              ("f", "Llave 1", "Misma fecha, sucursal, monto, tipo y últimos 4 dígitos del número de depósito."),
              ("f", "Llave 2", "Lo mismo, con la fecha hasta 2 días antes o después. Solo sobre lo que dejó pendiente la llave 1."),
              ("f", "Duplicado", "Si hay más de una coincidencia posible, no se parea y queda pendiente."),
              ("s", "Cómo usarlo en test", ""),
              ("f", "1. Cargar", "Ejecutar prueba_s1/ps1_carga.sql (solo desa o test). Carga estos mismos 17 depósitos y 16 recuentos."),
              ("f", "2. Procesar", "En F8, con un usuario de Tottus: Pantalla de proceso de pareo, fecha 20-01-2001, Procesar."),
              ("f", "3. Comparar", "Anotar el mensaje de la pantalla en la hoja Resumen."),
              ("f", "4. Verificar", "Ejecutar prueba_s1/ps2_verifica.sql y anotar el resultado de cada caso en la hoja Resultados."),
              ("f", "5. Limpiar", "Ejecutar prueba_s1/ps9_limpia.sql."),
              ("s", "Hojas", ""),
              ("h", "Escenarios", "Los 16 casos: qué se prueba, qué se espera, por qué y qué hacía la regla anterior."),
              ("h", "Depositos_Banco", "Entrada: los 17 depósitos del banco."),
              ("h", "Recuentos", "Entrada: los 16 recuentos de tienda."),
              ("h", "Sucursales", "Qué sucursal del banco corresponde a cada local."),
              ("h", "Simulador", "La regla nueva en fórmulas, campo por campo."),
              ("h", "Resultados", "Esperado, simulado y obtenido por depósito. Las celdas amarillas se completan a mano."),
              ("h", "Resumen", "Los totales que debe mostrar Form85."),
              ("s", "Tener en cuenta", ""),
              ("f", "Sucursal y local", "Son de ejemplo (223 y 302; 140 y 502 para E15). En test, ps1_carga.sql elige los de la base y los informa."),
              ("f", "Fechas de 2001", "Son a propósito: Form85 procesa todos los pendientes hasta la fecha elegida, y así solo entran los de prueba."),
              ("f", "Alcance", "El libro no carga datos en la base. El simulador ayuda a entender la regla, pero no reemplaza la prueba en Oracle.")]
    for f, (t, a, b) in enumerate(lineas, 1):
        x, y = lee.cell(f, 1, a), lee.cell(f, 2, b or None)
        y.alignment = Alignment(wrap_text=True, vertical="center")
        x.alignment = Alignment(vertical="center")
        lee.row_dimensions[f].height = {"t": 30, "s": 28}.get(t, 20)
        x.font = {"t": Font(bold=True, size=16, color=AZUL), "s": Font(bold=True, size=12, color=AZUL),
                  "n": Font(italic=True, color=GRIS)}.get(t, Font(bold=True))
        if t == "h":
            x.hyperlink, x.font = "#'%s'!A1" % a, Font(bold=True, underline="single", color="0563C1")
    lee.page_setup.orientation, lee.page_setup.fitToHeight = "landscape", 0
    lee.sheet_properties.pageSetUpPr.fitToPage = True

    wb.move_sheet("Resumen", -(len(wb.sheetnames) - 3))
    wb.move_sheet("Resultados", -(len(wb.sheetnames) - 4))
    wb.calculation.fullCalcOnLoad = True
    wb.save(SALIDA)
    print("Generado", SALIDA.name, wb.sheetnames)
    print("Nueva:", {k: esp(k) for k in COLORES}, "| anterior:", sum(a is not None for a in ant), "pareados,", malos, "distintos")


if __name__ == "__main__":
    sys.exit(main())
