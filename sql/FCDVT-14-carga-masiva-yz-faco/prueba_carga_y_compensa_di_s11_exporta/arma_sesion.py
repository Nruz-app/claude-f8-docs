# =====================================================================
# FCDVT-14 + FCDVT-259 + FSCC-12901 - Sesion 11 con exportacion
# Genera desde la sesion 10 (27-11-2026) los archivos de la sesion 11:
#   - carga_Y_compensa_v1.csv  (mismo contenido, fecha 16-12-2026)
#   - los 6 Prueba-*.xlsx de sobres para Form133 (sobres 5TT1612nn)
#   - Prueba-Y-DI_Exporta_Resumen.xlsx
# Ejecutar con:  py arma_sesion.py     (necesita openpyxl)
# xintec-nruz 17-12-2026
# =====================================================================
import os
import re
import sys
from datetime import datetime

try:
    import openpyxl
    from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
    from openpyxl.utils import get_column_letter
except ImportError:
    sys.exit("Falta openpyxl: py -m pip install openpyxl")

AQUI = os.path.dirname(os.path.abspath(__file__))
S10 = os.path.join(AQUI, "..", "prueba_carga_y_compensa_di_s10_exporta")

FECHA_TXT = "16-12-2026"
FECHA_NUM = "20261216"
DDMM = "1612"          # DDMM de los numeros de sobre: <local><TT><DDMM><nn>
LOCAL = 5

# (terminal, monto de la Y, montos de los 2 sobres, nombre del Excel)
CAJAS = [
    (1, 2670800, (2000000, 670000), "Prueba-1-OK-DINegativa_L5T1.xlsx"),
    (2, 860000, (500000, 375000), "Prueba-2-OK-DIPositiva_L5T2.xlsx"),
    (3, 2675000, (2000000, 670000), "Prueba-3-NoOK-SinDI_L5T3.xlsx"),
    (4, 2342000, (2000000, 342000), "Prueba-4-Normal-Cuadre_L5T4.xlsx"),
    (5, 1000000, (1000000, 199500), "Prueba-5-SinRecarga-FueraRango_L5T5.xlsx"),
    (6, 1500800, (1000000, 500000), "Prueba-6-OK-DINegativa_L5T6.xlsx"),
]

# Nombres de los Excel de la sesion 10 (origen del formato)
ORIGEN = {
    1: "Prueba-1-OK-DINegativa_L5T1.xlsx",
    2: "Prueba-2-OK-DIPositiva_L5T2.xlsx",
    3: "Prueba-3-NoOK-SinDI_L5T3.xlsx",
    4: "Prueba-4-Normal-Cuadre_L5T4.xlsx",
    5: "Prueba-5-SinRecarga-FueraRango_L5T5.xlsx",
    6: "Prueba-6-OK-DINegativa_L5T6.xlsx",
}


def sobre(terminal, n):
    return int("5%02d%s%02d" % (terminal, DDMM, n))


# ---------------------------------------------------------------- CSV
def arma_csv():
    origen = os.path.join(S10, "carga_Y_compensa_v1.csv")
    with open(origen, "rb") as fh:
        crudo = fh.read()
    texto = crudo.decode("cp1252")
    if "27-11-2026" not in texto:
        sys.exit("El origen no tiene la fecha 27-11-2026")
    texto = texto.replace("27-11-2026", FECHA_TXT)
    lineas = texto.replace("\r\n", "\n").split("\n")
    lineas = [l for l in lineas if l != ""]
    if len(lineas) != 13:
        sys.exit("Se esperaban 13 lineas (encabezado + 12), hay %d" % len(lineas))
    if len(lineas[0].split(";")) != 56:
        sys.exit("El encabezado no tiene 56 columnas")
    # Cuadre por caja: la Z (fila sin NRO_Y) = suma de las Y
    grupos = {}
    for l in lineas[1:]:
        c = l.split(";")
        if len(c) != 56:
            sys.exit("Linea con %d columnas: %s" % (len(c), l[:60]))
        t = int(c[2])
        tipo = c[9]
        total = int(c[11]) + int(c[12]) + int(c[13])
        g = grupos.setdefault(t, {"Y": 0, "Z": None})
        if tipo == "Y":
            g["Y"] += total
        elif tipo == "Z":
            g["Z"] = total
        else:
            sys.exit("TIPO inesperado: %r" % tipo)
    for t, g in sorted(grupos.items()):
        if g["Z"] != g["Y"]:
            sys.exit("T%d descuadrada: Z=%s suma Y=%s" % (t, g["Z"], g["Y"]))
    salida = os.path.join(AQUI, "carga_Y_compensa_v1.csv")
    with open(salida, "wb") as fh:
        fh.write(("\r\n".join(lineas) + "\r\n").encode("ascii"))
    print("CSV: %s (%d lineas, 6 cajas cuadradas)" % (os.path.basename(salida), len(lineas)))


