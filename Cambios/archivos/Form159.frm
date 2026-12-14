VERSION 5.00
Object = "{5E9E78A0-531B-11CF-91F6-C2863C385E30}#1.0#0"; "MSFLXGRD.OCX"
Object = "{86CF1D34-0C5F-11D2-A9FC-0000F8754DA1}#2.0#0"; "mscomct2.ocx"
Begin VB.Form Form159 
   Appearance      =   0  'Flat
   BackColor       =   &H00E6E8E8&
   BorderStyle     =   3  'Fixed Dialog
   Caption         =   "Envio Contable"
   ClientHeight    =   10095
   ClientLeft      =   45
   ClientTop       =   330
   ClientWidth     =   16575
   Icon            =   "Form159.frx":0000
   LinkTopic       =   "Form155"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   10095
   ScaleWidth      =   16575
   ShowInTaskbar   =   0   'False
   StartUpPosition =   1  'CenterOwner
   Begin VB.TextBox Txtfechacontable 
      Height          =   285
      Left            =   14040
      TabIndex        =   33
      Top             =   3840
      Visible         =   0   'False
      Width           =   1455
   End
   Begin VB.CommandButton btnActFecha 
      BackColor       =   &H00A4E8CB&
      Caption         =   "&Actualiza Fecha"
      Height          =   375
      Left            =   9720
      Style           =   1  'Graphical
      TabIndex        =   10
      ToolTipText     =   "Actualiza Fecha Contable (POR ENVIAR o Error SAP)"
      Top             =   3840
      Visible         =   0   'False
      Width           =   1335
   End
   Begin VB.TextBox hdIdAleatorio 
      Height          =   285
      Left            =   11760
      TabIndex        =   32
      Top             =   3840
      Visible         =   0   'False
      Width           =   1335
   End
   Begin VB.PictureBox imgCarga 
      BackColor       =   &H00E6E8E8&
      Height          =   2115
      Left            =   5640
      ScaleHeight     =   2055
      ScaleWidth      =   5235
      TabIndex        =   27
      Top             =   4200
      Visible         =   0   'False
      Width           =   5295
      Begin VB.PictureBox Picture3 
         Appearance      =   0  'Flat
         BackColor       =   &H00C0C0C0&
         BorderStyle     =   0  'None
         ForeColor       =   &H80000008&
         Height          =   810
         Left            =   3600
         Picture         =   "Form159.frx":030A
         ScaleHeight     =   810
         ScaleWidth      =   1425
         TabIndex        =   29
         TabStop         =   0   'False
         Top             =   -240
         Width           =   1425
      End
      Begin VB.PictureBox Picture1 
         BackColor       =   &H00C0C0C0&
         BorderStyle     =   0  'None
         Height          =   1035
         Index           =   1
         Left            =   4920
         ScaleHeight     =   1035
         ScaleWidth      =   405
         TabIndex        =   28
         TabStop         =   0   'False
         Top             =   1140
         Width           =   405
      End
      Begin VB.Line Line1 
         X1              =   -1200
         X2              =   5400
         Y1              =   2040
         Y2              =   2040
      End
      Begin VB.Image reloj 
         Height          =   480
         Left            =   720
         Picture         =   "Form159.frx":194E
         Top             =   1020
         Width           =   480
      End
      Begin VB.Image Image4 
         Height          =   1830
         Left            =   -120
         Picture         =   "Form159.frx":1D90
         Top             =   -1230
         Width           =   4665
      End
      Begin VB.Label Label7 
         BackColor       =   &H00C0C0C0&
         Height          =   1245
         Left            =   4920
         TabIndex        =   31
         Top             =   0
         Width           =   1005
      End
      Begin VB.Image Image5 
         Height          =   1500
         Left            =   2640
         Picture         =   "Form159.frx":2074
         Top             =   570
         Width           =   2745
      End
      Begin VB.Label Label8 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "   Cargando... "
         BeginProperty Font 
            Name            =   "MS Sans Serif"
            Size            =   9.75
            Charset         =   0
            Weight          =   700
            Underline       =   0   'False
            Italic          =   0   'False
            Strikethrough   =   0   'False
         EndProperty
         ForeColor       =   &H00365430&
         Height          =   240
         Left            =   1320
         TabIndex        =   30
         Top             =   1200
         Width           =   1455
      End
   End
   Begin VB.TextBox hdLocal 
      Height          =   285
      Left            =   1080
      TabIndex        =   22
      Top             =   3960
      Visible         =   0   'False
      Width           =   495
   End
   Begin VB.CommandButton btnExcel 
      BackColor       =   &H00A4E8CB&
      Caption         =   "&Excel"
      Height          =   375
      Left            =   7680
      Style           =   1  'Graphical
      TabIndex        =   9
      ToolTipText     =   "Buscar según criterio seleccionado"
      Top             =   3840
      Width           =   1335
   End
   Begin VB.CommandButton btnEnviar 
      BackColor       =   &H00A4E8CB&
      Caption         =   "&Enviar"
      Height          =   375
      Left            =   5400
      Style           =   1  'Graphical
      TabIndex        =   8
      ToolTipText     =   "Buscar según criterio seleccionado"
      Top             =   3840
      Width           =   1335
   End
   Begin VB.CommandButton btnBuscar 
      BackColor       =   &H00A4E8CB&
      Caption         =   "&Buscar"
      Height          =   375
      Left            =   3000
      Style           =   1  'Graphical
      TabIndex        =   7
      ToolTipText     =   "Buscar según criterio seleccionado"
      Top             =   3840
      Width           =   1335
   End
   Begin VB.TextBox hdTodos 
      Height          =   285
      Left            =   240
      TabIndex        =   20
      Top             =   3960
      Visible         =   0   'False
      Width           =   375
   End
   Begin VB.Frame FrameTipo 
      BackColor       =   &H00E6E8E8&
      Caption         =   "Envio Contable"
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
      Height          =   2655
      Left            =   360
      TabIndex        =   13
      Top             =   960
      Width           =   15255
      Begin VB.ComboBox cmbLocal 
         Height          =   315
         ItemData        =   "Form159.frx":2360
         Left            =   5040
         List            =   "Form159.frx":2362
         TabIndex        =   2
         Text            =   "TODOS"
         Top             =   1080
         Width           =   3375
      End
      Begin VB.ComboBox cmbOpera 
         Height          =   315
         ItemData        =   "Form159.frx":2364
         Left            =   600
         List            =   "Form159.frx":2366
         TabIndex        =   1
         Top             =   1080
         Width           =   3375
      End
      Begin VB.ComboBox cmbFecha 
         Height          =   315
         ItemData        =   "Form159.frx":2368
         Left            =   9360
         List            =   "Form159.frx":236A
         TabIndex        =   3
         Top             =   1080
         Width           =   2895
      End
      Begin VB.ComboBox cmbEstado 
         Height          =   315
         Left            =   9360
         TabIndex        =   6
         Top             =   1920
         Width           =   2895
      End
      Begin MSComCtl2.DTPicker dtpFechTer 
         Height          =   375
         Left            =   5040
         TabIndex        =   5
         Top             =   1920
         Width           =   3375
         _ExtentX        =   5953
         _ExtentY        =   661
         _Version        =   393216
         Format          =   147783681
         CurrentDate     =   43335
      End
      Begin MSComCtl2.DTPicker dtpFechIni 
         Height          =   375
         Left            =   600
         TabIndex        =   4
         Top             =   1920
         Width           =   3375
         _ExtentX        =   5953
         _ExtentY        =   661
         _Version        =   393216
         Format          =   147783681
         CurrentDate     =   43335
      End
      Begin VB.Label lblLocal 
         BackStyle       =   0  'Transparent
         Caption         =   "Local"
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
         Left            =   5040
         TabIndex        =   19
         Top             =   720
         Width           =   615
      End
      Begin VB.Label lblOperaciones 
         BackStyle       =   0  'Transparent
         Caption         =   "Operaciones"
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
         Index           =   0
         Left            =   600
         TabIndex        =   18
         Top             =   720
         Width           =   1215
      End
      Begin VB.Label lblFechIni 
         BackStyle       =   0  'Transparent
         Caption         =   "Fecha Inicio"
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
         TabIndex        =   17
         Top             =   1560
         Width           =   1455
      End
      Begin VB.Label lblFechTer 
         BackStyle       =   0  'Transparent
         Caption         =   "Fecha Termino"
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
         Left            =   5040
         TabIndex        =   16
         Top             =   1560
         Width           =   1455
      End
      Begin VB.Label Label4 
         BackStyle       =   0  'Transparent
         Caption         =   "Tipo Fecha"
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
         Left            =   9480
         TabIndex        =   15
         Top             =   720
         Width           =   1335
      End
      Begin VB.Label lblEstado 
         BackStyle       =   0  'Transparent
         Caption         =   "Estado"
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
         Index           =   0
         Left            =   9360
         TabIndex        =   14
         Top             =   1560
         Width           =   615
      End
   End
   Begin VB.PictureBox Picture1 
      Appearance      =   0  'Flat
      BackColor       =   &H00C0C0C0&
      BorderStyle     =   0  'None
      ForeColor       =   &H80000008&
      Height          =   810
      Index           =   0
      Left            =   13440
      Picture         =   "Form159.frx":236C
      ScaleHeight     =   810
      ScaleWidth      =   2295
      TabIndex        =   0
      Top             =   -240
      Width           =   2295
   End
   Begin MSFlexGridLib.MSFlexGrid Grid1 
      Height          =   4215
      Left            =   240
      TabIndex        =   21
      Top             =   4560
      Width           =   15375
      _ExtentX        =   27120
      _ExtentY        =   7435
      _Version        =   393216
      Cols            =   3
      FixedCols       =   0
      BackColor       =   16119285
      ForeColor       =   128
      BackColorFixed  =   10807499
      ForeColorFixed  =   3560496
      BackColorBkg    =   15132904
      WordWrap        =   -1  'True
      AllowBigSelection=   0   'False
      HighLight       =   2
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
   Begin VB.Label txtTotal 
      Alignment       =   1  'Right Justify
      BackColor       =   &H00E1FDFD&
      BorderStyle     =   1  'Fixed Single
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
      Height          =   315
      Left            =   6480
      TabIndex        =   26
      Top             =   9480
      Width           =   1425
   End
   Begin VB.Label txtCantidad 
      Alignment       =   1  'Right Justify
      BackColor       =   &H00E1FDFD&
      BorderStyle     =   1  'Fixed Single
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
      Height          =   315
      Left            =   6480
      TabIndex        =   25
      Top             =   9000
      Width           =   1425
   End
   Begin VB.Label lblMontoTotal 
      BackStyle       =   0  'Transparent
      Caption         =   "Monto Total"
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
      Index           =   1
      Left            =   4920
      TabIndex        =   24
      Top             =   9480
      Width           =   1215
   End
   Begin VB.Label lblCantidad 
      BackStyle       =   0  'Transparent
      Caption         =   "Cantidad"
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
      Index           =   1
      Left            =   4920
      TabIndex        =   23
      Top             =   9000
      Width           =   1215
   End
   Begin VB.Image imgOk 
      Height          =   255
      Left            =   240
      Picture         =   "Form159.frx":39B0
      Top             =   600
      Visible         =   0   'False
      Width           =   285
   End
   Begin VB.Image Image3 
      Height          =   1500
      Left            =   13350
      Picture         =   "Form159.frx":3DEE
      Top             =   580
      Width           =   2745
   End
   Begin VB.Label Label10 
      BackColor       =   &H00C0C0C0&
      Height          =   1005
      Left            =   15600
      TabIndex        =   11
      Top             =   0
      Width           =   1065
   End
   Begin VB.Label Label11 
      BackColor       =   &H00C0C0C0&
      Height          =   10305
      Left            =   16080
      TabIndex        =   12
      Top             =   960
      Width           =   495
   End
   Begin VB.Image Image2 
      Height          =   1830
      Left            =   -150
      Picture         =   "Form159.frx":40DA
      Top             =   -1230
      Width           =   4665
   End
   Begin VB.Image Image1 
      Height          =   810
      Left            =   2400
      Picture         =   "Form159.frx":43BE
      Top             =   -210
      Width           =   13590
   End
End
Attribute VB_Name = "Form159"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False

'---INI---- xintec-nruz 11-12-2026 FCDVT-32: fecha de envio nueva elegida en Form177 (Colombia, POR ENVIAR, operacion 22; "" = no se cambia) ----
Public FechaEnvioNueva As String
'Public FechaVentaNueva As String
'---FIN---- xintec-nruz 11-12-2026 FCDVT-32 ----

Private Sub DTPicker1_Change()
dtpFechTer.Value = DateSerial(dtpFechIni.Year, dtpFechIni.Month + 1, 0)
End Sub
'---INI---- xintec-nruz 14-12-2026 FCDVT-27/FCDVT-32: CON ERROR EN SAP como produccion ----
' Copia literal de btnActFecha_Click de produccion (Cambios/PROD/Form159.frm). La usa btnActFecha_Click
' cuando el estado es CON ERROR EN SAP: FrmFechaContable, sin control de perfil, solo Chile (Flg_Pais$ = "")
' con cambiarFechaContable (PKG_FR_F8_INT_SAP); en los demas paises no actualiza nada, igual que produccion.
Private Sub actFechaConErrorProd()
   Dim resul As Boolean
   Dim iRespuesta As Integer
   Dim contador As Integer
     
   Load FrmFechaContable
   FrmFechaContable.Show vbModal
   
   ' fechContable = Txtfechacontable.Text '
  
   If (Txtfechacontable.Text <> "") Then
 
   iRespuesta = MsgBox( _
                "¿Esta seguro de actualizar la Fecha Contable al " & Txtfechacontable.Text & " de los Registros seleccionados?", _
                vbYesNo + vbDefaultButton2 + vbQuestion, _
                "Confirmar")
   End If
  If iRespuesta = vbYes Then
    contador = 0
    If (cmbOpera.Text <> "") Then
        arrOpera = Split(cmbOpera.Text, "-")
        codOpera = Trim(arrOpera(0))
    End If
    
    filas = Grid1.Rows - 1

    If (filas > 0) Then
        For i = 1 To filas
         
         paquete = Grid1.TextMatrix(i, 1)
         operacion = Grid1.TextMatrix(i, 2)
         estado = Grid1.TextMatrix(i, 14)
         Guid = Grid1.TextMatrix(i, 11)
         marcado = Grid1.TextMatrix(i, 21)
         
         If (operacion = "COMPENSA") Then
            fechContable = Format(Txtfechacontable.Text, "dd/MM/yyyy")
         Else
            fechContable = Format(Txtfechacontable.Text, "yyyymmdd")
         End If
         
         
                    
            If (Flg_Pais$ = "") Then
                If (cmbEstado.Text = "CON ERROR EN SAP") Then
                   ' If (estado <> "ENVIADO" And (marcado = "V" Or marcado = "T")) Then '
                    If (estado = "CON ERROR EN SAP" And (marcado = "V" Or marcado = "T")) Then
                     resul = cambiarFechaContable(Guid, operacion, fechContable, paquete)
                     contador = contador + 1
                    End If
                End If
            End If
        
        Next i
        
        If (contador > 0) Then
            MsgBox " Se actualizaron " & contador & "  Registros  "
            Call listarAsociacion("", 2)
        End If
        
        
    Else
        btnActFecha.Enabled = True
        MsgBox " No Existe Registros de Busqueda Para Actualizar "
        Exit Sub
    End If
    
  End If
    
End Sub
'---FIN---- xintec-nruz 14-12-2026 FCDVT-27/FCDVT-32 ----

