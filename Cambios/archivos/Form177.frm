VERSION 5.00
Object = "{86CF1D34-0C5F-11D2-A9FC-0000F8754DA1}#2.0#0"; "mscomct2.ocx"
Begin VB.Form Form177 
   BackColor       =   &H00E0E0E0&
   Caption         =   "Seleccion Fecha Contable"
   ClientHeight    =   1275
   ClientLeft      =   120
   ClientTop       =   465
   ClientWidth     =   4140
   LinkTopic       =   "Form50"
   MaxButton       =   0   'False
   MinButton       =   0   'False
   ScaleHeight     =   1275
   ScaleWidth      =   4140
   StartUpPosition =   2  'CenterScreen
   Begin VB.CommandButton CmdCancelar 
      BackColor       =   &H00A4E8CB&
      Caption         =   "&Cancelar"
      Height          =   375
      Left            =   2220
      Style           =   1  'Graphical
      TabIndex        =   3
      Top             =   720
      Width           =   1455
   End
   Begin VB.CommandButton CmdAceptar 
      BackColor       =   &H00A4E8CB&
      Caption         =   "&Aceptar"
      Height          =   375
      Left            =   465
      Style           =   1  'Graphical
      TabIndex        =   2
      Top             =   720
      Width           =   1455
   End
   Begin MSComCtl2.DTPicker DTPfechacontable 
      Height          =   375
      Left            =   2085
      TabIndex        =   1
      Top             =   240
      Width           =   1815
      _ExtentX        =   3201
      _ExtentY        =   661
      _Version        =   393216
      Format          =   145817601
      CurrentDate     =   43698
   End
   Begin MSComCtl2.DTPicker DTPfechaenvio 
      Height          =   375
      Left            =   2085
      TabIndex        =   5
      Top             =   720
      Visible         =   0   'False
      Width           =   1815
      _ExtentX        =   3201
      _ExtentY        =   661
      _Version        =   393216
      Format          =   145817601
      CurrentDate     =   43698
   End
   Begin VB.CheckBox chkEnvio 
      BackColor       =   &H00E0E0E0&
      Caption         =   "Fecha Envio"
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
      Left            =   240
      TabIndex        =   6
      Top             =   780
      Visible         =   0   'False
      Width           =   1620
   End
   Begin VB.CheckBox chkContable 
      BackColor       =   &H00E0E0E0&
      Caption         =   "Fecha Contable"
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
      Left            =   240
      TabIndex        =   4
      Top             =   300
      Visible         =   0   'False
      Width           =   1740
   End
   Begin VB.Label Label1 
      BackStyle       =   0  'Transparent
      Caption         =   "Fecha Contable"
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
      Left            =   240
      TabIndex        =   0
      Top             =   300
      Width           =   1620
   End
End
Attribute VB_Name = "Form177"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'---INI---- xintec-nruz 09-12-2026 FCDVT-27/FCDVT-32: rango del mes actual (fecha del servidor) ----
Private mIniMes As Date
Private mFinMes As Date
'xintec-nruz 09-12-2026 FCDVT-27/FCDVT-32: el rango del mes solo aplica en POR ENVIAR (CON ERROR EN SAP sigue como siempre)
Private mSoloMes As Boolean
'xintec-nruz 11-12-2026 FCDVT-32: Colombia en POR ENVIAR, operacion 22 (Recaudaciones): fecha contable (col 4) y fecha de envio (col 10)
'xintec-nruz 09-12-2026 FCDVT-32: antes las dos fechas eran la contable y la de venta
Private mDosFechas As Boolean

Private Function FechaServidorMes() As Date
  Dim sFec As String
  On Error GoTo errFecha
  sFec = LeeFechaServidor()  ' dd/mm/yyyy
  FechaServidorMes = DateSerial(CInt(Right(sFec, 4)), CInt(Mid(sFec, 4, 2)), CInt(Left(sFec, 2)))
  Exit Function
errFecha:
  FechaServidorMes = Date
End Function
'---FIN---- xintec-nruz 09-12-2026 FCDVT-27/FCDVT-32 ----

Private Sub CmdAceptar_Click()
  '---INI---- xintec-nruz 09-12-2026 FCDVT-27/FCDVT-32: la fecha debe estar dentro del mes actual ----
  If (mSoloMes And (DTPfechacontable.Value < mIniMes Or DTPfechacontable.Value > mFinMes)) Then
     MsgBox "La fecha contable debe estar dentro del mes actual (" & Format(mIniMes, "dd/mm/yyyy") & " al " & Format(mFinMes, "dd/mm/yyyy") & ").", vbExclamation, "Fecha Contable"
     Exit Sub
  End If
  '---FIN---- xintec-nruz 09-12-2026 FCDVT-27/FCDVT-32 ----
  '---INI---- xintec-nruz 11-12-2026 FCDVT-32: Colombia POR ENVIAR (22), devuelve las fechas marcadas ("" = no se cambia) ----
  'xintec-nruz 09-12-2026 FCDVT-32: antes la segunda fecha era la de venta
  If mDosFechas Then
     If (chkContable.Value <> vbChecked And chkEnvio.Value <> vbChecked) Then
        MsgBox "Marque al menos una fecha para actualizar (Fecha Contable o Fecha Envio).", vbExclamation, "Fecha Contable"
        Exit Sub
     End If
     If (chkContable.Value = vbChecked) Then
        Form159.Txtfechacontable = DTPfechacontable.Value
     Else
        Form159.Txtfechacontable = ""
     End If
     If (chkEnvio.Value = vbChecked) Then
        Form159.FechaEnvioNueva = DTPfechaenvio.Value
     Else
        Form159.FechaEnvioNueva = ""
     End If
     Unload Me
     Exit Sub
  End If
  '---FIN---- xintec-nruz 11-12-2026 FCDVT-32 ----
  Form159.Txtfechacontable = DTPfechacontable.Value
  Unload Me
