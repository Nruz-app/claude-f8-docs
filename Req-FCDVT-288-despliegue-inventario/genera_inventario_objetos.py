#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
FCDVT-288 - Inventario de objetos por pais (carga masiva Y/Z + exportacion).

Genera FCDVT-288_inventario_objetos_por_pais.xlsx con tres hojas:
  - Inventario    : un bloque por pais (CHI, SFCL, FACO) con los objetos
                    creados, el script que los crea y una observacion.
  - Resumen       : conteo por pais/tipo y checklist de despliegue a PROD.
  - Prerequisitos : objetos que NO se crean y deben existir en la base.

Antes de escribir el archivo, verifica que cada nombre de objeto aparezca
realmente en los .sql de origen (con la marca {P} cuando el script es
multipais). Si algo no coincide, aborta sin generar el .xlsx.

Uso:  py -3 genera_inventario_objetos.py
"""

from datetime import date
from math import ceil
from pathlib import Path
import sys

from openpyxl import Workbook, load_workbook
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter

BASE = Path(__file__).resolve().parent
SQL = BASE.parent / "sql"
OUT = BASE / "FCDVT-288_inventario_objetos_por_pais.xlsx"

# --------------------------------------------------------------------------
# Datos: una fila = (tipo, nombre, archivos, observacion, token de verificacion)
# 'archivos' son rutas relativas a docs/sql/.  token=None -> no se verifica.
# --------------------------------------------------------------------------


def R(tipo, nombre, archivos, obs, token="auto"):
    # token="auto" -> se verifica el propio nombre; token=None -> no se verifica
    return {
        "tipo": tipo,
        "nombre": nombre,
        "archivos": archivos,
        "obs": obs,
        "token": nombre if token == "auto" else token,
    }


PAISES = [
    {
        "code": "CHI",
        "nombre": "Falabella Chile",
        "tickets": "FCDVT-1 (carga Z) + FCDVT-285 (exportar Z)",
        "strong": "1F4E79",
        "light": "DDEBF7",
        "prefix": "",
        "filas": [
            R("INSERCIÓN", "Menú 462 · Ingreso de cierre de terminal Z masivo (VTA_MENU + VTA_RELPERMEN)",
              ["FCDVT-1-carga-masiva-z-chi/01_menu_ingreso_masivo_z.sql"],
              "Inserta en VTA_MENU (MenuPrincipal) y VTA_RELPERMEN. Exige el exe "
              "nuevo (rama 462 de MDIForm1.SubBuscarOpcionMenu); con el exe anterior "
              "corta la carga de los permisos siguientes. No reejecutable (PK).",
              token="462"),
            R("INSERCIÓN", "Menú 463 · Exportar Cierres Z (VTA_MENU + VTA_RELPERMEN)",
              ["FCDVT-285-exporta-z-chi/01_menu_exporta_z.sql"],
              "Form176. Mismos perfiles que el 462. Ejecutar solo junto con el exe "
              "nuevo (rama 463); con el exe anterior el 463 cae en el Else.",
              token="463"),
            R("SECUENCIA", "SEQ_VTA_CARGA_Z",
              ["FCDVT-1-carga-masiva-z-chi/02_tablas_carga_z.sql"],
              "Solo se crea si no existe. start 1, increment 1, nocache nocycle."),
            R("SECUENCIA", "SEQ_VTA_CARGA_Z_LOG",
              ["FCDVT-1-carga-masiva-z-chi/02_tablas_carga_z.sql"],
              "Solo se crea si no existe."),
            R("TABLA", "VTA_CARGA_Z_DET",
              ["FCDVT-1-carga-masiva-z-chi/02_tablas_carga_z.sql"],
              "Incluye la PK_VTA_CARGA_Z_DET (det_carga, det_linea). Una fila por "
              "línea del CSV: identificación + 84 montos (v2.2: 99 columnas en total)."),
            R("TABLA", "VTA_CARGA_Z_RES",
              ["FCDVT-1-carga-masiva-z-chi/02_tablas_carga_z.sql"],
              "Incluye la PK_VTA_CARGA_Z_RES (res_carga, res_fecha, res_local, "
              "res_terminal). Es la grilla de Form174."),
            R("TABLA", "VTA_CARGA_Z_LOG",
              ["FCDVT-1-carga-masiva-z-chi/02_tablas_carga_z.sql"],
              "Incluye la PK_VTA_CARGA_Z_LOG (log_id). Errores por línea y campo."),
            R("ÍNDICE", "IND_VTA_CARGA_Z_LOG_01",
              ["FCDVT-1-carga-masiva-z-chi/02_tablas_carga_z.sql"],
              "Sobre VTA_CARGA_Z_LOG (log_carga, log_linea)."),
            R("PACKAGE", "PKG_F8_CARGA_MASIVA_Z",
              ["FCDVT-1-carga-masiva-z-chi/03_pkg_carga_masiva_z_spec.sql",
               "FCDVT-1-carga-masiva-z-chi/04_pkg_carga_masiva_z_body.sql"],
              "Buscar (Form174): prc_inicia, prc_inserta_linea, prc_procesa. "
              "c_encabezado = 93 columnas (9 identificación + 84 conceptos; v2.2, "
              "VTA_PAINT_Z CHI de producción)."),
            R("PACKAGE", "PKG_F8_GRABA_MASIVA_Z",
              ["FCDVT-1-carga-masiva-z-chi/04b_pkg_f8_graba_masiva_z_spec.sql",
               "FCDVT-1-carga-masiva-z-chi/04c_pkg_f8_graba_masiva_z_body.sql"],
              "Cargar (Form174): prc_graba → VTA_LIBVTA / VTA_ZZZ / VTA_TERMSTAT "
              "(usuario C_MASIVA). Usa c_estado_ok del package de Buscar: instalar "
              "después de 03/04."),
            R("PACKAGE", "PKG_F8_EXPORTA_MASIVA_Z",
              ["FCDVT-285-exporta-z-chi/02_pkg_f8_exporta_masiva_z_spec.sql",
               "FCDVT-285-exporta-z-chi/03_pkg_f8_exporta_masiva_z_body.sql"],
              "Exportar (Form176), ticket FCDVT-285: Z de Chile con el encabezado de "
              "93 columnas (9 + 84, heredado de PKG_F8_CARGA_MASIVA_Z.c_encabezado); "
              "el CSV exportado se recarga en Form174. Solo lectura."),
            R("GRANT/SINÓNIMO", "Grants + sinónimos de carga (Z)",
              ["FCDVT-1-carga-masiva-z-chi/05_grants_sinonimos.sql"],
              "No aplica en este despliegue: el exe y el dueño de las VTA_* son el "
              "mismo usuario. El script 05 está todo comentado (solo referencia si "
              "el exe usara otro usuario: grant execute/select + sinónimos como DBA).",
              token=None),
            R("GRANT/SINÓNIMO", "Grants + sinónimos de exportación (Z)",
              ["FCDVT-285-exporta-z-chi/04_grants_sinonimos.sql"],
              "No aplica en este despliegue (mismo dueño). Si se usara otro usuario: "
              "grant execute de PKG_F8_EXPORTA_MASIVA_Z + sinónimo como DBA, con los "
              "valores -- EDITAR del script (test: UINTRANETTS/INTRANETTS).",
              token=None),
        ],
    },
    {
        "code": "SFCL",
        "nombre": "Tottus Chile",
        "tickets": "FCDVT-10 (carga Y/Z) + FCDVT-287 (exportar Y/Z)",
        "strong": "375623",
        "light": "E2EFDA",
        "prefix": "SFCL",
        "filas": [
            R("INSERCIÓN", "Menú 460 · Ingreso de cierre de terminal Y masivo (VTA_SFCLMENU + VTA_SFCLRELPERMEN)",
              ["FCDVT-10-carga-masiva-yz-sfcl/01_menu_ingreso_masivo_y_sfcl.sql"],
              "Inserta en VTA_SFCLMENU y VTA_SFCLRELPERMEN. Exige el exe nuevo "
              "(rama 460 para FACO/SFCL). Un perfil sin fila no ve la opción.",
              token="460"),
            R("INSERCIÓN", "Menú 461 · Exportar Cierres Y y Z (VTA_SFCLMENU + VTA_SFCLRELPERMEN)",
              ["FCDVT-287-exporta-yz-sfcl/01_menu_exporta_yz_sfcl.sql"],
              "Form176. Mismos perfiles que el 460. Ejecutar solo junto con el exe "
              "nuevo (rama 461 para SFCL).", token="461"),
            R("SECUENCIA", "SEQ_VTA_SFCLCARGA_YZ",
              ["FCDVT-10-carga-masiva-yz-sfcl/02_tablas_carga_yz_sfcl.sql"],
              "Solo se crea si no existe. start 1, increment 1, nocache nocycle."),
            R("SECUENCIA", "SEQ_VTA_SFCLCARGA_YZ_LOG",
              ["FCDVT-10-carga-masiva-yz-sfcl/02_tablas_carga_yz_sfcl.sql"],
              "Solo se crea si no existe."),
            R("TABLA", "VTA_SFCLCARGA_YZ_DET",
              ["FCDVT-10-carga-masiva-yz-sfcl/02_tablas_carga_yz_sfcl.sql"],
              "Incluye la PK_VTA_SFCLCARGA_YZ_DET (det_carga, det_linea). Una fila "
              "por línea del CSV (74 columnas totales = 11 identificación + 63 "
              "conceptos); 63 columnas de concepto (lista fija c_encabezado) y 80 "
              "en total. La antigua VTA_SFCLCARGA_YZ_DETM ya no existe: la borra "
              "07_migra_det_ancha.sql."),
            R("TABLA", "VTA_SFCLCARGA_YZ_RES",
              ["FCDVT-10-carga-masiva-yz-sfcl/02_tablas_carga_yz_sfcl.sql"],
              "Incluye la PK_VTA_SFCLCARGA_YZ_RES (res_carga, res_fecha, res_local, "
              "res_terminal). Grilla de Form174."),
            R("TABLA", "VTA_SFCLCARGA_YZ_LOG",
              ["FCDVT-10-carga-masiva-yz-sfcl/02_tablas_carga_yz_sfcl.sql"],
              "Incluye la PK_VTA_SFCLCARGA_YZ_LOG (log_id)."),
            R("ÍNDICE", "IND_VTA_SFCLCARGA_YZ_LOG_01",
              ["FCDVT-10-carga-masiva-yz-sfcl/02_tablas_carga_yz_sfcl.sql"],
              "Sobre VTA_SFCLCARGA_YZ_LOG (log_carga, log_linea)."),
            R("PACKAGE", "PKG_F8_CARGA_MASIVA_YZ_SFCL",
              ["FCDVT-10-carga-masiva-yz-sfcl/03_pkg_carga_masiva_yz_sfcl_spec.sql",
               "FCDVT-10-carga-masiva-yz-sfcl/04_pkg_carga_masiva_yz_sfcl_body.sql"],
              "Buscar: prc_inicia / prc_inserta_linea / prc_procesa. Encabezado de "
              "74 columnas (11 identificación + 63 conceptos)."),
            R("PACKAGE", "PKG_F8_GRABA_MASIVA_YZ_SFCL",
              ["FCDVT-10-carga-masiva-yz-sfcl/04b_pkg_f8_graba_masiva_yz_sfcl_spec.sql",
               "FCDVT-10-carga-masiva-yz-sfcl/04c_pkg_f8_graba_masiva_yz_sfcl_body.sql"],
              "Cargar: prc_graba → VTA_SFCLLIBVTA / VTA_SFCLZZZ / "
              "VTA_SFCLTERMSTAT(Y); usa SEQ_VTA_SFCLTEC. Instalar después de 03/04."),
            R("PACKAGE", "PKG_F8_EXPORTA_MASIVA_YZ_SFCL",
              ["FCDVT-287-exporta-yz-sfcl/02_pkg_f8_exporta_masiva_yz_sfcl_spec.sql",
               "FCDVT-287-exporta-yz-sfcl/03_pkg_f8_exporta_masiva_yz_sfcl_body.sql"],
              "Exportar (Form176), ticket FCDVT-287: 74 columnas; montos truncados a "
              "entero. El CSV exportado se recarga en Form174. Solo lectura."),
            R("GRANT/SINÓNIMO", "Grants + sinónimos de carga (Y/Z SFCL)",
              ["FCDVT-10-carga-masiva-yz-sfcl/05_grants_sinonimos.sql"],
              "No aplica en este despliegue: el exe y el dueño de las VTA_* son el "
              "mismo usuario. Si se usara otro usuario: 5 grants (2 packages + 3 "
              "tablas) y 5 sinónimos como DBA; el script trae valores de test "
              "(UINTRANETTS/INTRANETTS) marcados -- EDITAR.", token=None),
            R("GRANT/SINÓNIMO", "Grants + sinónimos de exportación (Y/Z SFCL)",
              ["FCDVT-287-exporta-yz-sfcl/04_grants_sinonimos.sql"],
              "No aplica en este despliegue (mismo dueño). Si se usara otro usuario: "
              "grant execute de PKG_F8_EXPORTA_MASIVA_YZ_SFCL + sinónimo como DBA, "
              "con los valores -- EDITAR del script.", token=None),
        ],
    },
    {
        "code": "FACO",
        "nombre": "Falabella Colombia",
        "tickets": "FCDVT-14 (carga Y/Z) + FCDVT-259 (exportar Y/Z)",
        "strong": "BF8F00",
        "light": "FFF2CC",
        "prefix": "FACO",
        "filas": [
            R("INSERCIÓN", "Menú 460 · Ingreso de cierre de terminal Y masivo (VTA_FACOMENU + VTA_FACORELPERMEN)",
              ["FCDVT-14-carga-masiva-yz-faco/01_menu_ingreso_masivo_y.sql"],
              "Inserta en VTA_FACOMENU y VTA_FACORELPERMEN. Exige el exe nuevo "
              "(rama 460). Un perfil sin fila no ve la opción.", token="460"),
            R("INSERCIÓN", "Menú 461 · Exportar cierres Y y Z (VTA_FACOMENU + VTA_FACORELPERMEN)",
              ["FCDVT-259-exporta-yz-faco/01_menu_exporta_yz.sql"],
              "Form176. Mismos perfiles que el 460. Ejecutar solo junto con el exe "
              "nuevo (rama 461).", token="461"),
            R("SECUENCIA", "SEQ_VTA_FACOCARGA_YZ",
              ["FCDVT-14-carga-masiva-yz-faco/02_tablas_carga_yz.sql"],
              "Solo se crea si no existe. start 1, increment 1, nocache nocycle."),
            R("SECUENCIA", "SEQ_VTA_FACOCARGA_YZ_LOG",
              ["FCDVT-14-carga-masiva-yz-faco/02_tablas_carga_yz.sql"],
              "Solo se crea si no existe."),
            R("TABLA", "VTA_FACOCARGA_YZ_DET",
              ["FCDVT-14-carga-masiva-yz-faco/02_tablas_carga_yz.sql"],
              "Incluye la PK_VTA_FACOCARGA_YZ_DET (det_carga, det_linea). Una fila "
              "por línea del CSV (56 columnas totales = 11 identificación + 45 "
              "conceptos); 45 columnas de concepto en la DET (62 columnas en total)."),
            R("TABLA", "VTA_FACOCARGA_YZ_RES",
              ["FCDVT-14-carga-masiva-yz-faco/02_tablas_carga_yz.sql"],
              "Incluye la PK_VTA_FACOCARGA_YZ_RES (res_carga, res_fecha, res_local, "
              "res_terminal). Grilla de Form174."),
            R("TABLA", "VTA_FACOCARGA_YZ_LOG",
              ["FCDVT-14-carga-masiva-yz-faco/02_tablas_carga_yz.sql"],
              "Incluye la PK_VTA_FACOCARGA_YZ_LOG (log_id)."),
            R("ÍNDICE", "IND_VTA_FACOCARGA_YZ_LOG_01",
              ["FCDVT-14-carga-masiva-yz-faco/02_tablas_carga_yz.sql"],
              "Sobre VTA_FACOCARGA_YZ_LOG (log_carga, log_linea)."),
            R("PACKAGE", "PKG_F8_CARGA_MASIVA_YZ_FACO",
              ["FCDVT-14-carga-masiva-yz-faco/03_pkg_carga_masiva_yz_faco_spec.sql",
               "FCDVT-14-carga-masiva-yz-faco/04_pkg_carga_masiva_yz_faco_body.sql"],
              "Buscar (Form174): prc_inicia / prc_inserta_linea / prc_procesa. "
              "Encabezado de 56 columnas (11 identificación + 45 conceptos)."),
            R("PACKAGE", "PKG_F8_GRABA_MASIVA_YZ_FACO",
              ["FCDVT-14-carga-masiva-yz-faco/04b_pkg_f8_graba_masiva_yz_faco_spec.sql",
               "FCDVT-14-carga-masiva-yz-faco/04c_pkg_f8_graba_masiva_yz_faco_body.sql"],
              "Cargar (Form174): prc_graba → VTA_FACOLIBVTA / VTA_FACOZZZ / "
              "VTA_FACOTERMSTAT(Y). Instalar después de 03/04."),
            R("PACKAGE", "PKG_F8_EXPORTA_MASIVA_YZ_FACO",
              ["FCDVT-259-exporta-yz-faco/02_pkg_f8_exporta_masiva_yz_faco_spec.sql",
               "FCDVT-259-exporta-yz-faco/03_pkg_f8_exporta_masiva_yz_faco_body.sql"],
              "Exportar (Form176), ticket FCDVT-259: mismo encabezado de 56 columnas "
              "(11 + 45) de la carga. El CSV exportado se recarga en Form174. Solo lectura."),
            R("GRANT/SINÓNIMO", "Grants + sinónimos de carga (Y/Z FACO)",
              ["FCDVT-14-carga-masiva-yz-faco/05_grants_sinonimos.sql"],
              "No aplica en este despliegue: el exe y el dueño de las VTA_* son el "
              "mismo usuario. Si se usara otro usuario: 5 grants (2 packages + 3 "
              "tablas) y 5 sinónimos como DBA; el script trae valores de test "
              "(UINTRANETTS/INTRANETTS) marcados -- EDITAR.", token=None),
            R("GRANT/SINÓNIMO", "Grants + sinónimos de exportación (Y/Z FACO)",
              ["FCDVT-259-exporta-yz-faco/04_grants_sinonimos.sql"],
              "No aplica en este despliegue (mismo dueño). Si se usara otro usuario: "
              "grant execute de PKG_F8_EXPORTA_MASIVA_YZ_FACO + sinónimo como DBA, "
              "con los valores -- EDITAR del script.", token=None),
        ],
    },
]

# Objetos que NO se crean y deben existir (Prerequisitos)
PREREQ = {
    "CHI": [
        ("VTA_LIBVTA", "Cabecera del cierre Z que graba Cargar y lee Exportar."),
        ("VTA_ZZZ", "Detalle de la Z."),
        ("VTA_TERMSTAT", "Estado del terminal-día (cierre Z)."),
        ("VTA_ESTATUS", "Recaudación del local: PKG_F8_GRABA_MASIVA_Z lee/actualiza vta_strecauda. Si falta: ORA-00942 al Cargar."),
        ("VTA_TERMINALES", "Valida local y terminal vigentes al Buscar (PKG_F8_CARGA_MASIVA_Z.prc_procesa: VTA_{P}TERMINALES) y combos de Form174/Form176. Si falta: ORA-00942 al Buscar."),
        ("VTA_TEC_SEC", "Secuencia del techkey de la Z en Chile."),
        ("VTA_LOCALES", "Filtro por grupo ('TODOS LOS LOCALES') de PKG_F8_EXPORTA_MASIVA_Z y combos de Form174/Form176. Si falta: ORA-00942 al Exportar."),
        ("VTA_PAINT_Z", "Conceptos del encabezado: solo para pantallas/prechecks de la app y Form19; el package v2 ya no lo lee (c_encabezado fijo de 93)."),
        ("TRG_VTA_ZZZ_I", "Trigger de VTA_ZZZ que calcula REC_MEFECTIVO al insertar. Si falta no da error, pero la Z queda con el efectivo mal calculado (cuadratura)."),
        ("VTA_MENU", "Permisos de menú 462 y 463."),
        ("VTA_RELPERMEN", "Visibilidad de 462 y 463 por perfil."),
    ],
    "SFCL": [
        ("VTA_SFCLLIBVTA", "Cabecera del cierre Z / Y que graba Cargar y lee Exportar."),
        ("VTA_SFCLZZZ", "Detalle de la Z."),
        ("VTA_SFCLTERMSTAT", "Estado del terminal-día (Z)."),
        ("VTA_SFCLTERMSTATY", "Estado de las Y."),
        ("VTA_SFCLTERMINALES", "Validación de local y terminal vigentes (Form19Y.Oklt) y combos de Form176. Si falta: ORA-00942."),
        ("VTA_SFCLTARJ", "Tarjetas del terminal-día: la actualizan PKG_F8_GRABA_MASIVA_YZ_SFCL y el trigger TRG_VTA_SFCLZZZ_I."),
        ("TRG_VTA_SFCLZZZ_I", "Trigger (before insert en VTA_SFCLZZZ) que busca la Y en VTA_SFCLLIBVTA y actualiza VTA_SFCLTARJ y el movimiento 'AL'. Si falta no da error, pero tarjeta y movimiento quedan sin actualizar."),
        ("SEQ_VTA_SFCLTEC", "Secuencia del techkey de Tottus."),
        ("VTA_SFCLLOCALES", "Filtro por grupo ('TODOS LOS LOCALES') de PKG_F8_EXPORTA_MASIVA_YZ_SFCL y combos de Form176. Si falta: ORA-00942 al Exportar (FCDVT-287)."),
        ("VTA_SFCLMENU", "Permisos de menú 460 y 461."),
        ("VTA_SFCLRELPERMEN", "Visibilidad de 460 y 461 por perfil."),
    ],
    "FACO": [
        ("VTA_FACOLIBVTA", "Cabecera del cierre Z / Y que graba Cargar y lee Exportar."),
        ("VTA_FACOZZZ", "Detalle de la Z."),
        ("VTA_FACOTERMSTAT", "Estado del terminal-día (Z)."),
        ("VTA_FACOTERMSTATY", "Estado de las Y."),
        ("VTA_FACOTERMINALES", "Validación de local y terminal vigentes (Form19Y.Oklt) y combos de Form176. Si falta: ORA-00942."),
        ("TRG_VTA_FACOZZZ_I", "Trigger de VTA_FACOZZZ que completa REC_MCMRREVCMP y REC_TARJEXTERNA al insertar la Z. Si falta no da error, pero esos campos quedan sin calcular."),
        ("SEQ_VTA_FACOTEC", "Secuencia del techkey de Colombia."),
        ("VTA_FACOLOCALES", "Filtro por grupo ('TODOS LOS LOCALES') de PKG_F8_EXPORTA_MASIVA_YZ_FACO y combos de Form176 (vta_cod_local, vta_grupo). Si falta: ORA-00942 al Exportar (FCDVT-259)."),
        ("VTA_FACOMENU", "Permisos de menú 460 y 461."),
        ("VTA_FACORELPERMEN", "Visibilidad de 460 y 461 por perfil."),
    ],
}

CHECKLIST = [
    ("Versión del exe (Gversion)",
     "Subir Global Const Gversion de \"3.4.9\" a \"3.4.10\" en Módulo1.bas:203 "
     "antes de compilar.", "Todos"),
    ("vta_ultversion",
     "Actualizar VTA_ULTVERSION en la tabla de parámetros de CHI, SFCL y FACO; "
     "si difiere de Gversion, LeeParametros lanza actuf8.exe.", "Todos"),
    ("Prechecks obligatorios (solo lectura)",
     "Ejecutar 00_prechecks.sql de cada país antes de instalar. Gates obligatorios "
     "en FCDVT-1: secciones 11 a 15 = 0 filas (VTA_PAINT_Z CHI de producción, "
     "filas fijas de Form19, columnas que usa la carga, NOT NULL sin default y "
     "columnas de VTA_ZZZ que no están en producción).", "Todos"),
    ("Orden por país",
     "CHI: FCDVT-1 INSTALAR.sql (02 tablas → 03/04 Buscar → 04b/04c Cargar) → "
     "FCDVT-285 02/03 (Exportar) → menús 462/463 → pruebas. SFCL: FCDVT-10 "
     "INSTALAR.sql → FCDVT-287 02/03 → menús 460/461. FACO: FCDVT-14 INSTALAR.sql "
     "→ FCDVT-259 02/03 → menús 460/461. El package de Cargar usa c_estado_ok "
     "del de Buscar: no invertir el orden.", "Todos"),
    ("Permisos de menú",
     "460/461 (SFCL y FACO) y 462/463 (CHI): instalar solo junto con el exe "
     "nuevo. Con el exe anterior SubBuscarOpcionMenu cae en el Else y corta los "
     "permisos siguientes del perfil.", "Todos"),
    ("Grants y sinónimos",
     "No aplica en este despliegue: el exe se conecta con el mismo dueño de las "
     "VTA_*. Si cambiara el modelo, editar los -- EDITAR y ejecutar como dueño/DBA "
     "(en CHI el 05 está todo comentado).", "Todos"),
    ("Instalación limpia / migraciones",
     "PROD es instalación limpia (sin versiones previas): NO ejecutar "
     "00_renombra_faco.sql (dropea packages viejos sin sufijo), "
     "07_migra_det_ancha.sql (SFCL) ni 07_migra_det_92a84.sql (CHI v1→v2). Solo "
     "aplican a bases con versiones anteriores instaladas.", "Todos"),
    ("Homologaciones FCDVT-1",
     "00_homologa_paint_z.sql, 00_homologa_zzz.sql y 07_migra_det_92a84.sql son "
     "solo para desarrollo/test: NO ejecutar en PROD.", "CHI"),
    ("Compilar y probar",
     "Compilar recaudacion.vbp y probar Form174 (Buscar/Cargar), Form175 (log) y "
     "Form176 (Exportar) en cada país; recargar el CSV exportado. Al 21-12-2026 "
     "FCDVT-285 y FCDVT-287 siguen sin compilar ni ejecutar su SQL.", "Todos"),
    ("Cambios y manifiestos",
     "Sincronizar Cambios\\archivos, Cambios\\README.md y CAMBIOS\\MANIFIESTO.md5; "
     "regenerar MANIFIESTO_<ticket>.md5 y anotar en la sección Historial.",
     "Documentación"),
    ("Verificación post-instalación",
     "Ejecutar FCDVT-288_verifica_objetos.sql (solo lectura): 39 objetos creados, "
     "PKs, columnas de las DET, menús, prerrequisitos, triggers y user_errors de "
     "los 9 packages.", "Todos"),
]

# --------------------------------------------------------------------------
# Verificación de nombres contra los .sql
# --------------------------------------------------------------------------


def plantilla(nombre, prefijo):
    """Nombre con la marca {P} si el script es multipaís."""
    if prefijo:
        return nombre.replace("VTA_" + prefijo, "VTA_{P}")
    return nombre.replace("VTA_", "VTA_{P}")


def verificar():
    errores = []
    cache = {}

    def texto(rel):
        if rel not in cache:
            p = SQL / rel
            if not p.is_file():
                errores.append(f"falta el archivo {rel}")
                cache[rel] = ""
            else:
                cache[rel] = p.read_text(encoding="utf-8", errors="ignore").lower()
        return cache[rel]

    for pais in PAISES:
        for f in pais["filas"]:
            if not f["token"]:
                continue
            candidatos = {f["token"], plantilla(f["token"], pais["prefix"])}
            hallado = any(
                any(c.lower() in texto(rel) for c in candidatos)
                for rel in f["archivos"]
            )
            if not hallado:
                errores.append(
                    f"{pais['code']}: '{f['token']}' no aparece en "
                    + ", ".join(f["archivos"])
                )

    # Prerequisitos: el nombre debe existir en algún .sql de los tickets
    base = []
    for ticket in ("FCDVT-1-carga-masiva-z-chi", "FCDVT-10-carga-masiva-yz-sfcl", "FCDVT-14-carga-masiva-yz-faco",
                   "FCDVT-259-exporta-yz-faco", "FCDVT-285-exporta-z-chi", "FCDVT-287-exporta-yz-sfcl"):
        for p in (SQL / ticket).glob("*.sql"):
            base.append(p.read_text(encoding="utf-8", errors="ignore").lower())
    base = "\n".join(base)
    for pais, filas in PREREQ.items():
        for nombre, _uso in filas:
            if nombre.lower() not in base:
                errores.append(f"{pais}: prerequisito '{nombre}' no aparece en los .sql")

    if errores:
        print("VERIFICACION FALLIDA:")
        for e in errores:
            print("  -", e)
        sys.exit(1)
    print("Verificacion OK: todos los nombres existen en los .sql de origen.")


# --------------------------------------------------------------------------
# Estilos
# --------------------------------------------------------------------------

GRIS = "595959"
NEGRO = "262626"
THIN = Side(style="thin", color="BFBFBF")
BORDE = Border(left=THIN, right=THIN, top=THIN, bottom=THIN)
FMT = "%d-%m-%Y"


def fill(color):
    return PatternFill("solid", fgColor=color)


def fila_titulo(ws, row, texto, color, ncols=5, size=12, height=22):
    rango = f"A{row}:{get_column_letter(ncols)}{row}"
    ws.merge_cells(rango)
    c = ws.cell(row=row, column=1, value=texto)
    c.font = Font(bold=True, size=size, color="FFFFFF")
    c.alignment = Alignment(horizontal="left", vertical="center", indent=1)
    for col in range(1, ncols + 1):
        ws.cell(row=row, column=col).fill = fill(color)
    ws.row_dimensions[row].height = height


def display_scripts(archivos):
    """'sql\\FCDVT-1-carga-masiva-z-chi\\03_..._spec.sql + 04_..._body.sql' (carpeta una sola vez)."""
    grupos = {}
    orden = []
    for a in archivos:
        carpeta, nombre = a.rsplit("/", 1)
        if carpeta not in grupos:
            grupos[carpeta] = []
            orden.append(carpeta)
        grupos[carpeta].append(nombre)
    partes = []
    for carpeta in orden:
        ruta = "sql\\" + carpeta.replace("/", "\\") + "\\"
        partes.append(ruta + " + ".join(grupos[carpeta]))
    return " + ".join(partes)


def alto_fila(textos, anchos):
    """Alto estimado según el ancho de cada columna (en caracteres)."""
    lineas = 1
    for t, w in zip(textos, anchos):
        if not t:
            continue
        lineas = max(lineas, ceil(len(str(t)) / max(w * 0.95, 8)))
    return min(max(15, lineas * 12.6 + 3.5), 120)


# --------------------------------------------------------------------------
# Hoja 1: Inventario
# --------------------------------------------------------------------------


def hoja_inventario(wb):
    ws = wb.active
    ws.title = "Inventario"
    anchos = [5, 15, 46, 56, 86]
    for i, w in enumerate(anchos, start=1):
        ws.column_dimensions[get_column_letter(i)].width = w

    ws.sheet_view.showGridLines = False
    ws.page_setup.orientation = "landscape"
    ws.page_setup.fitToWidth = 1
    ws.page_setup.fitToHeight = 0
    ws.sheet_properties.pageSetUpPr.fitToPage = True

    fila_titulo(ws, 1, "FCDVT-288 · Despliegue a PROD — Inventario de objetos por país",
               NEGRO, size=14, height=28)
    fila_titulo(
        ws, 2,
        "Carga masiva de cierres Y/Z (Form174/175) y exportación a CSV (Form176) · "
        f"Generado el {date.today().strftime(FMT)}",
        GRIS, size=10, height=18)

    encabezados = ["N°", "Tipo de objeto", "Nombre del objeto",
                   "Script / archivo", "Observación"]
    for col, texto in enumerate(encabezados, start=1):
        c = ws.cell(row=3, column=col, value=texto)
        c.font = Font(bold=True, size=10, color="FFFFFF")
        c.fill = fill(GRIS)
        c.border = BORDE
        c.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
    ws.row_dimensions[3].height = 20
    ws.freeze_panes = "A4"

    row = 4
    for pais in PAISES:
        fuerte, suave = fill(pais["strong"]), fill(pais["light"])
        fila_titulo(
            ws, row,
            f"{pais['code']} · {pais['nombre']}   —   {pais['tickets']}",
            pais["strong"], height=24)
        row += 1

        for i, f in enumerate(pais["filas"], start=1):
            script = display_scripts(f["archivos"])
            valores = [i, f["tipo"], f["nombre"], script, f["obs"]]
            for col, valor in enumerate(valores, start=1):
                c = ws.cell(row=row, column=col, value=valor)
                c.fill = suave
                c.border = BORDE
                c.font = Font(size=10, bold=(col == 2))
                c.alignment = Alignment(
                    horizontal="center" if col == 1 else "left",
                    vertical="top",
                    wrap_text=(col >= 2))
            ws.row_dimensions[row].height = alto_fila(valores[1:], anchos[1:])
            row += 1

        conteo = {}
        for f in pais["filas"]:
            conteo[f["tipo"]] = conteo.get(f["tipo"], 0) + 1
        detalle = " · ".join(f"{n} {t.lower()}" for t, n in conteo.items())
        fila_titulo(ws, row,
                    f"Subtotal {pais['code']}: {len(pais['filas'])} objetos  —  {detalle}",
                    pais["light"], size=9, height=17)
        c = ws.cell(row=row, column=1)
        c.font = Font(bold=True, size=9, color=pais["strong"])
        row += 2  # deja una fila en blanco entre bloques

    ws.print_title_rows = "1:3"
    return ws


# --------------------------------------------------------------------------
# Hoja 2: Resumen
# --------------------------------------------------------------------------


def hoja_resumen(wb):
    ws = wb.create_sheet("Resumen")
    anchos = [26, 13, 13, 11, 11, 12, 15, 9]
    for i, w in enumerate(anchos, start=1):
        ws.column_dimensions[get_column_letter(i)].width = w
    ws.sheet_view.showGridLines = False

    fila_titulo(ws, 1, "FCDVT-288 · Resumen de objetos por país y tipo", NEGRO,
                ncols=8, size=14, height=28)

    tipos = ["INSERCIÓN", "SECUENCIA", "TABLA", "ÍNDICE", "PACKAGE", "GRANT/SINÓNIMO"]
    encabezados = ["País", "Menú (INSERT)", "Secuencia", "Tabla", "Índice",
                   "Package", "Grant/Sinónimo", "Total"]
    for col, texto in enumerate(encabezados, start=1):
        c = ws.cell(row=3, column=col, value=texto)
        c.font = Font(bold=True, size=10, color="FFFFFF")
        c.fill = fill(GRIS)
        c.border = BORDE
        c.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
    ws.row_dimensions[3].height = 30

    row = 4
    totales = [0] * len(tipos)
    for pais in PAISES:
        conteo = [sum(1 for f in pais["filas"] if f["tipo"] == t) for t in tipos]
        for i, v in enumerate(conteo):
            totales[i] += v
        ws.cell(row=row, column=1,
                value=f"{pais['code']} · {pais['nombre']}")
        for col, v in enumerate(conteo, start=2):
            ws.cell(row=row, column=col, value=v)
        ws.cell(row=row, column=8, value=sum(conteo))
        for col in range(1, 9):
            c = ws.cell(row=row, column=col)
            c.fill = fill(pais["light"])
            c.border = BORDE
            c.font = Font(size=10, bold=(col in (1, 8)),
                          color=pais["strong"] if col == 1 else "000000")
            c.alignment = Alignment(
                horizontal="left" if col == 1 else "center", vertical="center")
        ws.row_dimensions[row].height = 18
        row += 1

    ws.cell(row=row, column=1, value="TOTAL")
    for col, v in enumerate(totales, start=2):
        ws.cell(row=row, column=col, value=v)
    ws.cell(row=row, column=8, value=sum(totales))
    for col in range(1, 9):
        c = ws.cell(row=row, column=col)
        c.fill = fill(GRIS)
        c.border = BORDE
        c.font = Font(size=10, bold=True, color="FFFFFF")
        c.alignment = Alignment(
            horizontal="left" if col == 1 else "center", vertical="center")
    ws.row_dimensions[row].height = 18

    row += 3
    fila_titulo(ws, row, "Checklist de despliegue a producción", NEGRO,
                ncols=8, size=12, height=22)
    row += 1
    cabecera = [("Ítem", 1), ("Detalle", 2), ("¿Dónde aplica?", 8)]
    for texto, col in cabecera:
        c = ws.cell(row=row, column=col, value=texto)
        c.font = Font(bold=True, size=10, color="FFFFFF")
        c.fill = fill(GRIS)
        c.border = BORDE
        c.alignment = Alignment(horizontal="left", vertical="center", indent=1)
    ws.merge_cells(start_row=row, start_column=2, end_row=row, end_column=7)
    for col in range(1, 9):
        ws.cell(row=row, column=col).fill = fill(GRIS)
        ws.cell(row=row, column=col).border = BORDE
    ws.row_dimensions[row].height = 18

    for item, detalle, aplica in CHECKLIST:
        row += 1
        ws.cell(row=row, column=1, value=item)
        ws.cell(row=row, column=2, value=detalle)
        ws.cell(row=row, column=8, value=aplica)
        ws.merge_cells(start_row=row, start_column=2, end_row=row, end_column=7)
        for col in range(1, 9):
            c = ws.cell(row=row, column=col)
            c.border = BORDE
            c.font = Font(size=10, bold=(col == 1))
            c.alignment = Alignment(horizontal="left", vertical="top",
                                    wrap_text=True, indent=1)
        ws.cell(row=row, column=8).alignment = Alignment(
            horizontal="center", vertical="top", wrap_text=True)
        # el detalle va fusionado B:G (75 caracteres de ancho)
        ws.row_dimensions[row].height = max(30, alto_fila([item, detalle, aplica],
                                                          [26, 71, 9]))

    row += 2
    nota = ("Nota: los permisos de menú (460/461/462/463) solo se instalan en "
            "cada base cuando ahí ya corre el exe con la rama correspondiente; "
            "de lo contrario SubBuscarOpcionMenu corta la carga de los permisos "
            "siguientes del perfil.")
    ws.merge_cells(start_row=row, start_column=1, end_row=row, end_column=8)
    c = ws.cell(row=row, column=1, value=nota)
    c.font = Font(size=9, italic=True, color="7F0000")
    c.alignment = Alignment(horizontal="left", vertical="top", wrap_text=True,
                            indent=1)
    ws.row_dimensions[row].height = 44
    return ws


# --------------------------------------------------------------------------
# Hoja 3: Prerequisitos
# --------------------------------------------------------------------------


def hoja_prerequisitos(wb):
    ws = wb.create_sheet("Prerequisitos")
    anchos = [12, 28, 78, 14]
    for i, w in enumerate(anchos, start=1):
        ws.column_dimensions[get_column_letter(i)].width = w
    ws.sheet_view.showGridLines = False

    fila_titulo(ws, 1, "Objetos que NO se crean y deben existir en la base",
                NEGRO, ncols=4, size=14, height=28)
    fila_titulo(ws, 2,
                "Dependencias de los packages de carga y exportación (ya existen "
                "en producción; el inventario no las crea).",
                GRIS, ncols=4, size=10, height=18)

    encabezados = ["País", "Objeto existente", "Se usa en", "¿Se crea?"]
    for col, texto in enumerate(encabezados, start=1):
        c = ws.cell(row=3, column=col, value=texto)
        c.font = Font(bold=True, size=10, color="FFFFFF")
        c.fill = fill(GRIS)
        c.border = BORDE
        c.alignment = Alignment(horizontal="center", vertical="center",
                                wrap_text=True)
    ws.row_dimensions[3].height = 20

    row = 4
    for pais in PAISES:
        for objeto, uso in PREREQ[pais["code"]]:
            valores = [pais["code"], objeto, uso, "No"]
            for col, valor in enumerate(valores, start=1):
                c = ws.cell(row=row, column=col, value=valor)
                c.fill = fill(pais["light"])
                c.border = BORDE
                c.font = Font(size=10, bold=(col in (1, 2)),
                              color=pais["strong"] if col == 1 else "000000")
                c.alignment = Alignment(
                    horizontal="center" if col in (1, 4) else "left",
                    vertical="top", wrap_text=True)
            ws.row_dimensions[row].height = alto_fila(valores, anchos)
            row += 1

    row += 1
    notas = [
        "VTA_SFCLCARGA_YZ_DETM no se lista: la eliminó 07_migra_det_ancha.sql "
        "(FCDVT-10) y en una instalación limpia no se crea.",
        "PKG_F8_CARGA_MASIVA_YZ, PKG_F8_GRABA_MASIVA_YZ y PKG_F8_EXPORTA_MASIVA_YZ "
        "(sin sufijo de país) son la versión vieja: 00_renombra_faco.sql los dropea "
        "si existen. No se reinstalan.",
        "Los triggers TRG_VTA_ZZZ_I (CHI), TRG_VTA_SFCLZZZ_I (SFCL) y "
        "TRG_VTA_FACOZZZ_I (FACO) no los crea ningún script de estos tickets: si "
        "faltan no dan error, pero dejan campos o movimientos sin calcular.",
        "PROD es instalación limpia: 00_renombra_faco.sql, 07_migra_det_ancha.sql y "
        "07_migra_det_92a84.sql (CHI v1→v2) no se ejecutan.",
        "Las homologaciones de FCDVT-1 (00_homologa_paint_z.sql, "
        "00_homologa_zzz.sql) son solo para desarrollo/test; nunca en PROD.",
    ]
    for texto in notas:
        ws.merge_cells(start_row=row, start_column=1, end_row=row, end_column=4)
        c = ws.cell(row=row, column=1, value="• " + texto)
        c.font = Font(size=9, italic=True, color="404040")
        c.alignment = Alignment(horizontal="left", vertical="top",
                                wrap_text=True, indent=1)
        ws.row_dimensions[row].height = 30
        row += 1
    return ws


# --------------------------------------------------------------------------
# Main
# --------------------------------------------------------------------------


def main():
    verificar()

    wb = Workbook()
    hoja_inventario(wb)
    hoja_resumen(wb)
    hoja_prerequisitos(wb)
    wb.properties.title = "FCDVT-288 - Inventario de objetos por país"
    wb.properties.creator = "xintec-nruz"
    wb.save(OUT)

    # Relectura de control
    check = load_workbook(OUT)
    print(f"\nGenerado: {OUT}")
    print(f"Hojas: {', '.join(check.sheetnames)}")
    inv = check["Inventario"]
    total = sum(1 for pais in PAISES for _ in pais["filas"])
    print(f"Inventario: {inv.max_row} filas escritas, {total} objetos en {len(PAISES)} bloques")
    for pais in PAISES:
        print(f"  {pais['code']:<5} {pais['nombre']:<20} {len(pais['filas'])} objetos")
    print(f"Prerequisitos: {sum(len(v) for v in PREREQ.values())} objetos existentes")


if __name__ == "__main__":
    main()