Private Sub btnActFecha_Click()
   Dim resul As Boolean
   Dim iRespuesta As Integer
   Dim contador As Integer
   Dim fechEnvio As String
     
   '---INI---- xintec-nruz 14-12-2026 FCDVT-27/FCDVT-32: CON ERROR EN SAP como produccion (FrmFechaContable, sin control de perfil) ----
   If (cmbEstado.Text = "CON ERROR EN SAP") Then
      Call actFechaConErrorProd
      Exit Sub
   End If
   '---FIN---- xintec-nruz 14-12-2026 FCDVT-27/FCDVT-32 ----
   '---INI---- xintec-nruz 01-12-2026 FCDVT-27: solo perfiles ADM (9) y CTRCAJACENTRAL (-14) ----
   'If Not (PERFILUSER = PERFIL_USER_ADM Or PERFILUSER = PERFIL_USER_CTRCAJACENTRAL) Then
   '---FIN---- xintec-nruz 01-12-2026 FCDVT-27 ----
   '---INI---- xintec-nruz 03-12-2026 FCDVT-27/FCDVT-32: agrega perfil DIEZ (10) ----
   If Not (PERFILUSER = PERFIL_USER_ADM Or PERFILUSER = PERFIL_USER_CTRCAJACENTRAL Or PERFILUSER = PERFIL_USER_DIEZ) Then
   '---FIN---- xintec-nruz 03-12-2026 FCDVT-27/FCDVT-32 ----
      MsgBox "No tiene perfil autorizado para actualizar la fecha contable.", vbExclamation, "Acceso denegado"
      Exit Sub
   End If
   '---FIN---- xintec-nruz 01-12-2026 FCDVT-27 ----
   '---INI---- xintec-nruz 11-12-2026 FCDVT-32: Colombia en POR ENVIAR tambien elige la fecha de envio (operacion 22) en Form177 ----
   'FechaVentaNueva = ""
   FechaEnvioNueva = ""
   'xintec-nruz 09-12-2026 FCDVT-32 (revision): limpia la fecha anterior por si el modal se cierra con la X
   Txtfechacontable.Text = ""
   'xintec-nruz 11-12-2026 FCDVT-32: la operacion se lee antes del modal (el bloque POR ENVIAR de abajo la leia despues)
   codOpera = ""
   If (cmbOpera.Text <> "") Then
      arrOpera = Split(cmbOpera.Text, "-")
      codOpera = Trim(arrOpera(0))
   End If
   '---FIN---- xintec-nruz 11-12-2026 FCDVT-32 ----
   Load Form177
   Form177.Show vbModal
   
   ' fechContable = Txtfechacontable.Text '
   '---INI---- xintec-nruz 09-12-2026 FCDVT-27/FCDVT-32: fecha dentro del mes actual y distinta de la fecha de venta (solo POR ENVIAR) ----
   'If (Txtfechacontable.Text <> "" And cmbEstado.Text = "POR ENVIAR") Then
   'xintec-nruz 09-12-2026 FCDVT-32: Colombia valida aparte, con las dos fechas (antes la linea de arriba)
   If (Txtfechacontable.Text <> "" And cmbEstado.Text = "POR ENVIAR" And Flg_Pais$ <> "FACO") Then
      If Not validaFechaContableNueva(CDate(Txtfechacontable.Text)) Then
         Txtfechacontable.Text = ""
         Exit Sub
      End If
   End If
   '---FIN---- xintec-nruz 09-12-2026 FCDVT-27/FCDVT-32 ----
   '---INI---- xintec-nruz 11-12-2026 FCDVT-32: Colombia POR ENVIAR, valida la fecha contable (mes actual) y que no quede igual a la venta ----
   'xintec-nruz 09-12-2026 FCDVT-32: la segunda fecha era la de venta; ahora es la de envio (col 10) y no se compara con la venta
   If (Flg_Pais$ = "FACO" And cmbEstado.Text = "POR ENVIAR" And (Txtfechacontable.Text <> "" Or FechaEnvioNueva <> "")) Then
      If Not validaFechasFaco(Txtfechacontable.Text, FechaEnvioNueva) Then
         Txtfechacontable.Text = ""
         FechaEnvioNueva = ""
         Exit Sub
      End If
      sMsgFechas = ""
      'xintec-nruz 11-12-2026 FCDVT-32: en la 22 la Fecha Contable es la col 4 (N_IDPAREO) y la Fecha Envio la col 10
      If (Txtfechacontable.Text <> "") Then
         If (codOpera = "22") Then
            sMsgFechas = "la Fecha Contable (N_IDPAREO) al " & Txtfechacontable.Text
         Else
            sMsgFechas = "la Fecha Contable al " & Txtfechacontable.Text
         End If
      End If
      If (FechaEnvioNueva <> "") Then
         If (sMsgFechas <> "") Then
            sMsgFechas = sMsgFechas & " y "
         End If
         sMsgFechas = sMsgFechas & "la Fecha Envio al " & FechaEnvioNueva
      End If
      iRespuesta = MsgBox("¿Esta seguro de actualizar " & sMsgFechas & " de los Registros seleccionados?", vbYesNo + vbDefaultButton2 + vbQuestion, "Confirmar")
   End If
   '---FIN---- xintec-nruz 11-12-2026 FCDVT-32 ----
  
   'If (Txtfechacontable.Text <> "") Then
   'xintec-nruz 09-12-2026 FCDVT-32: en Colombia POR ENVIAR la confirmacion ya se pidio arriba (antes la linea de arriba)
   If (Txtfechacontable.Text <> "" And Not (Flg_Pais$ = "FACO" And cmbEstado.Text = "POR ENVIAR")) Then
 
   iRespuesta = MsgBox( _
                "¿Esta seguro de actualizar la Fecha Contable al " & Txtfechacontable.Text & " de los Registros seleccionados?", _
                vbYesNo + vbDefaultButton2 + vbQuestion, _
                "Confirmar")
   End If
  If iRespuesta = vbYes Then
    contador = 0
    If (cmbOpera.Text <> "") Then
        arrOpera = Split(cmbOpera.Text, "-")
        codOpera = Trim(arrOpera(0))
    End If
    
    filas = Grid1.Rows - 1

    If (filas > 0) Then
        For i = 1 To filas
         
         paquete = Grid1.TextMatrix(i, 1)
         operacion = Grid1.TextMatrix(i, 2)
         estado = Grid1.TextMatrix(i, 14)
         Guid = Grid1.TextMatrix(i, 11)
         If (cmbEstado.Text = "CON ERROR EN SAP") Then
            marcado = Grid1.TextMatrix(i, 21)
         Else
            marcado = Grid1.TextMatrix(i, 19)
         End If
         
         '---INI---- xintec-nruz 01-12-2026 FCDVT-27: solo compensaciones (COMPENSA), package nuevo ----
         If (operacion = "COMPENSA") Then
            fechContable = Format(Txtfechacontable.Text, "yyyymmdd")
         
         
                    
            If (Flg_Pais$ = "") Then
                'xintec-nruz 14-12-2026 FCDVT-27: CON ERROR EN SAP va por actFechaConErrorProd (como produccion); antes:
                'If (cmbEstado.Text = "CON ERROR EN SAP") Then
                    'If (estado = "CON ERROR EN SAP" And (marcado = "V" Or marcado = "T")) Then
                        'resul = cambiarFechaContableNueva(cmbEstado.Text, paquete, Guid, fechContable)
                        'contador = contador + 1
                    'End If
                'ElseIf (cmbEstado.Text = "POR ENVIAR") Then
                If (cmbEstado.Text = "POR ENVIAR") Then
                    If (estado <> "ENVIADO" And (marcado = "V" Or marcado = "T")) Then
                        resul = cambiarFechaContableNueva(cmbEstado.Text, paquete, Guid, fechContable)
                        contador = contador + 1
                        Grid1.TextMatrix(i, 10) = Format(Txtfechacontable.Text, "dd/MM/yyyy")
                    End If
                End If
            End If
         End If
         '---FIN---- xintec-nruz 01-12-2026 FCDVT-27 ----
         '---INI---- xintec-nruz 02-12-2026 FCDVT-27: restaura operaciones no COMPENSA en CON ERROR EN SAP (como produccion) ----
         'xintec-nruz 14-12-2026 FCDVT-27: CON ERROR EN SAP va por actFechaConErrorProd (como produccion); antes:
         'If (Flg_Pais$ = "" And operacion <> "COMPENSA" And cmbEstado.Text = "CON ERROR EN SAP") Then
            'If (estado = "CON ERROR EN SAP" And (marcado = "V" Or marcado = "T")) Then
                'resul = cambiarFechaContable(Guid, operacion, Format(Txtfechacontable.Text, "yyyymmdd"), paquete)
                'contador = contador + 1
            'End If
         'End If
         '---FIN---- xintec-nruz 02-12-2026 FCDVT-27 ----
         '---INI---- xintec-nruz 02-12-2026 FCDVT-32: Colombia, todas las operaciones (en RC. tambien Fech Con. = N_IDPAREO) ----
         If (Flg_Pais$ = "FACO") Then
            fechContable = ""
            If (Txtfechacontable.Text <> "") Then
                fechContable = Format(Txtfechacontable.Text, "yyyymmdd")
            End If
            'xintec-nruz 14-12-2026 FCDVT-32: CON ERROR EN SAP como produccion (en Colombia no se actualiza); antes:
            'If (cmbEstado.Text = "CON ERROR EN SAP") Then
                'If (estado = "CON ERROR EN SAP" And (marcado = "V" Or marcado = "T")) Then
                    'resul = cambiarFechaContableFaco(cmbEstado.Text, paquete, Guid, fechContable)
                    'If (resul = True) Then
                        'contador = contador + 1
                    'End If
                'End If
            'ElseIf (cmbEstado.Text = "POR ENVIAR") Then
            If (cmbEstado.Text = "POR ENVIAR") Then
                If (estado <> "ENVIADO" And (marcado = "V" Or marcado = "T")) Then
                    '---INI---- xintec-nruz 11-12-2026 FCDVT-32: en RC. (22) Fecha Contable -> col 4 (N_IDPAREO) y Fecha Envio -> col 10 (D_FECHA_CONTABLE);
                    ' en las demas operaciones solo Fecha Contable -> col 10. No se toca "Fech Ven." (col 9) ----
                    'xintec-nruz 09-12-2026 FCDVT-32: antes cambiaba fecha contable y/o fecha de venta
                    'resul = cambiarFechasFaco(paquete, fechContable, Format(FechaVentaNueva, "yyyymmdd"))
                    fechEnvio = ""
                    If (FechaEnvioNueva <> "") Then
                        fechEnvio = Format(FechaEnvioNueva, "yyyymmdd")
                    End If
                    If (codOpera = "22") Then
                        ' cambiarFechasFaco(paquete, D_FECHA_CONTABLE = "Fech Envio.", D_FECHA_IDPAREO = "Fech Con.")
                        resul = cambiarFechasFaco(paquete, fechEnvio, fechContable)
                    Else
                        resul = cambiarFechasFaco(paquete, fechContable, "")
                    End If
                    If (resul = True) Then
                        contador = contador + 1
                        If (codOpera = "22") Then
                            If (fechEnvio <> "") Then
                                Grid1.TextMatrix(i, 10) = Format(FechaEnvioNueva, "dd/MM/yyyy")
                            End If
                            If (fechContable <> "") Then
                                Grid1.TextMatrix(i, 4) = fechContable
                            End If
                        ElseIf (fechContable <> "") Then
                            Grid1.TextMatrix(i, 10) = Format(Txtfechacontable.Text, "dd/MM/yyyy")
                        End If
                    End If
                    '---FIN---- xintec-nruz 11-12-2026 FCDVT-32 ----
                End If
            End If
         End If
         '---FIN---- xintec-nruz 02-12-2026 FCDVT-32 ----
        
        Next i
        
        If (contador > 0) Then
            MsgBox " Se actualizaron " & contador & "  Registros  "
            '---INI---- xintec-nruz 01-12-2026 FCDVT-27: no re-buscar en POR ENVIAR (perderia la correccion) ----
            If (cmbEstado.Text <> "POR ENVIAR") Then
                Call listarAsociacion("", 2)
            End If
            '---FIN---- xintec-nruz 01-12-2026 FCDVT-27 ----
        End If
        
        
    Else
        btnActFecha.Enabled = True
        MsgBox " No Existe Registros de Busqueda Para Actualizar "
        Exit Sub
    End If
    
  End If
    
End Sub

Private Sub btnBuscar_Click()
    'xintec-nruz 14-12-2026 FCDVT-27/FCDVT-32: Enviar queda como lo deja listarAsociacion (como produccion)
    Dim bEnviarAnt As Boolean
    Call listarAsociacion("", 1)
    '---INI---- xintec-nruz 03-12-2026 FCDVT-27: recalcula la visibilidad de Actualiza Fecha tras Buscar (no depende de tocar Estado) ----
    'xintec-nruz 14-12-2026 FCDVT-27/FCDVT-32: cmbEstado_Click tambien cambia Enviar; se repone el estado que dejo la busqueda
    bEnviarAnt = btnEnviar.Enabled
    Call cmbEstado_Click
    btnEnviar.Enabled = bEnviarAnt
    '---FIN---- xintec-nruz 03-12-2026 FCDVT-27 ----
End Sub
Private Sub btnEnviar_Click()
Dim resul As Boolean
'xintec-nruz 09-12-2026 FCDVT-32 (revision): Boolean porque va ByRef a obtenerFechaContableFaco / obtenerFechaIdPareoFaco
Dim errLectura As Boolean


btnEnviar.Enabled = False

If (cmbOpera.Text <> "") Then
    arrOpera = Split(cmbOpera.Text, "-")
    codOpera = Trim(arrOpera(0))
End If

filas = Grid1.Rows - 1

If (filas > 0) Then

'xintec-nruz 09-12-2026 FCDVT-32 (revision): filas no enviadas por error al leer su correccion
nSaltadas = 0
For i = 1 To filas

paquete = Grid1.TextMatrix(i, 1)
operacion = Grid1.TextMatrix(i, 2)
movimiento = Grid1.TextMatrix(i, 3)
pareo = Grid1.TextMatrix(i, 4)
fechDocu = Grid1.TextMatrix(i, 5)
monedad = Grid1.TextMatrix(i, 6)
sociedad = Grid1.TextMatrix(i, 7)

