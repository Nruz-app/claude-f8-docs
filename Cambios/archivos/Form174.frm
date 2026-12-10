VERSION 5.00
Object = "{5E9E78A0-531B-11CF-91F6-C2863C385E30}#1.0#0"; "MSFLXGRD.OCX"
Object = "{F9043C88-F6F2-101A-A3C9-08002B2F49FB}#1.2#0"; "COMDLG32.OCX"
Begin VB.Form Form174 
   BackColor       =   &H00E0E0E0&
   Caption         =   " Ingreso de Cierres de Terminal Y Masivo"
   ClientHeight    =   9015
   ClientLeft      =   2055
   ClientTop       =   1410
   ClientWidth     =   11565
   LinkTopic       =   "Form71"
   MaxButton       =   0   'False
   ScaleHeight     =   9015
   ScaleWidth      =   11565
   StartUpPosition =   2  'CenterScreen
   Visible         =   0   'False
   Begin VB.PictureBox Picture1 
      Appearance      =   0  'Flat
      BackColor       =   &H00C0C0C0&
      BorderStyle     =   0  'None
      ForeColor       =   &H80000008&
      Height          =   570
      Left            =   10200
      Picture         =   "Form174.frx":0000
      ScaleHeight     =   570
      ScaleWidth      =   3135
      TabIndex        =   0
      Top             =   0
      Width           =   3135
   End
   Begin VB.CommandButton Command4 
      BackColor       =   &H00A4E8CB&
      Caption         =   "&Cargar"
      Height          =   375
      Left            =   7950
      MaskColor       =   &H00000080&
      Style           =   1  'Graphical
      TabIndex        =   10
      Top             =   2040
      Width           =   1695
   End
   Begin VB.CommandButton Command2 
      BackColor       =   &H00A4E8CB&
      Caption         =   "&Exportar Excel"
      Height          =   375
      Left            =   480
      MaskColor       =   &H00000080&
      Style           =   1  'Graphical
      TabIndex        =   8
      Top             =   8160
      Width           =   1695
   End
   Begin VB.CommandButton Command3 
      BackColor       =   &H00A4E8CB&
      Caption         =   "&Salir"
      Height          =   375
      Left            =   9585
      MaskColor       =   &H00000080&
      Style           =   1  'Graphical
      TabIndex        =   5
      Top             =   8160
      Width           =   1500
   End
   Begin VB.CommandButton Command1 
      BackColor       =   &H00A4E8CB&
      Caption         =   "&Buscar"
      Height          =   375
      Left            =   7950
      MaskColor       =   &H00000080&
      Style           =   1  'Graphical
      TabIndex        =   3
      Top             =   1440
      Width           =   1695
   End
   Begin VB.Frame Frame1 
      BackColor       =   &H00E0E0E0&
      Height          =   2055
      Left            =   480
      TabIndex        =   4
      Top             =   960
      Width           =   10605
      Begin VB.TextBox NombreArchivo 
         Height          =   285
         Left            =   1920
         TabIndex        =   9
         Top             =   480
         Width           =   3135
      End
      Begin VB.Label Label3 
         BackColor       =   &H00E0E0E0&
         Caption         =   "Archivo"
         BeginProperty Font 
            Name            =   "MS Sans Serif"
            Size            =   8.25
            Charset         =   0
            Weight          =   700
            Underline       =   0   'False
            Italic          =   0   'False
            Strikethrough   =   0   'False
         EndProperty
         ForeColor       =   &H00000080&
         Height          =   255
         Index           =   2
         Left            =   720
         TabIndex        =   7
         Top             =   480
         Width           =   1095
      End
      Begin VB.Label lblLoad 
         Alignment       =   2  'Center
         BackColor       =   &H80000018&
         BorderStyle     =   1  'Fixed Single
         Caption         =   "Cargando Espere por Favor ..."
         BeginProperty Font 
            Name            =   "MS Sans Serif"
            Size            =   8.25
            Charset         =   0
            Weight          =   700
            Underline       =   0   'False
            Italic          =   0   'False
            Strikethrough   =   0   'False
         EndProperty
         ForeColor       =   &H00000080&
         Height          =   255
         Left            =   600
         TabIndex        =   6
         Top             =   1080
         Visible         =   0   'False
         Width           =   4455
      End
   End
   Begin MSFlexGridLib.MSFlexGrid Grid1 
      Height          =   4600
      Left            =   480
      TabIndex        =   11
      Top             =   3120
      Width           =   10605
      _ExtentX        =   18706
      _ExtentY        =   8123
      _Version        =   393216
      Cols            =   4
      FixedCols       =   0
      BackColor       =   16119285
      ForeColor       =   128
      BackColorFixed  =   10807499
      ForeColorFixed  =   3560496
      BackColorSel    =   13692411
      ForeColorSel    =   128
      BackColorBkg    =   15132904
      BeginProperty Font {0BE35203-8F91-11CE-9DE3-00AA004BB851} 
         Name            =   "MS Sans Serif"
         Size            =   8.25
         Charset         =   0
         Weight          =   700
         Underline       =   0   'False
         Italic          =   0   'False
         Strikethrough   =   0   'False
      EndProperty
   End
   Begin MSComDlg.CommonDialog CmDlog 
      Left            =   9600
      Top             =   6240
      _ExtentX        =   847
      _ExtentY        =   847
      _Version        =   393216
   End
   Begin VB.Label Label10 
      BackColor       =   &H00C0C0C0&
      Height          =   1245
      Left            =   13320
      TabIndex        =   2
      Top             =   -240
      Width           =   1065
   End
   Begin VB.Label Label11 
      BackColor       =   &H00C0C0C0&
      Height          =   9585
      Left            =   13920
      TabIndex        =   1
      Top             =   0
      Width           =   615
   End
   Begin VB.Image Image1 
      Height          =   810
      Left            =   1620
      Picture         =   "Form174.frx":1644
      Top             =   -210
      Width           =   13590
   End
   Begin VB.Image Image2 
      Height          =   1830
      Left            =   -150
      Picture         =   "Form174.frx":171C
      Top             =   -1230
      Width           =   4665
   End
End
Attribute VB_Name = "Form174"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'---INI---- xintec-nruz 20-10-2026 FCDVT-14: carga masiva de cierres Y (FACO) ----
Private mArchivoCsv As String   'ruta del CSV elegido; la usara el boton de carga
Private mCarga As Double        'xintec-nruz 30-10-2026 FCDVT-14: carga de PKG_F8_CARGA_MASIVA_YZ_FACO (la usara Cargar)

Private Sub Form_Load()
    NombreArchivo.Text = ""
    NombreArchivo.Locked = True          'solo se llena con Buscar
    lblLoad.Visible = False
    mArchivoCsv = ""
    Call LimpiaGrilla      'xintec-nruz 22-10-2026 FCDVT-14: encabezados de la grilla del CSV
    Command4.Enabled = False   'xintec-nruz 04-11-2026 FCDVT-14: Cargar se habilita despues de un Buscar con grupos CARGADO
End Sub

'Boton Buscar: selecciona el archivo CSV y muestra la ruta en NombreArchivo
Private Sub Command1_Click()
    Dim nomFile As String
    On Error GoTo cancelado
    CmDlog.CancelError = True
    'CmDlog.DialogTitle = "Seleccione el archivo CSV de cierres Y"
    'xintec-nruz 02-11-2026 FCDVT-14: el archivo trae Y y Z (antes "cierres Y")
    CmDlog.DialogTitle = "Seleccione el archivo CSV de cierres Y y Z"
    CmDlog.Filter = "Archivos CSV (*.csv)|*.csv"
    CmDlog.FilterIndex = 1
    CmDlog.Flags = cdlOFNFileMustExist Or cdlOFNHideReadOnly Or cdlOFNPathMustExist
    CmDlog.filename = ""
    CmDlog.ShowOpen
    nomFile = Trim(CmDlog.filename)
    On Error GoTo 0

    If nomFile = "" Then
        MsgBox "Debe seleccionar un archivo", vbCritical + vbDefaultButton1, Me.Caption
        Exit Sub
    End If
    If LCase(Right(nomFile, 4)) <> ".csv" Then
        MsgBox "El archivo debe tener extension .csv", vbExclamation, Me.Caption
        Exit Sub
    End If

    mArchivoCsv = nomFile
    NombreArchivo.Text = nomFile
    NombreArchivo.ToolTipText = nomFile
    '---INI---- xintec-nruz 22-10-2026 FCDVT-14: muestra en la grilla los registros del archivo ----
    Call LimpiaGrilla
    'xintec-nruz 02-11-2026 FCDVT-14: CargaGrillaCsv valida el archivo con PKG_F8_CARGA_MASIVA_YZ_FACO y muestra el resumen
    Call CargaGrillaCsv(nomFile)
    '---FIN----
    Exit Sub
cancelado:
    'Cancelar en el dialogo (cdlCancel = 32755): se mantiene la seleccion anterior
    If Err.Number <> cdlCancel Then
        MsgBox "Error al seleccionar el archivo: " & Err.Description, vbCritical, Me.Caption
    End If
End Sub