# ---------------------------------------------------------------- Excel de sobres
def arma_excels():
    for terminal, monto_y, sobres, nombre in CAJAS:
        wb = openpyxl.load_workbook(os.path.join(S10, ORIGEN[terminal]))
        ws = wb.active
        for fila in ws.iter_rows(min_row=2):
            for celda in fila:
                v = celda.value
                if isinstance(v, str) and v.strip() == "20261127":
                    celda.value = FECHA_NUM
                elif isinstance(v, int):
                    s = str(v)
                    m = re.match(r"^(50\d)2711(\d{2})$", s)
                    if m:
                        celda.value = sobre(terminal, int(m.group(2)))
        destino = os.path.join(AQUI, nombre)
        wb.save(destino)
        print("XLSX: %s (sobres %d y %d)" % (nombre, sobre(terminal, 1), sobre(terminal, 2)))


# ---------------------------------------------------------------- Resumen
AZUL = "FF1F3864"
VERDE = "FF2E7D32"
GRIS = "FFE7E6E6"
AZULCLARO = "FFD9E1F2"
BORDE = Border(*[Side(style="thin", color="FFBFBFBF")] * 4)


def rotula(ws, fila, col, texto, fondo=GRIS, negrita=True, tam=11, color=None):
    c = ws.cell(row=fila, column=col, value=texto)
    c.font = Font(name="Calibri", size=tam, bold=negrita, color=color)
    c.fill = PatternFill("solid", fgColor=fondo)
    c.alignment = Alignment(wrap_text=True, vertical="center")
    return c


def par(ws, fila, etiqueta, valor, nota=None, col=1):
    rotula(ws, fila, col, etiqueta, fondo="FFFFFFFF", negrita=False)
    c = ws.cell(row=fila, column=col + 1, value=valor)
    c.font = Font(name="Calibri", size=11, bold=True)
    c.alignment = Alignment(wrap_text=True, vertical="top")
    if nota is not None:
        c2 = ws.cell(row=fila, column=col + 2, value=nota)
        c2.font = Font(name="Calibri", size=11)
        c2.alignment = Alignment(wrap_text=True, vertical="top")


