import re, sys, csv
import openpyxl
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.utils import get_column_letter

DOCS = sys.argv[1]
OUT = sys.argv[2]

spec = open(DOCS + '/sql/FCDVT-1-carga-masiva-z-chi/03_pkg_carga_masiva_z_spec.sql', encoding='cp1252').read()
carga = re.search(r"c_encabezado constant varchar2\(4000\) := '([^']+)'", spec).group(1).split(';')
expo = open(DOCS + '/sql/FCDVT-1-carga-masiva-z-chi/prueba_2026_12_01/carga_Z_compensa_30112026_30112026.csv',
            encoding='cp1252').readline().strip().rstrip(';').split(';')

paint = []
with open(DOCS + '/sql/FCDVT-1-carga-masiva-z-chi/pruebas_cargar/paint_z_chi.csv', encoding='cp1252') as f:
    for r in csv.DictReader(f, delimiter=';'):
        paint.append(dict(orden=int(r['FILA']), col=r['VTA_CMP_ASOC'].strip(), pop=int(r['VTA_POP_UP']),
                          val=int(r['VTA_VALIDADORZZZ']), glosa=r['VTAGLOSA_Z'].strip()))

wb_df = openpyxl.load_workbook(DOCS + '/Req-FCDVT-1-carga-masiva-z-chi/DF-SCC-vf_24.03.2025 Ingreso Cierre de caja F8 (3) (1).xlsx',
                               read_only=True, data_only=True)
ws = wb_df['F8-LV-CMP-TES']
rows = list(ws.iter_rows(values_only=True))
def fila(n):
    return [str(x).strip() for x in rows[n - 1] if x is not None and str(x).strip() != '']
df_ing = fila(42)
df_upd = fila(59)

def seccion(o):
    for hasta, nom in [(6, 'VENTAS'), (26, 'FORMAS DE PAGO'), (43, 'OTROS INGRESOS Y EGRESOS'),
                       (49, 'ACT. GIFT CARD'), (53, 'REVERSA ACTIVACION'), (60, 'TDE / REAJUSTE / SELLOS'),
                       (75, 'RECAUDACION'), (84, 'REVERSAS RECAUDACION'), (89, 'CANJE DE PUNTOS / VALIDACION'),
                       (999, 'FORMAS DE PAGO ADICIONALES (terceros, apps)')]:
        if o <= hasta:
            return nom

VALID = {0: 'No entra en la cuadratura', 1: 'x1 Venta', 2: 'x2 Recaudación (CMR/facturas/avance)',
         3: 'x3 Recaudación (empresas, telefonía, …)', 4: 'x4 Otras op. (dotaciones/atesoramiento)',
         5: 'x5 Envío dinero', 6: 'x6 Activación gift', 7: 'x7 Formas de pago'}

def norm(s):
    return re.sub(r'[^A-Z0-9$]', '', s.upper().replace('Ó', 'O').replace('Í', 'I'))
ALIAS = {'3CSI': '3CST', 'REVERSAACTIVACION': 'REVERSAACTIVATION', 'REVTICKETREGALONOVIOS': 'REVTREGALONOVIOS',
         'EMPRESARELACIONADAS': 'EMPRESARELACIONAD', 'REVPUNTOSMAS$$$': 'REVPUNTOSMAS$$$'}
def match(a, b):
    a, b = norm(a), norm(b)
    a = ALIAS.get(a, a)
    if not a or not b:
        return False
    if a == b:
        return True
    m = min(len(a), len(b))
    return m >= 8 and (a.startswith(b) or b.startswith(a))

# cruce DF (ingreso) <-> paint, secuencial con ventana y respaldo global
df_concepts = df_ing[9:]   # tras Fecha..Tipo
used = [False] * len(df_concepts)
ptr = 0
df_de = {}
for p in paint:
    if not p['glosa']:
        continue
    hit = None
    for j in range(ptr, min(ptr + 8, len(df_concepts))):
        if not used[j] and match(p['glosa'], df_concepts[j]):
            hit = j; break
    if hit is not None:
        ptr = hit + 1
    else:
        for j in range(len(df_concepts)):
            if not used[j] and match(p['glosa'], df_concepts[j]):
                hit = j; break
    if hit is not None:
        used[hit] = True
        df_de[p['orden']] = '%s (col %d)' % (df_concepts[hit], hit + 10)

ID = [('FECHA', 'Fecha del cierre (dd-mm-aaaa)', 'VTA_LIBVTA / VTA_ZZZ / VTA_TERMSTAT', 'Fecha'),
      ('LOCAL', 'Local', 'VTA_LIBVTA / VTA_TERMSTAT', 'Local'),
      ('TERMINAL', 'Terminal', 'VTA_LIBVTA / VTA_TERMSTAT', 'Terminal'),
      ('HORA', 'Hora de la Z (HH:MM)', 'VTA_LIBVTA.vta_hora', 'Hora'),
      ('SECUENCIA', 'Secuencia SRX', 'VTA_LIBVTA.vta_secuencia_srx', 'Secuencia'),
      ('NUM_BOLETA', 'N° boleta final', 'VTA_LIBVTA.vta_bolfinal', 'N° Boleta'),
      ('VENDEDOR', 'Vendedor', 'VTA_LIBVTA.vta_vendedor', 'Vendedor'),
      ('CONT_REPOSICION', 'Contador de reposición', 'VTA_LIBVTA.vta_crepo_inicial/final', 'Cont. Reposición'),
      ('TIPO_CARGA', 'INGRESAR / MODIFICAR', '(control de la carga)', 'Tipo')]