'Encabezado del CSV de carga masiva de Y FACO (54 columnas, docs/FCDVT-14/FORMATO_CARGA_Y_FACO.md seccion 3).
'xintec-nruz 30-10-2026 FCDVT-14: 56 columnas, con TIPO (Y/Z) y TIPO_CARGA despues de CONT_REPOSICION (antes 54).
'Debe ser igual a PKG_F8_CARGA_MASIVA_YZ_FACO.c_encabezado.
'Lo usa Exportar Excel y lo usara Cargar para validar el archivo.
Private Function EncabezadoCsvY() As String
    Dim s As String
    'xintec-nruz 11-11-2026 FCDVT-10: en Tottus (SFCL) el encabezado sale de VTA_PAINT_Z (PKG_F8_CARGA_MASIVA_YZ_SFCL.fn_encabezado)
    '---INI---- xintec-nruz 23-11-2026 FCDVT-1: Chile (solo Z) el encabezado sale de VTA_PAINT_Z ----
    If Flg_Pais$ = "CHI" Or Flg_Pais$ = "" Or Flg_Pais$ = "SFCL" Then
        EncabezadoCsvY = EncabezadoBase()
        Exit Function
    End If
    '---FIN----
    's = "FECHA;LOCAL;TERMINAL;NRO_Y;HORA;SECUENCIA;NUM_BOLETA;VENDEDOR;CONT_REPOSICION"
    s = "FECHA;LOCAL;TERMINAL;NRO_Y;HORA;SECUENCIA;NUM_BOLETA;VENDEDOR;CONT_REPOSICION;TIPO;TIPO_CARGA"
    s = s & ";VTA_MONTOBOL;VTA_MONTONCR;VTA_MONTOFAC;REC_MEFECTIVO;REC_MRECAUDAEFEC;REC_MCHKDIA"
    s = s & ";REC_MCHKFECHA;REC_MTARJ;REC_MSODIMAC;REC_MCMR;REC_MTREGALO;REC_MTOTCONVENIO"
    s = s & ";REC_MTRASPASOTDE;REC_MRENUEVA;REC_MTOTFACXCOB;REC_MDOTACIONES;REC_MRETIROS;REC_MABONOCMR"
    s = s & ";REC_MAVANCECMR;REC_MTOTPREPRENUEVA;REC_MTRANSFERENCIA;REC_MREVERSATRANS;REC_MRETIROTRANS;REC_MATRFEFEC"
    s = s & ";REC_MATRFCHK;REC_MATRFCMR;REC_MATRFDEB;REC_MATRFCRE;REC_MREVATOTTRF;REC_MREVATRFEFEC"
    s = s & ";REC_MREVATRFCMR;REC_MABONOTDE;REC_MTDE;REC_MSELLOSVRD;REC_MTOTRECAUDA;REC_MTOTREVRECAUDA"
    s = s & ";REC_MCANJEPUNTOS;REC_MREVCANJEPUNTOS;REC_MTOTSIF;REC_MRECTERCERO;REC_MDEVTERCERO;REC_MQUICKPAYCMR"
    s = s & ";REC_MQUICKPAYBCO;REC_ECOMPAY;REC_MPAGOPUNTOS"
    EncabezadoCsvY = s
End Function


