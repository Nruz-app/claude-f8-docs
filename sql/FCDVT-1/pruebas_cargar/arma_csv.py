# =====================================================================
# FCDVT-1 - arma_csv.py: genera los CSV de prueba (s01 a s09) de la carga
# masiva de cierres Z de Falabella Chile, con el encabezado REAL
# (encabezado.txt) y valida que cada terminal-dia cuadre (diferencia = 0)
# salvo los casos de descuadre (s03 T19 y s08).
#
# Uso (desde esta carpeta):
#   py arma_csv.py
#   py arma_csv.py --local 9001 --fecha 21-11-2026
#
# No se conecta a la base: usa encabezado.txt (93 columnas) y
# paint_z_chi.csv (validadorzzz/signo para la formula). CSV en ASCII CRLF.
# v2 xintec-nruz 15-12-2026: VTA_PAINT_Z CHI de PRODUCCION (84 conceptos;
#   antes 92 de test); la formula usa solo los conceptos editables (pop_up 0),
#   como PKG_F8_CARGA_MASIVA_Z.fn_diferencia_det.
# =====================================================================
import argparse, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))

def leer_encabezado():
    with open(os.path.join(HERE, "encabezado.txt"), encoding="ascii") as f:
        enc = f.read().strip()
    cols = enc.split(";")
    ident, montos = cols[:9], cols[9:]
    if len(ident) != 9 or len(montos) != 84:
        sys.exit(f"encabezado.txt tiene {len(cols)} columnas; se esperaban 93 (9 + 84)")
    return ident, montos

def leer_formula():
    grupos = {}
    with open(os.path.join(HERE, "paint_z_chi.csv"), encoding="cp1252") as f:
        next(f)  # encabezado
        for l in f:
            l = l.rstrip("\r\n")
            if not l.strip():
                continue
            f_ = l.split(";")
            if len(f_) < 5:
                continue
            col = f_[1].strip().upper()
            vld = int(f_[3] or 0)
            if int(f_[2] or 0) != 0:   # solo conceptos editables (pop_up 0)
                continue
            signo = -1 if f_[4].strip() == "-" else 1
            if 1 <= vld <= 7 and col:
                grupos.setdefault(vld, []).append((col, signo))
    return grupos

IDENT, MONTOS = leer_encabezado()
FORMULA = leer_formula()
if len(FORMULA) != 7:
    sys.exit(f"paint_z_chi.csv no trae los 7 grupos de vta_validadorzzz (hay {len(FORMULA)})")

def diferencia(montos):
    g = {i: 0 for i in range(1, 8)}
    for vld, items in FORMULA.items():
        for col, signo in items:
            g[vld] += signo * montos.get(col, 0)
    return g[7] - g[6] - g[5] - g[4] - g[3] - g[2] - g[1]

def fila(terminal, tipo_carga, montos, local, fecha, hora="21:00", sec="102", bol="5002", vend="93343", crepo="2918"):
    ident = [fecha, str(local), str(terminal), hora, sec, bol, vend, crepo, tipo_carga]
    vals = [str(montos.get(c, 0)) for c in MONTOS]
    return ";".join(ident + vals)

def fila_mod(terminal, montos, local, fecha):
    ident = [fecha, str(local), str(terminal), "", "", "", "", "", "MODIFICAR"]
    vals = [str(montos.get(c, "")) for c in MONTOS]
    return ";".join(ident + vals)

def cuadrada(m):
    return {"VTA_MONTOBOL": m, "REC_MEFECTIVOPOS": m}

def escribir(nombre, lineas):
    with open(os.path.join(HERE, nombre), "w", encoding="ascii", newline="") as f:
        f.write(";".join(IDENT + MONTOS) + "\r\n")
        for l in lineas:
            f.write(l + "\r\n")
    print(f"{nombre}: {len(lineas)} fila(s)")

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--local", type=int, default=9001)
    ap.add_argument("--fecha", default="21-11-2026")
    a = ap.parse_args()
    L, F = str(a.local), a.fecha

    casos = {
        "s01_ok.csv":                 [fila(1, "INGRESAR", cuadrada(890000), L, F)],
        "s02_dos_terminales.csv":     [fila(2, "INGRESAR", cuadrada(890000), L, F),
                                       fila(10, "INGRESAR", cuadrada(1250000), L, F)],
        "s03_mixto.csv":              [fila(12, "INGRESAR", cuadrada(500000), L, F),
                                       fila(19, "INGRESAR", {"VTA_MONTOBOL": 741000, "REC_MEFECTIVOPOS": 740000}, L, F),
                                       fila(20, "INGRESAR", cuadrada(250000), L, F, vend="12345678901"),
                                       fila(100, "INGRESAR", cuadrada(350000), L, F),
                                       fila(100, "INGRESAR", cuadrada(350000), L, F, hora="21:30")],
        "s04_reemplazo_v1.csv":       [fila(21, "INGRESAR", cuadrada(1750000), L, F)],
        "s05_reemplazo_v2.csv":       [fila(21, "INGRESAR", cuadrada(1860000), L, F, hora="21:30", sec="7212", bol="7212")],
        "s06_modificar.csv":          [fila_mod(1, {"VTA_MONTOBOL": 950000, "REC_MEFECTIVOPOS": 950000}, L, F)],
        "s07_modificar_inexistente.csv": [fila_mod(501, {"VTA_MONTOBOL": 300000, "REC_MEFECTIVOPOS": 300000}, L, F)],
        "s08_descuadre.csv":          [fila(40, "INGRESAR", {"VTA_MONTOBOL": 400000, "REC_MEFECTIVOPOS": 399000}, L, F)],
        "s09_errores.csv":            [fila(20, "INGRESAR", cuadrada(100000), L, F).replace(F, "31-02-2026", 1),
                                       fila(19, "BORRAR", cuadrada(100000), L, F),
                                       fila(12, "INGRESAR", {"VTA_MONTOBOL": "12a00", "REC_MEFECTIVOPOS": 100000}, L, F)],
    }

    # valida la cuadratura de los grupos correctos (y el descuadre esperado)
    for nombre, lineas in casos.items():
        for l in lineas:
            partes = l.split(";")
            m = dict(zip(MONTOS, partes[9:]))
            # solo validar montos numericos
            try:
                mnum = {k: int(v) for k, v in m.items() if v != "" and v.lstrip("-").isdigit()}
            except ValueError:
                mnum = {k: 0 for k in m}
            d = diferencia(mnum)
            es_mod = partes[8] == "MODIFICAR"
            if not es_mod and partes[0] == F and d != 0 and nombre not in ("s03_mixto.csv", "s08_descuadre.csv", "s09_errores.csv"):
                sys.exit(f"{nombre}: {partes[1]} descuadra (diferencia {d})")

    for nombre, lineas in casos.items():
        escribir(nombre, lineas)

    print("Encabezado: 93 columnas (9 + 84). Listo.")

if __name__ == "__main__":
    main()
