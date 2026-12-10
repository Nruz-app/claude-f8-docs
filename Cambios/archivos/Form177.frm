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
      Format          =   146210817
      CurrentDate     =   43698
   End
   Begin MSComCtl2.DTPicker DTPfechaventa 
      Height          =   375
      Left            =   2085
      TabIndex        =   5
      Top             =   720
      Visible         =   0   'False
      Width           =   1815
      _ExtentX        =   3201
      _ExtentY        =   661
      _Version        =   393216
      Format          =   146210817
      CurrentDate     =   43698
   End
   Begin VB.CheckBox chkVenta 
      BackColor       =   &H00E0E0E0&
      Caption         =   "Fecha Venta"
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
      Width           =   1620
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
'xintec-nruz 09-12-2026 FCDVT-32: Colombia en POR ENVIAR elige fecha contable y/o fecha de venta (dos calendarios)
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
  '---INI---- xintec-nruz 09-12-2026 FCDVT-32: Colombia POR ENVIAR, devuelve las fechas marcadas ("" = no se cambia) ----
  If mDosFechas Then
     If (chkContable.Value <> vbChecked And chkVenta.Value <> vbChecked) Then
        MsgBox "Marque al menos una fecha para actualizar (Fecha Contable o Fecha Venta).", vbExclamation, "Fecha Contable"
        Exit Sub
     End If
     If (chkContable.Value = vbChecked) Then
        Form159.Txtfechacontable = DTPfechacontable.Value
     Else
        Form159.Txtfechacontable = ""
     End If
     If (chkVenta.Value = vbChecked) Then
        Form159.FechaVentaNueva = DTPfechaventa.Value
     Else
        Form159.FechaVentaNueva = ""
     End If
     Unload Me
     Exit Sub
  End If
  '---FIN---- xintec-nruz 09-12-2026 FCDVT-32 ----
  Form159.Txtfechacontable = DTPfechacontable.Value
  Unload Me
End Sub

Private Sub CmdCancelar_Click()
  Form159.Txtfechacontable = ""
  'xintec-nruz 09-12-2026 FCDVT-32: tampoco cambia la fecha de venta
  Form159.FechaVentaNueva = ""
  Unload Me
End Sub

'---INI---- xintec-nruz 09-12-2026 FCDVT-32: cada casilla habilita su calendario ----
Private Sub chkContable_Click()
  DTPfechacontable.Enabled = (chkContable.Value = vbChecked)
End Sub

Private Sub chkVenta_Click()
  DTPfechaventa.Enabled = (chkVenta.Value = vbChecked)
End Sub
'---FIN---- xintec-nruz 09-12-2026 FCDVT-32 ----

Private Sub Form_Load()
  Dim fHoy As Date
  Dim fDef As Date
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
  '---INI---- xintec-nruz 09-12-2026 FCDVT-32: Colombia POR ENVIAR, segundo calendario para la fecha de venta (hasta hoy) ----
  mDosFechas = (Flg_Pais$ = "FACO")
  If mDosFechas Then
     Me.Caption = "Seleccion Fecha Contable / Fecha Venta"
     Label1.Visible = False
     chkContable.Visible = True
     chkVenta.Visible = True
     DTPfechaventa.Visible = True
     DTPfechaventa.Value = fHoy - 1
     DTPfechaventa.MaxDate = fHoy
     chkContable.Value = vbChecked
     chkVenta.Value = vbUnchecked
     DTPfechacontable.Enabled = True
     DTPfechaventa.Enabled = False
     CmdAceptar.Top = 1260
     CmdCancelar.Top = 1260
     ' xintec-nruz 10-12-2026 FCDVT-27/FCDVT-32: disposicion con dos calendarios (botones a 1260, alto +540)
      Me.Height = Me.Height + 540
  End If
  '---FIN---- xintec-nruz 09-12-2026 FCDVT-32 ----
End Sub

