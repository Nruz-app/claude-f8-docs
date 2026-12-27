# =====================================================================
# FCDVT-61 (HU-16.1) - Sesion de prueba 2: ECOMPAY en la Z y en las Y
# Genera los archivos de la sesion (fecha de venta 26-12-2026, local 5):
#   - carga_ecompay_26122026.csv      (Form174: Buscar + Cargar)
#   - Prueba-ECOMPAY_Resumen.xlsx     (esperado por pantalla + evidencia)
# y valida el CSV con ../../FCDVT-14-carga-masiva-yz-faco/valida_formato_carga_yz.py.
# Ejecutar con:  py -3 arma_sesion.py     (necesita openpyxl)
# xintec-nruz 27-12-2026
# =====================================================================
import os
import subprocess
import sys
from datetime import datetime

try:
    import openpyxl
    from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
except ImportError:
    sys.exit("Falta openpyxl: py -m pip install openpyxl")

AQUI = os.path.dirname(os.path.abspath(__file__))
VALIDADOR = os.path.join(AQUI, "..", "..", "FCDVT-14-carga-masiva-yz-faco", "valida_formato_carga_yz.py")

FECHA_TXT = "26-12-2026"
LOCAL = 5
ECOMPAY = -1769800          # valor del ticket (local 6, terminal 95, 08-04-2025)
CSV = "carga_ecompay_26122026.csv"
XLSX = "Prueba-ECOMPAY_Resumen.xlsx"

# Encabezado de la plantilla de carga masiva (56 columnas,
# PKG_F8_CARGA_MASIVA_YZ_FACO.c_encabezado)
ENCABEZADO = [
    "FECHA", "LOCAL", "TERMINAL", "NRO_Y", "HORA", "SECUENCIA", "NUM_BOLETA",
    "VENDEDOR", "CONT_REPOSICION", "TIPO", "TIPO_CARGA",
    "VTA_MONTOBOL", "VTA_MONTONCR", "VTA_MONTOFAC", "REC_MEFECTIVO",
    "REC_MRECAUDAEFEC", "REC_MCHKDIA", "REC_MCHKFECHA", "REC_MTARJ",
    "REC_MSODIMAC", "REC_MCMR", "REC_MTREGALO", "REC_MTOTCONVENIO",
    "REC_MTRASPASOTDE", "REC_MRENUEVA", "REC_MTOTFACXCOB", "REC_MDOTACIONES",
    "REC_MRETIROS", "REC_MABONOCMR", "REC_MAVANCECMR", "REC_MTOTPREPRENUEVA",
    "REC_MTRANSFERENCIA", "REC_MREVERSATRANS", "REC_MRETIROTRANS",
    "REC_MATRFEFEC", "REC_MATRFCHK", "REC_MATRFCMR", "REC_MATRFDEB",
    "REC_MATRFCRE", "REC_MREVATOTTRF", "REC_MREVATRFEFEC", "REC_MREVATRFCMR",
    "REC_MABONOTDE", "REC_MTDE", "REC_MSELLOSVRD", "REC_MTOTRECAUDA",
    "REC_MTOTREVRECAUDA", "REC_MCANJEPUNTOS", "REC_MREVCANJEPUNTOS",
    "REC_MTOTSIF", "REC_MRECTERCERO", "REC_MDEVTERCERO", "REC_MQUICKPAYCMR",
    "REC_MQUICKPAYBCO", "REC_ECOMPAY", "REC_MPAGOPUNTOS",
]