pmap = {p['col'].upper(): p for p in paint if p['col']}

# ---------- libro de salida ----------
wb = openpyxl.Workbook()
H = Font(bold=True, color='FFFFFF'); HF = PatternFill('solid', fgColor='1F4E78')
RED = PatternFill('solid', fgColor='F8CBAD'); YEL = PatternFill('solid', fgColor='FFF2CC'); GRN = PatternFill('solid', fgColor='E2EFDA')
thin = Side(style='thin', color='BFBFBF'); BOR = Border(left=thin, right=thin, top=thin, bottom=thin)

def hoja(ws, cab, filas, anchos):
    ws.append(cab)
    for c in ws[1]:
        c.font = H; c.fill = HF; c.alignment = Alignment(wrap_text=True, vertical='center'); c.border = BOR
    for f in filas:
        ws.append(f)
    for i, w in enumerate(anchos, 1):
        ws.column_dimensions[get_column_letter(i)].width = w
    for row in ws.iter_rows(min_row=2):
        for c in row:
            c.border = BOR; c.alignment = Alignment(wrap_text=True, vertical='top')
    ws.freeze_panes = 'B2'
    ws.auto_filter.ref = ws.dimensions

# Hoja Mapeo
ws1 = wb.active; ws1.title = 'Mapeo'
filas = []; difs = 0
n = max(len(carga), len(expo))
for i in range(n):
    c = carga[i] if i < len(carga) else '(no existe)'
    e = expo[i] if i < len(expo) else '(no existe)'
    igual = 'Sí' if c.upper() == e.upper() else 'NO'
    difs += igual == 'NO'
    if i < 9:
        _, conc, dest, dfn = ID[i]
        filas.append([i + 1, c, e, igual, conc, 'IDENTIFICACIÓN', dest, '', '', dfn, ''])
    else:
        p = pmap.get(c.upper())
        if p is None:
            filas.append([i + 1, c, e, igual, '(no está en VTA_PAINT_Z CHI)', '', '', '', '', '', 'REVISAR'])
            continue
        dest = 'VTA_LIBVTA' if c.upper().startswith('VTA_') else 'VTA_ZZZ'
        obs = ''
        if p['orden'] in (35, 54):
            obs = 'Homologado con producción (00_homologa_paint_z.sql)'
        filas.append([i + 1, c, e, igual, p['glosa'], seccion(p['orden']), dest, p['orden'], VALID.get(p['val'], p['val']),
                      df_de.get(p['orden'], 'sin match en DF'), obs])
hoja(ws1, ['#', 'Columna CSV CARGA (Form174 rama CHI / PKG_F8_CARGA_MASIVA_Z)', 'Columna CSV EXPORTACIÓN (Form176 / PKG_F8_EXPORTA_MASIVA_Z)',
           '¿Igual?', 'Concepto F8 (glosa pantalla Z / VTA_PAINT_Z)', 'Sección', 'Tabla destino', 'Orden VTA_PAINT_Z',
           'Grupo cuadratura (validadorzzz)', 'Nombre en plantilla DF negocio', 'Observación'],
     filas, [5, 30, 30, 8, 30, 26, 24, 9, 26, 30, 34])
for row in ws1.iter_rows(min_row=2):
    if row[3].value == 'NO':
        for c in row: c.fill = RED
    elif row[9].value == 'sin match en DF':
        row[9].fill = YEL

# Hoja Faltantes
ws2 = wb.create_sheet('Faltantes y diferencias')
f2 = []
f2.append(['CANDIDATO', 'ECOMPAY', 'REC_MTOTMISCELANEO', 'Está en el DF (bloque ACT. GIFT CARD / REVERSA ACTIVACION). En TEST estaba en VTA_PAINT_Z orden 54 y '
           'se eliminó con 00_homologa_paint_z.sql porque en PRODUCCION el orden 54 es REVERSA ABONO TDE.',
           'NO está en carga ni en exportación', 'Confirmar con VTA_PAINT_Z completo de PRODUCCION si existe rec_mtotmiscelaneo para CHI'])
f2.append(['CANDIDATO', 'REV PAGO KIOSCO', 'REC_MTOTMISCELANEO', 'Está en el DF (después de PAGO KIOSCO). En TEST estaba en VTA_PAINT_Z orden 35 y '
           'se reemplazó por PAGO.CHEQUE FALABELLA (valor de producción).',
           'NO está en carga ni en exportación', 'Misma columna que ECOMPAY: Form19 no puede tener dos conceptos con el mismo campo; confirmar en PRODUCCION'])