def hoja_resumen(wb):
    ws = wb.active
    ws.title = "Resumen"
    for col, ancho in {"A": 30, "B": 24, "C": 40, "D": 3, "E": 30, "F": 24, "G": 40}.items():
        ws.column_dimensions[col].width = ancho
    ws["A1"] = ("FCDVT-14 (carga masiva de Y) + FCDVT-259 (exportar) + FSCC-12901 (DI) - "
                "Sesion 11: local 5, terminales 1 a 6 - 16-12-2026")
    ws["A1"].font = Font(name="Calibri", size=14, bold=True, color=AZUL)
    ws.merge_cells("A1:G1")
    ws["A2"] = (
        "Nueva fecha de la sesion 10 (27-11-2026), cargando SOLO carga_Y_compensa_v1.csv (6 cajas). "
        "Flujo: py0 -> Form174 Buscar + Cargar v1 -> Form176 Exportar Cierres Y y Z (local 5, terminal 0, "
        "16-12 al 16-12) -> Form174 Buscar + Cargar el CSV exportado, sin abrirlo ni editarlo -> Form133 con "
        "los 6 Excel de sobres -> py2 -> cierre con CC. Pruebas 1 a 4: los mismos escenarios de las sesiones "
        "1 a 10 (solo cambian la fecha y los numeros de sobre). Pruebas 5 y 6: no hay recarga v1/v2, asi que "
        "T5 da FUERA_RANGO por +199.500 (la Y del v1 es 1.000.000 y los sobres 1.199.500) y T6 da "
        "DI -800 (1.500.000 contra 1.500.800). Detalle en las hojas Pasos y Exportacion y recarga.")
    ws["A2"].font = Font(name="Calibri", size=11)
    ws["A2"].alignment = Alignment(wrap_text=True, vertical="top")
    ws.merge_cells("A2:G2")
    ws.row_dimensions[2].height = 90

    bloques = [
        (1, "Prueba 1 - OK: DI negativa (faltante dentro del rango)",
         "Se prueba: con la Y 1 creada por la carga masiva (Form174), un faltante de 800 (dentro de -1.000 a "
         "+20.000): Form133 registra una DI automatica por -800 (mismo signo, valor exacto), la Dif. Real queda "
         "en 0 y la Y NO se cierra.",
         "DI_REGISTRADA por -800", "DI -800 (PROC_DI_AUTO, regul S)", "DI_REGISTRADA",
         "COMPENSACION AUTOMATICA DI", -800, -800, 0,
         "Dentro del rango: si (-800)"),
        (2, "Prueba 2 - OK: DI positiva (sobrante dentro del rango)",
         "Se prueba: con la Y 1 de la carga masiva, un sobrante de 15.000 (dentro del rango): Form133 registra "
         "una DI automatica por +15.000, la Dif. Real queda en 0 y la Y NO se cierra.",
         "DI_REGISTRADA por 15000", "DI +15.000 (PROC_DI_AUTO, regul S)", "DI_REGISTRADA",
         "COMPENSACION AUTOMATICA DI", 15000, 15000, 0,
         "Dentro del rango: si (+15.000)"),
        (3, "Prueba 3 - NO OK: no se crea la DI (fuera de rango)",
         "Se prueba: con la Y 1 de la carga masiva, un faltante de 5.000 (bajo el minimo de -1.000): Form133 NO "
         "registra DI; la caja queda con diferencia, abierta, para gestion de tiendas.",
         "FUERA_RANGO", "No se registra", "FUERA_RANGO", "-", -5000, 0, -5000,
         "No: menor que -1.000"),
        (4, "Prueba 4 - Caso normal: cuadre exacto (sin diferencia)",
         "Se prueba: el efectivo de la Y es igual a los sobres (DR 0). No hace falta DI: Form133 no registra "
         "nada y la Y queda abierta (la cierra el cron o el cierre con CC).",
         "DR_CERO", "No se registra", "DR_CERO", "-", 0, 0, 0,
         "Sin diferencia (DR 0)"),
        (5, "Prueba 5 - Sin recarga: la Y del v1 no alcanza los sobres",
         "Se prueba: la Y del v1 (1.000.000) contra los sobres de 1.199.500. Sin el v2 de la sesion 9 (que "
         "subia la Y a 1.200.000), la diferencia real queda en +199.500: fuera del rango, Form133 no registra "
         "DI y la caja queda abierta con el descuadre.",
         "FUERA_RANGO", "No se registra", "FUERA_RANGO", "-", 199500, 0, 199500,
         "No: mayor que +20.000"),
        (6, "Prueba 6 - OK: DI negativa",
         "Se prueba: con la Y 1 de la carga masiva (1.500.800), un faltante de 800: Form133 registra una DI "
         "automatica por -800, la Dif. Real queda en 0 y la Y NO se cierra.",
         "DI_REGISTRADA por -800", "DI -800 (PROC_DI_AUTO, regul S)", "DI_REGISTRADA",
         "COMPENSACION AUTOMATICA DI", -800, -800, 0,
         "Dentro del rango: si (-800)"),
    ]

    def bloque(fila, col, datos):
        (n, titulo, desc, msg, di, log, obs, difcaja, comp, difreal, rango) = datos
        c = rotula(ws, fila, col, titulo, fondo=VERDE, color="FFFFFFFF", tam=12)
        c.alignment = Alignment(wrap_text=True, vertical="center")
        ws.merge_cells(start_row=fila, start_column=col, end_row=fila, end_column=col + 2)
        ws.row_dimensions[fila].height = 30
        d = ws.cell(row=fila + 1, column=col, value=desc)
        d.font = Font(name="Calibri", size=11)
        d.alignment = Alignment(wrap_text=True, vertical="top")
        ws.merge_cells(start_row=fila + 1, start_column=col, end_row=fila + 1, end_column=col + 2)
        ws.row_dimensions[fila + 1].height = 46

        rotula(ws, fila + 2, col, "Datos")
        ws.merge_cells(start_row=fila + 2, start_column=col, end_row=fila + 2, end_column=col + 2)
        t = CAJAS[n - 1][0]
        monto_y = CAJAS[n - 1][1]
        s1, s2 = CAJAS[n - 1][2]
        nombre = CAJAS[n - 1][3]
        filas = [
            ("Archivo a cargar (Form133)", nombre, None),
            ("Como se crea la Y (Form174)", "carga_Y_compensa_v1.csv (grupo T%d)" % t, None),
            ("Local / Terminal", "%d / %d" % (LOCAL, t), None),
            ("Fecha de venta", FECHA_TXT, None),
            ("N de Y", 1, "NRO_Y 1 informado en el CSV; Cargar la graba como Y 1"),
        ]
        r = fila + 3
        for et, val, nota in filas:
            par(ws, r, et, val, nota, col=col)
            r += 1

        rotula(ws, r, col, "Sobres del Excel (EFE)")
        ws.merge_cells(start_row=r, start_column=col, end_row=r, end_column=col + 2)
        r += 1
        par(ws, r, "Sobre 1", sobre(t, 1), None, col=col)
        ws.cell(row=r, column=col + 2, value=s1).font = Font(name="Calibri", size=11)
        r += 1
        par(ws, r, "Sobre 2", sobre(t, 2), None, col=col)
        ws.cell(row=r, column=col + 2, value=s2).font = Font(name="Calibri", size=11)
        r += 1
        par(ws, r, "Total sobres", "2 sobre(s)", None, col=col)
        ws.cell(row=r, column=col + 2, value=s1 + s2).font = Font(name="Calibri", size=11)
        r += 1

        rotula(ws, r, col, "Y creada con la carga masiva (detalle del CSV)")
        ws.merge_cells(start_row=r, start_column=col, end_row=r, end_column=col + 2)
        r += 1
        for et, val, nota in [
            ("EFECTIVO", monto_y, "Viene del CSV (REC_MEFECTIVO)"),
            ("BOLETAS", monto_y, "Igual al efectivo (venta = pago)"),
            ("Resto de montos", 0, "Todo lo demas en 0"),
        ]:
            par(ws, r, et, val, nota, col=col)
            r += 1

        rotula(ws, r, col, "Resultado esperado")
        ws.merge_cells(start_row=r, start_column=col, end_row=r, end_column=col + 2)
        r += 1
        dr = s1 + s2 - monto_y
        for et, val, nota in [
            ("DR (sobres - efectivo Y)", dr, rango),
            ("Log (VTA_FACOLOG_COMPENSA_DI)", log, "Resultado de la DI automatica"),
            ("Mensaje de Form133", "Local %d Terminal %d Y 1: %s" % (LOCAL, t, msg), None),
            ("DI en VTA_FACOMOVDET", di, None),
            ("Observacion (Form4)", obs, None),
            ("F8 Y: Dif. de Caja", difcaja, None),
            ("F8 Y: Compensacion", comp, None),
            ("F8 Y: Dif. Real", difreal, None),
            ("F8 Y: Estado", "Pendiente (abierta)",
             "Ni Cargar (Form174) ni Form133 cierran la Y"),
        ]:
            par(ws, r, et, val, nota, col=col)
            r += 1
        return r

    fila = 4
    for i in range(0, 6, 2):
        fin1 = bloque(fila, 1, bloques[i])
        fin2 = bloque(fila, 5, bloques[i + 1])
        fila = max(fin1, fin2) + 2