# (terminal, escenario, titulo, filas)
# fila = (tipo, nro_y, hora, secuencia, num_boleta, boletas, efectivo, ecompay)
# En las filas "correctas" la venta (BOLETAS) es igual al pago
# (EFECTIVO + ECOMPAY). En T2 la Y llega SIN ECOMPAY, como en el ticket:
# venta - pago de esa Y = el ECOMPAY que falta.
CAJAS = [
    (1, "DATOS_CORRECTOS", "La Y trae ECOMPAY (lo que deberia llegar)", [
        ("Y", 1, "17:45", 2101, 6101000, 1000000, 2769800, ECOMPAY),
        ("Z", None, "21:00", 2102, 6101000, 1000000, 2769800, ECOMPAY),
    ]),
    (2, "REPRODUCE_TICKET", "La Y llega SIN ECOMPAY (lo que reporta FCDVT-61)", [
        ("Y", 1, "14:20", 2103, 6102000, 1000000, 2769800, 0),
        ("Z", None, "21:00", 2104, 6102000, 1000000, 2769800, ECOMPAY),
    ]),
    (3, "VARIAS_Y", "Dos Y que suman el ECOMPAY de la Z (criterio 2 del Jira)", [
        ("Y", 1, "16:10", 2105, 6103000, 600000, 1600000, -1000000),
        ("Y", 2, "19:30", 2106, 6103500, 400000, 1169800, -769800),
        ("Z", None, "21:00", 2107, 6103500, 1000000, 2769800, ECOMPAY),
    ]),
]


def linea(terminal, fila):
    tipo, nro_y, hora, sec, bol, boletas, efectivo, ecompay = fila
    montos = dict.fromkeys(ENCABEZADO[11:], 0)
    montos["VTA_MONTOBOL"] = boletas
    montos["REC_MEFECTIVO"] = efectivo
    montos["REC_ECOMPAY"] = ecompay
    campos = [FECHA_TXT, LOCAL, terminal, "" if nro_y is None else nro_y, hora, sec,
              bol, 71000 + terminal, 4001 + 100 * terminal, tipo, "INGRESAR"]
    campos += [montos[c] for c in ENCABEZADO[11:]]
    return ";".join(str(c) for c in campos)


# ---------------------------------------------------------------- CSV
def arma_csv():
    if len(ENCABEZADO) != 56:
        sys.exit("El encabezado no tiene 56 columnas")
    lineas = [";".join(ENCABEZADO)]
    for terminal, _, _, filas in CAJAS:
        zs = [f for f in filas if f[0] == "Z"]
        ys = [f for f in filas if f[0] == "Y"]
        if len(zs) != 1 or not ys:
            sys.exit("T%d: tiene que tener 1 Z y al menos 1 Y" % terminal)
        z = zs[0]
        if z[5] != sum(f[5] for f in ys):
            sys.exit("T%d descuadrada: BOLETAS Z %d <> suma Y" % (terminal, z[5]))
        # venta = pago en todas las filas, salvo la Y de T2 (le falta ECOMPAY)
        for f in filas:
            esperado = f[5] - f[7] if (terminal == 2 and f[0] == "Y") else f[5]
            if f[6] + f[7] != esperado and not (terminal == 2 and f[0] == "Y"):
                sys.exit("T%d %s%s: venta <> pago" % (terminal, f[0], f[1] or ""))
            if terminal == 2 and f[0] == "Y" and f[5] - (f[6] + f[7]) != ECOMPAY:
                sys.exit("T2 Y: venta - pago tiene que ser el ECOMPAY que falta")
        for f in filas:
            lineas.append(linea(terminal, f))
    destino = os.path.join(AQUI, CSV)
    with open(destino, "wb") as fh:
        fh.write(("\r\n".join(lineas) + "\r\n").encode("ascii"))
    print("CSV: %s (%d lineas)" % (CSV, len(lineas)))
    return destino


def valida_csv(ruta):
    if not os.path.isfile(VALIDADOR):
        print("AVISO: no esta el validador %s" % VALIDADOR)
        return
    r = subprocess.run([sys.executable, "-I", VALIDADOR, ruta],
                       capture_output=True, text=True)
    print(r.stdout.strip())
    if r.returncode != 0:
        print(r.stderr.strip())
        sys.exit("El CSV no pasa valida_formato_carga_yz.py")


# ---------------------------------------------------------------- Resumen
AZUL = "FF1F3864"
VERDE = "FF2E7D32"
NARANJA = "FFC55A11"
AZULCLARO = "FFD9E1F2"
AMARILLO = "FFFFF2CC"
BORDE = Border(*[Side(style="thin", color="FFBFBFBF")] * 4)
MILES = '#,##0;-#,##0;0'