MontoPun = Grid1.TextMatrix(i, 8)



  'CCG xintec MAPE MPAM SPOR 28-04-2020
    If (Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE") Then
      'MontoPun = Replace(MontoPun, ".", "")
      'Monto = Replace(MontoPun, ",", ".")
      Monto = Replace(Grid1.TextMatrix(i, 20), ",", ".")
    Else
      MontoPun = Replace(MontoPun, ".", "")
      Monto = Replace(MontoPun, ",", "")
    End If



fechaVen = Grid1.TextMatrix(i, 9)
fechCont = Grid1.TextMatrix(i, 10)
'---INI---- xintec-nruz 01-12-2026 FCDVT-27: override fecha contable POR ENVIAR (tabla nueva) ----
If (operacion = "COMPENSA" And cmbEstado.Text = "POR ENVIAR") Then
    fechCont = obtenerFechaContable(paquete, fechCont)
End If
'---FIN---- xintec-nruz 01-12-2026 FCDVT-27 ----
Guid = Grid1.TextMatrix(i, 11)
bp = Grid1.TextMatrix(i, 12)
localResult = Grid1.TextMatrix(i, 13)
estado = Grid1.TextMatrix(i, 14)
descripcion = Grid1.TextMatrix(i, 15)
numDep = Grid1.TextMatrix(i, 16)

numPareo = Grid1.TextMatrix(i, 17)
tipoGrupo = Grid1.TextMatrix(i, 18)


If (cmbEstado.Text = "CON ERROR EN SAP") Then
    marcado = Grid1.TextMatrix(i, 21)
Else
    marcado = Grid1.TextMatrix(i, 19)
End If
'xintec-nruz 09-12-2026 FCDVT-32 (revision): si falla la lectura de una correccion la fila no se envia
saltarFila = False
'---INI---- xintec-nruz 02-12-2026 FCDVT-32: override fecha POR ENVIAR Colombia (tabla VTA_FACOCAMBIO_FECHA_CONTABLE) ----
If (Flg_Pais$ = "FACO" And cmbEstado.Text = "POR ENVIAR" And estado <> "ENVIADO" And (marcado = "V" Or marcado = "T")) Then
    'fechOverride = obtenerFechaContableFaco(paquete)
    'xintec-nruz 09-12-2026 FCDVT-32 (revision): con aviso de error (antes la linea de arriba)
    fechOverride = obtenerFechaContableFaco(paquete, errLectura)
    If (errLectura) Then
        saltarFila = True
    End If
    If (Not IsNull(fechOverride)) Then
        fechCont = fechOverride
    End If
    '---INI---- xintec-nruz 11-12-2026 FCDVT-32: en RC. (22) el N_IDPAREO (col 4) se corrige aparte de la fecha contable (col 10) ----
    'fechVentaOverride = obtenerFechaVentaFaco(paquete, errLectura)
    'If (Not IsNull(fechVentaOverride)) Then
    '    fechaVen = fechVentaOverride
    'End If
    If (operacion = "RC.") Then
        pareoOverride = obtenerFechaIdPareoFaco(paquete, errLectura)
        If (errLectura) Then
            saltarFila = True
        End If
        If (Not IsNull(pareoOverride)) Then
            pareo = Format(pareoOverride, "yyyymmdd")
        End If
    End If
    '---FIN---- xintec-nruz 11-12-2026 FCDVT-32 ----
    If (saltarFila) Then
        nSaltadas = nSaltadas + 1
    End If
End If
'---FIN---- xintec-nruz 02-12-2026 FCDVT-32 ----
'CCG xintec MAPE MPAM SPOR 28-04-2020
If ((Flg_Pais$ = "") Or (Flg_Pais$ = "FACO") Or (Flg_Pais$ = "PER") Or (Flg_Pais$ = "FAOR") Or (Flg_Pais$ = "FAIQ") Or (Flg_Pais$ = "HTPE") Or (Flg_Pais$ = "MPAM") Or (Flg_Pais$ = "MAPE") Or (Flg_Pais$ = "SPOR")) Then

    'If (estado <> "ENVIADO" And (marcado = "V" Or marcado = "T")) Then
    'xintec-nruz 09-12-2026 FCDVT-32 (revision): no envia la fila si fallo la lectura de su correccion (antes la linea de arriba)
    If (estado <> "ENVIADO" And (marcado = "V" Or marcado = "T") And Not saltarFila) Then
    
    
        fechDocu = Format(fechDocu, "dd/MMMM/yyyy")
        fechaVen = Format(fechaVen, "dd/MMMM/yyyy")
        fechCont = Format(fechCont, "dd/MMMM/yyyy")
        
        
        If (cmbEstado.Text = "CON ERROR EN SAP") Then
            resul = cambiarEstado(Guid, codOpera)
        Else
            resul = enviarSap(paquete, operacion, movimiento, pareo, fechDocu, monedad, sociedad, Monto, fechaVen, fechCont, Guid, bp, localResult, estado, descripcion, numDep, numPareo, tipoGrupo)
        End If
    End If



Else

    If (estado <> "ENVIADO") Then  'And (marcado = "V" Or marcado = "T")
    
    
        fechDocu = Format(fechDocu, "dd/MMMM/yyyy")
        fechaVen = Format(fechaVen, "dd/MMMM/yyyy")
        fechCont = Format(fechCont, "dd/MMMM/yyyy")
        
           'CCG XINTEC
           'Monto = FormatMonto(Monto)
        
        
        
        If (cmbEstado.Text = "CON ERROR EN SAP") Then
            resul = cambiarEstado(Guid, codOpera)
        Else
            resul = enviarSap(paquete, operacion, movimiento, pareo, fechDocu, monedad, sociedad, Monto, fechaVen, fechCont, Guid, bp, localResult, estado, descripcion, numDep, numPareo, tipoGrupo)
        End If
    End If
 End If
Next i

'MsgBox " Registro Enviado Correctamente "
'---INI---- xintec-nruz 09-12-2026 FCDVT-32 (revision): aviso de filas no enviadas ----
If (nSaltadas > 0) Then
    MsgBox nSaltadas & " registro(s) no se enviaron porque no se pudo leer su fecha corregida. Vuelva a buscar y envielos de nuevo.", vbExclamation, "Envio Contable"
End If
'---FIN---- xintec-nruz 09-12-2026 FCDVT-32 ----
If (Flg_Pais$ = "SFCL") Then
    Grid1.Clear
Else
    Call listarAsociacion("", 2)
End If

Else
    btnEnviar.Enabled = True
    MsgBox " No Existe Registros de Busqueda Para Enviar "
    Exit Sub

End If

End Sub

Private Sub btnExcel_Click()
Call excel
End Sub

'CCG DUDAS
Private Sub cmbEstado_Click()
If (cmbOpera.Text <> "") Then

    arrOpera = Split(cmbOpera.Text, "-")
    codOpera = Trim(arrOpera(0))
    
    estado = cmbEstado.Text
    If (Flg_Pais$ = "SFCL") Then
            If (codOpera = 17 And estado = "CON ERROR EN SAP") Then
                btnEnviar.Enabled = False
            Else
                btnEnviar.Enabled = True
            End If
    ElseIf (Flg_Pais$ = "") Then
            If (codOpera = 22 And estado = "CON ERROR EN SAP") Then
                btnEnviar.Enabled = False
            Else
                btnEnviar.Enabled = True
            End If
            
            If (Flg_Pais$ = "") Then
        '---INI---- xintec-nruz 01-12-2026 FCDVT-27: fecha contable en POR ENVIAR y CON ERROR EN SAP, perfil ADM/CTRCAJACENTRAL ----
        'If (cmbEstado.Text = "CON ERROR EN SAP") Then
        '    btnActFecha.Visible = True
        'Else
        '    btnActFecha.Visible = False
        'End If
        'xintec-nruz 14-12-2026 FCDVT-27: CON ERROR EN SAP como produccion (boton visible para todos los perfiles); antes:
        'If (cmbEstado.Text = "POR ENVIAR" Or cmbEstado.Text = "CON ERROR EN SAP") Then
        If (cmbEstado.Text = "CON ERROR EN SAP") Then
            btnActFecha.Visible = True
        ElseIf (cmbEstado.Text = "POR ENVIAR") Then
            '---INI---- xintec-nruz 03-12-2026 FCDVT-27: agrega perfil DIEZ (10) ----
            'If (PERFILUSER = PERFIL_USER_ADM Or PERFILUSER = PERFIL_USER_CTRCAJACENTRAL) Then
            If (PERFILUSER = PERFIL_USER_ADM Or PERFILUSER = PERFIL_USER_CTRCAJACENTRAL Or PERFILUSER = PERFIL_USER_DIEZ) Then
            '---FIN---- xintec-nruz 03-12-2026 FCDVT-27 ----
                btnActFecha.Visible = True
            Else
                btnActFecha.Visible = False
            End If
        Else
            btnActFecha.Visible = False
        End If
        '---FIN---- xintec-nruz 01-12-2026 FCDVT-27 ----
     Else
            'XINTEC CCG
            If (codOpera = 22 And estado = "CON ERROR EN SAP") Then
                btnEnviar.Enabled = False
            Else
                btnEnviar.Enabled = True
            End If
    End If
    '---INI---- xintec-nruz 02-12-2026 FCDVT-32: Colombia, Actualiza Fecha en POR ENVIAR y CON ERROR EN SAP, perfil ADM/CTRCAJACENTRAL ----
    ElseIf (Flg_Pais$ = "FACO") Then
        '---INI---- xintec-nruz 03-12-2026 FCDVT-32: agrega perfil DIEZ (10) ----
        'If ((cmbEstado.Text = "POR ENVIAR" Or cmbEstado.Text = "CON ERROR EN SAP") And (PERFILUSER = PERFIL_USER_ADM Or PERFILUSER = PERFIL_USER_CTRCAJACENTRAL)) Then
        'xintec-nruz 14-12-2026 FCDVT-32: CON ERROR EN SAP como produccion (en Colombia el boton no aparece); antes:
        'If ((cmbEstado.Text = "POR ENVIAR" Or cmbEstado.Text = "CON ERROR EN SAP") And (PERFILUSER = PERFIL_USER_ADM Or PERFILUSER = PERFIL_USER_CTRCAJACENTRAL Or PERFILUSER = PERFIL_USER_DIEZ)) Then
        If (cmbEstado.Text = "POR ENVIAR" And (PERFILUSER = PERFIL_USER_ADM Or PERFILUSER = PERFIL_USER_CTRCAJACENTRAL Or PERFILUSER = PERFIL_USER_DIEZ)) Then
        '---FIN---- xintec-nruz 03-12-2026 FCDVT-32 ----
            btnActFecha.Visible = True
        Else
            btnActFecha.Visible = False
        End If
        'xintec-nruz 14-12-2026 FCDVT-32: CON ERROR EN SAP como produccion (no se habilita Enviar para reenviar la 22); antes:
        'btnEnviar.Enabled = True
    '---FIN---- xintec-nruz 02-12-2026 FCDVT-32 ----
    End If
Else
    
    If (Flg_Pais$ = "") Then
        '---INI---- xintec-nruz 01-12-2026 FCDVT-27: fecha contable en POR ENVIAR y CON ERROR EN SAP, perfil ADM/CTRCAJACENTRAL ----
        'If (cmbEstado.Text = "CON ERROR EN SAP") Then
        '    btnActFecha.Visible = True
        'Else
        '    btnActFecha.Visible = False
        'End If
        'xintec-nruz 14-12-2026 FCDVT-27: CON ERROR EN SAP como produccion (boton visible para todos los perfiles); antes:
        'If (cmbEstado.Text = "POR ENVIAR" Or cmbEstado.Text = "CON ERROR EN SAP") Then
        If (cmbEstado.Text = "CON ERROR EN SAP") Then
            btnActFecha.Visible = True
        ElseIf (cmbEstado.Text = "POR ENVIAR") Then
            '---INI---- xintec-nruz 03-12-2026 FCDVT-27: agrega perfil DIEZ (10) ----
            'If (PERFILUSER = PERFIL_USER_ADM Or PERFILUSER = PERFIL_USER_CTRCAJACENTRAL) Then
            If (PERFILUSER = PERFIL_USER_ADM Or PERFILUSER = PERFIL_USER_CTRCAJACENTRAL Or PERFILUSER = PERFIL_USER_DIEZ) Then
            '---FIN---- xintec-nruz 03-12-2026 FCDVT-27 ----
                btnActFecha.Visible = True
            Else
                btnActFecha.Visible = False
            End If
        Else
            btnActFecha.Visible = False
        End If
        '---FIN---- xintec-nruz 01-12-2026 FCDVT-27 ----
    End If
    '---INI---- xintec-nruz 02-12-2026 FCDVT-32: Colombia, Actualiza Fecha en POR ENVIAR y CON ERROR EN SAP, perfil ADM/CTRCAJACENTRAL ----
    If (Flg_Pais$ = "FACO") Then
        '---INI---- xintec-nruz 03-12-2026 FCDVT-32: agrega perfil DIEZ (10) ----
        'If ((cmbEstado.Text = "POR ENVIAR" Or cmbEstado.Text = "CON ERROR EN SAP") And (PERFILUSER = PERFIL_USER_ADM Or PERFILUSER = PERFIL_USER_CTRCAJACENTRAL)) Then
        'xintec-nruz 14-12-2026 FCDVT-32: CON ERROR EN SAP como produccion (en Colombia el boton no aparece); antes:
        'If ((cmbEstado.Text = "POR ENVIAR" Or cmbEstado.Text = "CON ERROR EN SAP") And (PERFILUSER = PERFIL_USER_ADM Or PERFILUSER = PERFIL_USER_CTRCAJACENTRAL Or PERFILUSER = PERFIL_USER_DIEZ)) Then
        If (cmbEstado.Text = "POR ENVIAR" And (PERFILUSER = PERFIL_USER_ADM Or PERFILUSER = PERFIL_USER_CTRCAJACENTRAL Or PERFILUSER = PERFIL_USER_DIEZ)) Then
        '---FIN---- xintec-nruz 03-12-2026 FCDVT-32 ----
            btnActFecha.Visible = True
        Else
            btnActFecha.Visible = False
        End If
    End If
    '---FIN---- xintec-nruz 02-12-2026 FCDVT-32 ----
    btnEnviar.Enabled = True
End If

End Sub

Private Sub cmbEstado_KeyPress(KeyAscii As Integer)
If KeyAscii >= 48 And KeyAscii <= 57 Or KeyAscii = 127 Or KeyAscii = 8 Then
        KeyAscii = 0
    Else
        KeyAscii = 0
    End If
End Sub
Private Sub cmbFecha_KeyPress(KeyAscii As Integer)
If KeyAscii >= 48 And KeyAscii <= 57 Or KeyAscii = 127 Or KeyAscii = 8 Then
        KeyAscii = 0
    Else
        KeyAscii = 0
    End If
    
End Sub


Private Sub cmbLocal_KeyPress(KeyAscii As Integer)
If KeyAscii >= 48 And KeyAscii <= 57 Or KeyAscii = 127 Or KeyAscii = 8 Then
        KeyAscii = 0
    Else
        KeyAscii = 0
    End If
End Sub


Private Sub cmbOpera_Click()

arrOpera = Split(cmbOpera.Text, "-")
codOpera = Trim(arrOpera(0))

If (Flg_Pais$ = "SFCL") Then
    If (codOpera = 17) Then
    
        'cmbLocal.Clear
        cmbLocal.Text = "TODOS"
        cmbLocal.Enabled = False
        
        estado = cmbEstado.Text
         
        If (estado = "CON ERROR EN SAP") Then
            btnEnviar.Enabled = False
        Else
            btnEnviar.Enabled = True
        End If
        
        
    Else
         btnEnviar.Enabled = True
        If (hdLocal.Text = "17") Then
            cmbLocal.Text = ""
            cmbLocal.Enabled = True
            Call cargarLocal
        End If
    
    End If
ElseIf (Flg_Pais$ = "") Then
        If (codOpera = 22) Then
    
        'cmbLocal.Clear
        cmbLocal.Text = "TODOS"
        cmbLocal.Enabled = False
        
        estado = cmbEstado.Text
         
        If (estado = "CON ERROR EN SAP") Then
            btnEnviar.Enabled = False
        Else
            btnEnviar.Enabled = True
        End If
        
        
    Else
         btnEnviar.Enabled = True
        If (hdLocal.Text = "22") Then
            cmbLocal.Text = ""
            cmbLocal.Enabled = True
            Call cargarLocal
        End If
    
    End If
Else
'XINTEC CCG
If (codOpera = 22) Then
    
        'cmbLocal.Clear
        cmbLocal.Text = "TODOS"
        cmbLocal.Enabled = False
        
        estado = cmbEstado.Text
         
        '---INI---- xintec-nruz 02-12-2026 FCDVT-32: en Colombia se reenvia la 22 CON ERROR EN SAP (antes If (estado = "CON ERROR EN SAP")) ----
        'If (estado = "CON ERROR EN SAP" And Flg_Pais$ <> "FACO") Then
        'xintec-nruz 14-12-2026 FCDVT-27/FCDVT-32: CON ERROR EN SAP como produccion (se revierte el reenvio de la 22 en Colombia)
        If (estado = "CON ERROR EN SAP") Then
        '---FIN---- xintec-nruz 02-12-2026 FCDVT-32 ----
            btnEnviar.Enabled = False
        Else
            btnEnviar.Enabled = True
        End If
        
        
    Else
         btnEnviar.Enabled = True
        If (hdLocal.Text = "22") Then
            cmbLocal.Text = ""
            cmbLocal.Enabled = True
            Call cargarLocal
        End If
    
    End If

End If

hdLocal.Text = codOpera

End Sub


Private Sub cmbOpera_KeyPress(KeyAscii As Integer)
If KeyAscii >= 48 And KeyAscii <= 57 Or KeyAscii = 127 Or KeyAscii = 8 Then
        KeyAscii = 0
Else
        KeyAscii = 0
End If

End Sub

Private Sub cmbTrans_KeyPress(KeyAscii As Integer)
If KeyAscii >= 48 And KeyAscii <= 57 Or KeyAscii = 127 Or KeyAscii = 8 Then
        KeyAscii = 0
    Else
        KeyAscii = 0
    End If
End Sub

Private Sub Form_Load()
Call cargarLocal
Call cargaOperaciones
'Call listarAsociacion("")
Call listaFecha
Call cargaEstado

dtpFechIni.Value = Date
dtpFechTer.Value = Date

End Sub

Private Function cargarLocal()
Dim cod, nombre As String
Set conex = CreateObject("ADODB.Recordset")
With conex
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

'cmbLocal.Clear

sqLc = "SELECT vta_cod_local,vta_Alias"
sqLc = sqLc & " From   vta_" & Flg_Pais$ & "locales "
sqLc = sqLc & "where   vta_estado_local   in ( 'N','V')"

If PERFILUSER < PERFIL_USER_TDO Then
   If PERFILUSER = PERFIL_USER_GRP Or PERFILUSER = PERFIL_JEFEUSER_GRP Then
        sqLc = sqLc & " and vta_grupo = " & LOCALUSER & " "
    Else
         sqLc = sqLc & " and vta_cod_local = " & LOCALUSER & " "
    End If
End If

 sqLc = sqLc & " order by vta_cod_local "
 
On Error GoTo oraerror
Call conex.Open(sqLc)

  cmbLocal.AddItem "TODOS"
  For i = 1 To conex.RecordCount
  
      cod = conex.Fields(0).Value
      nombre = conex.Fields(1).Value
      
      cmbLocal.AddItem Right("     " & cod, 5) & "-" & nombre
      conex.MoveNext
   
   Next i
   Set Consulta.ActiveConnection = Nothing

Exit Function
   
oraerror:
   Set Consulta.ActiveConnection = Nothing
   SystemMsg = "Error al Cargar Local"
   frmLogOraError.Show 1
   Exit Function


End Function

Private Function cargaOperaciones()
Dim cod, nombre As String
Set conex = CreateObject("ADODB.Recordset")
With conex
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With


If (Flg_Pais$ = "SFCL") Then
    'GSCFIN-2914´INICIO
    sqOp = " select to_number(p.vta_ccodtipo || p.vta_ccodigo) as vta_coddif,"
    sqOp = sqOp & " p.vta_xglosa as vta_glosadif"
    sqOp = sqOp & " from vta_sfclparam p"
    sqOp = sqOp & " Where p.vta_ccodtipo = 6"
    sqOp = sqOp & " and p.vta_ccodigo = 4"
    sqOp = sqOp & " Union"
    'FIN
    sqOp = sqOp & " SELECT c.vta_coddif, c.vta_glosadif "
    sqOp = sqOp & " From   vta_" & Flg_Pais$ & "concepdif c, sap_concepdif cc "
    sqOp = sqOp & " where c.vta_coddif = cc.sap_codigo "
    If (Flg_Pais$ = "SFCL") Then
        sqOp = sqOp & " and  cc.cod_pais = '" & Flg_Pais$ & "'"
        sqOp = sqOp & " and  cc.cod_epresa = 'SFCL'"
    ElseIf (Flg_Pais$ = "") Then
        sqOp = sqOp & " and  cc.cod_pais = 'FR' "
        sqOp = sqOp & " and  cc.cod_epresa = 'FR'"
    End If
    sqOp = sqOp & " order by 1 asc "
 ElseIf (Flg_Pais$ = "") Then
    sqOp = " select * from "
    sqOp = sqOp & " ( select 615 as cod_orden ,'Registro Certificado Dev.Deb.' as vta_glosadif from dual "
    sqOp = sqOp & " union "
    sqOp = sqOp & " select 62 as cod_orden ,'Registro Certificado CMR' as vta_glosadif from dual "
    sqOp = sqOp & " union "
    sqOp = sqOp & " select 64 as cod_orden ,'Registro Certificado TBK' as vta_glosadif from dual "
    sqOp = sqOp & " union "
    sqOp = sqOp & "  select 63 as cod_orden ,'Registro Certificado Prosegur' as vta_glosadif from dual "
    sqOp = sqOp & " union "
    sqOp = sqOp & "  select 66 as cod_orden ,'Registro Certificado Rescate Cheque' as vta_glosadif from dual "
    sqOp = sqOp & " union "
    sqOp = sqOp & "  select 68 as cod_orden ,'DepCheq' as vta_glosadif from dual " 'CBR GSCFIN-2993
    sqOp = sqOp & " union "
    sqOp = sqOp & "SELECT c.vta_coddif, c.vta_glosadif "
    sqOp = sqOp & " From   vta_" & Flg_Pais$ & "concepdif c, sap_concepdif cc "
    sqOp = sqOp & " where c.vta_coddif = cc.sap_codigo "
    sqOp = sqOp & " and  cc.cod_pais = 'FR' "
    sqOp = sqOp & " and  cc.cod_epresa = 'FR'"
    sqOp = sqOp & " and cc.vta_coddif not in (6))t "
     sqOp = sqOp & " order by t.cod_orden "
ElseIf (Flg_Pais$ = "FACO") Then
    'sqOp = " select * from "
    'sqOp = sqOp & " ( select 615 as cod_orden ,'Registro Certificado Dev.Deb.' as vta_glosadif from dual "
    'sqOp = sqOp & " union "
    'sqOp = sqOp & " select 62 as cod_orden ,'Registro Certificado CMR' as vta_glosadif from dual "
    'sqOp = sqOp & " union "
    'sqOp = sqOp & " select 64 as cod_orden ,'Registro Certificado TBK' as vta_glosadif from dual "
    'sqOp = sqOp & " union "
    'sqOp = sqOp & "  select 63 as cod_orden ,'Registro Certificado Prosegur' as vta_glosadif from dual "
    'sqOp = sqOp & " union "
    'sqOp = sqOp & "  select 66 as cod_orden ,'Registro Certificado Rescate Cheque' as vta_glosadif from dual "
    'sqOp = sqOp & " union "
    'sqOp = sqOp & "SELECT c.vta_coddif, c.vta_glosadif "
    'sqOp = sqOp & " From   vta_" & Flg_Pais$ & "concepdif c, sap_concepdif cc "
    'sqOp = sqOp & " where c.vta_coddif = cc.sap_codigo "
    'sqOp = sqOp & " and  cc.cod_pais = '" & Flg_Pais$ & "' "
    'sqOp = sqOp & " and  cc.cod_epresa = '" & Flg_Pais$ & "' "
    'sqOp = sqOp & " and cc.vta_coddif not in (6))t "
    'sqOp = sqOp & " order by t.cod_orden "
    
    'sqOp = " select * from "
    'sqOp = sqOp & "( select t1.cod as cod_orden,t1.glosa from (SELECT to_char(c.vta_coddif) as cod,c.vta_glosadif as glosa FROM VTA_FACOCONCEPDIF C where c.vta_coddif not in (6)) t1 ,"
    'sqOp = sqOp & "         (select d.sap_codigo as cod from sap_concepdif d where d.cod_pais = 'FACO') t3"
    'sqOp = sqOp & " Where t1.cod = t3.cod"
    'sqOp = sqOp & " Union"
    'sqOp = sqOp & " select '6'||t2.cod as cod_orden,t2.glosa from (select p.vta_ccodigo as cod,p.vta_xglosa as glosa from vta_facoparam p where p.vta_ccodtipo = 60) t2,"
    'sqOp = sqOp & " (select d.sap_codigo as cod from sap_concepdif d where d.cod_pais = 'FACO') t3 "
    'sqOp = sqOp & " Where t2.cod = t3.cod )t "
    'sqOp = sqOp & " order by t.cod_orden "
    
    'XINTEC CCG
    sqOp = " select * from "
    sqOp = sqOp & " ( select t1.cod as cod_orden, t1.glosa from (SELECT to_char(c.vta_coddif) as cod,c.vta_glosadif as glosa FROM VTA_FACOCONCEPDIF C) t1 , "
    sqOp = sqOp & " (select d.sap_codigo as cod from sap_concepdif d where d.cod_pais = 'FACO') t3 "
    sqOp = sqOp & " Where t1.cod = t3.cod and t1.cod not in (6) "
    sqOp = sqOp & " Union "
    sqOp = sqOp & " select '6'||t2.cod as cod_orden, t2.glosa from (select (case when to_number(p.vta_ccodigo) < 10 then '0'||p.vta_ccodigo else p.vta_ccodigo end) as cod ,p.vta_xglosa as glosa from vta_facoparam p where p.vta_ccodtipo = 60) t2, "
    sqOp = sqOp & " (select d.sap_codigo as cod from sap_concepdif d where d.cod_pais = 'FACO') t3 "
    sqOp = sqOp & " where t2.cod = t3.cod and t2.cod not in (6))t "
    sqOp = sqOp & " order by t.cod_orden "
    
ElseIf (Flg_Pais$ = "PER") Then
     
sqOp = " select * from "
sqOp = sqOp & " (select to_number(t1.cod) as cod_orden, "
sqOp = sqOp & "  t1.Glosa "
sqOp = sqOp & "  from (SELECT to_char(c.vta_coddif) as cod, "
sqOp = sqOp & "  c.vta_glosadif as glosa "
sqOp = sqOp & "  FROM VTA_PERCONCEPDIF C) t1, "
sqOp = sqOp & " (select d.sap_codigo as cod "
sqOp = sqOp & "  from sap_concepdif d "
sqOp = sqOp & "  where d.cod_pais = 'PER') t3 "
sqOp = sqOp & "  Where t1.cod = t3.cod and t1.cod not in (6,28,9) "
sqOp = sqOp & " Union "

'sqOp = sqOp & "  select to_number('6'||p.vta_ccodigo) as cod_orden, "
'sqOp = sqOp & "  p.vta_xglosa as glosa "
'sqOp = sqOp & "  from  vta_perparam p "
'sqOp = sqOp & "  where p.vta_ccodtipo = 6 and p.vta_ccodigo IN ('2') "

 sqOp = sqOp & " select to_number(d.vta_cod_tarj) as cod_orden, "
 sqOp = sqOp & " d.vta_glo_traj as glosa "
 sqOp = sqOp & " from vta_PERdettarj d "
 sqOp = sqOp & " Where  d.vta_cod_tarj IN (7002,7001) "
 sqOp = sqOp & " Union "
 sqOp = sqOp & "  select to_number(p.vta_cod_tarj) as cod_orden, "
 sqOp = sqOp & "  'Fal/sob TarjBanc '||p.vta_glo_traj as glosa "
 sqOp = sqOp & "  from  vta_PERdettarj p "
 sqOp = sqOp & "  where p.vta_cod_tarj IN (101, 102, 103, 104, 105, 106, 107)  "
 sqOp = sqOp & " Union "
 sqOp = sqOp & "  select to_number(p.vta_ccodtipo) as cod_orden, "
 sqOp = sqOp & "  p.vta_xglosa as glosa "
 sqOp = sqOp & "  from  vta_PERparam p "
 sqOp = sqOp & "  where p.vta_ccodtipo IN (2005) "
 sqOp = sqOp & " Union "
 sqOp = sqOp & "  select to_number(p.vta_cod_tarj) as cod_orden, "
 sqOp = sqOp & "  'Fal/sob '||p.vta_glo_traj as glosa "
 sqOp = sqOp & "  from  vta_PERdettarj p "
 sqOp = sqOp & "  where p.vta_cod_tarj IN (1000, 6001, 1001)) t "
 sqOp = sqOp & " order by t.cod_orden "
 
'CCG xintec MPAM MAPE SPOR 28-04-2020
ElseIf (PAIS$ = "HTPE" Or PAIS$ = "HTOR" Or PAIS$ = "MPAM" Or PAIS$ = "MAPE" Or PAIS$ = "SPOR") Then
    sqOp = " select * from "
    sqOp = sqOp & " (select to_number(t1.cod) as cod_orden, "
    sqOp = sqOp & "  t1.Glosa "
    sqOp = sqOp & "  from (SELECT to_char(c.vta_coddif) as cod, "
    sqOp = sqOp & "  c.vta_glosadif as glosa "
    sqOp = sqOp & "  FROM VTA_" & Flg_Pais$ & "CONCEPDIF C) t1, "
    sqOp = sqOp & " (select d.sap_codigo as cod "
    sqOp = sqOp & "  from sap_concepdif d "
    sqOp = sqOp & "  where d.cod_pais = '" & PAIS$ & "') t3 "
    sqOp = sqOp & "  Where t1.cod = t3.cod and t1.cod not in (6,28) "
    sqOp = sqOp & " Union "

    sqOp = sqOp & " select to_number(d.vta_cod_tarj) as cod_orden, "
    sqOp = sqOp & " d.vta_glo_traj as glosa "
    sqOp = sqOp & " from vta_" & Flg_Pais$ & "dettarj d "
    sqOp = sqOp & " Where  d.vta_cod_tarj IN (7002,7001) "
    sqOp = sqOp & " Union "
    sqOp = sqOp & "  select to_number(p.vta_cod_tarj) as cod_orden, "
    sqOp = sqOp & "  'Fal/sob TarjBanc '||p.vta_glo_traj as glosa "
    sqOp = sqOp & "  from  vta_" & Flg_Pais$ & "dettarj p "
    sqOp = sqOp & "  where p.vta_cod_tarj IN (101, 102, 103, 104, 105, 106, 107)  "
    'nk xintec HTPE 16-02-2020
    sqOp = sqOp & "         Union "
    sqOp = sqOp & "         select to_number(sb.vta_cod_tarj) as cod_orden, "
    sqOp = sqOp & "                'Fal/sob Vale Alimento ' || sb.vta_glo_traj as glosa "
    sqOp = sqOp & "           from vta_" & Flg_Pais$ & "dettarj sb "
    sqOp = sqOp & "          Where sb.vta_cod_tarj IN (5501,5502,5503) "
    sqOp = sqOp & " Union "
    sqOp = sqOp & "  select to_number(p.vta_ccodtipo) as cod_orden, "
    sqOp = sqOp & "  p.vta_xglosa as glosa "
    sqOp = sqOp & "  from  vta_" & Flg_Pais$ & "param p "
    sqOp = sqOp & "  where p.vta_ccodtipo IN (2005) "
    
    
    
    sqOp = sqOp & " Union "
    sqOp = sqOp & "  select to_number(p.vta_cod_tarj) as cod_orden, "
    sqOp = sqOp & "  'Fal/sob '||p.vta_glo_traj as glosa "
    sqOp = sqOp & "  from  vta_" & Flg_Pais$ & "dettarj p "
    sqOp = sqOp & "  where p.vta_cod_tarj IN (1000, 6001, 1001)) t "
    sqOp = sqOp & " order by t.cod_orden "
       
ElseIf (Flg_Pais$ = "FAOR" Or PAIS$ = "FAIQ") Then
    
sqOp = " select * from "
sqOp = sqOp & " (select to_number(t1.cod) as cod_orden, "
sqOp = sqOp & "  t1.Glosa "
sqOp = sqOp & "  from (SELECT to_char(c.vta_coddif) as cod, "
sqOp = sqOp & "  c.vta_glosadif as glosa "
sqOp = sqOp & "  FROM VTA_FAORCONCEPDIF C) t1, "
sqOp = sqOp & "  (select d.sap_codigo as cod "
sqOp = sqOp & "  from sap_concepdif d "
sqOp = sqOp & "  where d.cod_pais = 'FAOR') t3 "
sqOp = sqOp & "  Where t1.cod = t3.cod and t1.cod not in (28,6,9) "
sqOp = sqOp & " Union "

'sqOp = sqOp & "  select to_number('6'||p.vta_ccodigo) as cod_orden, "
'sqOp = sqOp & "  p.vta_xglosa as glosa "
'sqOp = sqOp & "  from  vta_faorparam p "
'sqOp = sqOp & "  where p.vta_ccodtipo = 6 and p.vta_ccodigo IN ('2') "

sqOp = sqOp & " select to_number(d.vta_cod_tarj) as cod_orden, "
sqOp = sqOp & " d.vta_glo_traj as glosa "
sqOp = sqOp & " from vta_FAORdettarj d "
sqOp = sqOp & " Where  d.vta_cod_tarj IN (7002,7001) "

sqOp = sqOp & " Union "
sqOp = sqOp & "  select to_number(p.vta_cod_tarj) as cod_orden, "
sqOp = sqOp & "  'Fal/sob TarjBanc '||p.vta_glo_traj as glosa "
sqOp = sqOp & "  from  vta_FAORdettarj p "
sqOp = sqOp & "  where p.vta_cod_tarj IN (101, 102, 103, 104, 105, 106, 107)  "
sqOp = sqOp & " Union "
sqOp = sqOp & "  select to_number(p.vta_ccodtipo) as cod_orden, "
sqOp = sqOp & "  p.vta_xglosa as glosa "
sqOp = sqOp & "  from  vta_FAORparam p "
sqOp = sqOp & "  where p.vta_ccodtipo IN (2005) "
sqOp = sqOp & " Union "
sqOp = sqOp & "  select to_number(p.vta_cod_tarj) as cod_orden, "
sqOp = sqOp & "  'Fal/sob '||p.vta_glo_traj as glosa "
sqOp = sqOp & "  from  vta_FAORdettarj p "
sqOp = sqOp & "  where p.vta_cod_tarj IN (1000, 6001, 1001)) t "
sqOp = sqOp & " order by t.cod_orden  "
    
ElseIf (Flg_Pais$ = "FAOR" And PAIS$ = "FAIQ") Then
   
sqOp = " select * from "
sqOp = sqOp & " (select to_number(t1.cod) as cod_orden, "
sqOp = sqOp & "  t1.Glosa "
sqOp = sqOp & "  from (SELECT to_char(c.vta_coddif) as cod, "
sqOp = sqOp & "  c.vta_glosadif as glosa "
sqOp = sqOp & "  FROM VTA_FAORCONCEPDIF C) t1, "
sqOp = sqOp & "  (select d.sap_codigo as cod "
sqOp = sqOp & "  from sap_concepdif d "
sqOp = sqOp & "  where d.cod_pais = 'FAOR') t3 "
sqOp = sqOp & "  Where t1.cod = t3.cod and t1.cod not in (28,6,9) "
sqOp = sqOp & " Union "

'sqOp = sqOp & "  select to_number('6'||p.vta_ccodigo) as cod_orden, "
'sqOp = sqOp & "  p.vta_xglosa as glosa "
'sqOp = sqOp & "  from  vta_faorparam p "
'sqOp = sqOp & "  where p.vta_ccodtipo = 6 and p.vta_ccodigo IN ('2') "

sqOp = sqOp & " select to_number(d.vta_cod_tarj) as cod_orden, "
sqOp = sqOp & " d.vta_glo_traj as glosa "
sqOp = sqOp & " from vta_FAORdettarj d "
sqOp = sqOp & " Where  d.vta_cod_tarj IN (7002,7001) "

sqOp = sqOp & " Union "
sqOp = sqOp & "  select to_number(p.vta_cod_tarj) as cod_orden, "
sqOp = sqOp & "  'Fal/sob TarjBanc '||p.vta_glo_traj as glosa "
sqOp = sqOp & "  from  vta_FAORdettarj p "
sqOp = sqOp & "  where p.vta_cod_tarj IN (101, 102, 103, 104, 105, 106, 107)  "
sqOp = sqOp & " Union "
sqOp = sqOp & "  select to_number(p.vta_cod_tarj) as cod_orden, "
sqOp = sqOp & "  'Fal/sob '||p.vta_glo_traj as glosa "
sqOp = sqOp & "  from  vta_FAORdettarj p "
sqOp = sqOp & "  where p.vta_cod_tarj IN (1000, 6001, 1001)) t "
sqOp = sqOp & " order by t.cod_orden  "

    
End If
    
    
On Error GoTo oraerror
Call conex.Open(sqOp)

   'cmbOpera.AddItem "TODOS"
   For i = 1 To conex.RecordCount
  
      cod = conex.Fields(0).Value
      nombre = conex.Fields(1).Value
      
      cmbOpera.AddItem Right("     " & cod, 5) & "-" & nombre
      
      conex.MoveNext
   
   Next i



Set Consulta.ActiveConnection = Nothing

Exit Function
   
oraerror:
   Set Consulta.ActiveConnection = Nothing
   SystemMsg = "Error al Cargar Local"
   frmLogOraError.Show 1
   Exit Function


End Function
Private Function listaFecha()
    cmbFecha.AddItem "Fecha Venta"
    cmbFecha.AddItem "Fecha Contable"
    cmbFecha.AddItem "Fecha Envio"
End Function
Private Function cargaEstado()
Dim cod, nombre As String
Set conex = CreateObject("ADODB.Recordset")
With conex
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

sqE = " select e.n_idestadoenvio,e.a_estadoenvio "
sqE = sqE & " from sap_estadoenvios e "
sqE = sqE & " order by e.n_idestadoenvio "

On Error GoTo oraerror
Call conex.Open(sqE)

'cmbEstado.AddItem "TODOS"
 For i = 1 To conex.RecordCount
  
      cod = conex.Fields(0).Value
      nombre = conex.Fields(1).Value
      
      cmbEstado.AddItem nombre
      'cmbEstado.AddItem Right("     " & cod, 5) & "-" & nombre
      
      conex.MoveNext
   
   Next i

Set Consulta.ActiveConnection = Nothing

Exit Function
   
oraerror:
   Set Consulta.ActiveConnection = Nothing
   SystemMsg = "Error al Cargar Estado"
   frmLogOraError.Show 1
   Exit Function
   
End Function

Private Function listarAsociacion(ByVal Todos As String, ByVal num As String)
Dim codLocal, nomLocal, rutTrans, nomTrans
On Error GoTo oraerror

If (cmbLocal.Text = "") Then
    MsgBox " Seleccione un Local "
    Screen.MousePointer = 0
    Exit Function
End If

If (cmbOpera.Text = "") Then
    MsgBox " Seleccione un Operacion "
    Screen.MousePointer = 0
    Exit Function
End If


If (cmbFecha.Text = "") Then
    MsgBox " Seleccione un Tipo de Fecha "
    Screen.MousePointer = 0
    Exit Function
Else
    If (cmbFecha.Text = "Fecha Venta") Then
        tipoFecha = "D_FECHA_VENTA"
    ElseIf (cmbFecha.Text = "Fecha Contable") Then
        tipoFecha = "D_FECHA_CONTABLE"
    ElseIf (cmbFecha.Text = "Fecha Envio") Then
        tipoFecha = "D_FECHA_DOCUMENTO"
    End If
End If

filEstado = cmbEstado.Text
If (cmbEstado.Text = "") Then 'If (cmbEstado.Text = "TODOS") Then
    'filEstado = 0
    MsgBox " Seleccione un Tipo de Estado "
    Exit Function
Else
    'arrEstado = Split(cmbEstado.Text, "-")
    'estadoVal = Trim(arrEstado(1))
    'filEstado = estadoVal
    filEstado = cmbEstado.Text
End If

If (validarFecha(dtpFechIni.Value, dtpFechTer.Value) = False) Then
     MsgBox " El Rango de Dias es mayor a " & cantidadDias & " dias que es lo Permitido "
     Exit Function
End If



If (cmbLocal.Text <> "TODOS") Then
    arrLocal = Split(cmbLocal.Text, "-")
    codLocal = Trim(arrLocal(0))
Else
    codLocal = 0
End If
If (cmbOpera.Text <> "TODOS") Then
    arrOpera = Split(cmbOpera.Text, "-")
    codOpera = Trim(arrOpera(0))
Else
    codOpera = 0
End If


'If (Todos <> "T") Then

    If (Flg_Pais$ = "SFCL" And filEstado = "POR ENVIAR") Then
        If (validarAux = True) Then
            MsgBox "No se puede Realizar la busqueda, por favor intente mas tarde... "
            Exit Function
        
        End If
    End If

'End If

Fechaini = Format(dtpFechIni.Value, "dd/MMMM/yyyy")
FechaTer = Format(dtpFechTer.Value, "dd/MMMM/yyyy")

imgCarga.Visible = True

Call sleep(2)

If (Flg_Pais$ = "SFCL") Then
    If (codOpera <> 17 And codLocal <> 0) Then
        If (validar(codOpera, codLocal) = False) Then
            MsgBox "No existe Asociacion entre el Local y la Operacion "
            Exit Function
        End If
    End If
ElseIf (Flg_Pais$ = "") Then
    If (codOpera <> 22 And codLocal <> 0) Then
        If (validar(codOpera, codLocal) = False) Then
            MsgBox "No existe Asociacion entre el Local y la Operacion "
            Exit Function
        End If
    End If
Else
    'XINTEC CCG
    If (codOpera <> 22 And codLocal <> 0) Then
        If (validar(codOpera, codLocal) = False) Then
            MsgBox "No existe Asociacion entre el Local y la Operacion "
            Exit Function
        End If
    End If
End If
'frmwait.Show
'If (Todos <> "T") Then
        'xintec 08-05-2019
        idAleatorioGuid = 0
        idAleatorioGuid = CLng((100 - 999999) * Rnd + 999999)
        idAleatorio = CLng((1000 - 9999) * Rnd + 9999)
        
        If (Flg_Pais$ = "") Then
            idAleatorio = "16900"
        End If
        
        'If (num = 2) Then
         '   idAleatorio = hdIdAleatorio.Text
        'End If
        
        hdIdAleatorio.Text = idAleatorio
        
        If (cargarTabla(codOpera, codLocal, Fechaini, FechaTer, tipoFecha, filEstado, idAleatorioGuid, idAleatorio) = False) Then
            MsgBox " No Existe Registros Asociados para estas Fechas "
            imgCarga.Visible = False
            Screen.MousePointer = 0
            Exit Function
        End If
'End If

Set conex = CreateObject("ADODB.Recordset")
With conex
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

Grid1.Clear
If (cmbEstado.Text = "CON EXITO EN SAP" Or cmbEstado.Text = "CON ERROR EN SAP") Then
    Grid1.Cols = 22
Else
    Grid1.Cols = 21 '04-11 Correcion decimales
End If
Grid1.Rows = 1

If (Flg_Pais$ = "") Then
    Grid1.ColWidth(0) = 600
'CCG xintec MAPE MPAM SPOR 28-04-2020
ElseIf (Flg_Pais$ = "FACO" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "FAIQ" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE") Then
    Grid1.ColWidth(0) = 600
Else
    Grid1.ColWidth(0) = 0
End If
Grid1.ColWidth(1) = 3500
Grid1.ColWidth(2) = 1100
Grid1.ColWidth(3) = 600
Grid1.ColWidth(4) = 1000
Grid1.ColWidth(5) = 1200
Grid1.ColWidth(6) = 800
Grid1.ColWidth(7) = 500
Grid1.ColWidth(8) = 1200
Grid1.ColWidth(9) = 1200
Grid1.ColWidth(10) = 1200
Grid1.ColWidth(11) = 3700
Grid1.ColWidth(12) = 1200
Grid1.ColWidth(13) = 400
Grid1.ColWidth(14) = 2000
Grid1.ColWidth(15) = 4100
Grid1.ColWidth(16) = 1000
Grid1.ColWidth(17) = 1000
Grid1.ColWidth(18) = 1000

If (cmbEstado.Text = "CON EXITO EN SAP" Or cmbEstado.Text = "CON ERROR EN SAP") Then
    Grid1.ColWidth(19) = 2000
    Grid1.ColWidth(20) = 3700
    Grid1.ColWidth(21) = 0
Else
    Grid1.ColWidth(19) = 0
    Grid1.ColWidth(20) = 0 '04-11 Correcion decimales
End If

Grid1.ColAlignment(0) = 4
Grid1.ColAlignment(1) = 4
Grid1.ColAlignment(2) = 4
Grid1.ColAlignment(3) = 4
Grid1.ColAlignment(4) = 4
Grid1.ColAlignment(5) = 4
Grid1.ColAlignment(6) = 4
Grid1.ColAlignment(7) = 4
Grid1.ColAlignment(8) = 8
Grid1.ColAlignment(9) = 4
Grid1.ColAlignment(10) = 4
Grid1.ColAlignment(11) = 4
Grid1.ColAlignment(12) = 4
Grid1.ColAlignment(13) = 4
Grid1.ColAlignment(14) = 4
Grid1.ColAlignment(15) = 4
Grid1.ColAlignment(16) = 4
Grid1.ColAlignment(17) = 4



If (cmbEstado.Text = "CON EXITO EN SAP" Or cmbEstado.Text = "CON ERROR EN SAP") Then
    Grid1.ColAlignment(18) = 4
    Grid1.ColAlignment(19) = 4
    Grid1.ColAlignment(20) = 4
Else
    Grid1.ColAlignment(18) = 4
End If

If (Flg_Pais$ = "") Then
 Grid1.TextMatrix(0, 0) = "Todos"
End If
'CCG xintec MAPE MPAM SPOR 28-04-2020
If (Flg_Pais$ = "FACO" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "FAIQ" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "MAPE") Then
 Grid1.TextMatrix(0, 0) = "Todos"
End If
'Grid1.TextMatrix(0, 0) = ""
Grid1.TextMatrix(0, 1) = "N° Paquete"
Grid1.TextMatrix(0, 2) = "Operacion."
Grid1.TextMatrix(0, 3) = "Mov"
If (Flg_Pais$ = "SFCL") Then
    If (codOpera = 17) Then
        Grid1.TextMatrix(0, 4) = "Fech Con."
    Else
        Grid1.TextMatrix(0, 4) = "Fech Car."
    End If
ElseIf (Flg_Pais$ = "") Then
     If (codOpera = 22) Then
        Grid1.TextMatrix(0, 4) = "Fech Con."
    Else
        Grid1.TextMatrix(0, 4) = "Fech Car."
    End If
Else
    If (codOpera = 22) Then
        Grid1.TextMatrix(0, 4) = "Fech Con."
    Else
        Grid1.TextMatrix(0, 4) = "Fech Car."
    End If
End If
Grid1.TextMatrix(0, 5) = "Fech Doc."
Grid1.TextMatrix(0, 6) = "Moneda"
Grid1.TextMatrix(0, 7) = "Soc"
Grid1.TextMatrix(0, 8) = "Monto"
Grid1.TextMatrix(0, 9) = "Fech Ven."
If (Flg_Pais$ = "SFCL") Then
    If (codOpera = 17) Then
        Grid1.TextMatrix(0, 10) = "Fech Envio."
    Else
        Grid1.TextMatrix(0, 10) = "Fech Con."
    End If
ElseIf (Flg_Pais$ = "") Then
    If (codOpera = 22) Then
        Grid1.TextMatrix(0, 10) = "Fech Envio."
   Else
        Grid1.TextMatrix(0, 10) = "Fech Con."
    End If
Else
    If (codOpera = 22) Then
        Grid1.TextMatrix(0, 10) = "Fech Envio."
    Else
        Grid1.TextMatrix(0, 10) = "Fech Con."
    End If
End If
Grid1.TextMatrix(0, 11) = "Guid"
Grid1.TextMatrix(0, 12) = "BP"
Grid1.TextMatrix(0, 13) = "Loc"
Grid1.TextMatrix(0, 14) = "Estado"
Grid1.TextMatrix(0, 15) = "Descripcion"
Grid1.TextMatrix(0, 16) = "numDepo"
Grid1.TextMatrix(0, 17) = "N° Pareo"
Grid1.TextMatrix(0, 18) = "Grupo"


If (cmbEstado.Text = "CON EXITO EN SAP" Or cmbEstado.Text = "CON ERROR EN SAP") Then
    Grid1.TextMatrix(0, 19) = "N° Sap"
    Grid1.TextMatrix(0, 20) = "Descripcion Problema"
    Grid1.TextMatrix(0, 21) = ""
Else
    Grid1.TextMatrix(0, 19) = ""
    Grid1.TextMatrix(0, 20) = ""
End If
fila = 1

sq = " select "
sq = sq & " e.a_numero_paquete, "
sq = sq & " e.a_operacion, "
sq = sq & " e.a_movimiento, "
sq = sq & " e.n_idpareo, "
sq = sq & " e.d_fecha_documento, "
sq = sq & " e.a_moneda, "
sq = sq & " e.a_sociedad, "
sq = sq & " e.n_monto, "
sq = sq & " e.d_fecha_venta, "
sq = sq & " e.d_fecha_contable, "
sq = sq & " e.a_id_guid, "
sq = sq & " e.a_bp, "
sq = sq & " e.n_mlocal, "
sq = sq & " e.a_estado, "
sq = sq & " e.a_descripcion, "
'xintec 08-05-2019
sq = sq & " nvl(e.n_numdeposito,0), "
sq = sq & " nvl(e.n_idpareo_sap,0), "
sq = sq & " nvl(e.a_tipogroup_sap,'') "


If (cmbEstado.Text = "CON EXITO EN SAP" Or cmbEstado.Text = "CON ERROR EN SAP") Then
    sq = sq & " ,nvl(e.a_numero_sap,0), "
    sq = sq & " nvl(e.a_descripcion_problema,' ') "
End If

If (Flg_Pais$ = "SFCL") Then
    sq = sq & " FROM vta_envioContab e "
ElseIf (Flg_Pais$ = "") Then
    sq = sq & " FROM vta_envioContab_fr e where e.c_idbusqueda = '" & idAleatorioGuid & "'"
ElseIf (Flg_Pais$ = "FAOR" And PAIS$ = "FAIQ") Then
    sq = sq & " FROM vta_envioContab_" & PAIS$ & " e where e.c_idbusqueda = '" & idAleatorioGuid & "'"
'CCG xintec HTPE || HTOR || MAPE || MPAM || SPOR 28-04-2020
ElseIf (PAIS$ = "HTPE" Or PAIS$ = "HTOR" Or PAIS$ = "MPAM" Or PAIS$ = "SPOR" Or PAIS$ = "MAPE") Then
    sq = sq & " FROM vta_envioContab_" & PAIS$ & " e where e.c_idbusqueda = '" & idAleatorioGuid & "'"
Else
    sq = sq & " FROM vta_envioContab_" & Flg_Pais$ & " e where e.c_idbusqueda = '" & idAleatorioGuid & "'"
End If

If (Flg_Pais$ <> "SFCL") Then
    sq = sq & " and rownum < 16000 "
Else
    sq = sq & " where rownum < 16000 "
End If

On Error GoTo oraerror
Call conex.Open(sq)

canFilas = conex.RecordCount

cantidadRegistro = 0
montototalIni = 0

If (canFilas > 0) Then


For i = 0 To canFilas - 1

    paquete = conex.Fields(0).Value
    operacion = conex.Fields(1).Value
    movimiento = conex.Fields(2).Value
    pareo = conex.Fields(3).Value
    fechDocu = conex.Fields(4).Value
    monedad = conex.Fields(5).Value
    sociedad = conex.Fields(6).Value
    Monto = conex.Fields(7).Value
    fechaVen = conex.Fields(8).Value
    fechCont = conex.Fields(9).Value
    Guid = conex.Fields(10).Value
    bp = conex.Fields(11).Value
    localResult = conex.Fields(12).Value
    estado = conex.Fields(13).Value
    descripcion = conex.Fields(14).Value
    numdepo = conex.Fields(15).Value
    numPareo = conex.Fields(16).Value
    tipoGrou = conex.Fields(17).Value
    
    
    If (cmbEstado.Text = "CON EXITO EN SAP" Or cmbEstado.Text = "CON ERROR EN SAP") Then
        numSap = conex.Fields(18).Value
        descPro = conex.Fields(19).Value
    End If
    
    Grid1.AddItem " "
    Grid1.row = fila
    
    Grid1.TextMatrix(fila, 0) = ""
    
    If (Todos = "T" And estado <> "ENVIADO A SAP") Then
        Grid1.CellPictureAlignment = 4
        Set Grid1.CellPicture = imgOk.Picture
        If (estado = "CON ERROR EN SAP") Then
            Grid1.TextMatrix(fila, 21) = Todos
        Else
            Grid1.TextMatrix(fila, 19) = Todos
        End If
    End If

    'CCG xintec MAPE || MPAM || SPOR 28-04-2020
    If (Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "MAPE") Then
        cantidadRegisto = (CDbl(cantidadRegisto) + 1)
        montototalIni = (CDbl(Format(montototalIni, "#,##0.00")) + CDbl(Format(Monto, "#,##0.00")))
        MontoTotal = (montototalIni)
        monpun = Format(Monto, "#,##0.00")
    Else
        cantidadRegisto = (CDbl(cantidadRegisto) + 1)
        montototalIni = (CDbl(montototalIni) + CDbl(Monto))
        MontoTotal = (montototalIni)
        'monpun = Monto
        monpun = Format(Monto, "##,##")
    End If

   
    
    Grid1.TextMatrix(fila, 1) = paquete
    Grid1.TextMatrix(fila, 2) = operacion
    Grid1.TextMatrix(fila, 3) = movimiento
    Grid1.TextMatrix(fila, 4) = pareo
    Grid1.TextMatrix(fila, 5) = fechDocu
    Grid1.TextMatrix(fila, 6) = monedad
    Grid1.TextMatrix(fila, 7) = sociedad
    Grid1.TextMatrix(fila, 8) = monpun
    Grid1.TextMatrix(fila, 9) = fechaVen
    Grid1.TextMatrix(fila, 10) = fechCont
    Grid1.TextMatrix(fila, 11) = Guid
    Grid1.TextMatrix(fila, 12) = bp
    Grid1.TextMatrix(fila, 13) = localResult
    Grid1.TextMatrix(fila, 14) = estado
    Grid1.TextMatrix(fila, 15) = descripcion
    Grid1.TextMatrix(fila, 16) = numdepo
    Grid1.TextMatrix(fila, 17) = numPareo
    Grid1.TextMatrix(fila, 18) = tipoGrou
    If (cmbEstado.Text = "CON EXITO EN SAP" Or cmbEstado.Text = "CON ERROR EN SAP") Then
        Grid1.TextMatrix(fila, 19) = numSap
        Grid1.TextMatrix(fila, 20) = descPro
    Else
        Grid1.TextMatrix(fila, 20) = Monto
    End If
fila = fila + 1
conex.MoveNext

txtCantidad.Caption = cantidadRegisto
'CCG xintec MAPE MPAM SPOR  28-04-2020
If (Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "MAPE") Then
    MontoTotal = Format(MontoTotal, "#,##0.00")
Else
    MontoTotal = Format(MontoTotal, "##,##")
End If
txtTotal.Caption = MontoTotal

Next i
Else
    MontoTotal = 0
    txtTotal.Caption = 0
    txtCantidad.Caption = 0
    txtTotal.Caption = 0
    imgCarga.Visible = False
    If num <> 2 Then
        MsgBox " No Existe Registros para estas Fechas "
        Screen.MousePointer = 0
        txtCantidad.Caption = 0
        txtTotal.Caption = 0
    End If
    Exit Function
End If

'XINTEC CCG
If (Flg_Pais$ = "") Then
    Call borrarBusqueda(idAleatorioGuid)
'CCG xintec MAPE MPAM SPOR 28-04-2020
ElseIf (Flg_Pais$ = "FACO" Or Flg_Pais$ = "FAIQ" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "MAPE") Then
    Call borrarBusqueda(idAleatorioGuid)
End If


If (Flg_Pais$ = "SFCL") Then
    If (codOpera = 17 And cmbEstado.Text = "CON ERROR EN SAP") Then
        btnEnviar.Enabled = False
    Else
        btnEnviar.Enabled = True
    End If
ElseIf (Flg_Pais$ = "") Then
    If (codOpera = 22 And cmbEstado.Text = "CON ERROR EN SAP") Then
        'btnEnviar.Enabled = False 'cbranter GSCFIN-2993
        btnEnviar.Enabled = True 'cbranter GSCFIN-2993
    Else
        btnEnviar.Enabled = True
    End If
Else
    'XINTEC CCG
    '---INI---- xintec-nruz 02-12-2026 FCDVT-32: en Colombia se reenvia la 22 CON ERROR EN SAP (antes sin Flg_Pais$ <> "FACO") ----
    'If (codOpera = 22 And cmbEstado.Text = "CON ERROR EN SAP" And Flg_Pais$ <> "FACO") Then
    'xintec-nruz 14-12-2026 FCDVT-27/FCDVT-32: CON ERROR EN SAP como produccion (se revierte el reenvio de la 22 en Colombia)
    If (codOpera = 22 And cmbEstado.Text = "CON ERROR EN SAP") Then
    '---FIN---- xintec-nruz 02-12-2026 FCDVT-32 ----
        btnEnviar.Enabled = False
    Else
        btnEnviar.Enabled = True
    End If
End If
'Unload frmwait
imgCarga.Visible = False

Exit Function

oraerror:
   'SystemMsg = " Problemas al Listar Asociacion "
   MsgBox "Error en," & Err.Description & " - " & Err.Number, vbCritical + vbInformation
   imgCarga.Visible = False
   btnEnviar.Enabled = True
   frmLogOraError.Show 1
   
End Function
Public Sub sleep(PauseTime As Integer)
    Dim start As Single
    start = Timer
   Do While Timer < start + PauseTime
    If (Timer < start) Then 'midnight crossover
        start = start - (86400 + 1)
    End If
    DoEvents   ' Yield to other processes.

    Loop
End Sub



Private Function cargarTabla(ByVal codOpera As String, ByVal codLocal As String, ByVal Fechaini As String, ByVal FechaTer As String, ByVal tipoFecha As String, ByVal filEstado As String, ByVal idAleatorioGuid As String, ByVal idAleatorio As String) As Boolean
Set conexion = CreateObject("ADODB.Recordset")
With conexion
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
'codLocal = 223

'idAleatorio = CLng((1000 - 9999) * Rnd + 9999)

If (Flg_Pais$ = "SFCL") Then
 sq = " declare rs_resultado varchar2(250); "
 sq = sq & " BEGIN "
 sq = sq & " rs_resultado := pkg_f8_int_sap.prc_ins_sel_doc_contab7(" & codLocal & "," & codOpera & ",'" & filEstado & "','" & tipoFecha & "','" & Fechaini & "','" & FechaTer & "','" & idAleatorio & "'); "
 sq = sq & " END;"
ElseIf (Flg_Pais$ = "") Then
    'sq = " select  pkg_fr_f8_int_sap.prc_ins_sel_doc_contab7(" & codLocal & "," & codOpera & ",'" & filEstado & "','" & tipoFecha & "','" & Fechaini & "','" & FechaTer & "','" & idAleatorio & "') from dual "
    sq = " declare rs_resultado varchar2(250); "
    sq = sq & " BEGIN "
    sq = sq & " rs_resultado := pkg_fr_f8_int_sap.prc_ins_sel_doc_contab7(" & idAleatorioGuid & "," & codLocal & "," & codOpera & ",'" & filEstado & "','" & tipoFecha & "','" & Fechaini & "','" & FechaTer & "','" & idAleatorio & "'); "
    sq = sq & " END;"
ElseIf (Flg_Pais$ = "FAOR" And PAIS$ = "FAIQ") Then
    'XINTEC CCG
    sq = " declare rs_resultado varchar2(250); "
    sq = sq & " BEGIN "
    sq = sq & " rs_resultado := pkg_faiq_f8_int_sap.prc_ins_sel_doc_contab7(" & idAleatorioGuid & "," & codLocal & "," & codOpera & ",'" & filEstado & "','" & tipoFecha & "','" & Fechaini & "','" & FechaTer & "','" & idAleatorio & "'); "
    sq = sq & " END;"
'CCG xintec HTPE || HTOR || MAPE || MPAM || SPOR 28-04-2020
ElseIf (PAIS$ = "HTPE" Or PAIS$ = "HTOR" Or PAIS$ = "MPAM" Or PAIS$ = "MAPE" Or PAIS$ = "SPOR") Then
    sq = " declare rs_resultado varchar2(250); "
    sq = sq & " BEGIN "
    sq = sq & " rs_resultado := pkg_" & PAIS$ & "_f8_int_sap.prc_ins_sel_doc_contab7(" & idAleatorioGuid & "," & codLocal & "," & codOpera & ",'" & filEstado & "','" & tipoFecha & "','" & Fechaini & "','" & FechaTer & "','" & idAleatorio & "'); "
    sq = sq & " END;"
Else
    'XINTEC CCG
    'sq = " select  pkg_fr_f8_int_sap.prc_ins_sel_doc_contab7(" & codLocal & "," & codOpera & ",'" & filEstado & "','" & tipoFecha & "','" & Fechaini & "','" & FechaTer & "','" & idAleatorio & "') from dual "
    sq = " declare rs_resultado varchar2(250); "
    sq = sq & " BEGIN "
    sq = sq & " rs_resultado := pkg_" & Flg_Pais$ & "_f8_int_sap.prc_ins_sel_doc_contab7(" & idAleatorioGuid & "," & codLocal & "," & codOpera & ",'" & filEstado & "','" & tipoFecha & "','" & Fechaini & "','" & FechaTer & "','" & idAleatorio & "'); "
    sq = sq & " END;"

End If
On Error GoTo salir
 Call conexion.Open(sq)
 
Set conexion.ActiveConnection = Nothing
cargarTabla = True
    
Exit Function

salir:
    'SystemMsg = Err.Number & " " & Err.Description
    'MsgBox SystemMsg, vbCritical, Me.Caption
    'Set conex.ActiveConnection = Nothing
    cargarTabla = False
    Exit Function
End Function

Private Sub Grid1_Click()

If (codOpera <> "") Then

    arrOpera = Split(cmbOpera.Text, "-")
    codOpera = Trim(arrOpera(0))

End If

'If (Flg_Pais$ = "SFCL") Then
'    If (cmbEstado.Text = "POR ENVIAR" Or (cmbEstado.Text = "CON ERROR EN SAP" And codOpera <> 17)) Then
'
'        If (hdTodos.Text = "T") Then
'            hdTodos.Text = ""
'        Else
'            hdTodos.Text = "T"
'        End If
'
'        Todos = hdTodos.Text
'
'        With Grid1
'        fila = .MouseRow
'        columuna = .MouseCol
'
'        If (.MouseRow = 0 And .MouseCol < 2) Then  '.MouseRow = 0 And .MouseCol = 1
'
'
'             Call listarAsociacion(Todos, 1)
'
'        End If
'
'        End With
'
'    End If
'ElseIf (Flg_Pais$ = "") Then
If (Flg_Pais$ = "") Then
    If (cmbEstado.Text = "POR ENVIAR" Or (cmbEstado.Text = "CON ERROR EN SAP" And codOpera <> 22)) Then

        If (hdTodos.Text = "T") Then
            hdTodos.Text = ""
        Else
            hdTodos.Text = "T"
        End If

        Todos = hdTodos.Text

        With Grid1
        fila = .MouseRow
        columuna = .MouseCol

        If (.MouseRow = 0 And .MouseCol < 2) Then  '.MouseRow = 0 And .MouseCol = 1


             Call listarAsociacion(Todos, 1)

        End If

        End With

    End If
    'XINTEC CCG
Else
    'CCG xintec HTPE || MAPE || MPAM || SPOR 28-04-2020
    If (Flg_Pais$ = "FACO" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "FAIQ" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "MAPE") Then
        '---INI---- xintec-nruz 02-12-2026 FCDVT-32: en Colombia se marca tambien la 22 CON ERROR EN SAP (antes sin Or Flg_Pais$ = "FACO") ----
        'If (cmbEstado.Text = "POR ENVIAR" Or (cmbEstado.Text = "CON ERROR EN SAP" And (codOpera <> 22 Or Flg_Pais$ = "FACO"))) Then
        '---FIN---- xintec-nruz 02-12-2026 FCDVT-32 ----
        'xintec-nruz 14-12-2026 FCDVT-27/FCDVT-32: CON ERROR EN SAP como produccion (la 22 CON ERROR no se marca en Colombia)
        If (cmbEstado.Text = "POR ENVIAR" Or (cmbEstado.Text = "CON ERROR EN SAP" And codOpera <> 22)) Then
            If (hdTodos.Text = "T") Then
                hdTodos.Text = ""
            Else
                hdTodos.Text = "T"
            End If
            Todos = hdTodos.Text
            With Grid1
            fila = .MouseRow
            columuna = .MouseCol
            If (.MouseRow = 0 And .MouseCol < 2) Then  '.MouseRow = 0 And .MouseCol = 1
                 Call listarAsociacion(Todos, 1)
            End If
            End With
        End If
    End If
    
End If
End Sub


Private Function excel()
Dim totcon  As Integer
Dim fila  As Integer

'frmwait.Show
imgCarga.Visible = True

Call sleep(2)

Set apexcel = CreateObject("Excel.application")
apexcel.Workbooks.Add
Set newSheet = apexcel.Worksheets.Add
newSheet.Name = "Buscar"
apexcel.Cells(1, 1).Value = "Asociacion Tienda"

apexcel.Cells(3, 1).Value = Grid1.TextMatrix(0, 1)
apexcel.Cells(3, 2).Value = Grid1.TextMatrix(0, 2)
apexcel.Cells(3, 3).Value = Grid1.TextMatrix(0, 3)
apexcel.Cells(3, 4).Value = Grid1.TextMatrix(0, 4)
apexcel.Cells(3, 5).Value = Grid1.TextMatrix(0, 5)
apexcel.Cells(3, 6).Value = Grid1.TextMatrix(0, 6)
apexcel.Cells(3, 7).Value = Grid1.TextMatrix(0, 7)
apexcel.Cells(3, 8).Value = Grid1.TextMatrix(0, 8)
apexcel.Cells(3, 9).Value = Grid1.TextMatrix(0, 9)
apexcel.Cells(3, 10).Value = Grid1.TextMatrix(0, 10)
apexcel.Cells(3, 11).Value = Grid1.TextMatrix(0, 11)
apexcel.Cells(3, 12).Value = Grid1.TextMatrix(0, 12)
apexcel.Cells(3, 13).Value = Grid1.TextMatrix(0, 13)
apexcel.Cells(3, 14).Value = Grid1.TextMatrix(0, 14)
apexcel.Cells(3, 15).Value = Grid1.TextMatrix(0, 15)
apexcel.Cells(3, 16).Value = Grid1.TextMatrix(0, 16)
apexcel.Cells(3, 17).Value = Grid1.TextMatrix(0, 17)
apexcel.Cells(3, 18).Value = Grid1.TextMatrix(0, 18)

If (cmbEstado.Text = "CON EXITO EN SAP" Or cmbEstado.Text = "CON ERROR EN SAP") Then
    apexcel.Cells(3, 19).Value = Grid1.TextMatrix(0, 19)
    apexcel.Cells(3, 20).Value = Grid1.TextMatrix(0, 20)

End If

d = 4
For i = 1 To Grid1.Rows - 1

    apexcel.Cells(i + 3, 1).Value = Grid1.TextMatrix(i, 1)
    apexcel.Cells(i + 3, 2).Value = Grid1.TextMatrix(i, 2)
    apexcel.Cells(i + 3, 3).Value = Grid1.TextMatrix(i, 3)
    apexcel.Cells(i + 3, 4).Value = Grid1.TextMatrix(i, 4)
    apexcel.Cells(i + 3, 5).Value = Grid1.TextMatrix(i, 5)
    apexcel.Cells(i + 3, 6).Value = Grid1.TextMatrix(i, 6)
    apexcel.Cells(i + 3, 7).Value = Grid1.TextMatrix(i, 7)
    MontoPun = Grid1.TextMatrix(i, 8)
    Monto = Replace(MontoPun, ".", "")
    apexcel.Cells(i + 3, 8).Value = Monto
    apexcel.Cells(i + 3, 9).Value = Grid1.TextMatrix(i, 9)
    apexcel.Cells(i + 3, 10).Value = Grid1.TextMatrix(i, 10)
    apexcel.Cells(i + 3, 11).Value = Grid1.TextMatrix(i, 11)
    apexcel.Cells(i + 3, 12).Value = Grid1.TextMatrix(i, 12)
    apexcel.Cells(i + 3, 13).Value = Grid1.TextMatrix(i, 13)
    apexcel.Cells(i + 3, 14).Value = Grid1.TextMatrix(i, 14)
    apexcel.Cells(i + 3, 15).Value = Grid1.TextMatrix(i, 15)
    apexcel.Cells(i + 3, 16).Value = Grid1.TextMatrix(i, 16)
    apexcel.Cells(i + 3, 17).Value = Grid1.TextMatrix(i, 17)
    apexcel.Cells(i + 3, 18).Value = Grid1.TextMatrix(i, 18)
    'apexcel.cells(i + 3, 4).Value = Format(Trim(Grid1.TextMatrix(i, 6)), "dd-mm-yyyy")
    If (cmbEstado.Text = "CON EXITO EN SAP" Or cmbEstado.Text = "CON ERROR EN SAP") Then
        apexcel.Cells(i + 3, 19).Value = Grid1.TextMatrix(i, 19)
        apexcel.Cells(i + 3, 20).Value = Grid1.TextMatrix(i, 20)
    End If
Next i

'Unload frmwait
imgCarga.Visible = False

apexcel.Visible = True
apexcel.ActiveWindow.Zoom = 90
Set apexcel = Nothing
Screen.MousePointer = vbDefault

End Function

Private Sub Grid1_DblClick()

arrOpera = Split(cmbOpera.Text, "-")
codOpera = Trim(arrOpera(0))
'If (Flg_Pais$ = "SFCL") Then
'        If (cmbEstado.Text = "POR ENVIAR" Or (cmbEstado.Text = "CON ERROR EN SAP" And codOpera <> 17)) Then
'
'            With Grid1
'
'            If .MouseRow > 0 And .MouseCol = 0 Then
'
'
'                If (Grid1.TextMatrix(.MouseRow, 14) <> "ENVIADO A SAP") Then
'
'                    If (cmbEstado.Text = "CON ERROR EN SAP") Then
'
'                        If (Grid1.TextMatrix(.MouseRow, 21) = "V" Or Grid1.TextMatrix(.MouseRow, 21) = "T") Then
'
'                            Grid1.CellAlignment = 4
'                            Grid1.TextMatrix(.MouseRow, 21) = ""
'                            Grid1.CellPictureAlignment = 4
'                            Set Grid1.CellPicture = Nothing
'
'                        Else
'
'                            Grid1.CellAlignment = 4
'                            Grid1.TextMatrix(.MouseRow, 21) = "V"
'                            'Grid1.Visible = False
'                            Grid1.CellPictureAlignment = 4
'                            Set Grid1.CellPicture = imgOk.Picture
'                        End If
'                    Else
'                        If (Grid1.TextMatrix(.MouseRow, 19) = "V" Or Grid1.TextMatrix(.MouseRow, 19) = "T") Then
'
'                           Grid1.CellAlignment = 4
'                            Grid1.TextMatrix(.MouseRow, 19) = ""
'                            Grid1.CellPictureAlignment = 4
'                            Set Grid1.CellPicture = Nothing
'
'                        Else
'
'                            Grid1.CellAlignment = 4
'                            Grid1.TextMatrix(.MouseRow, 19) = "V"
'                            'Grid1.Visible = False
'                            Grid1.CellPictureAlignment = 4
'                           Set Grid1.CellPicture = imgOk.Picture
'                        End If
'                    End If
'
'                End If
'
'             End If
'
'            End With
'
'        End If
'ElseIf (Flg_Pais$ = "") Then

If (Flg_Pais$ = "") Then
    If (cmbEstado.Text = "POR ENVIAR" Or (cmbEstado.Text = "CON ERROR EN SAP" And codOpera <> 22)) Then

            With Grid1

            If .MouseRow > 0 And .MouseCol = 0 Then
                If (Grid1.TextMatrix(.MouseRow, 14) <> "ENVIADO A SAP") Then
                    If (cmbEstado.Text = "CON ERROR EN SAP") Then
                        If (Grid1.TextMatrix(.MouseRow, 21) = "V" Or Grid1.TextMatrix(.MouseRow, 21) = "T") Then
                            Grid1.CellAlignment = 4
                            Grid1.TextMatrix(.MouseRow, 21) = ""
                            Grid1.CellPictureAlignment = 4
                            Set Grid1.CellPicture = Nothing

                        Else

                            Grid1.CellAlignment = 4
                            Grid1.TextMatrix(.MouseRow, 21) = "V"
                            'Grid1.Visible = False
                            Grid1.CellPictureAlignment = 4
                            Set Grid1.CellPicture = imgOk.Picture
                        End If
                    Else
                        If (Grid1.TextMatrix(.MouseRow, 19) = "V" Or Grid1.TextMatrix(.MouseRow, 19) = "T") Then

                            Grid1.CellAlignment = 4
                            Grid1.TextMatrix(.MouseRow, 19) = ""
                            Grid1.CellPictureAlignment = 4
                            Set Grid1.CellPicture = Nothing

                        Else

                            Grid1.CellAlignment = 4
                            Grid1.TextMatrix(.MouseRow, 19) = "V"
                            'Grid1.Visible = False
                            Grid1.CellPictureAlignment = 4
                            Set Grid1.CellPicture = imgOk.Picture
                        End If
                    End If
                End If
            End If
          End With
    End If
Else
'XINTEC CCG
'**********************
'CCG xintec MAPE MPAM SPOR 28-04-2020
If (Flg_Pais$ = "FACO" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "FAIQ" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "MAPE") Then
    '---INI---- xintec-nruz 02-12-2026 FCDVT-32: en Colombia se marca tambien la 22 CON ERROR EN SAP (antes sin Or Flg_Pais$ = "FACO") ----
    'If (cmbEstado.Text = "POR ENVIAR" Or (cmbEstado.Text = "CON ERROR EN SAP" And (codOpera <> 22 Or Flg_Pais$ = "FACO"))) Then
    '---FIN---- xintec-nruz 02-12-2026 FCDVT-32 ----
    'xintec-nruz 14-12-2026 FCDVT-27/FCDVT-32: CON ERROR EN SAP como produccion (la 22 CON ERROR no se marca en Colombia)
    If (cmbEstado.Text = "POR ENVIAR" Or (cmbEstado.Text = "CON ERROR EN SAP" And codOpera <> 22)) Then

            With Grid1

            If .MouseRow > 0 And .MouseCol = 0 Then
                If (Grid1.TextMatrix(.MouseRow, 14) <> "ENVIADO A SAP") Then
                    If (cmbEstado.Text = "CON ERROR EN SAP") Then
                        If (Grid1.TextMatrix(.MouseRow, 21) = "V" Or Grid1.TextMatrix(.MouseRow, 21) = "T") Then
                            Grid1.CellAlignment = 4
                            Grid1.TextMatrix(.MouseRow, 21) = ""
                            Grid1.CellPictureAlignment = 4
                            Set Grid1.CellPicture = Nothing

                        Else

                            Grid1.CellAlignment = 4
                            Grid1.TextMatrix(.MouseRow, 21) = "V"
                            'Grid1.Visible = False
                            Grid1.CellPictureAlignment = 4
                            Set Grid1.CellPicture = imgOk.Picture
                        End If
                    Else
                        If (Grid1.TextMatrix(.MouseRow, 19) = "V" Or Grid1.TextMatrix(.MouseRow, 19) = "T") Then

                            Grid1.CellAlignment = 4
                            Grid1.TextMatrix(.MouseRow, 19) = ""
                            Grid1.CellPictureAlignment = 4
                            Set Grid1.CellPicture = Nothing

                        Else

                            Grid1.CellAlignment = 4
                            Grid1.TextMatrix(.MouseRow, 19) = "V"
                            'Grid1.Visible = False
                            Grid1.CellPictureAlignment = 4
                            Set Grid1.CellPicture = imgOk.Picture
                        End If
                    End If
                End If
            End If
          End With
    End If
End If

'**********************
End If
End Sub

Private Function enviarSap(ByVal paquete As String, ByVal operacion As String, ByVal movimiento As String, ByVal pareo As String, ByVal fechDocu As String, ByVal monedad As String, ByVal sociedad As String, ByVal Monto As String, ByVal fechaVen As String, ByVal fechCont As String, ByVal Guid As String, ByVal bp As String, ByVal localResult As String, ByVal estado As String, ByVal descripcion As String, ByVal numDep As String, ByVal numPareo As String, ByVal tipoGrupo As String) As Boolean

Set conex = CreateObject("ADODB.Recordset")
With conex
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With


 'sq = " declare rs_resultado varchar2(10); "
 'sq = sq & " BEGIN "
 'sq = sq & " rs_resultado := PKG_F8_INT_SAP.PRC_INS_SAP_ENVIADOS('" & paquete & "','" & operacion & "','" & movimiento & "','" & pareo & "','" & fechDocu & "','" & monedad & "','" & sociedad & "','" & Monto & "','" & fechaVen & "','" & fechCont & "','" & Guid & "','" & bp & "','" & localResult & "','" & estado & "','" & descripcion & "'); "
 'sq = sq & " END;"
 
 If (Flg_Pais$ = "SFCL") Then
    sq = "  call PKG_F8_INT_SAP.PRC_INS_SAP_ENVIADOS('" & paquete & "','" & operacion & "','" & movimiento & "','" & pareo & "','" & fechDocu & "','" & monedad & "','" & sociedad & "','" & Monto & "','" & fechaVen & "','" & fechCont & "','" & Guid & "','" & bp & "','" & localResult & "','" & estado & "','" & descripcion & "','" & numDep & "','" & numPareo & "','" & tipoGrupo & "') "
ElseIf (Flg_Pais$ = "") Then
    sq = "  call PKG_FR_F8_INT_SAP.PRC_INS_SAP_ENVIADOS('" & paquete & "','" & operacion & "','" & movimiento & "','" & pareo & "','" & fechDocu & "','" & monedad & "','" & sociedad & "','" & Monto & "','" & fechaVen & "','" & fechCont & "','" & Guid & "','" & bp & "','" & localResult & "','" & estado & "','" & descripcion & "','" & numDep & "','" & numPareo & "','" & tipoGrupo & "') "
ElseIf (Flg_Pais$ = "FAOR" And PAIS$ = "FAIQ") Then
    sq = "  call PKG_" & PAIS$ & "_F8_INT_SAP.PRC_INS_SAP_ENVIADOS('" & paquete & "','" & operacion & "','" & movimiento & "','" & pareo & "','" & fechDocu & "','" & monedad & "','" & sociedad & "','" & Monto & "','" & fechaVen & "','" & fechCont & "','" & Guid & "','" & bp & "','" & localResult & "','" & estado & "','" & descripcion & "','" & numDep & "','" & numPareo & "','" & tipoGrupo & "') "
'CCG xintec HTPE || HTOR || MPAM || MAPE || SPOR 28-04-2020
ElseIf (PAIS$ = "HTPE" Or PAIS$ = "HTOR" Or PAIS$ = "MPAM" Or PAIS$ = "MAPE" Or PAIS$ = "SPOR") Then
    sq = "  call PKG_" & PAIS$ & "_F8_INT_SAP.PRC_INS_SAP_ENVIADOS('" & paquete & "','" & operacion & "','" & movimiento & "','" & pareo & "','" & fechDocu & "','" & monedad & "','" & sociedad & "','" & Monto & "','" & fechaVen & "','" & fechCont & "','" & Guid & "','" & bp & "','" & localResult & "','" & estado & "','" & descripcion & "','" & numDep & "','" & numPareo & "','" & tipoGrupo & "') "
Else
    sq = "  call PKG_" & Flg_Pais$ & "_F8_INT_SAP.PRC_INS_SAP_ENVIADOS('" & paquete & "','" & operacion & "','" & movimiento & "','" & pareo & "','" & fechDocu & "','" & monedad & "','" & sociedad & "','" & Monto & "','" & fechaVen & "','" & fechCont & "','" & Guid & "','" & bp & "','" & localResult & "','" & estado & "','" & descripcion & "','" & numDep & "','" & numPareo & "','" & tipoGrupo & "') "
End If
 
On Error GoTo oraerror
 Call conex.Open(sq)
   
  'While Not conex.EOF
 
    'vali = conex!A_NUMERO_PAQUETE
    
 'Wend
     
   
Set conex.ActiveConnection = Nothing

enviarSap = True

Exit Function

oraerror:
   Set conex.ActiveConnection = Nothing
   SystemMsg = Err.Number & " " & Err.Description
   frmLogOraError.Show 1
   enviarSap = False
   Exit Function


End Function
Private Function cambiarEstado(ByVal Guid As String, ByVal operacion As String) As Boolean

Set conex = CreateObject("ADODB.Recordset")
With conex
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

'CCG xintec MAPE MPAM SPOR 28-04-2020
If (Flg_Pais$ = "FACO" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "FAIQ" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "SPOR") Then
    'CCG xintec MAPE MPAM SPOR 28-04-2020
    If (PAIS$ = "FAIQ" Or PAIS$ = "HTPE" Or PAIS$ = "HTOR" Or PAIS$ = "MPAM" Or PAIS$ = "MAPE" Or PAIS$ = "SPOR") Then
        sq = "  call PKG_" & PAIS$ & "_F8_INT_SAP.PRC_UPDATE_F8('" & Guid & "','" & operacion & "') "
    Else
        sq = "  call PKG_" & Flg_Pais$ & "_F8_INT_SAP.PRC_UPDATE_F8('" & Guid & "','" & operacion & "') "
    End If
Else
 sq = " call PKG_FR_F8_INT_SAP.PRC_UPDATE_F8('" & Guid & "','" & operacion & "') "
End If

On Error GoTo oraerror
 Call conex.Open(sq)
      
Set conex.ActiveConnection = Nothing

cambiarEstado = True

Exit Function

oraerror:
   Set conex.ActiveConnection = Nothing
   SystemMsg = Err.Number & " " & Err.Description
   frmLogOraError.Show 1
   cambiarEstado = False
   Exit Function


End Function


Function validar(ByVal codOpera As String, ByVal codLocal As String) As Boolean
Set con = CreateObject("ADODB.Recordset")
With con
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

If (Mid(codOpera, 1, 1) = "6") Then
    codOpera = "6"
End If


If (Flg_Pais$ = "SFCL") Then
    sq = " select * from sap_asociacion_tienda sa "
ElseIf (Flg_Pais$ = "") Then
    sq = " select * from sap_asociacion_tienda_fr sa "
ElseIf (Flg_Pais$ = "FAOR" And PAIS$ = "FAIQ") Then
    sq = " select * from sap_asociacion_tienda_" & PAIS$ & " sa "
'CCG xintec MAPE || MPAM || SPOR 11-03-2020
ElseIf (PAIS$ = "HTPE" Or PAIS$ = "HTOR" Or PAIS$ = "MPAM" Or PAIS$ = "MAPE" Or PAIS$ = "SPOR") Then
    sq = " select * from sap_asociacion_tienda_" & PAIS$ & " sa "
Else
    sq = " select * from sap_asociacion_tienda_" & Flg_Pais$ & " sa "
End If
sq = sq & " where sa.sap_codigo_local = " & codLocal
sq = sq & " and sa.sap_coddif = " & codOpera


Call con.Open(sq)

canFilas = con.RecordCount

If (canFilas > 0) Then
    validar = True
Else
    validar = False
End If

Set con.ActiveConnection = Nothing
Exit Function

End Function


Function validarFecha(ByVal fechIni As String, ByVal fechTer As String) As Boolean
Set con = CreateObject("ADODB.Recordset")
With con
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

fechIniFor = Format(fechIni, "yyyy-mm-dd")
fechterFor = Format(fechTer, "yyyy-mm-dd")

resCanDia = DateDiff("d", fechIniFor, fechterFor)

'If (Flg_Pais$ = "FAOR" And PAIS$ = "FAIQ") Then
 '   sq = " select p.vta_ccodigo from vta_" & PAIS$ & "param p "
  '  sq = sq & " where p.vta_ccodtipo = 50151"
'Else
    sq = " select p.vta_ccodigo from vta_" & Flg_Pais$ & "param p "
    sq = sq & " where p.vta_ccodtipo = 50151"
'End If

Call con.Open(sq)

canDias = CInt(con.Fields(0).Value)

cantidadDias = canDias

If (resCanDia > canDias) Then
    validarFecha = False
    
Else
    validarFecha = True
End If

Set con.ActiveConnection = Nothing
Exit Function

End Function


Function borrarBusqueda(ByVal idAleatorioGuid As String)
Set conex = CreateObject("ADODB.Recordset")
With conex
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

'CCG xintec MAPE MPAM SPOR HTPE 28-04-2020
If (Flg_Pais$ = "FACO" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "FAIQ" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "SPOR") Then
  'CCG xintec MAPE || MPAM || SPOR 28-04-2020
  If (PAIS$ = "FAIQ" Or PAIS$ = "HTPE" Or PAIS$ = "HTOR" Or PAIS$ = "MPAM" Or PAIS$ = "MAPE" Or PAIS$ = "SPOR") Then
    sq = " declare rs_resultado varchar2(250); "
    sq = sq & " BEGIN "
    sq = sq & " rs_resultado := pkg_" & PAIS$ & "_f8_int_sap.FNC_BORRA_BUSQUEDA(" & idAleatorioGuid & "); "
    sq = sq & " END;"
   Else
    sq = " declare rs_resultado varchar2(250); "
    sq = sq & " BEGIN "
    sq = sq & " rs_resultado := pkg_" & Flg_Pais$ & "_f8_int_sap.FNC_BORRA_BUSQUEDA(" & idAleatorioGuid & "); "
    sq = sq & " END;"
   End If
Else
 sq = " declare rs_resultado varchar2(250); "
    sq = sq & " BEGIN "
    sq = sq & " rs_resultado := pkg_fr_f8_int_sap.FNC_BORRA_BUSQUEDA(" & idAleatorioGuid & "); "
    sq = sq & " END;"
End If
Call conex.Open(sq)
 
Set conex.ActiveConnection = Nothing
Exit Function

End Function

Function validarAux() As Boolean
Set con = CreateObject("ADODB.Recordset")
With con
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

sq = " select * from sap_enviados2_aux "


Call con.Open(sq)

canFilas = con.RecordCount

If (canFilas > 0) Then
    validarAux = True
Else
    validarAux = False
End If

Set con.ActiveConnection = Nothing
Exit Function

End Function

Private Function cambiarFechaContable(ByVal Guid As String, ByVal operacion As String, ByVal FechaContable As String, ByVal paquete As String) As Boolean

Set conex = CreateObject("ADODB.Recordset")
With conex
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

 sq = "  call PKG_FR_F8_INT_SAP.PRC_UPDATE_F8_FECHA_CONTABLE('" & Guid & "','" & operacion & "','" & FechaContable & "','" & paquete & "') "


On Error GoTo oraerror
 Call conex.Open(sq)
      
Set conex.ActiveConnection = Nothing

cambiarFechaContable = True

Exit Function

oraerror:
   Set conex.ActiveConnection = Nothing
   SystemMsg = Err.Number & " " & Err.Description
   frmLogOraError.Show 1
   cambiarFechaContable = False
   Exit Function


End Function

'---INI---- xintec-nruz 01-12-2026 FCDVT-27: package nuevo PKG_F8_CAMBIA_FECHA_CONTABLE (grilla) ----
Private Function cambiarFechaContableNueva(ByVal estado As String, ByVal paquete As String, ByVal Guid As String, ByVal FechaContable As String) As Boolean

Set conex = CreateObject("ADODB.Recordset")
With conex
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

 sq = "  call PKG_F8_CAMBIA_FECHA_CONTABLE.prc_cambia_fecha_contable('" & estado & "','" & paquete & "','" & Guid & "','" & FechaContable & "') "

On Error GoTo oraerror
 Call conex.Open(sq)

Set conex.ActiveConnection = Nothing

cambiarFechaContableNueva = True

Exit Function

oraerror:
   Set conex.ActiveConnection = Nothing
   SystemMsg = Err.Number & " " & Err.Description
   frmLogOraError.Show 1
   cambiarFechaContableNueva = False
   Exit Function

End Function
'---FIN---- xintec-nruz 01-12-2026 FCDVT-27 ----

'---INI---- xintec-nruz 01-12-2026 FCDVT-27: override fecha contable POR ENVIAR (tabla nueva) ----
Private Function obtenerFechaContable(ByVal paquete As String, ByVal fechActual As Variant) As Variant

Set conex = CreateObject("ADODB.Recordset")
With conex
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

 sq = "  select PKG_F8_CAMBIA_FECHA_CONTABLE.fnc_get_fecha_contable('" & paquete & "') from dual "

On Error GoTo oraerror
 Call conex.Open(sq)

If (Not conex.EOF) Then
    If (IsNull(conex.Fields(0).Value)) Then
        obtenerFechaContable = fechActual
    Else
        obtenerFechaContable = conex.Fields(0).Value
    End If
Else
    obtenerFechaContable = fechActual
End If

Set conex.ActiveConnection = Nothing

Exit Function

oraerror:
   Set conex.ActiveConnection = Nothing
   obtenerFechaContable = fechActual
   Exit Function

End Function
'---FIN---- xintec-nruz 01-12-2026 FCDVT-27 ----

'---INI---- xintec-nruz 02-12-2026 FCDVT-32: package PKG_F8_CAMBIA_FEC_CONT_FACO (Colombia) ----
Private Function cambiarFechaContableFaco(ByVal estado As String, ByVal paquete As String, ByVal Guid As String, ByVal FechaContable As String) As Boolean

Set conex = CreateObject("ADODB.Recordset")
With conex
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

 sq = "  call PKG_F8_CAMBIA_FEC_CONT_FACO.prc_cambia_fecha_contable('" & estado & "','" & paquete & "','" & Guid & "','" & FechaContable & "') "

On Error GoTo oraerror
 Call conex.Open(sq)

Set conex.ActiveConnection = Nothing

cambiarFechaContableFaco = True

Exit Function

oraerror:
   Set conex.ActiveConnection = Nothing
   SystemMsg = Err.Number & " " & Err.Description
   frmLogOraError.Show 1
   cambiarFechaContableFaco = False
   Exit Function

End Function

' Devuelve la fecha corregida del paquete (Date) o Null si no hay correccion.
'xintec-nruz 11-12-2026 FCDVT-32: es D_FECHA_CONTABLE (col 10 "Fech Envio." en la operacion 22 y "Fech Con." en las demas)
' Si falla la consulta avisa con frmLogOraError y devuelve Null (se envia con la
' fecha de la grilla).
'xintec-nruz 09-12-2026 FCDVT-32 (revision): hayError (opcional) avisa si fallo la lectura, para no enviar la fila (antes sin ese parametro)
Private Function obtenerFechaContableFaco(ByVal paquete As String, Optional ByRef hayError As Boolean) As Variant

hayError = False
obtenerFechaContableFaco = Null

Set conex = CreateObject("ADODB.Recordset")
With conex
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

 sq = "  select PKG_F8_CAMBIA_FEC_CONT_FACO.fnc_get_fecha_contable('" & paquete & "') from dual "

On Error GoTo oraerror
 Call conex.Open(sq)

If (Not conex.EOF) Then
    If (Not IsNull(conex.Fields(0).Value)) Then
        obtenerFechaContableFaco = conex.Fields(0).Value
    End If
End If

Set conex.ActiveConnection = Nothing

Exit Function

oraerror:
   Set conex.ActiveConnection = Nothing
   SystemMsg = "No se pudo leer la fecha corregida del paquete " & paquete & ": " & Err.Number & " " & Err.Description
   frmLogOraError.Show 1
   obtenerFechaContableFaco = Null
   hayError = True
   Exit Function

End Function

'---INI---- xintec-nruz 09-12-2026 FCDVT-27/FCDVT-32: valida la fecha contable nueva antes de actualizar ----
' 1) debe estar dentro del mes actual (fecha del servidor), del dia 1 al ultimo dia del mes.
' 2) debe ser distinta de la fecha de venta (col 9 "Fech Ven." = D_FECHA_VENTA) de cada fila que se va a
'    actualizar (mismas filas que procesa btnActFecha_Click). Si alguna coincide no se actualiza ninguna.
' Solo se usa en POR ENVIAR; CON ERROR EN SAP sigue como siempre (sin estas validaciones).
Private Function validaFechaContableNueva(ByVal fechaNueva As Date) As Boolean
    Dim sFec As String
    Dim fHoy As Date
    Dim fIni As Date
    Dim fFin As Date
    Dim k As Long
    Dim kEstado As String
    Dim kMarcado As String
    Dim kOperacion As String
    Dim kSeActualiza As Boolean
    Dim nIguales As Long
    Dim sIguales As String

    validaFechaContableNueva = False
    fechaNueva = DateValue(fechaNueva)

    On Error Resume Next
    sFec = LeeFechaServidor()  ' dd/mm/yyyy
    fHoy = DateSerial(CInt(Right(sFec, 4)), CInt(Mid(sFec, 4, 2)), CInt(Left(sFec, 2)))
    If (Err.Number <> 0) Then
        Err.Clear
        fHoy = Date
    End If
    On Error GoTo 0

    fIni = DateSerial(Year(fHoy), Month(fHoy), 1)
    fFin = DateSerial(Year(fHoy), Month(fHoy) + 1, 0)
    If (fechaNueva < fIni Or fechaNueva > fFin) Then
        MsgBox "La fecha contable debe estar dentro del mes actual (" & Format(fIni, "dd/mm/yyyy") & " al " & Format(fFin, "dd/mm/yyyy") & ").", vbExclamation, "Fecha Contable"
        Exit Function
    End If

    nIguales = 0
    sIguales = ""
    For k = 1 To Grid1.Rows - 1
        kOperacion = Grid1.TextMatrix(k, 2)
        kEstado = Grid1.TextMatrix(k, 14)
        kMarcado = Grid1.TextMatrix(k, 19)
        kSeActualiza = False
        If (kMarcado = "V" Or kMarcado = "T") Then
            kSeActualiza = (kEstado <> "ENVIADO")
            ' en Chile, en POR ENVIAR, solo se actualizan las compensaciones
            If (Flg_Pais$ = "" And kOperacion <> "COMPENSA") Then
                kSeActualiza = False
            End If
        End If
        If (kSeActualiza And IsDate(Grid1.TextMatrix(k, 9))) Then
            If (DateValue(CDate(Grid1.TextMatrix(k, 9))) = fechaNueva) Then
                nIguales = nIguales + 1
                If (nIguales <= 10) Then
                    sIguales = sIguales & vbCrLf & "  " & Grid1.TextMatrix(k, 1)
                End If
            End If
        End If
    Next k

    If (nIguales > 0) Then
        If (nIguales > 10) Then
            sIguales = sIguales & vbCrLf & "  ... (" & nIguales & " registros en total)"
        End If
        MsgBox "La fecha contable no puede ser igual a la fecha de venta." & vbCrLf & _
               "Registros seleccionados con fecha de venta " & Format(fechaNueva, "dd/mm/yyyy") & ":" & sIguales & vbCrLf & vbCrLf & _
               "No se actualizo ningun registro.", vbExclamation, "Fecha Contable"
        Exit Function
    End If

    validaFechaContableNueva = True
End Function
'---FIN---- xintec-nruz 09-12-2026 FCDVT-27/FCDVT-32 ----

'---INI---- xintec-nruz 11-12-2026 FCDVT-32: Colombia en POR ENVIAR, fecha contable y fecha de envio del paquete (antes la segunda era la fecha de venta) ----
' Guarda la correccion del paquete en VTA_FACOCAMBIO_FECHA_CONTABLE. Las fechas van en 'yyyymmdd';
' "" = esa fecha no se cambia (llega como NULL y el package conserva la que tenia).
' p_fechaContable -> D_FECHA_CONTABLE: col 10 "Fech Envio." en la operacion 22 y "Fech Con." en las demas.
' p_fechaIdPareo  -> D_FECHA_IDPAREO : col 4 "Fech Con." (N_IDPAREO, yyyymmdd) de la operacion 22.
Private Function cambiarFechasFaco(ByVal paquete As String, ByVal fechaContable As String, ByVal fechaIdPareo As String) As Boolean

Set conex = CreateObject("ADODB.Recordset")
With conex
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

 sq = "  call PKG_F8_CAMBIA_FEC_CONT_FACO.prc_cambia_fechas('" & paquete & "','" & fechaContable & "','" & fechaIdPareo & "') "

On Error GoTo oraerror
 Call conex.Open(sq)

Set conex.ActiveConnection = Nothing

cambiarFechasFaco = True

Exit Function

oraerror:
   Set conex.ActiveConnection = Nothing
   SystemMsg = Err.Number & " " & Err.Description
   frmLogOraError.Show 1
   cambiarFechasFaco = False
   Exit Function

End Function

' Devuelve el N_IDPAREO corregido del paquete (col 4 "Fech Con." de la operacion 22) o Null si no hay correccion.
' Si falla la consulta avisa con frmLogOraError y devuelve Null (se envia con el N_IDPAREO de la grilla).
'xintec-nruz 11-12-2026 FCDVT-32: reemplaza a obtenerFechaVentaFaco (fecha de venta, 09-12-2026)
Private Function obtenerFechaIdPareoFaco(ByVal paquete As String, Optional ByRef hayError As Boolean) As Variant

hayError = False
obtenerFechaIdPareoFaco = Null

Set conex = CreateObject("ADODB.Recordset")
With conex
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

 sq = "  select PKG_F8_CAMBIA_FEC_CONT_FACO.fnc_get_fecha_idpareo('" & paquete & "') from dual "

On Error GoTo oraerror
 Call conex.Open(sq)

If (Not conex.EOF) Then
    If (Not IsNull(conex.Fields(0).Value)) Then
        obtenerFechaIdPareoFaco = conex.Fields(0).Value
    End If
End If

Set conex.ActiveConnection = Nothing

Exit Function

oraerror:
   Set conex.ActiveConnection = Nothing
   SystemMsg = "No se pudo leer la fecha contable (N_IDPAREO) corregida del paquete " & paquete & ": " & Err.Number & " " & Err.Description
   frmLogOraError.Show 1
   obtenerFechaIdPareoFaco = Null
   hayError = True
   Exit Function

End Function

' Valida las fechas elegidas en Form177 (Colombia, POR ENVIAR) antes de actualizar:
' 1) la fecha contable, si se cambia, debe estar dentro del mes actual (fecha del servidor);
' 2) la fecha de envio, si se cambia, no puede ser posterior a hoy (fecha del servidor);
' 3) en cada fila que se va a actualizar (marcada en col 19 y no ENVIADO) la fecha contable final
'    debe ser distinta de la fecha de venta (col 9 "Fech Ven."). "Final" = la nueva si se cambia; si
'    no, la ya guardada para el paquete o la de la grilla. La fecha contable es la col 4
'    ("Fech Con." = N_IDPAREO yyyymmdd) en la 22 (RC.) y la col 10 en las demas.
'    Si alguna coincide no se actualiza ninguna.
'    (11-12-2026) La fecha de envio de la 22 no se compara con la venta; solo tiene el tope de hoy.
Private Function validaFechasFaco(ByVal sContable As String, ByVal sEnvio As String) As Boolean
    Dim sFec As String
    Dim fHoy As Date
    Dim fIni As Date
    Dim fFin As Date
    Dim fCont As Date
    Dim fEnvio As Date
    Dim k As Long
    Dim kEstado As String
    Dim kMarcado As String
    Dim kOperacion As String
    Dim kPareo As String
    Dim kCont As Variant
    Dim kVta As Variant
    Dim nIguales As Long
    Dim sIguales As String
    'xintec-nruz 09-12-2026 FCDVT-32 (revision): correcciones ya guardadas del paquete (kErr va ByRef, debe ser Boolean)
    Dim kContGuardada As Variant
    Dim kIdPareoGuardado As Variant
    Dim kErr As Boolean

    validaFechasFaco = False

    On Error Resume Next
    sFec = LeeFechaServidor()  ' dd/mm/yyyy
    fHoy = DateSerial(CInt(Right(sFec, 4)), CInt(Mid(sFec, 4, 2)), CInt(Left(sFec, 2)))
    If (Err.Number <> 0) Then
        Err.Clear
        fHoy = Date
    End If
    On Error GoTo 0

    fIni = DateSerial(Year(fHoy), Month(fHoy), 1)
    fFin = DateSerial(Year(fHoy), Month(fHoy) + 1, 0)

    If (sContable <> "") Then
        fCont = DateValue(CDate(sContable))
        If (fCont < fIni Or fCont > fFin) Then
            MsgBox "La fecha contable debe estar dentro del mes actual (" & Format(fIni, "dd/mm/yyyy") & " al " & Format(fFin, "dd/mm/yyyy") & ").", vbExclamation, "Fecha Contable"
            Exit Function
        End If
    End If

    If (sEnvio <> "") Then
        fEnvio = DateValue(CDate(sEnvio))
        If (fEnvio > fHoy) Then
            MsgBox "La fecha de envio no puede ser posterior a hoy (" & Format(fHoy, "dd/mm/yyyy") & ").", vbExclamation, "Fecha Envio"
            Exit Function
        End If
    End If

    nIguales = 0
    sIguales = ""
    For k = 1 To Grid1.Rows - 1
        kOperacion = Grid1.TextMatrix(k, 2)
        kEstado = Grid1.TextMatrix(k, 14)
        kMarcado = Grid1.TextMatrix(k, 19)
        If ((kMarcado = "V" Or kMarcado = "T") And kEstado <> "ENVIADO") Then
            kCont = Null
            kVta = Null
            'xintec-nruz 09-12-2026 FCDVT-32 (revision): la fecha que no se cambia se toma primero de la correccion ya guardada del paquete
            kContGuardada = Null
            kIdPareoGuardado = Null
            kErr = False
            If (sContable = "") Then
                If (kOperacion = "RC.") Then
                    kIdPareoGuardado = obtenerFechaIdPareoFaco(Grid1.TextMatrix(k, 1), kErr)
                Else
                    kContGuardada = obtenerFechaContableFaco(Grid1.TextMatrix(k, 1), kErr)
                End If
            End If
            If (kErr) Then
                Exit Function
            End If
            If (sContable <> "") Then
                kCont = fCont
            ElseIf (kOperacion = "RC.") Then
                If (Not IsNull(kIdPareoGuardado)) Then
                    kCont = CDate(kIdPareoGuardado)
                Else
                    kPareo = Trim(Grid1.TextMatrix(k, 4))
                    If (Len(kPareo) = 8 And IsNumeric(kPareo)) Then
                        kCont = DateSerial(CInt(Left(kPareo, 4)), CInt(Mid(kPareo, 5, 2)), CInt(Right(kPareo, 2)))
                    End If
                End If
            ElseIf (Not IsNull(kContGuardada)) Then
                kCont = CDate(kContGuardada)
            ElseIf (IsDate(Grid1.TextMatrix(k, 10))) Then
                kCont = DateValue(CDate(Grid1.TextMatrix(k, 10)))
            End If
            If (IsDate(Grid1.TextMatrix(k, 9))) Then
                kVta = DateValue(CDate(Grid1.TextMatrix(k, 9)))
            End If
            If (Not IsNull(kCont) And Not IsNull(kVta)) Then
                If (kCont = kVta) Then
                    nIguales = nIguales + 1
                    If (nIguales <= 10) Then
                        sIguales = sIguales & vbCrLf & "  " & Grid1.TextMatrix(k, 1) & " (" & Format(kVta, "dd/mm/yyyy") & ")"
                    End If
                End If
            End If
        End If
    Next k

    If (nIguales > 0) Then
        If (nIguales > 10) Then
            sIguales = sIguales & vbCrLf & "  ... (" & nIguales & " registros en total)"
        End If
        MsgBox "La fecha contable no puede ser igual a la fecha de venta." & vbCrLf & _
               "Registros seleccionados que quedarian con las dos fechas iguales:" & sIguales & vbCrLf & vbCrLf & _
               "No se actualizo ningun registro.", vbExclamation, "Fecha Contable"
        Exit Function
    End If

    validaFechasFaco = True
End Function
'---FIN---- xintec-nruz 11-12-2026 FCDVT-32 ----
'---FIN---- xintec-nruz 02-12-2026 FCDVT-32 ----