def hoja_exporta(wb):
    ws = wb.create_sheet("Exportacion y recarga")
    for col, ancho in {"A": 6, "B": 34, "C": 52, "D": 46}.items():
        ws.column_dimensions[col].width = ancho
    ws["A1"] = ("Exportar con Form176 (FCDVT-259) y recargar el CSV exportado con Form174 (FCDVT-14) - "
                "16-12-2026, local 5")
    ws["A1"].font = Font(name="Calibri", size=14, bold=True, color=AZUL)
    ws.merge_cells("A1:D1")
    ws["A2"] = (
        "Form176 exporta los cierres Y/Z de la fecha con la MISMA plantilla de la carga masiva "
        "(PKG_F8_CARGA_MASIVA_YZ_FACO.c_encabezado, 56 columnas): por terminal, la Z y sus Y, con "
        "TIPO_CARGA = INGRESAR y NRO_Y = la secuencia de la Y. El CSV exportado se vuelve a cargar con el "
        "Buscar de Form174 sin abrirlo ni editarlo; Cargar REEMPLAZA el terminal-dia (borra la zzz de los "
        "techkeys, la libvta F8/Y y las termstaty del dia, y graba lo del archivo) y no toca los sobres (prd), "
        "la DI (movdet) ni la observacion (compdes). Por eso el archivo exportado tiene que cuadrar: la Z igual "
        "a la suma de sus Y.")
    ws["A2"].font = Font(name="Calibri", size=11)
    ws["A2"].alignment = Alignment(wrap_text=True, vertical="top")
    ws.merge_cells("A2:D2")
    ws.row_dimensions[2].height = 76

    encabezados = ["Paso", "Accion", "Resultado esperado", "Verificacion"]
    for col, texto in enumerate(encabezados, start=1):
        c = rotula(ws, 4, col, texto, fondo=AZULCLARO)
    pasos = [
        ("1", "Form174: Buscar y Cargar carga_Y_compensa_v1.csv",
         "6 grupos CARGADO -> GRABADO. Mensaje por grupo: 'Grabado: Z + 1 Y (numeros 1 a 1)'. Anotar el numero de carga v1.",
         "py2 parte A: 6 filas GRABADO, res_cant_z 1, res_cant_y 1, sin res_lin_error; libvta y zzz con 2 filas por caja."),
        ("2", "Form176: local 5, terminal 0, Fecha Inicio = Fecha Fin = 16-12-2026 -> Exportar",
         "'Cierres exportados: 12 filas (6 terminales - 6 Y y 6 Z)'. Guardar como "
         "carga_Y_compensa_16122026_16122026.csv.",
         "py2 parte C1: fn_lineas devuelve 12 lineas. El CSV tiene 13 lineas y 56 columnas, fechas 16-12-2026, "
         "TIPO_CARGA INGRESAR, NRO_Y 1 en las Y y vacio en las Z."),
        ("3", "Form174: Buscar con el CSV exportado, sin abrirlo ni editarlo",
         "6 grupos CARGADO con los mismos totales (2.670.800 / 860.000 / 2.675.000 / 2.342.000 / 1.000.000 / 1.500.800).",
         "py2 parte C1: las dos cargas del dia, la v1 con 6 filas y la recarga con 6."),
        ("4", "Form174: Cargar",
         "6 grupos GRABADO con 'Grabado: Z + 1 Y (numeros 1 a 1). Reemplazo lo anterior: 1 Z y 1 Y'. Anotar el numero de carga 2.",
         "py2 parte C2: 2 filas por caja en libvta (F8/99 + Y/1) y 2 en zzz; si hay 4, Cargar no reemplazo. "
         "La termstat de la Z conserva la glosa de la carga v1 (solo se inserta si no existe)."),
        ("5", "Form133: los 6 Excel de sobres, de a una caja",
         "T1 DI_REGISTRADA -800; T2 DI_REGISTRADA 15000; T3 FUERA_RANGO; T4 DR_CERO; T5 FUERA_RANGO (+199.500); T6 DI_REGISTRADA -800.",
         "py2 parte B: log, DR actual, DI en movdet, observacion y sobres. Los montos no cambian con la recarga."),
        ("6", "Form3Y y Form4 de cada caja",
         "Dif. de Caja = sobres - efectivo de la Y; Compensacion = DI; Dif. Real = 0 en T1, T2, T4 y T6, -5.000 en T3 "
         "y +199.500 en T5. Form4: fila 'Diferencia no Imputable' con la DI y la observacion en T1, T2 y T6.",
         "py2 parte B2 (fn_dif_real de cada Y)."),
        ("7", "CC (Form43): Cerrar Terminal, local 5, del 16-12 al 16-12",
         "Se cierran T1, T2, T4 y T6 (Dif. Real 0). Quedan Pendientes T3 (-5.000) y T5 (+199.500).",
         "py2 parte B2: ter_estado = 1 en T1, T2, T4 y T6."),
        ("8", "Opcional, despues del cierre: volver a cargar el CSV exportado",
         "T1, T2, T4 y T6 dan ERROR 'El terminal tiene 1 cierre(s) Y cerrado(s) ... no se reemplaza'. T3 y T5, "
         "que siguen abiertas, se graban de nuevo con el mismo monto.",
         "py2 parte C2: los montos de T3 y T5 no cambian."),
    ]
    fila = 5
    for p in pasos:
        for col, texto in enumerate(p, start=1):
            c = ws.cell(row=fila, column=col, value=texto)
            c.font = Font(name="Calibri", size=11, bold=(col == 1))
            c.alignment = Alignment(wrap_text=True, vertical="top")
            c.border = BORDE
        ws.row_dimensions[fila].height = 46
        fila += 1
    ws.cell(row=fila + 1, column=1,
            value=("Respuesta: el CSV exportado es la misma plantilla de carga, asi que se puede volver a cargar "
                   "sin cambios y Cargar reemplaza el terminal-dia. Lo que no se ajusta solo es la DI si la Y se "
                   "recarga despues de cargar los sobres (aqui la recarga es antes, con los mismos montos, asi que "
                   "la DI se calcula igual).")).font = Font(name="Calibri", size=11, italic=True)
    ws.merge_cells(start_row=fila + 1, start_column=1, end_row=fila + 1, end_column=4)
    ws.cell(row=fila + 1, column=1).alignment = Alignment(wrap_text=True, vertical="top")
    ws.row_dimensions[fila + 1].height = 46