End Sub

Private Sub CmdCancelar_Click()
  Form159.Txtfechacontable = ""
  'xintec-nruz 11-12-2026 FCDVT-32: tampoco cambia la fecha de envio
  Form159.FechaEnvioNueva = ""
  Unload Me
End Sub

'---INI---- xintec-nruz 11-12-2026 FCDVT-32: cada casilla habilita su calendario ----
'xintec-nruz 09-12-2026 FCDVT-32: el segundo calendario era de la fecha de venta (chkVenta_Click)
Private Sub chkContable_Click()
  DTPfechacontable.Enabled = (chkContable.Value = vbChecked)
End Sub

Private Sub chkEnvio_Click()
  DTPfechaenvio.Enabled = (chkEnvio.Value = vbChecked)
End Sub
'---FIN---- xintec-nruz 11-12-2026 FCDVT-32 ----

Private Sub Form_Load()
  Dim fHoy As Date
  Dim fDef As Date
  Dim sOpera As String
  Dim vOpera As Variant
  'xintec-nruz 14-12-2026 FCDVT-32: el formulario conserva sus variables entre aperturas (Unload no las reinicia)
  mDosFechas = False
  Me.Top = 100
  Me.Left = 100
  '---INI---- xintec-nruz 09-12-2026 FCDVT-27/FCDVT-32: solo POR ENVIAR limita al mes actual; CON ERROR EN SAP como siempre ----
  mSoloMes = (Form159.cmbEstado.Text = "POR ENVIAR")
  If Not mSoloMes Then
     DTPfechacontable.Value = Date - 1
     Exit Sub
  End If
  '---FIN---- xintec-nruz 09-12-2026 FCDVT-27/FCDVT-32 ----
  'DTPfechacontable.Value = Date - 1
  '---INI---- xintec-nruz 09-12-2026 FCDVT-27/FCDVT-32: solo fechas del mes actual (antes Date - 1 sin limite) ----
  fHoy = FechaServidorMes()
  mIniMes = DateSerial(Year(fHoy), Month(fHoy), 1)
  mFinMes = DateSerial(Year(fHoy), Month(fHoy) + 1, 0)
  fDef = fHoy - 1
  If (fDef < mIniMes) Then
     fDef = mIniMes
  End If
  ' primero el valor (dentro del rango) y despues los limites, para que el DTPicker no reclame
  DTPfechacontable.Value = fDef
  DTPfechacontable.MinDate = mIniMes
  DTPfechacontable.MaxDate = mFinMes
  '---FIN---- xintec-nruz 09-12-2026 FCDVT-27/FCDVT-32 ----
  '---INI---- xintec-nruz 11-12-2026 FCDVT-32: Colombia POR ENVIAR, operacion 22, segundo calendario para la fecha de envio (hasta hoy) ----
  ' Fecha Contable -> col 4 "Fech Con." (N_IDPAREO); Fecha Envio -> col 10 "Fech Envio." (D_FECHA_CONTABLE)
  mDosFechas = False
  If (Flg_Pais$ = "FACO") Then
     sOpera = ""
     If (Form159.cmbOpera.Text <> "") Then
        vOpera = Split(Form159.cmbOpera.Text, "-")
        sOpera = Trim(vOpera(0))
     End If
     mDosFechas = (sOpera = "22")
  End If
  If mDosFechas Then
     Me.Caption = "Seleccion Fecha Contable / Fecha Envio"
     Label1.Visible = False
     chkContable.Visible = True
     chkEnvio.Visible = True
     DTPfechaenvio.Visible = True
     DTPfechaenvio.Value = fHoy - 1
     DTPfechaenvio.MaxDate = fHoy
     chkContable.Value = vbChecked
     chkEnvio.Value = vbUnchecked
     DTPfechacontable.Enabled = True
     DTPfechaenvio.Enabled = False
     CmdAceptar.Top = 1260
     CmdCancelar.Top = 1260
     ' xintec-nruz 10-12-2026 FCDVT-27/FCDVT-32: disposicion con dos calendarios (botones a 1260, alto +540)
      Me.Height = Me.Height + 540
  End If
  '---FIN---- xintec-nruz 11-12-2026 FCDVT-32 ----
End Sub
