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
      Left            =   2400
      Style           =   1  'Graphical
      TabIndex        =   3
      Top             =   720
      Width           =   1335
   End
   Begin VB.CommandButton CmdAceptar 
      BackColor       =   &H00A4E8CB&
      Caption         =   "&Aceptar"
      Height          =   375
      Left            =   480
      Style           =   1  'Graphical
      TabIndex        =   2
      Top             =   720
      Width           =   1455
   End
   Begin MSComCtl2.DTPicker DTPfechacontable 
      Height          =   375
      Left            =   1680
      TabIndex        =   1
      Top             =   240
      Width           =   1815
      _ExtentX        =   3201
      _ExtentY        =   661
      _Version        =   393216
      Format          =   139919361
      CurrentDate     =   43698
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
      Left            =   120
      TabIndex        =   0
      Top             =   240
      Width           =   1575
   End
End
Attribute VB_Name = "Form177"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
Private Sub CmdAceptar_Click()
  Form159.Txtfechacontable = DTPfechacontable.Value
  Unload Me
End Sub

Private Sub CmdCancelar_Click()
  Form159.Txtfechacontable = ""
  Unload Me
End Sub

Private Sub Form_Load()
  Me.Top = 100
  Me.Left = 100
  DTPfechacontable.Value = Date - 1
End Sub