def hoja_pasos(wb):
    ws = wb.create_sheet("Pasos")
    for col, ancho in {"A": 5, "B": 34, "C": 120}.items():
        ws.column_dimensions[col].width = ancho
    for col, texto in enumerate(["#", "Paso", "Detalle"], start=1):
        rotula(ws, 1, col, texto, fondo=AZULCLARO)
    pasos = [
        ("0", "Checks previos: py0_prechecks.sql (solo lectura)",
         "FCDVT-14: PKG_F8_CARGA_MASIVA_YZ_FACO y PKG_F8_GRABA_MASIVA_YZ_FACO VALID, permiso 460, tablas "
         "VTA_FACOCARGA_YZ_*. FCDVT-259: PKG_F8_EXPORTA_MASIVA_YZ_FACO VALID y permiso 461. DI (FSCC-12901): "
         "PKG_F8_COMPENSA_DI_CARGA VALID; parametros 1502 CA_DI_ACTIVO S, CA_DI_MIN -1000, CA_DI_MAX 20000. "
         "Las cajas 5/1 a 5/6 sin Y, Z cerrada, sobres ni movimientos el 16-12-2026 y sin cargas previas ni log "
         "del dia. Cargar REEMPLAZA: por eso el dia tiene que estar limpio. Si una terminal no sirve, la ultima "
         "consulta lista las libres del local 5 (cambiarla en el CSV, los Excel, el resumen y los scripts)."),
        ("1", "F8 (toolbar)",
         "Local 5, Fecha 16-12-2026. Dejarla abierta: Form174 y Form133 validan la terminal con la fecha de esta "
         "pantalla. No presionar el boton Salir de Form174 (actua sobre la fecha fija vFechaPrueba 20261102)."),
        ("2", "Carga v1 (Form174): Buscar + Cargar carga_Y_compensa_v1.csv",
         "F8 - boton Y - 'Ingreso del YYY Masivo' (Form174) - Buscar - 6 grupos CARGADO con total 2.670.800 "
         "(T1), 860.000 (T2), 2.675.000 (T3), 2.342.000 (T4), 1.000.000 (T5) y 1.500.800 (T6) - Cargar - "
         "anotar el numero de carga v1: 'Grabado: Z + 1 Y (numeros 1 a 1)' por grupo, sin errores."),
        ("3", "Revisar la carga v1 (Form175 / py2 parte A)",
         "Cada fila GRABADO con N de Y 1 y la glosa 'CARGA MASIVA DE CIERRE Y - CARGA <v1>' en la termstaty. "
         "En libvta: por caja 1 F8/99 (la Z) y 1 Y/1 con el total del CSV."),
        ("4", "Exportar (Form176): local 5, terminal 0, 16-12-2026 a 16-12-2026",
         "F8 - boton Y - 'Exportar Cierres Y y Z' (Form176) - Exportar - guardar en esta carpeta como "
         "carga_Y_compensa_16122026_16122026.csv. Esperado 'Cierres exportados: 12 filas (6 terminales - 6 Y y "
         "6 Z)'. Los calendarios abren en ayer y no dejan elegir hoy ni dias posteriores; hacia atras no tienen "
         "limite. El rango maximo es de 3 dias incluidos."),
        ("5", "Revisar el CSV exportado (sin abrirlo ni editarlo)",
         "13 lineas (encabezado de 56 columnas + 12): por caja la Z (NRO_Y vacio) y la Y 1, con TIPO_CARGA "
         "INGRESAR y las mismas fechas, horas, secuencias, boletas, vendedores y montos del v1. py2 parte C1: "
         "fn_lineas devuelve 12 lineas."),
        ("6", "Recargar (Form174): Buscar + Cargar el CSV exportado",
         "6 grupos CARGADO con los mismos totales - Cargar - 6 GRABADO con 'Grabado: Z + 1 Y (numeros 1 a 1). "
         "Reemplazo lo anterior: 1 Z y 1 Y'. Anotar el numero de carga 2. Prueba el ida y vuelta carga -> "
         "exportar -> recargar. No debe dar ERROR: las Y siguen abiertas (-1)."),
        ("7", "Revisar la recarga (py2 parte C2)",
         "2 filas por caja en libvta (F8/99 + Y/1) y 2 en zzz; si hay 4, Cargar no reemplazo. Montos iguales a "
         "los del v1. La termstat de la Z conserva la glosa de la carga v1."),
        ("8", "Sobres (Form133) de las 6 cajas, de a una",
         "Recaudador y el Excel de cada prueba. Mensaje 'Se Cargaron 2 Registros' y 'Compensacion automatica "
         "de DI' donde corresponda: T1 DI_REGISTRADA -800, T2 DI_REGISTRADA 15000, T3 FUERA_RANGO, T4 DR_CERO, "
         "T5 FUERA_RANGO (+199.500) y T6 DI_REGISTRADA -800."),
        ("9", "Revisar en SQL: py2_resultados.sql",
         "Parte A: las dos cargas y lo grabado (libvta/zzz con 2 filas por caja). Parte B: log, DR actual, DI, "
         "observacion y sobres. Parte C: C1 las dos cargas lado a lado, C2 la recarga (2 filas por caja)."),
        ("10", "Revisar la F8 de cada Y (Form3Y) y Form4",
         "Dif. de Caja, Compensacion, Dif. Real y Estado (Pendiente) contra el bloque de cada prueba. Form4: la "
         "fila 'Diferencia no Imputable' con la DI y la observacion COMPENSACION AUTOMATICA DI en T1, T2 y T6."),
        ("11", "Cierre de las Y con CC (Form43), despues de las 6 pruebas",
         "Cerrar del 16-12 al 16-12 eligiendo el local 5 (con el local 5 no pregunta y cierra directamente). Se "
         "cierran T1, T2, T4 y T6 (Dif. Real 0); quedan Pendientes T3 (-5.000) y T5 (+199.500) para gestion de "
         "tiendas. No ejecutar el cron de cierre diario sobre el 16-12 durante la prueba. Opcional despues del "
         "cierre: volver a cargar el CSV exportado; en las cajas cerradas debe rechazar el reemplazo."),
        ("12", "Repetir (opcional): py9_limpiar.sql",
         "Primero con v_ejecutar = 'N' (solo cuenta) y despues con 'S': borra sobres, DI, observaciones, lo "
         "grabado por Cargar y el log del dia de T1 a T6 (commit al final) y deja los grupos de las dos cargas "
         "en CARGADO. Para repetir, conviene Buscar + Cargar v1 y despues el CSV exportado, en el mismo orden."),
    ]
    fila = 2
    for p in pasos:
        for col, texto in enumerate(p, start=1):
            c = ws.cell(row=fila, column=col, value=texto)
            c.font = Font(name="Calibri", size=11, bold=(col == 1))
            c.alignment = Alignment(wrap_text=True, vertical="top")
            c.border = BORDE
        ws.row_dimensions[fila].height = 60
        fila += 1