def celda(ws, fila, col, valor, negrita=False, fondo=None, color=None, formato=None):
    c = ws.cell(row=fila, column=col, value=valor)
    c.font = Font(name="Calibri", size=11, bold=negrita, color=color)
    c.alignment = Alignment(wrap_text=True, vertical="top")
    c.border = BORDE
    if fondo:
        c.fill = PatternFill("solid", fgColor=fondo)
    if formato:
        c.number_format = formato
    return c


def hoja_resumen(wb):
    ws = wb.active
    ws.title = "Esperado en pantalla"
    anchos = {"A": 7, "B": 22, "C": 30, "D": 26, "E": 16, "F": 16, "G": 16, "H": 22, "I": 8}
    for col, ancho in anchos.items():
        ws.column_dimensions[col].width = ancho
    ws["A1"] = ("FCDVT-61 - Sesion de prueba 2: ECOMPAY en la Z y en las Y - local %d, %s"
                % (LOCAL, FECHA_TXT))
    ws["A1"].font = Font(name="Calibri", size=14, bold=True, color=AZUL)
    ws.merge_cells("A1:I1")
    ws["A2"] = (
        "Se carga con Form174 (Buscar + Cargar) un CSV con la Z y las Y de 3 cajas. Mismo exe, solo "
        "cambian los datos: si la Y que se carga CON ECOMPAY lo muestra en Form3Y (T1 y T3) y la que se "
        "carga SIN ECOMPAY muestra 0 (T2, igual que la captura del ticket), la pantalla dibuja lo que "
        "esta grabado y el problema de FCDVT-61 es de CARGA DE DATOS (como llega la Y), no de la "
        "aplicacion. Si T1 muestra 0 en Form3Y, es de APLICACION. Completar las columnas amarillas con "
        "lo que se ve en pantalla.")
    ws["A2"].font = Font(name="Calibri", size=11)
    ws["A2"].alignment = Alignment(wrap_text=True, vertical="top")
    ws.merge_cells("A2:I2")
    ws.row_dimensions[2].height = 75

    enc = ["Caja", "Escenario", "Pantalla", "Como llegar", "BOLETAS", "EFECTIVO",
           "ECOMPAY esperado", "ECOMPAY visto en pantalla", "OK"]
    for col, texto in enumerate(enc, start=1):
        celda(ws, 4, col, texto, negrita=True, fondo=AZULCLARO)
    fila = 5
    for terminal, escenario, titulo, filas in CAJAS:
        for f in filas:
            tipo, nro_y = f[0], f[1]
            if tipo == "Z":
                pantalla = "Z (Form3)"
                como = "F8 > local %d > %s > terminal %d" % (LOCAL, FECHA_TXT, terminal)
            else:
                pantalla = "Y %d (Form3Y)" % nro_y
                como = "F8 Y > terminal %d > Cierre de Y = %d" % (terminal, nro_y)
            esperado = f[7]
            color = VERDE if esperado != 0 else NARANJA
            celda(ws, fila, 1, "T%d" % terminal, negrita=True)
            celda(ws, fila, 2, escenario)
            celda(ws, fila, 3, pantalla)
            celda(ws, fila, 4, como)
            celda(ws, fila, 5, f[5], formato=MILES)
            celda(ws, fila, 6, f[6], formato=MILES)
            celda(ws, fila, 7, esperado, negrita=True, color=color, formato=MILES)
            celda(ws, fila, 8, None, fondo=AMARILLO, formato=MILES)
            celda(ws, fila, 9, None, fondo=AMARILLO)
            fila += 1
    fila += 1
    notas = [
        "T1 - %s." % CAJAS[0][2],
        "T2 - %s: la Y trae BOLETAS 1.000.000 y EFECTIVO 2.769.800, pero ECOMPAY 0; la Z si lo trae. "
        "Venta - pago de la Y = -1.769.800 = el ECOMPAY que falta (misma senal que R4 / H1)." % CAJAS[1][2],
        "T3 - %s: Y1 -1.000.000 + Y2 -769.800 = Z -1.769.800." % CAJAS[2][2],
        "ECOMPAY se graba negativo, como en la captura del ticket: la pantalla no aplica vta_signo.",
        "La fila ECOMPAY es la ultima del panel derecho de la F8 (bajo QUICKPAYDEBITO).",
    ]
    for n in notas:
        c = ws.cell(row=fila, column=1, value=n)
        c.font = Font(name="Calibri", size=11)
        c.alignment = Alignment(wrap_text=True, vertical="top")
        ws.merge_cells(start_row=fila, start_column=1, end_row=fila, end_column=9)
        ws.row_dimensions[fila].height = 32
        fila += 1