'---INI---- xintec-nruz 03-11-2026 FCDVT-14: Exportar Excel genera una plantilla .xlsx con formato (antes CSV, comentado arriba) ----
'Hoja Carga: encabezado de 56 columnas (EncabezadoCsvY) con la glosa en un comentario, FECHA y HORA como texto,
'numeros enteros validados y listas en TIPO / TIPO_CARGA. Hoja Instrucciones con los pasos y un ejemplo. Hoja Listas oculta.
'El usuario completa Carga y la guarda como "CSV (delimitado por comas)" para elegirla en Buscar (Buscar no cambia).
'Constantes de Excel (enlace tardio): xlValidateInputOnly = 0, xlValidateWholeNumber = 1, xlValidateList = 3,
'xlValidAlertStop = 1, xlBetween = 1, xlSheetHidden = 0, xlOpenXMLWorkbook = 51
Private Sub Command2_Click()
    Dim ruta As String, i As Integer, r As Integer
    Dim xlApp As Object, xlBook As Object, xlHoja As Object, xlInst As Object, xlLis As Object
    Dim vCols() As String, vFila() As String, vFecha As String, vTexto() As String
    On Error GoTo cancelado
    CmDlog.CancelError = True
    CmDlog.DialogTitle = "Guardar plantilla Excel de carga masiva de Y y Z"
    CmDlog.Filter = "Libro de Excel (*.xlsx)|*.xlsx"
    CmDlog.FilterIndex = 1
    CmDlog.DefaultExt = "xlsx"
    CmDlog.Flags = cdlOFNOverwritePrompt Or cdlOFNHideReadOnly Or cdlOFNPathMustExist
    'xintec-nruz 11-11-2026 FCDVT-10: nombre con el prefijo del pais (antes plantilla_carga_YZ_FACO.xlsx fijo)
    'CmDlog.filename = "plantilla_carga_YZ_FACO.xlsx"
    'xintec-nruz 10-12-2026 FCDVT-285: Chile (solo Z) plantilla_carga_Z_CHI.xlsx (antes plantilla_carga_YZ_.xlsx, con el prefijo vacio)
    'CmDlog.filename = "plantilla_carga_YZ_" & PrefijoCargaYZ() & ".xlsx"
    If Flg_Pais$ = "CHI" Or Flg_Pais$ = "" Then
        CmDlog.filename = "plantilla_carga_Z_CHI.xlsx"
    Else
        CmDlog.filename = "plantilla_carga_YZ_" & PrefijoCargaYZ() & ".xlsx"
    End If
    CmDlog.ShowSave
    ruta = Trim(CmDlog.filename)
    On Error GoTo errExcel
    If ruta = "" Then Exit Sub
    If LCase(Right(ruta, 5)) <> ".xlsx" Then ruta = ruta & ".xlsx"

    Screen.MousePointer = vbHourglass
    vCols = Split(EncabezadoCsvY(), ";")
    'xintec-nruz 11-11-2026 FCDVT-10: sin encabezado (Tottus: no se pudo leer de la base) no se genera la plantilla;
    'vUltCol = ultima columna de la hoja Carga (FACO: BD, 56 columnas; Tottus: segun VTA_PAINT_Z)
    Dim vUltCol As String
    If UBound(vCols) < 11 Then
        Screen.MousePointer = vbDefault
        Exit Sub
    End If
    vUltCol = ColumnaExcel(UBound(vCols) + 1)
    vFecha = Format(DateAdd("d", -1, CDate(LeeFechaServidor)), "dd-mm-yyyy")

    Set xlApp = CreateObject("Excel.Application")
    xlApp.DisplayAlerts = False
    Set xlBook = xlApp.Workbooks.Add
    Do While xlBook.Worksheets.Count < 3
        xlBook.Worksheets.Add , xlBook.Worksheets(xlBook.Worksheets.Count)
    Loop
    Do While xlBook.Worksheets.Count > 3
        xlBook.Worksheets(xlBook.Worksheets.Count).Delete
    Loop
    Set xlHoja = xlBook.Worksheets(1)
    Set xlInst = xlBook.Worksheets(2)
    Set xlLis = xlBook.Worksheets(3)
    xlHoja.Name = "Carga"
    xlInst.Name = "Instrucciones"
    xlLis.Name = "Listas"

    'Listas de TIPO y TIPO_CARGA (con nombre, para que la validacion funcione desde otra hoja)
    xlLis.Cells(1, 1).Value = "Y"
    xlLis.Cells(2, 1).Value = "Z"
    xlLis.Cells(1, 2).Value = "INGRESAR"
    xlBook.Names.Add "ListaTipo", "=Listas!$A$1:$A$2"
    'xintec-nruz 11-11-2026 FCDVT-10: Tottus (SFCL) tambien MODIFICAR (antes solo INGRESAR)
    'xlBook.Names.Add "ListaTipoCarga", "=Listas!$B$1:$B$1"
    'xintec-nruz 19-11-2026 FCDVT-10: reglas de Colombia, Tottus solo INGRESAR (antes If SFCL con MODIFICAR):
    'If Flg_Pais$ = "SFCL" Then
        'xlLis.Cells(2, 2).Value = "MODIFICAR"
        'xlBook.Names.Add "ListaTipoCarga", "=Listas!$B$1:$B$2"
    'Else
        'xlBook.Names.Add "ListaTipoCarga", "=Listas!$B$1:$B$1"
    'End If
    '---INI---- xintec-nruz 23-11-2026 FCDVT-1: Chile (solo Z) INGRESAR y MODIFICAR ----
    If Flg_Pais$ = "CHI" Or Flg_Pais$ = "" Then
        xlLis.Cells(2, 2).Value = "MODIFICAR"
        xlBook.Names.Add "ListaTipoCarga", "=Listas!$B$1:$B$2"
    Else
        xlBook.Names.Add "ListaTipoCarga", "=Listas!$B$1:$B$1"
    End If
    '---FIN----

    'Hoja Carga, fila 1: encabezado tecnico (no se cambia) con la glosa en un comentario
    For i = 0 To UBound(vCols)
        xlHoja.Cells(1, i + 1).Value = vCols(i)
        'xintec-nruz 11-11-2026 FCDVT-10: en Tottus (SFCL) la glosa de los montos sale de VTA_PAINT_Z
        'xlHoja.Cells(1, i + 1).AddComment GlosaColumnaCsv(i + 1)
        '---INI---- xintec-nruz 10-12-2026 FCDVT-285: Chile (solo Z) con glosas propias: identificacion con GlosaColumnaZ y montos con la glosa de VTA_PAINT_Z (antes las glosas de FACO, corridas 2 columnas porque Chile no tiene NRO_Y ni TIPO) ----
        'If Flg_Pais$ = "SFCL" And i >= 11 Then
        If Flg_Pais$ = "CHI" Or Flg_Pais$ = "" Then
            If i < 9 Then
                xlHoja.Cells(1, i + 1).AddComment GlosaColumnaZ(i + 1)
            Else
                xlHoja.Cells(1, i + 1).AddComment GlosaPaintZ(vCols(i)) & ". Monto entero, sin separador de miles. INGRESAR: vacio = 0. MODIFICAR: vacio = no cambia."
            End If
        ElseIf Flg_Pais$ = "SFCL" And i >= 11 Then
        '---FIN----
        'xintec-nruz 19-11-2026 FCDVT-10: reglas de Colombia, vacï¿½o = 0 (antes INGRESAR: vacï¿½o = 0. MODIFICAR: vacï¿½o = no cambia.)
            'xlHoja.Cells(1, i + 1).AddComment GlosaPaintZ(vCols(i)) & ". Monto entero, sin separador de miles. INGRESAR: vacï¿½o = 0. MODIFICAR: vacï¿½o = no cambia."
            xlHoja.Cells(1, i + 1).AddComment GlosaPaintZ(vCols(i)) & ". Monto entero, sin separador de miles. Vacio = 0."
        Else
            xlHoja.Cells(1, i + 1).AddComment GlosaColumnaCsv(i + 1)
        End If
    Next i
    'xintec-nruz 11-11-2026 FCDVT-10: hasta la ultima columna del pais (antes A1:BD1 fijo)
    'With xlHoja.Range("A1:BD1")
    With xlHoja.Range("A1:" & vUltCol & "1")
        .Font.Bold = True
        .Font.Color = 3560496
        .Interior.Color = 10807499          'mismo fondo que el encabezado de la grilla
    End With

    '---INI---- xintec-nruz 10-12-2026 FCDVT-285: columnas de Chile (solo Z, sin NRO_Y ni TIPO): HORA en D y enteros en B:C, E:H y J en adelante ----
    '(antes las de FACO tambien en Chile: HORA en E y enteros en B:D, F:I y L en adelante; Excel rechazaba la HORA "18:05" de Chile)
    Dim vColHora As String, vEnteros(2) As String
    If Flg_Pais$ = "CHI" Or Flg_Pais$ = "" Then
        vColHora = "D"
        vEnteros(0) = "B2:C2000"
        vEnteros(1) = "E2:H2000"
        vEnteros(2) = "J2:" & vUltCol & "2000"
    Else
        vColHora = "E"
        vEnteros(0) = "B2:D2000"
        vEnteros(1) = "F2:I2000"
        vEnteros(2) = "L2:" & vUltCol & "2000"
    End If
    '---FIN----
    'Filas 2 a 2000: FECHA y HORA como texto
    xlHoja.Range("A2:A2000").NumberFormat = "@"
    'xintec-nruz 10-12-2026 FCDVT-285: columna de HORA del pais (antes E fija)
    'xlHoja.Range("E2:E2000").NumberFormat = "@"
    xlHoja.Range(vColHora & "2:" & vColHora & "2000").NumberFormat = "@"
    With xlHoja.Range("A2:A2000").Validation
        .Delete
        .Add 0
        .InputTitle = "FECHA"
        .InputMessage = "dd-mm-yyyy, anterior a hoy (ej. " & vFecha & ")"
    End With
    'xintec-nruz 10-12-2026 FCDVT-285: columna de HORA del pais (antes E fija)
    'With xlHoja.Range("E2:E2000").Validation
    With xlHoja.Range(vColHora & "2:" & vColHora & "2000").Validation
        .Delete
        .Add 0
        .InputTitle = "HORA"
        .InputMessage = "HH:MM, 24 horas (ej. 18:05)"
    End With

    'Identificacion numerica y montos: solo enteros
    For r = 1 To 3
        'xintec-nruz 11-11-2026 FCDVT-10: montos hasta la ultima columna del pais (antes L2:BD2000 fijo)
        'With xlHoja.Range(Choose(r, "B2:D2000", "F2:I2000", "L2:BD2000")).Validation
        'xintec-nruz 10-12-2026 FCDVT-285: rangos de enteros del pais (antes los de FACO tambien en Chile)
        'With xlHoja.Range(Choose(r, "B2:D2000", "F2:I2000", "L2:" & vUltCol & "2000")).Validation
        With xlHoja.Range(vEnteros(r - 1)).Validation
            .Delete
            .Add 1, 1, 1, "-999999999999", "999999999999"
            .ErrorTitle = "Solo numeros enteros"
            .ErrorMessage = "Ingrese un numero entero, sin decimales ni separador de miles (negativos con -)."
        End With
    Next r

    'TIPO y TIPO_CARGA: listas
    '---INI---- xintec-nruz 23-11-2026 FCDVT-1: Chile (solo Z) no tiene TIPO; TIPO_CARGA en columna I ----
    If Flg_Pais$ = "CHI" Or Flg_Pais$ = "" Then
        With xlHoja.Range("I2:I2000").Validation
            .Delete
            .Add 3, 1, 1, "=ListaTipoCarga"
            .ErrorTitle = "TIPO_CARGA"
            .ErrorMessage = "Debe ser INGRESAR o MODIFICAR."
        End With
    Else
    '---FIN----
        With xlHoja.Range("J2:J2000").Validation
            .Delete
            .Add 3, 1, 1, "=ListaTipo"
            .ErrorTitle = "TIPO"
            .ErrorMessage = "Debe ser Y (cierre Y) o Z (cierre Z del terminal y fecha)."
        End With
        With xlHoja.Range("K2:K2000").Validation
            .Delete
            .Add 3, 1, 1, "=ListaTipoCarga"
            .ErrorTitle = "TIPO_CARGA"
            'xintec-nruz 11-11-2026 FCDVT-10: Tottus (SFCL) tambien MODIFICAR (antes "Debe ser INGRESAR.")
            'xintec-nruz 19-11-2026 FCDVT-10: reglas de Colombia, solo INGRESAR (antes en SFCL "Debe ser INGRESAR o MODIFICAR.")
            '.ErrorMessage = IIf(Flg_Pais$ = "SFCL", "Debe ser INGRESAR o MODIFICAR.", "Debe ser INGRESAR.")
            .ErrorMessage = "Debe ser INGRESAR."
        End With
    '---INI---- xintec-nruz 23-11-2026 FCDVT-1 ----
    End If
    '---FIN----
    'xintec-nruz 11-11-2026 FCDVT-10: hasta la ultima columna del pais (antes A1:BD1 fijo)
    'xlHoja.Range("A1:BD1").EntireColumn.AutoFit
    xlHoja.Range("A1:" & vUltCol & "1").EntireColumn.AutoFit

    'Hoja Instrucciones
    ReDim vTexto(12)
    vTexto(0) = "Plantilla de carga masiva de cierres Y y Z (FACO) - Ingreso del YYY Masivo"
    vTexto(1) = ""
    vTexto(2) = "1. Complete la hoja Carga desde la fila 2: una fila por cada cierre Y y una fila Z por cada terminal y fecha."
    vTexto(3) = "2. El total de la Z (BOLETAS + N.CREDITO + FACTURA) debe ser igual a la suma de los totales de sus Y."
    vTexto(4) = "3. FECHA (dd-mm-yyyy, anterior a hoy) y HORA (HH:MM) ya tienen formato de texto: escribalas tal cual."
    vTexto(5) = "4. Numeros y montos: enteros, sin decimales ni separador de miles; negativos con el signo menos. Vacio = 0."
    vTexto(6) = "5. TIPO (Y o Z) y TIPO_CARGA (INGRESAR) se eligen de la lista. En la fila Z, NRO_Y va vacio."
    vTexto(7) = "6. Pase el mouse sobre cada encabezado de la hoja Carga para ver que dato va."
    vTexto(8) = "7. No cambie ni mueva los encabezados de la fila 1 y no agregue columnas."
    vTexto(9) = "8. Para cargar: con la hoja Carga activa, Archivo > Guardar como > ""CSV (delimitado por comas) (*.csv)"". Acepte el aviso de que solo se guarda la hoja activa."
    vTexto(10) = "9. En F8 > boton Y > Ingreso del YYY Masivo > Buscar, elija ese archivo .csv."
    vTexto(11) = ""
    vTexto(12) = "Ejemplo (no se carga; solo muestra como se llena un terminal y fecha con su Z y dos Y):"
    'xintec-nruz 11-11-2026 FCDVT-10: textos de Tottus (SFCL): cuadratura con N.DEBITO y GUIA, Y1 automatica y MODIFICAR
    If Flg_Pais$ = "SFCL" Then
        vTexto(0) = "Plantilla de carga masiva de cierres Y y Z (Tottus Chile) - Ingreso del YYY Masivo"
        'xintec-nruz 19-11-2026 FCDVT-10: reglas de Colombia: 1 Z y al menos 1 Y, Z = suma de las Y, solo INGRESAR (antes Y1 automatica y MODIFICAR)
        'vTexto(3) = "2. INGRESAR: el total de venta de la Z (BOLETAS + N.CREDITO + FACTURA + N.DEBITO + GUIA FACTURABLES) debe ser igual a la suma de sus Y. Una Z sin Y crea la Y1 automatica (copia de la Z)."
        'vTexto(5) = "4. Nï¿½meros y montos: enteros, sin decimales ni separador de miles; negativos con el signo menos. INGRESAR: vacï¿½o = 0. MODIFICAR: vacï¿½o = no cambia."
        'vTexto(6) = "5. TIPO (Y o Z) y TIPO_CARGA (INGRESAR o MODIFICAR) se eligen de la lista. En la fila Z, NRO_Y va vacï¿½o. MODIFICAR cambia solo los montos informados de una Z o Y (con su NRO_Y) que ya existe."
        vTexto(3) = "2. Cada terminal y fecha lleva 1 Z y al menos 1 Y. El total de la Z (BOLETAS + N.CREDITO + FACTURA + N.DEBITO + GUIA FACTURABLES) debe ser igual a la suma de los totales de sus Y."
    End If
    '---INI---- xintec-nruz 10-12-2026 FCDVT-285: textos de Chile (solo Z, INGRESAR o MODIFICAR, sin TIPO ni NRO_Y) (antes los de FACO) ----
    If Flg_Pais$ = "CHI" Or Flg_Pais$ = "" Then
        vTexto(0) = "Plantilla de carga masiva de cierres Z (Falabella Chile) - Ingreso Z Masivo"
        vTexto(2) = "1. Complete la hoja Carga desde la fila 2: una fila por cada cierre Z (terminal y fecha). Chile no lleva cierres Y."
        vTexto(3) = "2. Los totales (EFECTIVO, TOTAL TARJETAS, RECAUDACION y otros) no van en el archivo: los calcula F8. Al Buscar se valida la cuadratura de cada Z."
        vTexto(5) = "4. Numeros y montos: enteros, sin decimales ni separador de miles; negativos con el signo menos. INGRESAR: vacio = 0. MODIFICAR: vacio = no cambia."
        vTexto(6) = "5. TIPO_CARGA se elige de la lista: INGRESAR (crea o reemplaza la Z) o MODIFICAR (cambia solo los montos informados de una Z que ya existe). No hay columnas TIPO ni NRO_Y."
        vTexto(10) = "9. En F8 > boton Z > Ingreso Z Masivo > Buscar, elija ese archivo .csv."
        vTexto(12) = "Ejemplo (no se carga; solo muestra las primeras columnas de tres cierres Z de un local y fecha):"
    End If
    '---FIN----
    For i = 0 To 12
        xlInst.Cells(i + 1, 1).Value = vTexto(i)
    Next i
    xlInst.Cells(1, 1).Font.Bold = True
    xlInst.Range("A14:O17").NumberFormat = "@"
    For r = 0 To 3
        'xintec-nruz 11-11-2026 FCDVT-10: ejemplo de Tottus (SFCL) con sus columnas; FACO sigue con el ejemplo fijo
        If Flg_Pais$ = "SFCL" Then
            vFila = Split(EjemploSFCL(r, vCols, vFecha), ";")
        'xintec-nruz 10-12-2026 FCDVT-285: ejemplo de Chile con sus columnas (antes el de FACO, con NRO_Y y TIPO)
        ElseIf Flg_Pais$ = "CHI" Or Flg_Pais$ = "" Then
            vFila = Split(EjemploCHI(r, vCols, vFecha), ";")
        Else
        vFila = Split(Choose(r + 1, _
            "FECHA;LOCAL;TERMINAL;NRO_Y;HORA;SECUENCIA;NUM_BOLETA;VENDEDOR;CONT_REPOSICION;TIPO;TIPO_CARGA;VTA_MONTOBOL;VTA_MONTONCR;VTA_MONTOFAC;REC_MEFECTIVO", _
            vFecha & ";5;1;;21:00;102;5002;93343;2918;Z;INGRESAR;300000;0;0;300000", _
            vFecha & ";5;1;1;12:00;101;5001;93343;2918;Y;INGRESAR;100000;0;0;100000", _
            vFecha & ";5;1;2;18:00;102;5002;93343;2918;Y;INGRESAR;200000;0;0;200000"), ";")
        End If
        For i = 0 To UBound(vFila)
            xlInst.Cells(14 + r, i + 1).Value = vFila(i)
        Next i
    Next r
    xlInst.Range("A14:O14").Font.Bold = True
    xlInst.Range("A14:O14").Interior.Color = 10807499
    xlInst.Range("A14:O17").Columns.AutoFit

    'Listas oculta; se guarda con Carga activa
    xlLis.Visible = 0
    xlHoja.Activate
    xlHoja.Range("A2").Select
    'Inmoviliza la fila 1 y las columnas A:C; si Excel no da la ventana (oculto), se sigue sin inmovilizar
    On Error Resume Next
    xlApp.ActiveWindow.SplitRow = 1
    xlApp.ActiveWindow.SplitColumn = 3
    xlApp.ActiveWindow.FreezePanes = True
    Err.Clear
    On Error GoTo errExcel
    xlBook.SaveAs ruta, 51
    xlBook.Close False
    xlApp.Quit
    Set xlLis = Nothing
    Set xlInst = Nothing
    Set xlHoja = Nothing
    Set xlBook = Nothing
    Set xlApp = Nothing
    Screen.MousePointer = vbDefault

    If MsgBox("Plantilla guardada en:" & vbCrLf & ruta & vbCrLf & vbCrLf & _
              "Completela y guardela como como CSV (delimitado por comas) para cargarla con Buscar." & vbCrLf & vbCrLf & _
              "¿Desea abrirla en Excel?", vbQuestion + vbYesNo, Me.Caption) = vbYes Then
        Shell "explorer.exe """ & ruta & """", vbNormalFocus
    End If
    Exit Sub
cancelado:
    'Cancelar en el dialogo (cdlCancel): no se hace nada
    If Err.Number <> cdlCancel Then MsgBox "Error al elegir el archivo: " & Err.Description, vbCritical, Me.Caption
    Exit Sub
errExcel:
    Screen.MousePointer = vbDefault
    MsgBox "No se pudo generar la plantilla Excel: " & Err.Description, vbCritical, Me.Caption
    Resume limpiar
limpiar:
    On Error Resume Next
    If Not xlBook Is Nothing Then xlBook.Close False
    If Not xlApp Is Nothing Then xlApp.Quit
    Set xlLis = Nothing
    Set xlInst = Nothing
    Set xlHoja = Nothing
    Set xlBook = Nothing
    Set xlApp = Nothing
End Sub

'Texto del comentario de cada columna de la plantilla (glosa de Form19Y; docs/FCDVT-14/FORMATO_CARGA_Y_FACO.md seccion 3)
Private Function GlosaColumnaCsv(ByVal n As Integer) As String
    Dim s As String, vG() As String
    Select Case n
        Case 1: GlosaColumnaCsv = "FECHA. Obligatoria. dd-mm-yyyy, anterior a hoy."
        Case 2: GlosaColumnaCsv = "LOCAL. Obligatorio. Numero entero."
        Case 3: GlosaColumnaCsv = "TERMINAL. Obligatorio. Numero entero."
        Case 4: GlosaColumnaCsv = "N° DE CIERRE DE Y. Opcional: vacio = el siguiente numero. En la fila Z va vacio."
        Case 5: GlosaColumnaCsv = "HORA. Obligatoria. HH:MM (24 horas)."
        Case 6: GlosaColumnaCsv = "SECUENCIA. Obligatoria. Numero entero."
        Case 7: GlosaColumnaCsv = "N° BOLETA. Obligatorio. Numero entero."
        Case 8: GlosaColumnaCsv = "VENDEDOR. Obligatorio. Numero entero."
        Case 9: GlosaColumnaCsv = "CONT. REPOSICION. Obligatorio. Numero entero."
        Case 10: GlosaColumnaCsv = "TIPO. Y = cierre Y; Z = cierre Z del terminal y fecha (una sola)."
        'xintec-nruz 11-11-2026 FCDVT-10: Tottus (SFCL) tambien MODIFICAR (antes solo "TIPO_CARGA. INGRESAR.")
        'xintec-nruz 19-11-2026 FCDVT-10: reglas de Colombia, solo INGRESAR (antes en SFCL INGRESAR o MODIFICAR)
        'Case 11: GlosaColumnaCsv = IIf(Flg_Pais$ = "SFCL", "TIPO_CARGA. INGRESAR (reemplaza la Z y las Y del dï¿½a) o MODIFICAR (cambia solo los montos informados; la Y con su NRO_Y).", "TIPO_CARGA. INGRESAR.")
        Case 11: GlosaColumnaCsv = "TIPO_CARGA. INGRESAR."
        Case 12 To 56
            s = "BOLETAS|N.CREDITO (va en negativo)|FACTURA|EFECTIVO|EFECT.RECAUDACION|CHEQUES AL DIA|CHEQUE POSFECHADO"
            s = s & "|TARJETA CREDITO|TARJETA DEBITO|CMR|GIFT CARD|TARJETA EMPRESA / GIFT CARD EMPRESA|TDE|RENUEVA CMR"
            s = s & "|FACTURAS X COBRAR|DOTACIONES|RETIROS (va en negativo)|ABONO CMR|AVANCE CMR|PREPAGO RENUEVA"
            s = s & "|ENVIO DINERO NACIONAL|REV. TRANS. GIRO EFEC.|RETIRO DINERO NACIONAL|ACT. GIFT CARD > EFECTIVO"
            s = s & "|ACT. GIFT CARD > CHEQUE|ACT. GIFT CARD > CMR|ACT. GIFT CARD > TARJETA DEBITO|ACT. GIFT CARD > TARJETA CREDITO"
            s = s & "|REVERSA ACTIVACION|REVERSA ACTIVACION > EFECTIVO|REVERSA ACTIVACION > CMR|ABONO TDE|TRASPASO TDE"
            s = s & "|SELLOS VERDES|RECAUDACION|REVERSA RECAUDACION|CANJE DE PUNTOS|REV. CANJE DE PUNTOS|PAGO FACTURAS"
            s = s & "|REC. A TERCEROS|REV. REC. A TERCEROS|QUICKPAYCMR|QUICKPAYDEBITO|ECOMPAY|PUNTOS+PESOS"
            vG = Split(s, "|")
            GlosaColumnaCsv = vG(n - 12) & ". Monto entero, sin separador de miles. Vacio = 0."
        Case Else
            GlosaColumnaCsv = ""
    End Select
End Function
'---FIN----

'---INI---- xintec-nruz 30-10-2026 FCDVT-14: Buscar valida el CSV en la base (PKG_F8_CARGA_MASIVA_YZ_FACO) ----
'Cada linea del archivo se envia al package, que la separa, la valida y la guarda en
'VTA_FACOCARGA_YZ_DET (errores por fila y campo en VTA_FACOCARGA_YZ_LOG). Despues arma el
'resumen VTA_FACOCARGA_YZ_RES: una fila por fecha / local / terminal con la cantidad de Y,
'el monto total de las Y, el monto total de la Z y el estado (PENDIENTE / ERROR / PROCESADO).
'xintec-nruz 03-11-2026 FCDVT-14: PROCESADO pasa a CARGADO; tablas VTA_<pfx>CARGA_YZ_* del pais (package multipais).
'Monto total = TOTALES (BOLETAS + N.CREDITO + FACTURA). PROCESADO = 1 Z, al menos 1 Y, sin
'errores y total Z = suma total Y. Esta etapa no graba Y ni Z (eso lo hara Cargar).
'Columna 7 de la grilla (oculta): motivo del estado; se ve con doble clic.
Private Sub LimpiaGrilla()
    Dim i As Integer
    '---INI---- xintec-nruz 23-11-2026 FCDVT-1: Chile (solo Z) grilla de 6 columnas ----
    If Flg_Pais$ = "CHI" Or Flg_Pais$ = "" Then
        Grid1.Clear
        Grid1.Rows = 1
        Grid1.Cols = 6
        Grid1.TextMatrix(0, 0) = "Local"
        Grid1.TextMatrix(0, 1) = "Terminal"
        Grid1.TextMatrix(0, 2) = "Fecha"
        Grid1.TextMatrix(0, 3) = "Monto Total Z"
        Grid1.TextMatrix(0, 4) = "Estado"
        Grid1.TextMatrix(0, 5) = "Motivo"
        Grid1.ColWidth(0) = 800
        Grid1.ColWidth(1) = 900
        Grid1.ColWidth(2) = 1200
        Grid1.ColWidth(3) = 1700
        Grid1.ColWidth(4) = 1400
        Grid1.ColWidth(5) = 0               'motivo: oculto, se muestra con doble clic
        For i = 0 To 5
            Grid1.FixedAlignment(i) = 4      'encabezado centrado
        Next i
        Grid1.ColAlignment(0) = 4
        Grid1.ColAlignment(1) = 4
        Grid1.ColAlignment(2) = 4
        Grid1.ColAlignment(3) = 7            'monto a la derecha
        Grid1.ColAlignment(4) = 4
        Call AjustaTamanoPais
        Exit Sub
    End If
    '---FIN----
    Grid1.Clear
    Grid1.Rows = 1
    Grid1.Cols = 8
    Grid1.TextMatrix(0, 0) = "Local"
    Grid1.TextMatrix(0, 1) = "Terminal"
    Grid1.TextMatrix(0, 2) = "Fecha"
    Grid1.TextMatrix(0, 3) = "Cant. Y"
    Grid1.TextMatrix(0, 4) = "Monto Total Y"
    Grid1.TextMatrix(0, 5) = "Monto Total Z"
    Grid1.TextMatrix(0, 6) = "Estado"
    Grid1.TextMatrix(0, 7) = "Motivo"
    Grid1.ColWidth(0) = 800
    Grid1.ColWidth(1) = 900
    Grid1.ColWidth(2) = 1200
    Grid1.ColWidth(3) = 800
    Grid1.ColWidth(4) = 1700
    Grid1.ColWidth(5) = 1700
    Grid1.ColWidth(6) = 1400
    Grid1.ColWidth(7) = 0               'motivo: oculto, se muestra con doble clic
    For i = 0 To 7
        Grid1.FixedAlignment(i) = 4      'encabezado centrado
    Next i
    Grid1.ColAlignment(0) = 4
    Grid1.ColAlignment(1) = 4
    Grid1.ColAlignment(2) = 4
    Grid1.ColAlignment(3) = 4
    Grid1.ColAlignment(4) = 7            'montos a la derecha
    Grid1.ColAlignment(5) = 7
    Grid1.ColAlignment(6) = 4
    Call AjustaTamanoPais
End Sub

'---INI---- xintec-nruz 25-11-2026: redimensiona form + grilla por pais ----
Private Sub AjustaTamanoPais()
    Dim i As Integer, suma As Long, anchoGrilla As Long, anchoCliente As Long
    suma = 0
    For i = 0 To Grid1.Cols - 1
        suma = suma + Grid1.ColWidth(i)
    Next i
    anchoGrilla = suma + 450                        ' scrollbar vertical + bordes de celda
    anchoCliente = Grid1.Left + anchoGrilla + 480   ' margen izq + grilla + margen der

    Grid1.Width = anchoGrilla
    Frame1.Width = anchoGrilla
    'xintec-nruz 25-11-2026: frame angosto, Buscar/Cargar pasan debajo del textbox (lado a lado)
    Command1.Left = Grid1.Left + 1920                ' "Buscar" alineado con el textbox
    Command1.Top = 2400
    Command4.Left = Command1.Left + Command1.Width + 120   ' "Cargar" al lado de "Buscar"
    Command4.Top = 2400
    Command3.Left = Grid1.Left + anchoGrilla - Command3.Width   ' "Salir" alineado a la derecha
    Picture1.Left = Grid1.Left + anchoGrilla - 885              ' logo superior derecho pegado al borde
    Me.Width = anchoCliente + (Me.Width - Me.ScaleWidth)        ' conserva el borde del formulario
End Sub
'---FIN----

Private Sub CargaGrillaCsv(ByVal ruta As String)
    Dim nArch As Integer, linea As String
    Dim lineas() As String, nLineas As Long, i As Long
    Dim cmd As ADODB.Command
    Dim vOk As String, vErr As String, vLinErr As String

    mCarga = 0
    Command4.Enabled = False   'xintec-nruz 04-11-2026 FCDVT-14: Cargar solo despues de un Buscar con grupos CARGADO
    lblLoad.Visible = True
    Screen.MousePointer = vbHourglass
    DoEvents

    '1) Lee el archivo completo (errores de archivo, antes de tocar la base)
    On Error GoTo errArchivo
    nLineas = 0
    ReDim lineas(0)
    nArch = FreeFile
    Open ruta For Input As #nArch
    Do While Not EOF(nArch)
        Line Input #nArch, linea
        nLineas = nLineas + 1
        ReDim Preserve lineas(nLineas)
        lineas(nLineas) = linea
    Loop
    Close #nArch
    If nLineas = 0 Then
        Screen.MousePointer = vbDefault
        lblLoad.Visible = False
        MsgBox "El archivo esta vacio", vbExclamation, Me.Caption
        Exit Sub
    End If

    On Error GoTo oraerror
    '2) Abre la carga
    Set cmd = New ADODB.Command
    Set cmd.ActiveConnection = Ado_Conn
    With cmd
        .CommandType = adCmdText
        'xintec-nruz 11-11-2026 FCDVT-10: package del pais (Tottus: PKG_F8_CARGA_MASIVA_YZ_SFCL; antes PKG_F8_CARGA_MASIVA_YZ_FACO fijo)
        '.CommandText = "BEGIN PKG_F8_CARGA_MASIVA_YZ_FACO.prc_inicia(?, ?, ?, ?); END;"
        .CommandText = "BEGIN " & PaqueteCargaYZ() & ".prc_inicia(?, ?, ?, ?); END;"
        .Parameters.Append .CreateParameter(, adVarChar, adParamInput, 20, Flg_Pais$)
        .Parameters.Append .CreateParameter(, adVarChar, adParamInput, 1000, Left(ruta, 1000))
        .Parameters.Append .CreateParameter(, adVarChar, adParamInput, 50, LOGINUSER)
        .Parameters.Append .CreateParameter(, adDouble, adParamOutput)
        .Execute
    End With
    mCarga = cmd.Parameters(3).Value
    Set cmd.ActiveConnection = Nothing
    Set cmd = Nothing

    '3) Envia cada linea (con su numero en el archivo); las vacias no se envian, salvo la 1
    Set cmd = New ADODB.Command
    Set cmd.ActiveConnection = Ado_Conn
    With cmd
        .CommandType = adCmdText
        'xintec-nruz 03-11-2026 FCDVT-14: multipais, el pais va primero (antes prc_inserta_linea(carga, linea, texto))
        '.CommandText = "BEGIN PKG_F8_CARGA_MASIVA_YZ_FACO.prc_inserta_linea(?, ?, ?); END;"
        'xintec-nruz 11-11-2026 FCDVT-10: package del pais (antes PKG_F8_CARGA_MASIVA_YZ_FACO fijo)
        '.CommandText = "BEGIN PKG_F8_CARGA_MASIVA_YZ_FACO.prc_inserta_linea(?, ?, ?, ?); END;"
        .CommandText = "BEGIN " & PaqueteCargaYZ() & ".prc_inserta_linea(?, ?, ?, ?); END;"
        .Parameters.Append .CreateParameter(, adVarChar, adParamInput, 20, Flg_Pais$)
        .Parameters.Append .CreateParameter(, adDouble, adParamInput, , mCarga)
        .Parameters.Append .CreateParameter(, adDouble, adParamInput, , 0)
        .Parameters.Append .CreateParameter(, adVarChar, adParamInput, 4000, "")
    End With
    For i = 1 To nLineas
        If i = 1 Or Trim(Replace(lineas(i), ";", "")) <> "" Then
            'cmd.Parameters(1).Value = i
            'cmd.Parameters(2).Value = Left(lineas(i), 4000)
            cmd.Parameters(2).Value = i
            cmd.Parameters(3).Value = Left(lineas(i), 4000)
            cmd.Execute
        End If
    Next i
    Set cmd.ActiveConnection = Nothing
    Set cmd = Nothing

    '4) Valida contra la base y arma el resumen
    Set cmd = New ADODB.Command
    Set cmd.ActiveConnection = Ado_Conn
    With cmd
        .CommandType = adCmdText
        'xintec-nruz 03-11-2026 FCDVT-14: multipais, el pais va primero (antes prc_procesa(carga, ok, err, lin))
        '.CommandText = "BEGIN PKG_F8_CARGA_MASIVA_YZ_FACO.prc_procesa(?, ?, ?, ?); END;"
        'xintec-nruz 11-11-2026 FCDVT-10: package del pais (antes PKG_F8_CARGA_MASIVA_YZ_FACO fijo)
        '.CommandText = "BEGIN PKG_F8_CARGA_MASIVA_YZ_FACO.prc_procesa(?, ?, ?, ?, ?); END;"
        .CommandText = "BEGIN " & PaqueteCargaYZ() & ".prc_procesa(?, ?, ?, ?, ?); END;"
        .Parameters.Append .CreateParameter(, adVarChar, adParamInput, 20, Flg_Pais$)
        .Parameters.Append .CreateParameter(, adDouble, adParamInput, , mCarga)
        .Parameters.Append .CreateParameter(, adDouble, adParamOutput)
        .Parameters.Append .CreateParameter(, adDouble, adParamOutput)
        .Parameters.Append .CreateParameter(, adDouble, adParamOutput)
        .Execute
    End With
    'vOk = IIf(IsNull(cmd.Parameters(1).Value), "0", cmd.Parameters(1).Value)
    'vErr = IIf(IsNull(cmd.Parameters(2).Value), "0", cmd.Parameters(2).Value)
    'vLinErr = IIf(IsNull(cmd.Parameters(3).Value), "0", cmd.Parameters(3).Value)
    vOk = IIf(IsNull(cmd.Parameters(2).Value), "0", cmd.Parameters(2).Value)
    vErr = IIf(IsNull(cmd.Parameters(3).Value), "0", cmd.Parameters(3).Value)
    vLinErr = IIf(IsNull(cmd.Parameters(4).Value), "0", cmd.Parameters(4).Value)
    Set cmd.ActiveConnection = Nothing
    Set cmd = Nothing

    '5) Grilla
    Call LlenaGrillaResumen(mCarga)
    Command4.Enabled = (Val(vOk) > 0)   'xintec-nruz 04-11-2026 FCDVT-14: hay grupos CARGADO para grabar
    Screen.MousePointer = vbDefault
    lblLoad.Visible = False
    If Grid1.Rows = 1 Then
        'xintec-nruz 03-11-2026 FCDVT-14: tabla de log del pais (antes VTA_FACOCARGA_YZ_LOG fijo)
        MsgBox "Carga N°" & mCarga & ": el archivo no genero ningun resumen." & vbCrLf & _
               "Revise que el encabezado sea el de la plantilla (Exportar Excel)." & vbCrLf & _
               "Detalle en VTA_" & PrefijoCargaYZ() & "CARGA_YZ_LOG.", vbExclamation, Me.Caption
    Else
        'xintec-nruz 03-11-2026 FCDVT-14: el clic abre Form175 (antes "Doble clic en una fila para ver el motivo.")
        'xintec-nruz 03-11-2026 FCDVT-14: estado CARGADO (antes "Grupos procesados") y tabla de log del pais
        MsgBox "Carga N° " & mCarga & vbCrLf & vbCrLf & _
               "Grupos cargados: " & vOk & vbCrLf & _
               "Grupos con error: " & vErr & vbCrLf & _
               "Lineas con error: " & vLinErr & vbCrLf & vbCrLf & _
               "Clic en una fila para ver el detalle del log." & vbCrLf & _
               "Detalle por fila y campo. ", _
               IIf(Val(vErr) > 0 Or Val(vLinErr) > 0, vbExclamation, vbInformation), Me.Caption
    End If
    Exit Sub
errArchivo:
    Close
    Screen.MousePointer = vbDefault
    lblLoad.Visible = False
    MsgBox "No se pudo leer el archivo: " & Err.Description, vbCritical, Me.Caption
    Exit Sub
oraerror:
    Screen.MousePointer = vbDefault
    lblLoad.Visible = False
    If Not cmd Is Nothing Then Set cmd.ActiveConnection = Nothing
    'xintec-nruz 11-11-2026 FCDVT-10: package del pais (antes PKG_F8_CARGA_MASIVA_YZ_FACO fijo)
    SystemMsg = "Problemas al validar el archivo en la base (" & PaqueteCargaYZ() & ", carga " & mCarga & ")"
    frmLogOraError.Show 1
    'Si el resumen alcanzo a crearse, muestra los grupos que quedaron PENDIENTE
    If mCarga > 0 Then Call LlenaGrillaResumen(mCarga)
End Sub

'xintec-nruz 03-11-2026 FCDVT-14: prefijo de las tablas VTA_<pfx>CARGA_YZ_* del pais (Chile sin prefijo, como vta_locales)
Private Function PrefijoCargaYZ() As String
    PrefijoCargaYZ = UCase(IIf(Flg_Pais$ = "CHI", "", Flg_Pais$))
End Function

'---INI---- xintec-nruz 11-11-2026 FCDVT-10: carga masiva de Tottus (SFCL) con sus propios packages ----
'Package de Buscar del pais: FACO usa PKG_F8_CARGA_MASIVA_YZ_FACO y Tottus PKG_F8_CARGA_MASIVA_YZ_SFCL (mismas firmas)
Private Function PaqueteCargaYZ() As String
    '---INI---- xintec-nruz 23-11-2026 FCDVT-1: Chile (solo Z) usa su propio package ----
    If Flg_Pais$ = "CHI" Or Flg_Pais$ = "" Then
        PaqueteCargaYZ = "PKG_F8_CARGA_MASIVA_Z"
    ElseIf Flg_Pais$ = "SFCL" Then
        PaqueteCargaYZ = "PKG_F8_CARGA_MASIVA_YZ_SFCL"
    Else
        PaqueteCargaYZ = "PKG_F8_CARGA_MASIVA_YZ_FACO"
    End If
    '---FIN----
End Function

'Package de Cargar del pais: FACO usa PKG_F8_GRABA_MASIVA_YZ_FACO y Tottus PKG_F8_GRABA_MASIVA_YZ_SFCL (mismas firmas)
Private Function PaqueteGrabaYZ() As String
    '---INI---- xintec-nruz 23-11-2026 FCDVT-1: Chile (solo Z) usa su propio package ----
    If Flg_Pais$ = "CHI" Or Flg_Pais$ = "" Then
        PaqueteGrabaYZ = "PKG_F8_GRABA_MASIVA_Z"
    ElseIf Flg_Pais$ = "SFCL" Then
        PaqueteGrabaYZ = "PKG_F8_GRABA_MASIVA_YZ_SFCL"
    Else
        PaqueteGrabaYZ = "PKG_F8_GRABA_MASIVA_YZ_FACO"
    End If
    '---FIN----
End Function

'Encabezado del CSV leido de la base (Tottus: conceptos de VTA_PAINT_Z). Vacio si no se pudo leer.
Private Function EncabezadoBase() As String
    Dim Consulta As Object
    EncabezadoBase = ""
    Set Consulta = CreateObject("ADODB.Recordset")
    With Consulta
        .ActiveConnection = Ado_Conn
        .CursorLocation = adUseClient
        .CursorType = adOpenForwardOnly
        .LockType = adLockReadOnly
    End With
    On Error GoTo oraerror
    Call Consulta.Open("select " & PaqueteCargaYZ() & ".fn_encabezado('" & Flg_Pais$ & "') encab from dual")
    If Not Consulta.EOF Then EncabezadoBase = IIf(IsNull(Consulta!encab), "", Consulta!encab)
    Set Consulta.ActiveConnection = Nothing
    Exit Function
oraerror:
    Set Consulta.ActiveConnection = Nothing
    SystemMsg = "Problemas al leer el encabezado de la plantilla (" & PaqueteCargaYZ() & ".fn_encabezado)"
    frmLogOraError.Show 1
End Function

'Glosa de VTA_PAINT_Z de una columna de monto del CSV (Tottus); la columna si no la encuentra
Private Function GlosaPaintZ(ByVal vColumna As String) As String
    Dim Consulta As Object
    GlosaPaintZ = vColumna
    Set Consulta = CreateObject("ADODB.Recordset")
    With Consulta
        .ActiveConnection = Ado_Conn
        .CursorLocation = adUseClient
        .CursorType = adOpenForwardOnly
        .LockType = adLockReadOnly
    End With
    On Error GoTo oraerror
    'xintec-nruz 10-12-2026 FCDVT-285: Chile con Flg_Pais$ vacio busca vta_localiz = 'CHI' (antes Flg_Pais$ tal cual)
    'Call Consulta.Open("select max(vtaglosa_z) glosa from vta_paint_z " & _
    '                   "where vta_localiz = '" & Flg_Pais$ & "' " & _
    '                   "and upper(trim(vta_cmp_asoc)) = '" & UCase(Replace(vColumna, "'", "")) & "'")
    Call Consulta.Open("select max(vtaglosa_z) glosa from vta_paint_z " & _
                       "where vta_localiz = '" & IIf(Flg_Pais$ = "", "CHI", Flg_Pais$) & "' " & _
                       "and upper(trim(vta_cmp_asoc)) = '" & UCase(Replace(vColumna, "'", "")) & "'")
    If Not Consulta.EOF Then
        If Not IsNull(Consulta!Glosa) Then GlosaPaintZ = Trim(Consulta!Glosa)
    End If
    Set Consulta.ActiveConnection = Nothing
    Exit Function
oraerror:
    Set Consulta.ActiveConnection = Nothing
End Function

'Letra de una columna de Excel (1 = A, 27 = AA); el encabezado de Tottus tiene mas columnas que el de FACO (BD)
Private Function ColumnaExcel(ByVal n As Integer) As String
    If n > 26 Then
        ColumnaExcel = Chr(64 + (n - 1) \ 26) & Chr(65 + (n - 1) Mod 26)
    Else
        ColumnaExcel = Chr(64 + n)
    End If
End Function

'Filas del ejemplo de la hoja Instrucciones para Tottus: encabezado (primeras 15 columnas), la Z y dos Y
Private Function EjemploSFCL(ByVal r As Integer, vCols() As String, ByVal vFecha As String) As String
    Dim i As Integer, s As String
    Select Case r
        Case 0
            s = vCols(0)
            For i = 1 To 14
                If i <= UBound(vCols) Then s = s & ";" & vCols(i)
            Next i
        Case 1
            s = vFecha & ";216;6;;21:00;102;5002;93343;2918;Z;INGRESAR;300000;0;0;0"
        Case 2
            s = vFecha & ";216;6;1;12:00;101;5001;93343;2918;Y;INGRESAR;100000;0;0;0"
        Case Else
            s = vFecha & ";216;6;2;18:00;102;5002;93343;2918;Y;INGRESAR;200000;0;0;0"
    End Select
    EjemploSFCL = s
End Function
'---FIN---- xintec-nruz 11-11-2026 FCDVT-10 ----

'---INI---- xintec-nruz 10-12-2026 FCDVT-285: plantilla de Chile (solo Z) ----
'Comentario de las columnas de identificacion (1 a 9) de la plantilla de Chile
'(docs/sql/FCDVT-1/FORMATO_CARGA_Z_CHI.md seccion 2.1). Los montos usan GlosaPaintZ.
Private Function GlosaColumnaZ(ByVal n As Integer) As String
    Select Case n
        Case 1: GlosaColumnaZ = "FECHA. Obligatoria. dd-mm-yyyy, anterior a hoy."
        Case 2: GlosaColumnaZ = "LOCAL. Obligatorio. Numero entero."
        Case 3: GlosaColumnaZ = "TERMINAL. Obligatorio. Numero entero."
        Case 4: GlosaColumnaZ = "HORA. Obligatoria en INGRESAR. HH:MM (24 horas)."
        Case 5: GlosaColumnaZ = "SECUENCIA. Obligatoria en INGRESAR. Numero entero."
        Case 6: GlosaColumnaZ = "N° BOLETA (boleta final). Obligatorio en INGRESAR. Numero entero."
        Case 7: GlosaColumnaZ = "VENDEDOR. Obligatorio en INGRESAR. Numero entero (max. 10 digitos)."
        Case 8: GlosaColumnaZ = "CONT. REPOSICION. Obligatorio en INGRESAR. Numero entero."
        Case 9: GlosaColumnaZ = "TIPO_CARGA. INGRESAR (crea o reemplaza la Z) o MODIFICAR (cambia solo los montos informados; HORA a CONT_REPOSICION se ignoran)."
        Case Else: GlosaColumnaZ = ""
    End Select
End Function

'Filas del ejemplo de la hoja Instrucciones para Chile: encabezado (primeras 15 columnas) y tres Z
Private Function EjemploCHI(ByVal r As Integer, vCols() As String, ByVal vFecha As String) As String
    Dim i As Integer, s As String
    Select Case r
        Case 0
            s = vCols(0)
            For i = 1 To 14
                If i <= UBound(vCols) Then s = s & ";" & vCols(i)
            Next i
        Case 1
            s = vFecha & ";5;1;21:00;101;5001;93343;2918;INGRESAR;300000;0;0;0;0;300000"
        Case 2
            s = vFecha & ";5;2;21:05;102;5002;93343;2918;INGRESAR;150000;-10000;0;0;0;140000"
        Case Else
            s = vFecha & ";5;3;21:10;103;5003;93343;2918;MODIFICAR;250000;0;0;0;0;250000"
    End Select
    EjemploCHI = s
End Function
'---FIN---- xintec-nruz 10-12-2026 FCDVT-285 ----

'Llena Grid1 con el resumen de la carga (VTA_<pfx>CARGA_YZ_RES). ERROR en rojo, PENDIENTE en amarillo, GRABADO en verde (xintec-nruz 04-11-2026 FCDVT-14).
Private Sub LlenaGrillaResumen(ByVal vCarga As Double)
    Dim Consulta As Object, sq As String, c As Integer
    Call LimpiaGrilla
    Set Consulta = CreateObject("ADODB.Recordset")
    With Consulta
        .ActiveConnection = Ado_Conn
        .CursorLocation = adUseClient
        .CursorType = adOpenForwardOnly
        .LockType = adLockReadOnly
    End With
    '---INI---- xintec-nruz 23-11-2026 FCDVT-1: Chile (solo Z) lee VTA_CARGA_Z_RES (6 columnas) ----
    If Flg_Pais$ = "CHI" Or Flg_Pais$ = "" Then
        sq = "select res_local, res_terminal, to_char(res_fecha, 'dd-mm-yyyy') fecha, " & _
             "       nvl(res_total_z, 0) total_z, res_estado, res_mensaje " & _
             "from   vta_carga_z_res " & _
             "where  res_carga = " & CStr(vCarga) & " " & _
             "order by res_fecha, res_local, res_terminal"
        On Error GoTo oraerror
        Call Consulta.Open(sq)
        Do While Not Consulta.EOF
            Grid1.AddItem Consulta!res_local & vbTab & Consulta!res_terminal & vbTab & Consulta!fecha & vbTab & _
                          Format(Consulta!total_z, gFormat) & vbTab & Consulta!res_estado & vbTab & _
                          IIf(IsNull(Consulta!res_mensaje), "", Consulta!res_mensaje)
            If Consulta!res_estado <> "CARGADO" Then
                Grid1.row = Grid1.Rows - 1
                For c = 0 To 4
                    Grid1.col = c
                    If Consulta!res_estado = "ERROR" Then
                        Grid1.CellBackColor = &HFF
                        Grid1.CellForeColor = &H80000005
                    ElseIf Consulta!res_estado = "GRABADO" Then
                        Grid1.CellBackColor = &HA4E8CB
                    Else
                        Grid1.CellBackColor = &H80FFFF
                    End If
                Next c
            End If
            Consulta.MoveNext
        Loop
        Set Consulta.ActiveConnection = Nothing
        Exit Sub
    End If
    '---FIN----
    'sq = "select res_local, res_terminal, to_char(res_fecha, 'dd-mm-yyyy') fecha, res_cant_y, " & _
    '     "       nvl(res_total_y, 0) total_y, nvl(res_total_z, 0) total_z, res_estado, res_mensaje " & _
    '     "from   vta_" & Flg_Pais$ & "carga_yz_res " & _
    '     "where  res_carga = " & CStr(vCarga) & " " & _
    '     "order by res_fecha, res_local, res_terminal"
    'xintec-nruz 03-11-2026 FCDVT-14: multipais, prefijo del pais con Chile sin prefijo (antes "vta_" & Flg_Pais$)
    sq = "select res_local, res_terminal, to_char(res_fecha, 'dd-mm-yyyy') fecha, res_cant_y, " & _
         "       nvl(res_total_y, 0) total_y, nvl(res_total_z, 0) total_z, res_estado, res_mensaje " & _
         "from   vta_" & PrefijoCargaYZ() & "carga_yz_res " & _
         "where  res_carga = " & CStr(vCarga) & " " & _
         "order by res_fecha, res_local, res_terminal"
    On Error GoTo oraerror
    Call Consulta.Open(sq)
    Do While Not Consulta.EOF
        Grid1.AddItem Consulta!res_local & vbTab & Consulta!res_terminal & vbTab & Consulta!fecha & vbTab & _
                      Consulta!res_cant_y & vbTab & Format(Consulta!total_y, gFormat) & vbTab & _
                      Format(Consulta!total_z, gFormat) & vbTab & Consulta!res_estado & vbTab & _
                      IIf(IsNull(Consulta!res_mensaje), "", Consulta!res_mensaje)
        'xintec-nruz 03-11-2026 FCDVT-14: el estado correcto es CARGADO (antes PROCESADO)
        'If Consulta!res_estado <> "PROCESADO" Then
        If Consulta!res_estado <> "CARGADO" Then
            Grid1.row = Grid1.Rows - 1
            For c = 0 To 6
                Grid1.col = c
                If Consulta!res_estado = "ERROR" Then
                    Grid1.CellBackColor = &HFF            'rojo, como Form133
                    Grid1.CellForeColor = &H80000005
                'xintec-nruz 04-11-2026 FCDVT-14: GRABADO (Cargar ya lo grabo) en verde, como los totales de Form19Y
                ElseIf Consulta!res_estado = "GRABADO" Then
                    Grid1.CellBackColor = &HA4E8CB
                Else
                    Grid1.CellBackColor = &H80FFFF        'amarillo: PENDIENTE (el proceso se cayo)
                End If
            Next c
        End If
        Consulta.MoveNext
    Loop
    Set Consulta.ActiveConnection = Nothing
    Exit Sub
oraerror:
    Set Consulta.ActiveConnection = Nothing
    SystemMsg = "Problemas de comunicacion con servidor al leer el resumen de la carga " & CStr(vCarga)
    frmLogOraError.Show 1
End Sub

'Clic: abre Form175 con el detalle del log del grupo
'xintec-nruz 03-11-2026 FCDVT-14: Form175 con el log del grupo (antes MsgBox con el estado y el motivo)
'xintec-nruz 03-11-2026 FCDVT-14: un solo clic (antes Grid1_DblClick); clic en el encabezado no abre nada
'Private Sub Grid1_DblClick()
Private Sub Grid1_Click()
    If Grid1.Rows < 2 Or Grid1.row < 1 Then Exit Sub
    If Grid1.MouseRow < 1 Then Exit Sub
    'MsgBox "Fecha " & Grid1.TextMatrix(Grid1.Row, 2) & ", local " & Grid1.TextMatrix(Grid1.Row, 0) & _
    '       ", terminal " & Grid1.TextMatrix(Grid1.Row, 1) & vbCrLf & vbCrLf & _
    '       "Estado: " & Grid1.TextMatrix(Grid1.Row, 6) & vbCrLf & _
    '       Grid1.TextMatrix(Grid1.Row, 7), vbInformation, Me.Caption
    If mCarga <= 0 Then Exit Sub
    'xintec-nruz 24-11-2026 FCDVT-1: columnas de estado/motivo segun pais (CHI = 6 columnas)
    Call Form175.MuestraLog(mCarga, Grid1.TextMatrix(Grid1.row, 2), Grid1.TextMatrix(Grid1.row, 0), _
                            Grid1.TextMatrix(Grid1.row, 1), Grid1.TextMatrix(Grid1.row, Grid1.Cols - 2), _
                            Grid1.TextMatrix(Grid1.row, Grid1.Cols - 1))
End Sub

'---INI---- xintec-nruz 04-11-2026 FCDVT-14: boton Cargar ----
'Graba los grupos CARGADO de la carga (mCarga) con PKG_F8_GRABA_MASIVA_YZ_FACO.prc_graba:
'libvta 'F8'/99 + zzz (+ termstat -1 si falta) para la Z y libvta 'Y' + zzz + termstaty -1
'para cada Y. REEMPLAZA la Z y las Y que el terminal-dia ya tenga (como Form19). El package
'hace commit por grupo: un grupo que falla queda en ERROR con el motivo y no deja nada a medias.
Private Sub Command4_Click()
    Dim cmd As ADODB.Command
    Dim r As Integer, nCargados As Integer
    Dim vOk As String, vErr As String

    If mCarga <= 0 Then
        MsgBox "Primero use Buscar para validar un archivo.", vbExclamation, Me.Caption
        Exit Sub
    End If
    nCargados = 0
    For r = 1 To Grid1.Rows - 1
        If Grid1.TextMatrix(r, Grid1.Cols - 2) = "CARGADO" Then nCargados = nCargados + 1   'xintec-nruz 24-11-2026 FCDVT-1: col. estado segun pais (CHI = 6 columnas)
    Next r
    If nCargados = 0 Then
        MsgBox "La carga N° " & mCarga & " no tiene grupos CARGADO para grabar.", vbExclamation, Me.Caption
        Command4.Enabled = False
        Exit Sub
    End If
    'xintec-nruz 11-11-2026 FCDVT-10: en Tottus (SFCL) el aviso incluye MODIFICAR
    'xintec-nruz 19-11-2026 FCDVT-10: reglas de Colombia: el mismo aviso que FACO (antes en SFCL con Y1 y MODIFICAR)
    'If MsgBox("Se grabarï¿½n " & nCargados & " cierre(s) de terminal (Z y sus Y) de la carga Nï¿½ " & mCarga & "." & vbCrLf & vbCrLf & _
              'IIf(Flg_Pais$ = "SFCL", "INGRESAR: si un terminal ya tiene la Z o cierres Y ese dï¿½a, se REEMPLAZAN por los del archivo (sin Y en el archivo, se crea la Y1)." & vbCrLf & "MODIFICAR: solo cambian los montos informados.", _
                  '"Si un terminal ya tiene la Z o cierres Y ese dï¿½a, se REEMPLAZAN por los del archivo.") & vbCrLf & _
              '"Los grupos con error no se graban." & vbCrLf & vbCrLf & _
              '"ï¿½Desea continuar?", vbQuestion + vbYesNo + vbDefaultButton2, Me.Caption) <> vbYes Then
    If MsgBox("Se grabaron " & nCargados & " cierre(s) de terminal (Z y sus Y) de la carga N° " & mCarga & "." & vbCrLf & vbCrLf & _
              "Si un terminal ya tiene la Z o cierres Y ese dia, se REEMPLAZAN por los del archivo." & vbCrLf & _
              "Los grupos con error no se graban." & vbCrLf & vbCrLf & _
              "¿Desea continuar?", vbQuestion + vbYesNo + vbDefaultButton2, Me.Caption) <> vbYes Then
        Exit Sub
    End If

    lblLoad.Visible = True
    Screen.MousePointer = vbHourglass
    DoEvents

    On Error GoTo oraerror
    Set cmd = New ADODB.Command
    Set cmd.ActiveConnection = Ado_Conn
    With cmd
        .CommandType = adCmdText
        'xintec-nruz 04-11-2026 FCDVT-14: grabado en package propio (antes PKG_F8_CARGA_MASIVA_YZ_FACO.prc_graba)
        '.CommandText = "BEGIN PKG_F8_CARGA_MASIVA_YZ_FACO.prc_graba(?, ?, ?, ?, ?); END;"
        'xintec-nruz 11-11-2026 FCDVT-10: package del pais (Tottus: PKG_F8_GRABA_MASIVA_YZ_SFCL; antes PKG_F8_GRABA_MASIVA_YZ_FACO fijo)
        '.CommandText = "BEGIN PKG_F8_GRABA_MASIVA_YZ_FACO.prc_graba(?, ?, ?, ?, ?); END;"
        .CommandText = "BEGIN " & PaqueteGrabaYZ() & ".prc_graba(?, ?, ?, ?, ?); END;"
        .Parameters.Append .CreateParameter(, adVarChar, adParamInput, 20, Flg_Pais$)
        .Parameters.Append .CreateParameter(, adDouble, adParamInput, , mCarga)
        .Parameters.Append .CreateParameter(, adVarChar, adParamInput, 50, LOGINUSER)
        .Parameters.Append .CreateParameter(, adDouble, adParamOutput)
        .Parameters.Append .CreateParameter(, adDouble, adParamOutput)
        .Execute
    End With
    vOk = IIf(IsNull(cmd.Parameters(3).Value), "0", cmd.Parameters(3).Value)
    vErr = IIf(IsNull(cmd.Parameters(4).Value), "0", cmd.Parameters(4).Value)
    Set cmd.ActiveConnection = Nothing
    Set cmd = Nothing

    Call LlenaGrillaResumen(mCarga)
    Command4.Enabled = False
    Screen.MousePointer = vbDefault
    lblLoad.Visible = False
    MsgBox "Carga N° " & mCarga & vbCrLf & vbCrLf & _
           "Grupos grabados: " & vOk & vbCrLf & _
           "Grupos no grabados: " & vErr & vbCrLf & vbCrLf & _
           "Clic en una fila para ver el detalle del log.", _
           IIf(Val(vErr) > 0, vbExclamation, vbInformation), Me.Caption
    Exit Sub
oraerror:
    Screen.MousePointer = vbDefault
    lblLoad.Visible = False
    If Not cmd Is Nothing Then Set cmd.ActiveConnection = Nothing
    'xintec-nruz 11-11-2026 FCDVT-10: package del pais (antes PKG_F8_GRABA_MASIVA_YZ_FACO fijo)
    SystemMsg = "Problemas al grabar los cierres en la base (" & PaqueteGrabaYZ() & ".prc_graba, carga " & mCarga & ")"
    frmLogOraError.Show 1
    'Muestra como quedo cada grupo (los ya grabados quedan GRABADO)
    Call LlenaGrillaResumen(mCarga)
End Sub

'---INI---- xintec-nruz 20-10-2026 FSCC-12901: PRUEBA cierre diario desde Salir (temporal) ----
'Mientras no se programe nhal1, Salir ejecuta PKG_F8_CIERRE_DIARIO para FACO con la fecha
'de prueba fija (vFechaPrueba = 02-11-2026 desde el 03-11, COMPENSA_DI prueba_test7; antes 14-10-2026 prueba_test6, 15-09-2026 prueba_test5, 20-08-2026 prueba_test4, 15-10-2026 FCDVT-56 y 17-09-2026 prueba_test3). Antes de produccion dejar Command3_Click solo con Unload Me.
Private Sub Command3_Click()
    Unload Me
End Sub