def hoja_sobres(wb):
    ws = wb.create_sheet("Sobres")
    anchos = [8, 40, 8, 9, 15, 12, 10, 14, 14, 14]
    for i, ancho in enumerate(anchos, start=1):
        ws.column_dimensions[get_column_letter(i)].width = ancho
    encabezados = ["Prueba", "Archivo", "local", "terminal", "Numero sobre", "monto",
                   "montodif", "numero recuento", "prv_fechavta", "cierre de Y(caja)"]
    for col, texto in enumerate(encabezados, start=1):
        rotula(ws, 1, col, texto, fondo=AZULCLARO)
    fila = 2
    for n, (terminal, monto_y, sobres, nombre) in enumerate(CAJAS, start=1):
        for i, monto in enumerate(sobres, start=1):
            valores = [n, nombre, str(LOCAL), str(terminal), str(sobre(terminal, i)), monto, "0", "123",
                       FECHA_NUM, "1"]
            for col, valor in enumerate(valores, start=1):
                c = ws.cell(row=fila, column=col, value=valor)
                c.font = Font(name="Calibri", size=11)
                c.border = BORDE
            fila += 1


def arma_resumen():
    wb = openpyxl.Workbook()
    hoja_resumen(wb)
    hoja_exporta(wb)
    hoja_pasos(wb)
    hoja_sobres(wb)
    destino = os.path.join(AQUI, "Prueba-Y-DI_Exporta_Resumen.xlsx")
    wb.save(destino)
    print("XLSX: %s (hojas: %s)" % (os.path.basename(destino), ", ".join(wb.sheetnames)))


if __name__ == "__main__":
    if not os.path.isdir(S10):
        sys.exit("No existe la sesion 9: %s" % S10)
    arma_csv()
    arma_excels()
    arma_resumen()
    print("Listo: %s" % datetime.now().strftime("%d-%m-%Y %H:%M"))