for p in paint:
    if p['pop'] == 0:
        continue
    if p['pop'] == 3:
        mot = 'Total/subtotal (pop_up 3): lo calcula la carga o el trigger TRG_VTA_ZZZ_I; no se pide en el archivo'
    elif p['col']:
        mot = 'pop_up 1 (solo lectura en pantalla): resultado de la validación, no se ingresa'
    else:
        mot = 'Título de sección (pop_up 1), no es un monto'
    f2.append(['No aplica', p['glosa'] or '(línea en blanco)', p['col'] or '', 'VTA_PAINT_Z orden %d, pop_up %d' % (p['orden'], p['pop']),
               'No está en el CSV (correcto)', mot])
for j, d in enumerate(df_concepts):
    if not used[j]:
        f2.append(['Revisar', d, '', 'Plantilla DF negocio, columna %d (fila 42 ingreso)' % (j + 10),
                   'Sin equivalente en VTA_PAINT_Z CHI', 'Concepto del DF que no cruzó con ningún concepto de la pantalla Z (puede ser bloque repetido del DF, subconcepto sin campo propio o glosa distinta)'])
for p in paint:
    if p['pop'] == 0 and p['orden'] not in df_de:
        f2.append(['En CSV, no en DF', p['glosa'], p['col'], 'VTA_PAINT_Z orden %d (%s)' % (p['orden'], seccion(p['orden'])),
                   'SÍ está en carga y exportación', 'Concepto de la pantalla Z que la plantilla DF del negocio no trae; el CSV lo incluye (no falta)'])
hoja(ws2, ['Tipo', 'Concepto', 'Columna BD', 'Origen', 'Estado en CSV', 'Motivo / acción'], f2, [12, 26, 24, 50, 30, 70])
for row in ws2.iter_rows(min_row=2):
    if row[0].value == 'CANDIDATO':
        for c in row: c.fill = RED; c.font = Font(bold=True)
    elif row[0].value in ('Revisar', 'En CSV, no en DF'):
        for c in row: c.fill = YEL
    else:
        for c in row: c.fill = GRN

# Hoja Encabezados
ws3 = wb.create_sheet('Encabezados')
m = max(len(carga), len(expo), len(df_ing), len(df_upd))
g = lambda L, i: L[i] if i < len(L) else ''
hoja(ws3, ['#', 'CSV carga (c_encabezado)', 'CSV exportación', 'DF negocio Falabella Chile - ingreso (fila 42)', 'DF negocio Falabella Chile - update (fila 59)'],
     [[i + 1, g(carga, i), g(expo, i), g(df_ing, i), g(df_upd, i)] for i in range(m)], [5, 30, 30, 36, 36])

# Hoja Resumen
ws0 = wb.create_sheet('Resumen', 0)
res = [
    ['Columnas CSV carga', len(carga)],
    ['Columnas CSV exportación', len(expo)],
    ['Diferencias carga vs exportación', difs],
    ['Montos en CSV (92 esperados)', len(carga) - 9],
    ['Conceptos editables VTA_PAINT_Z CHI (pop_up 0)', sum(1 for p in paint if p['pop'] == 0)],
    ['Columnas DF negocio Falabella Chile (ingreso)', len(df_ing)],
    ['Conceptos DF sin equivalente en pantalla Z', used.count(False)],
    ['', ''],
    ['Conclusión', 'Carga y exportación tienen exactamente las mismas columnas (las dos salen de PKG_F8_CARGA_MASIVA_Z.c_encabezado). '
                   'Toda columna que falte, falta en las dos. Los candidatos a columna faltante son ECOMPAY y REV PAGO KIOSCO '
                   '(campo REC_MTOTMISCELANEO), que estaban en VTA_PAINT_Z de TEST y se quitaron al homologar con PRODUCCION. '
                   'Ver hoja "Faltantes y diferencias".'],
    ['Fuentes', 'sql/FCDVT-1-carga-masiva-z-chi/03_pkg_carga_masiva_z_spec.sql; sql/FCDVT-1-carga-masiva-z-chi/prueba_2026_12_01/carga_Z_compensa_30112026_30112026.csv; '
                'sql/FCDVT-1-carga-masiva-z-chi/pruebas_cargar/paint_z_chi.csv; Req-FCDVT-1-carga-masiva-z-chi/DF-SCC-vf_24.03.2025 ... (3) (1).xlsx'],
]
for r in res: ws0.append(r)
ws0.column_dimensions['A'].width = 48; ws0.column_dimensions['B'].width = 110
for row in ws0.iter_rows():
    row[0].font = Font(bold=True)
    for c in row: c.alignment = Alignment(wrap_text=True, vertical='top')

wb.save(OUT)
print('carga', len(carga), 'expo', len(expo), 'difs', difs, 'pop0', sum(1 for p in paint if p['pop'] == 0),
      'df', len(df_ing), 'df_sin_match', used.count(False))
print('sin match paint->DF:', [p['glosa'] for p in paint if p['pop'] == 0 and p['orden'] not in df_de])
print('DF sin usar:', [d for j, d in enumerate(df_concepts) if not used[j]])
print('no en paint:', [c for c in carga[9:] if c.upper() not in pmap])