def hoja_pasos(wb):
    ws = wb.create_sheet("Pasos")
    for col, ancho in {"A": 5, "B": 36, "C": 100}.items():
        ws.column_dimensions[col].width = ancho
    for col, texto in enumerate(["#", "Paso", "Detalle y resultado esperado"], start=1):
        celda(ws, 1, col, texto, negrita=True, fondo=AZULCLARO)
    pasos = [
        ("0", "pe0_prechecks.sql (solo lectura)",
         "Paquetes de FCDVT-14 VALID, DET con REC_ECOMPAY, permiso 460, pantalla_lee_ecompay = SI y el "
         "26-12-2026 libre en las cajas 5/1, 5/2 y 5/3 (consultas 5 a 8 sin filas)."),
        ("1", "F8: local 5, fecha 26-12-2026",
         "Dejarla abierta: Form174 trabaja con la fecha de la pantalla principal. No presionar Salir en "
         "Form174."),
        ("2", "Form174 (boton Y > Ingreso del YYY Masivo) > Buscar %s" % CSV,
         "3 grupos CARGADO: T1 1 Y total 1.000.000; T2 1 Y total 1.000.000; T3 2 Y total 1.000.000."),
        ("3", "Form174 > Cargar",
         "3 grupos GRABADO. Mensaje: T1 y T2 'Grabado: Z + 1 Y (numeros 1 a 1)'; T3 'Grabado: Z + 2 Y "
         "(numeros 1 a 2)'. Clic en el grupo: Form175 muestra el log GRABADO. Anotar el numero de carga."),
        ("4", "pe2_resultados.sql",
         "A1/A2 la carga; A3 libvta; A4 el ECOMPAY que va a dibujar cada pantalla contra el esperado "
         "(todas OK); A5 venta - pago de cada Y (T2 Y1 = -1.769.800) y el veredicto por caja."),
        ("5", "Form3 (Z) de T1, T2 y T3",
         "Panel derecho, fila ECOMPAY: -1.769.800 en las tres. Anotar en la hoja 'Esperado en pantalla'."),
        ("6", "Form3Y (Y) de T1, T2 y T3",
         "T1 Y1 -1.769.800; T2 Y1 0 (igual que la captura del ticket); T3 Y1 -1.000.000 e Y2 -769.800."),
        ("7", "02_veredicto_app_o_data.sql en test, periodo 26-12-2026 a 26-12-2026",
         "V2: T1 OK, T2 DATA_CARGA_MASIVA, T3 OK. V3b: CARGA_DE_DATA. Valida la logica del veredicto con "
         "datos conocidos antes de correrlo sobre el periodo real o en produccion."),
        ("8", "Conclusion",
         "T1 y T3 muestran ECOMPAY en la Y -> el exe dibuja lo grabado; FCDVT-61 es de carga de datos "
         "(origen de la Y). Si T1 muestra 0 en Form3Y -> es de aplicacion (revisar VTA_PAINT_Z / ifin)."),
        ("9", "pe9_limpiar.sql (opcional, para repetir)",
         "Primero v_ejecutar = 'N' (cuenta) y despues 'S' (borra lo grabado y deja los grupos en "
         "CARGADO; commit al final). Solo test."),
    ]
    fila = 2
    for p in pasos:
        for col, texto in enumerate(p, start=1):
            celda(ws, fila, col, texto, negrita=(col == 1))
        ws.row_dimensions[fila].height = 48
        fila += 1


def arma_resumen():
    wb = openpyxl.Workbook()
    hoja_resumen(wb)
    hoja_pasos(wb)
    destino = os.path.join(AQUI, XLSX)
    wb.save(destino)
    print("XLSX: %s (hojas: %s)" % (XLSX, ", ".join(wb.sheetnames)))


if __name__ == "__main__":
    ruta = arma_csv()
    valida_csv(ruta)
    arma_resumen()
    print("Listo: %s" % datetime.now().strftime("%d-%m-%Y %H:%M"))
