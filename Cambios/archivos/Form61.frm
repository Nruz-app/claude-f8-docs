VERSION 5.00
Object = "{86CF1D34-0C5F-11D2-A9FC-0000F8754DA1}#2.0#0"; "mscomct2.ocx"
Begin VB.Form Form61 
   BackColor       =   &H00E6E8E8&
   Caption         =   "Registro de certificados"
   ClientHeight    =   7065
   ClientLeft      =   60
   ClientTop       =   450
   ClientWidth     =   10845
   Icon            =   "Form61.frx":0000
   LinkTopic       =   "Form41"
   ScaleHeight     =   7065
   ScaleWidth      =   10845
   StartUpPosition =   1  'CenterOwner
   Begin VB.ComboBox Combo14 
      Height          =   315
      Left            =   9000
      Style           =   2  'Dropdown List
      TabIndex        =   65
      Top             =   3720
      Visible         =   0   'False
      Width           =   855
   End
   Begin VB.TextBox Text_numcta 
      ForeColor       =   &H00000080&
      Height          =   315
      Left            =   7440
      MaxLength       =   20
      TabIndex        =   67
      Top             =   4080
      Visible         =   0   'False
      Width           =   2415
   End
   Begin VB.ComboBox Combo13 
      Height          =   315
      Left            =   7080
      Style           =   2  'Dropdown List
      TabIndex        =   66
      Top             =   3720
      Visible         =   0   'False
      Width           =   1935
   End
   Begin VB.Frame Frame7 
      BackColor       =   &H00E6E8E8&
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
      Height          =   615
      Left            =   0
      TabIndex        =   29
      Top             =   2040
      Width           =   9975
      Begin VB.ComboBox Combo2 
         Height          =   315
         Left            =   7440
         Style           =   2  'Dropdown List
         TabIndex        =   30
         Top             =   120
         Visible         =   0   'False
         Width           =   1095
      End
      Begin VB.ComboBox Combo1 
         Height          =   315
         Left            =   2040
         Style           =   2  'Dropdown List
         TabIndex        =   0
         Top             =   200
         Width           =   3855
      End
      Begin VB.Label Label24 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Tipo de Certificado"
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
         Height          =   195
         Left            =   120
         TabIndex        =   31
         Top             =   240
         Width           =   1635
      End
   End
   Begin VB.Frame Frame2 
      BackColor       =   &H00E6E8E8&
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
      Height          =   3975
      Left            =   0
      TabIndex        =   24
      Top             =   2640
      Width           =   9975
      Begin VB.ComboBox Combo16 
         Height          =   315
         Left            =   7440
         Style           =   2  'Dropdown List
         TabIndex        =   72
         Top             =   1080
         Visible         =   0   'False
         Width           =   1695
      End
      Begin VB.Label Label_ctrl_bancos 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Control Bancos"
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
         Height          =   195
         Left            =   6000
         TabIndex        =   73
         Top             =   1200
         Visible         =   0   'False
         Width           =   1305
      End
      Begin VB.ComboBox Combo15 
         Height          =   315
         Left            =   5880
         Style           =   2  'Dropdown List
         TabIndex        =   71
         Top             =   3120
         Visible         =   0   'False
         Width           =   3735
      End
      Begin VB.ComboBox Combo12 
         Height          =   315
         Left            =   2640
         Style           =   0  'Dropdown Combo
         TabIndex        =   64
         Top             =   1680
         Visible         =   0   'False
         Width           =   3135
      End
      Begin VB.ComboBox Combo7 
         Height          =   315
         Left            =   7440
         Style           =   2  'Dropdown List
         TabIndex        =   63
         Top             =   1920
         Visible         =   0   'False
         Width           =   1335
      End
      Begin VB.ComboBox Combo11 
         Height          =   315
         Left            =   9000
         Style           =   2  'Dropdown List
         TabIndex        =   61
         Top             =   600
         Visible         =   0   'False
         Width           =   855
      End
      Begin VB.ComboBox Combo10 
         Height          =   315
         Left            =   6720
         Style           =   2  'Dropdown List
         TabIndex        =   60
         Top             =   600
         Visible         =   0   'False
         Width           =   2295
      End
      Begin VB.ComboBox Combo9 
         Height          =   315
         Left            =   9000
         Style           =   2  'Dropdown List
         TabIndex        =   58
         Top             =   240
         Visible         =   0   'False
         Width           =   855
      End
      Begin VB.ComboBox Combo8 
         Height          =   315
         Left            =   6720
         Style           =   2  'Dropdown List
         TabIndex        =   57
         Top             =   240
         Visible         =   0   'False
         Width           =   2295
      End
      Begin VB.ComboBox Combo6 
         Height          =   315
         Left            =   2640
         Style           =   2  'Dropdown List
         TabIndex        =   56
         Top             =   1320
         Visible         =   0   'False
         Width           =   3135
      End
      Begin VB.TextBox Text_rut_co 
         Height          =   285
         Left            =   6840
         TabIndex        =   54
         Top             =   2760
         Width           =   1935
      End
      Begin VB.TextBox Text_ctacte_co 
         Height          =   285
         Left            =   2640
         TabIndex        =   53
         Top             =   1680
         Width           =   3135
      End
      Begin VB.TextBox Text_email_co 
         Height          =   285
         Left            =   2640
         TabIndex        =   49
         Top             =   960
         Width           =   3135
      End
      Begin VB.TextBox Text_poblacion_co 
         Height          =   285
         Left            =   2640
         TabIndex        =   48
         Top             =   600
         Width           =   3135
      End
      Begin VB.TextBox Text_calle_co 
         Height          =   315
         Left            =   2640
         TabIndex        =   47
         Top             =   240
         Width           =   1815
      End
      Begin VB.ComboBox Combo5 
         Height          =   315
         Left            =   2640
         TabIndex        =   42
         Text            =   "Sr"
         Top             =   3120
         Width           =   1215
      End
      Begin VB.TextBox Text_nombre_co 
         Height          =   285
         Left            =   2640
         TabIndex        =   41
         Top             =   3480
         Width           =   3495
      End
      Begin VB.TextBox NUM_APROBACION 
         Height          =   285
         Left            =   9000
         TabIndex        =   39
         Text            =   "NUM_APROBACION"
         Top             =   3480
         Width           =   735
      End
      Begin VB.TextBox NUM_TARJETA 
         Height          =   285
         Left            =   8040
         TabIndex        =   38
         Text            =   "NUM_TARJETA"
         Top             =   3480
         Width           =   735
      End
      Begin VB.ComboBox Combo4 
         Height          =   315
         Left            =   2640
         Style           =   2  'Dropdown List
         TabIndex        =   1
         Top             =   240
         Visible         =   0   'False
         Width           =   2175
      End
      Begin VB.ComboBox Combo3 
         Height          =   315
         Left            =   6840
         Style           =   2  'Dropdown List
         TabIndex        =   36
         Top             =   3480
         Visible         =   0   'False
         Width           =   1095
      End
      Begin VB.TextBox Text_folio 
         ForeColor       =   &H00000080&
         Height          =   315
         Left            =   2640
         MaxLength       =   20
         TabIndex        =   8
         Top             =   2760
         Visible         =   0   'False
         Width           =   2175
      End
      Begin VB.TextBox Text_descri 
         ForeColor       =   &H00000080&
         Height          =   315
         Left            =   2640
         MaxLength       =   70
         TabIndex        =   7
         Top             =   2400
         Width           =   5175
      End
      Begin VB.TextBox Text_monto_total 
         Alignment       =   1  'Right Justify
         ForeColor       =   &H00000080&
         Height          =   315
         Left            =   2640
         MaxLength       =   20
         TabIndex        =   6
         Top             =   2040
         Width           =   2175
      End
      Begin VB.TextBox Text_terminal 
         ForeColor       =   &H00000080&
         Height          =   315
         Left            =   2640
         MaxLength       =   8
         TabIndex        =   4
         Top             =   1320
         Width           =   2175
      End
      Begin VB.TextBox Text_local 
         ForeColor       =   &H00000080&
         Height          =   315
         Left            =   2640
         MaxLength       =   4
         TabIndex        =   3
         Top             =   960
         Width           =   2175
      End
      Begin VB.TextBox Text_secuencia 
         ForeColor       =   &H00000080&
         Height          =   315
         Left            =   2640
         MaxLength       =   8
         TabIndex        =   5
         Top             =   1680
         Width           =   2175
      End
      Begin MSComCtl2.DTPicker DTP_fecha_txs 
         Height          =   315
         Left            =   2640
         TabIndex        =   2
         Top             =   600
         Visible         =   0   'False
         Width           =   1815
         _ExtentX        =   3201
         _ExtentY        =   556
         _Version        =   393216
         CalendarBackColor=   16119285
         CalendarForeColor=   128
         CalendarTitleBackColor=   12632256
         CalendarTitleForeColor=   128
         CalendarTrailingForeColor=   8421504
         Format          =   151060481
         CurrentDate     =   37707
      End
      Begin VB.Label Lab_cci 
         BackStyle       =   0  'Transparent
         Caption         =   "CCI"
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
         Height          =   165
         Left            =   5280
         TabIndex        =   70
         Top             =   3240
         Visible         =   0   'False
         Width           =   435
      End
      Begin VB.Label Lab_formPago 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Forma Pago"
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
         Height          =   195
         Left            =   6000
         TabIndex        =   69
         Top             =   1080
         Visible         =   0   'False
         Width           =   1020
      End
      Begin VB.Label Lab_numcta 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Numero Cuenta"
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
         Height          =   195
         Left            =   6000
         TabIndex        =   68
         Top             =   1560
         Visible         =   0   'False
         Width           =   1320
      End
      Begin VB.Label Label_region 
         BackColor       =   &H00E6E8E8&
         Caption         =   "Region"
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
         Left            =   6000
         TabIndex        =   62
         Top             =   720
         Width           =   615
      End
      Begin VB.Label Label_nit 
         BackStyle       =   0  'Transparent
         Caption         =   "NIT"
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
         Height          =   375
         Left            =   6000
         TabIndex        =   59
         Top             =   360
         Width           =   375
      End
      Begin VB.Label Lab2_id_banco 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Clave Banco"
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
         Height          =   195
         Left            =   6000
         TabIndex        =   55
         Top             =   2040
         Visible         =   0   'False
         Width           =   1095
      End
      Begin VB.Label Label_ident_rut 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "N° Identificacion"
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
         Height          =   195
         Left            =   5280
         TabIndex        =   52
         Top             =   2880
         Visible         =   0   'False
         Width           =   1425
      End
      Begin VB.Label Label_cuenta_bco 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Cta Bancaria"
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
         Height          =   195
         Left            =   120
         TabIndex        =   51
         Top             =   1800
         Visible         =   0   'False
         Width           =   1110
      End
      Begin VB.Label Label_id_banco 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Id Banco"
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
         Height          =   195
         Left            =   120
         TabIndex        =   50
         Top             =   1440
         Visible         =   0   'False
         Width           =   780
      End
      Begin VB.Label Label_email 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Email"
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
         Height          =   195
         Left            =   120
         TabIndex        =   46
         Top             =   1080
         Visible         =   0   'False
         Width           =   465
      End
      Begin VB.Label Label_poblacion 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Población"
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
         Height          =   195
         Left            =   120
         TabIndex        =   45
         Top             =   720
         Visible         =   0   'False
         Width           =   840
      End
      Begin VB.Label Label_calle 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Calle"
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
         Height          =   195
         Left            =   120
         TabIndex        =   44
         Top             =   360
         Visible         =   0   'False
         Width           =   435
      End
      Begin VB.Label Label_tratamiento 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Tratamiento"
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
         Height          =   195
         Left            =   120
         TabIndex        =   43
         Top             =   3240
         Visible         =   0   'False
         Width           =   1020
      End
      Begin VB.Label Label_nombre 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Nombre"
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
         Height          =   195
         Left            =   120
         TabIndex        =   40
         Top             =   3600
         Visible         =   0   'False
         Width           =   660
      End
      Begin VB.Label Label_codigo1 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Medio de Pago"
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
         Height          =   195
         Left            =   120
         TabIndex        =   37
         Top             =   360
         Width           =   1290
      End
      Begin VB.Label Label1 
         BackStyle       =   0  'Transparent
         ForeColor       =   &H00000080&
         Height          =   315
         Left            =   4800
         TabIndex        =   35
         Top             =   1680
         Visible         =   0   'False
         Width           =   3975
      End
      Begin VB.Label Label_folio 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "N° Tarjeta CMR"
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
         Height          =   195
         Left            =   120
         TabIndex        =   34
         Top             =   2880
         Visible         =   0   'False
         Width           =   1350
      End
      Begin VB.Label Label_descripcion 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Descripción"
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
         Height          =   195
         Left            =   120
         TabIndex        =   33
         Top             =   2520
         Width           =   2460
      End
      Begin VB.Label Label_monto 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Monto"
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
         Height          =   195
         Left            =   120
         TabIndex        =   32
         Top             =   2160
         Width           =   540
      End
      Begin VB.Label Label_seguro 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Terminal/seguro"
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
         Height          =   195
         Left            =   120
         TabIndex        =   28
         Top             =   1440
         Width           =   1395
      End
      Begin VB.Label Label_codigo 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Local/codigo"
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
         Height          =   195
         Left            =   120
         TabIndex        =   27
         Top             =   1080
         Width           =   1140
      End
      Begin VB.Label Labe_fecha 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Fecha de Transacción"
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
         Height          =   195
         Left            =   120
         TabIndex        =   26
         Top             =   720
         Visible         =   0   'False
         Width           =   1920
      End
      Begin VB.Label Labelsecuencia 
         AutoSize        =   -1  'True
         BackStyle       =   0  'Transparent
         Caption         =   "Secuencia/Folio"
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
         Height          =   195
         Left            =   120
         TabIndex        =   25
         Top             =   1800
         Width           =   1410
      End
   End
   Begin VB.CommandButton Cmd_salir 
      BackColor       =   &H00A4E8CB&
      Caption         =   "&Salir"
      CausesValidation=   0   'False
      Height          =   375
      Left            =   8760
      Style           =   1  'Graphical
      TabIndex        =   22
      Top             =   6600
      Width           =   1215
   End
   Begin VB.CommandButton Cmd_grabar 
      BackColor       =   &H00A4E8CB&
      Caption         =   "&Grabar"
      Height          =   375
      Left            =   7320
      Style           =   1  'Graphical
      TabIndex        =   9
      Top             =   6600
      Width           =   1215
   End
   Begin VB.PictureBox Picture2 
      Appearance      =   0  'Flat
      BackColor       =   &H00C0C0C0&
      BorderStyle     =   0  'None
      ForeColor       =   &H80000008&
      Height          =   810
      Left            =   7560
      Picture         =   "Form61.frx":030A
      ScaleHeight     =   810
      ScaleWidth      =   2295
      TabIndex        =   20
      Top             =   -240
      Width           =   2295
   End
   Begin VB.Frame Frame1 
      BackColor       =   &H00E6E8E8&
      Height          =   1215
      Left            =   0
      TabIndex        =   11
      Top             =   840
      Width           =   9975
      Begin VB.Label LabelDY 
         BackStyle       =   0  'Transparent
         Caption         =   "Cierre Y"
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
         Left            =   4200
         TabIndex        =   19
         Top             =   720
         Visible         =   0   'False
         Width           =   735
      End
      Begin VB.Label LabelY 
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
         Height          =   255
         Left            =   5400
         TabIndex        =   18
         Top             =   720
         Visible         =   0   'False
         Width           =   1215
      End
      Begin VB.Label Label5 
         BackStyle       =   0  'Transparent
         Caption         =   "Terminal"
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
         Left            =   4200
         TabIndex        =   17
         Top             =   360
         Width           =   975
      End
      Begin VB.Label Label7 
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
         Height          =   255
         Left            =   5400
         TabIndex        =   16
         Top             =   360
         Width           =   1215
      End
      Begin VB.Label Label6 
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
         Left            =   360
         TabIndex        =   15
         Top             =   720
         Width           =   735
      End
      Begin VB.Label Label8 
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
         Height          =   255
         Left            =   1080
         TabIndex        =   14
         Top             =   720
         Width           =   3015
      End
      Begin VB.Label Label9 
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
         Height          =   255
         Left            =   1080
         TabIndex        =   13
         Top             =   360
         Width           =   1335
      End
      Begin VB.Label Label10 
         BackStyle       =   0  'Transparent
         Caption         =   "Fecha"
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
         Left            =   360
         TabIndex        =   12
         Top             =   360
         Width           =   735
      End
   End
   Begin VB.Label Label20 
      BackColor       =   &H00C0C0C0&
      Height          =   6075
      Left            =   10560
      TabIndex        =   23
      Top             =   2400
      Width           =   495
   End
   Begin VB.Image Image3 
      Height          =   1500
      Left            =   7560
      Picture         =   "Form61.frx":194E
      Top             =   600
      Width           =   2745
   End
   Begin VB.Label Label4 
      BackColor       =   &H00C0C0C0&
      Height          =   1245
      Left            =   9720
      TabIndex        =   21
      Top             =   0
      Width           =   1125
   End
   Begin VB.Image Image1 
      Height          =   810
      Left            =   960
      Picture         =   "Form61.frx":1C3A
      Top             =   -220
      Width           =   13590
   End
   Begin VB.Image Image2 
      Height          =   1830
      Left            =   0
      Picture         =   "Form61.frx":1D12
      Top             =   -1250
      Width           =   4665
   End
   Begin VB.Label Label11 
      BackColor       =   &H00C0C0C0&
      Height          =   6075
      Left            =   10320
      TabIndex        =   10
      Top             =   1080
      Width           =   735
   End
End
Attribute VB_Name = "Form61"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
'xintec-nruz 16-12-2026 FCDVT-66: códigos de Control Bancos (vta_facoparam tipo 50219), en el mismo orden que la lista de Combo16
Private mCodCtrlBancos() As String

Sub HabilitaSegunPago(prt_tipo_pago As String)
    Frame2.Enabled = True
    Cmd_grabar.Enabled = True
    Text_local.Visible = False
    Text_terminal.Visible = False
    Text_secuencia.Visible = False
    Text_monto_total.Visible = False
    Text_descri.Visible = False
    Labe_fecha.Visible = False
    DTP_fecha_txs.Visible = False
    Label_folio.Visible = False
    Text_folio.Visible = False
    DTP_fecha_txs.Enabled = True
    Text_terminal.Enabled = True
    Text_local.Enabled = True
    Text_monto_total.Enabled = True
    DTP_fecha_txs.Visible = False
    Labe_fecha.Visible = False
    Label_codigo.Visible = False
    Label_seguro.Visible = False
    Labelsecuencia.Visible = False
    Label_monto.Visible = False
    Label_descripcion.Visible = False
    Label_folio.Visible = False
    Label_codigo1.Visible = False
    Combo4.Visible = False
    Text_ctacte_co.Visible = False
    Label_codigo.Caption = "Local/codigo"
     Label_folio.Caption = "N° Tarjeta CMR"
    'CCG XINTEC
    '------------------------------------------
    Combo10.Visible = False
    Combo11.Visible = False
    Label_region.Visible = False
    'xintec-nruz 16-12-2026 FCDVT-66: Control Bancos solo se muestra en Giros ACH de Colombia
    Combo16.Visible = False
    Label_ctrl_bancos.Visible = False
' CHILE
'1   Regalo
'2   CMR
'3   Prosegur
'4   TBK
'6   Rescate cheque
'7   Gift Card
' 8 vale credito
   Select Case prt_tipo_pago
   Case "1" ' Regalo
       
        Label_codigo.Caption = "Cód.Barra"
        Label_seguro.Caption = "Cod. Seguro"
        Labelsecuencia.Caption = "N° Folio"
        Text_terminal.Width = 2175
        Text_local.Width = 2175
        Text_secuencia.Width = 2175
        
        Text_local.MaxLength = 15
        Text_terminal.MaxLength = 15
        Text_secuencia.MaxLength = 15
        
        Text_local.Text = ""
        Text_terminal.Text = ""
        
        
        
        Text_descri.MaxLength = 50
        Text_descri.Width = 5100
        
        Label_descripcion = "Descripción "
        
        Label_seguro.Visible = True
        Label_codigo.Visible = True
        Labelsecuencia.Visible = True
        Label_descripcion.Visible = True
        Label_monto.Visible = True
        Text_monto_total.Visible = True
        Text_terminal.Visible = True
        Text_local.Visible = True
        Text_secuencia.Visible = True
        Text_descri.Visible = True
        
        'XINTEC CCG (Ocultar campos para ACH)
        '------------------------------------
        Label_tratamiento.Visible = False '1
        Label_nombre.Visible = False '2
        Label_calle.Visible = False '3
        Label_poblacion.Visible = False '4
        Label_email.Visible = False '5
        Label_id_banco.Visible = False '6
        Label_cuenta_bco.Visible = False '7
        Label_ident_rut.Visible = False '8
        '------------------------------------
        Combo5.Visible = False '1
        Text_nombre_co.Visible = False '2
        Text_calle_co.Visible = False '3
        Text_poblacion_co.Visible = False '4
        Text_email_co.Visible = False '5
        'Text_id_banco.Visible = False '6
        'Text_ctacte_co.Visible = False '7
        Text_rut_co.Visible = False '8
        Lab2_id_banco.Visible = False '9
        'id_banco_co.Visible = False '9
        Combo6.Visible = False '10
        Combo7.Visible = False '11
        Combo8.Visible = False '12
        Combo9.Visible = False '13
        Label_nit.Visible = False '14
        Label_region.Visible = False '15
        Combo10.Visible = False '16
        Combo11.Visible = False '17
        Combo12.Visible = False '18
        'CCG XINTEC PER/FAOR
        Text_numcta.Visible = False
        Lab_formPago.Visible = False
        Lab_numcta.Visible = False
        Lab_cci.Visible = False
        Text_numcta.Visible = False
        Combo13.Visible = False
        Combo14.Visible = False
        Combo15.Visible = False
        Label_region.Visible = False
        
        If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónCertificadosRegalo) Then
           Cmd_grabar.Visible = True
        Else
          Cmd_grabar.Visible = False
        End If
        
   Case "2", "17" ' CMR
        Text_terminal.Width = 1000
        Text_local.Width = 1000
        Text_secuencia.Width = 1500
        Text_local.MaxLength = 4
        Text_terminal.MaxLength = 5
        Text_secuencia.MaxLength = 10

        Label_codigo.Caption = "Local"
        Label_seguro.Caption = "Terminal"
        Labelsecuencia.Caption = "Secuencia"
        If prt_tipo_pago = 17 Then
          Label_descripcion = "Nombre que Autoriza CMR"
        Else
         Label_descripcion = "Código de Autorización "
        End If
        Text_descri.MaxLength = 50
        Text_descri.Width = 5100
        
        Label_seguro.Visible = True
        Label_codigo.Visible = True
        Labe_fecha.Visible = True
        Label_folio.Visible = True
        Label_descripcion.Visible = True
        Labelsecuencia.Visible = True
        Label_monto.Visible = True
        Text_monto_total.Visible = True
        DTP_fecha_txs.Visible = True
        Label_folio.Caption = "Secuencia"
        Text_folio.Visible = True
        Text_terminal.Visible = True
        Text_local.Visible = True
        Text_secuencia.Visible = True
        Text_descri.Visible = True
        
        'XINTEC CCG (Ocultar campos para ACH)
        '------------------------------------
        Label_tratamiento.Visible = False '1
        Label_nombre.Visible = False '2
        Label_calle.Visible = False '3
        Label_poblacion.Visible = False '4
        Label_email.Visible = False '5
        Label_id_banco.Visible = False '6
        Label_cuenta_bco.Visible = False '7
        Label_ident_rut.Visible = False '8
        '------------------------------------
        Combo5.Visible = False '1
        Text_nombre_co.Visible = False '2
        Text_calle_co.Visible = False '3
        Text_poblacion_co.Visible = False '4
        Text_email_co.Visible = False '5
        'Text_id_banco.Visible = False '6
        'Text_ctacte_co.Visible = False '7
        Text_rut_co.Visible = False '8
        Lab2_id_banco.Visible = False '9
        'id_banco_co.Visible = False '9
        Combo6.Visible = False '10
        Combo7.Visible = False '11
        Combo8.Visible = False '12
        Combo9.Visible = False '13
        Label_nit.Visible = False '14
        Label_region.Visible = False '15
        Combo10.Visible = False '16
        Combo11.Visible = False '17
        Combo12.Visible = False '18
        
        'CCG XINTEC PER/FAOR
        Text_numcta.Visible = False
        Lab_formPago.Visible = False
        Lab_numcta.Visible = False
        Lab_cci.Visible = False
        Text_numcta.Visible = False
        Combo13.Visible = False
        Combo14.Visible = False
        Combo15.Visible = False

        'CCG XINTEC
        'Xintec 11-05-2020 MAPE,MPAM y SPOR
        If (Flg_Pais$ = "PER" Or _
        (Flg_Pais$ = "HTPE" And PAIS$ = "HTPE") Or _
        (Flg_Pais$ = "HTPE" And PAIS$ = "HTOR") Or _
        (Flg_Pais$ = "FAOR" And PAIS$ = "FAOR") Or _
        (Flg_Pais$ = "FAOR" And PAIS$ = "FAIQ") Or (Flg_Pais$ = "MAPE") Or (Flg_Pais$ = "MPAM") Or (Flg_Pais$ = "SPOR")) Then
           If prt_tipo_pago = 2 Then
                Combo4.Visible = True
                Label_calle.Visible = True
                Label_calle.Caption = "Sub tipo"
                Call Combo_3y4_CMR_PER
                Combo4.ListIndex = 0
                Combo3.ListIndex = Combo4.ListIndex
           End If
        End If
                         
        If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónOpciónCertificadosCMR) Then
           Cmd_grabar.Visible = True
        Else
           Cmd_grabar.Visible = False
        End If
         
         If prt_tipo_pago = 17 Then
          Label_folio.Caption = "N° de Nota Crédito"
        Else
         Label_folio.Caption = "N° Tarjeta CMR"
        End If
   Case "3"  ' Prosegur
   
        Text_terminal.Width = 1000
        Text_local.Width = 1000
        Text_secuencia.Width = 1500
        Text_local.MaxLength = 4
        Text_terminal.MaxLength = 5
        Text_secuencia.MaxLength = 10
        
        Label_codigo.Caption = "Local"
        Label_seguro.Caption = "Terminal"
        Labelsecuencia.Caption = "Secuencia"
        Label_descripcion = "Descripción "
        Label_monto.Visible = True
        Text_monto_total.Visible = True
        Text_descri.MaxLength = 50
        Text_descri.Width = 5100
       
        
        DTP_fecha_txs.Visible = True
        Text_terminal.Visible = True
        Text_local.Visible = True
        Text_secuencia.Visible = True
        Text_descri.Visible = True
        
        Labe_fecha.Visible = True
        Label_codigo.Visible = True
        Label_seguro.Visible = True
        Labelsecuencia.Visible = True
        Label_descripcion.Visible = True
        
        'XINTEC CCG (Ocultar campos para ACH)
        '------------------------------------
        Label_tratamiento.Visible = False '1
        Label_nombre.Visible = False '2
        Label_calle.Visible = False '3
        Label_poblacion.Visible = False '4
        Label_email.Visible = False '5
        Label_id_banco.Visible = False '6
        Label_cuenta_bco.Visible = False '7
        Label_ident_rut.Visible = False '8
        '------------------------------------
        Combo5.Visible = False '1
        Text_nombre_co.Visible = False '2
        Text_calle_co.Visible = False '3
        Text_poblacion_co.Visible = False '4
        Text_email_co.Visible = False '5
        'Text_id_banco.Visible = False '6
        Combo12.Visible = False '7
        Text_rut_co.Visible = False '8
        Lab2_id_banco.Visible = False '9
        'id_banco_co.Visible = False '9
        Combo6.Visible = False '10
        Combo7.Visible = False '11
        Combo8.Visible = False '12
        Combo9.Visible = False '13
        Label_nit.Visible = False '14
        Label_region.Visible = False '15
        Combo10.Visible = False '16
        Combo11.Visible = False '17
        Combo12.Visible = False '18
        
        'CCG XINTEC PER/FAOR
        Text_numcta.Visible = False
        Lab_formPago.Visible = False
        Lab_numcta.Visible = False
        Lab_cci.Visible = False
        Text_numcta.Visible = False
        Combo13.Visible = False
        Combo14.Visible = False
        Combo15.Visible = False

        
        If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónCertificadosProsegur) Then
           Cmd_grabar.Visible = True
        Else
          Cmd_grabar.Visible = False
        End If
 Case "5" ' Atesora y Dotacion
        Label_codigo.Visible = True
        Text_terminal.Width = 1000
        Text_local.Width = 1000
        Text_secuencia.Width = 1500
        Text_local.MaxLength = 4
        Text_terminal.MaxLength = 5
        Text_secuencia.MaxLength = 10
        Label_codigo.Caption = "Local"
        Label_seguro.Caption = "Terminal"
        Label_seguro.Visible = True
        Labelsecuencia.Caption = "Vendedor"
        Labe_fecha.Visible = True
        DTP_fecha_txs.Visible = True
                Label_monto.Visible = True
        Text_monto_total.Visible = True
        Label_descripcion = "Descripción "
        Text_descri.MaxLength = 50
        Text_descri.Width = 5100
        
        'XINTEC CCG (Ocultar campos para ACH)
        '------------------------------------
        Label_tratamiento.Visible = False '1
        Label_nombre.Visible = False '2
        Label_calle.Visible = False '3
        Label_poblacion.Visible = False '4
        Label_email.Visible = False '5
        Label_id_banco.Visible = False '6
        Label_cuenta_bco.Visible = False '7
        Label_ident_rut.Visible = False '8
        '------------------------------------
        Combo5.Visible = False '1
        Text_nombre_co.Visible = False '2
        Text_calle_co.Visible = False '3
        Text_poblacion_co.Visible = False '4
        Text_email_co.Visible = False '5
        'Text_id_banco.Visible = False '6
        Combo12.Visible = False '7
        Text_rut_co.Visible = False '8
        Lab2_id_banco.Visible = False '9
        'id_banco_co.Visible = False '9
        Combo6.Visible = False '10
        Combo7.Visible = False '11
        Combo8.Visible = False '12
        Combo9.Visible = False '13
        Label_nit.Visible = False '14
        Label_region.Visible = False '15
        Combo10.Visible = False '16
        Combo11.Visible = False '17
         Combo12.Visible = False '18
        
        'CCG XINTEC PER/FAOR
        Text_numcta.Visible = False
        Lab_formPago.Visible = False
        Lab_numcta.Visible = False
        Lab_cci.Visible = False
        Text_numcta.Visible = False
        Combo13.Visible = False
        Combo14.Visible = False
        Combo15.Visible = False

        
        If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónCertificadosDOT) Then
           Cmd_grabar.Visible = True
        Else
          Cmd_grabar.Visible = False
        End If
     'xintec srf 160998 18-12-2019
     Case "4", "18", "19", "20", "21"     ' TBK,Cornershop,Rappi,Pedidos Ya y Uber Eats
      
       
        
        Label_seguro.Caption = "Cód. Autorización"
              
        Combo4.Visible = True
        Label_codigo1.Visible = True
        Label_codigo1.Caption = "Tipo tarjeta"
        
        Text_local.Visible = False
        
        Labelsecuencia.Caption = "N° Tarjeta (ult. 4 dig.)"
        
        Text_terminal.Width = 2175
        Text_local.Width = 2175
        Text_secuencia.Width = 2175
        Text_local.MaxLength = 10
        Text_terminal.MaxLength = 10
        
        If Flg_Pais$ = "" And prt_tipo_pago = 20 Then
            Text_secuencia.MaxLength = 15
        Else
            Text_secuencia.MaxLength = 4
        End If
         
        Text_local.Text = "0"
        Text_terminal.Text = ""
        Label_descripcion = "Rut"
        Text_descri.MaxLength = 12
        Text_descri.Width = 1900
        Label_seguro.Visible = True
        Labelsecuencia.Visible = True
        Label_descripcion.Visible = True
        Label_monto.Visible = True
        Text_monto_total.Visible = True
        
         Text_terminal.Visible = True
         Text_secuencia.Visible = True
         Text_descri.Visible = True
         
         'XINTEC CCG (Ocultar campos para ACH)
        '------------------------------------
        Label_tratamiento.Visible = False '1
        Label_nombre.Visible = False '2
        Label_calle.Visible = False '3
        Label_poblacion.Visible = False '4
        Label_email.Visible = False '5
        Label_id_banco.Visible = False '6
        Label_cuenta_bco.Visible = False '7
        Label_ident_rut.Visible = False '8
        Text_ctacte_co.Visible = False
        '------------------------------------
        Combo5.Visible = False '1
        Text_nombre_co.Visible = False '2
        Text_calle_co.Visible = False '3
        Text_poblacion_co.Visible = False '4
        Text_email_co.Visible = False '5
        'Text_id_banco.Visible = False '6
        Combo12.Visible = False '7
        Text_rut_co.Visible = False '8
        Lab2_id_banco.Visible = False '9
        'id_banco_co.Visible = False '9
        Combo6.Visible = False '10
        Combo7.Visible = False '11
        Combo8.Visible = False '12
        Combo9.Visible = False '13
        Label_nit.Visible = False '14
        Label_region.Visible = False '15
        Combo10.Visible = False '16
        Combo11.Visible = False '17
        Combo12.Visible = False '18
        
        'CCG XINTEC PER/FAOR
        Text_numcta.Visible = False
        Lab_formPago.Visible = False
        Lab_numcta.Visible = False
        Lab_cci.Visible = False
        Text_numcta.Visible = False
        Combo13.Visible = False
        Combo14.Visible = False
        Combo15.Visible = False

        If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónCertificadosTBK) Then
           Cmd_grabar.Visible = True
        Else
          Cmd_grabar.Visible = False
        End If
'        If Flg_Pais$ = "SFCL" Then
'          Label_descripcion.Visible = False
'          Text_descri.Visible = False
'          Text_descri.Text = "0"
'        End If
   Case "6" ' Rescate Cheque
      
        Label_codigo.Caption = ""
        Label_seguro.Caption = "Nr. Cheque"
        
       ' Label_codigo.Visible = False
       ' Text_local.Visible = False
        Labelsecuencia.Caption = "Nr. Cta cte  "
        Text_terminal.Width = 2175
        Text_local.Width = 2175
        Text_secuencia.Width = 2175
        Text_local.MaxLength = 15
        Text_terminal.MaxLength = 15
        Text_secuencia.MaxLength = 20
         
        Text_local.Text = "0"
        Text_terminal.Text = ""
        Label_descripcion = "Rut"
        Text_descri.MaxLength = 12
        Text_descri.Width = 1900
        Label_monto.Visible = True
        Text_monto_total.Visible = True
        Label_seguro.Visible = True
        Label_descripcion.Visible = True
        Labelsecuencia.Visible = True
        Text_terminal.Visible = True
        Text_secuencia.Visible = True
        Text_descri.Visible = True
        
        
        'XINTEC CCG (Ocultar campos para ACH)
        '------------------------------------
        Label_tratamiento.Visible = False '1
        Label_nombre.Visible = False '2
        Label_calle.Visible = False '3
        Label_poblacion.Visible = False '4
        Label_email.Visible = False '5
        Label_id_banco.Visible = False '6
        Label_cuenta_bco.Visible = False '7
        Label_ident_rut.Visible = False '8
        '------------------------------------
        Combo5.Visible = False '1
        Text_nombre_co.Visible = False '2
        Text_calle_co.Visible = False '3
        Text_poblacion_co.Visible = False '4
        Text_email_co.Visible = False '5
        'Text_id_banco.Visible = False '6
        Combo12.Visible = False '7
        Text_rut_co.Visible = False '8
        Lab2_id_banco.Visible = False '9
        'id_banco_co.Visible = False '9
        Combo6.Visible = False '10
        Combo7.Visible = False '11
        Combo8.Visible = False '12
        Combo9.Visible = False '13
        Label_nit.Visible = False '14
        Label_region.Visible = False '15
        Combo10.Visible = False '16
        Combo11.Visible = False '17
        Combo12.Visible = False '18
        'CCG XINTEC PER/FAOR
        Text_numcta.Visible = False
        Lab_formPago.Visible = False
        Lab_numcta.Visible = False
        Lab_cci.Visible = False
        Text_numcta.Visible = False
        Combo13.Visible = False
        Combo14.Visible = False
        Combo15.Visible = False

        
        If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónCertificadosRescateCheque) Then
           Cmd_grabar.Visible = True
        Else
          Cmd_grabar.Visible = False
        End If
    Case "7"  ' gift Card
        Text_terminal.Width = 1000
        Text_local.Width = 1000
        Text_secuencia.Width = 1500
        Text_local.MaxLength = 4
        Text_terminal.MaxLength = 5
        Text_secuencia.MaxLength = 10
        
        Label_codigo.Caption = "Local"
        Label_seguro.Caption = "Terminal"
        Labelsecuencia.Caption = "Secuencia"
        Label_descripcion = "Descripción "
        
        Text_descri.MaxLength = 50
        Text_descri.Width = 5100
       
 
        DTP_fecha_txs.Value = Trim(FormVariable.DTPicker1.Value) ' fecha
        Text_local.Text = Trim(FormVariable.Combo2.Text)  'local
        Text_terminal.Text = Trim(FormVariable.Combo3.Text) ' terminal
         
        DTP_fecha_txs.Visible = True
        Text_terminal.Visible = True
        Text_local.Visible = True
        
        DTP_fecha_txs.Enabled = False
        Text_terminal.Enabled = False
        Text_local.Enabled = False
        
        Text_secuencia.Visible = True
        
        Text_descri.Visible = True
        Label_monto.Visible = True
        Text_monto_total.Visible = True
        Labe_fecha.Visible = True
        Label_codigo.Visible = True
        Label_seguro.Visible = True
        Labelsecuencia.Visible = True
        Label_descripcion.Visible = True
        If Text_monto_total.Enabled Then
          Text_monto_total.Enabled = False
        End If
        
        'XINTEC CCG (Ocultar campos para ACH)
        '------------------------------------
        Label_tratamiento.Visible = False '1
        Label_nombre.Visible = False '2
        Label_calle.Visible = False '3
        Label_poblacion.Visible = False '4
        Label_email.Visible = False '5
        Label_id_banco.Visible = False '6
        Label_cuenta_bco.Visible = False '7
        Label_ident_rut.Visible = False '8
        '------------------------------------
        Combo5.Visible = False '1
        Text_nombre_co.Visible = False '2
        Text_calle_co.Visible = False '3
        Text_poblacion_co.Visible = False '4
        Text_email_co.Visible = False '5
        'Text_id_banco.Visible = False '6
        Combo12.Visible = False '7
        Text_rut_co.Visible = False '8
        Lab2_id_banco.Visible = False '9
        'id_banco_co.Visible = False '9
        Combo6.Visible = False '10
        Combo7.Visible = False '11
        Combo8.Visible = False '12
        Combo9.Visible = False '13
        Label_nit.Visible = False '14
        Label_region.Visible = False '15
        Combo10.Visible = False '16
        Combo11.Visible = False '17
         Combo12.Visible = False '18
        'CCG XINTEC PER/FAOR
        Text_numcta.Visible = False
        Lab_formPago.Visible = False
        Lab_numcta.Visible = False
        Lab_cci.Visible = False
        Text_numcta.Visible = False
        Combo13.Visible = False
        Combo14.Visible = False
        Combo15.Visible = False

        
        If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónCertificadosGiftCard) Then
           Cmd_grabar.Visible = True
        Else
          Cmd_grabar.Visible = False
        End If
   Case "8" ' Vale Credito
      
      '  Label_codigo.Caption = ""
      '  Label_seguro.Caption = "Nr. Cheque"
         Labelsecuencia.Caption = "Vale Credito"
       ' Label_codigo.Visible = False
       ' Text_local.Visible = False
        'Labelsecuencia.Caption = "Nr. Cta cte  "
        'Text_terminal.Width = 2175
        'Text_local.Width = 2175
        'Text_secuencia.Width = 2175
        'Text_local.MaxLength = 15
        'Text_terminal.MaxLength = 15
        Text_secuencia.MaxLength = 20
         
        Text_local.Text = "0"
        Text_terminal.Text = "0"
       ' Label_descripcion = "Rut"
       ' Text_descri.MaxLength = 12
       ' Text_descri.Width = 1900
        
        Label_monto.Visible = True
        Text_monto_total.Visible = True
        
        'Label_seguro.Visible = True
        'Label_descripcion.Visible = True
        Labelsecuencia.Visible = True
        'Text_terminal.Visible = True
        Text_secuencia.Visible = True
        'Text_descri.Visible = True
        
        'XINTEC CCG (Ocultar campos para ACH)
        '------------------------------------
        Label_tratamiento.Visible = False '1
        Label_nombre.Visible = False '2
        Label_calle.Visible = False '3
        Label_poblacion.Visible = False '4
        Label_email.Visible = False '5
        Label_id_banco.Visible = False '6
        Label_cuenta_bco.Visible = False '7
        Label_ident_rut.Visible = False '8
        '------------------------------------
        Combo5.Visible = False '1
        Text_nombre_co.Visible = False '2
        Text_calle_co.Visible = False '3
        Text_poblacion_co.Visible = False '4
        Text_email_co.Visible = False '5
        'Text_id_banco.Visible = False '6
        Combo12.Visible = False '7
        Text_rut_co.Visible = False '8
        Lab2_id_banco.Visible = False '9
        'id_banco_co.Visible = False '9
        Combo6.Visible = False '10
        Combo7.Visible = False '11
        Combo8.Visible = False '12
        Combo9.Visible = False '13
        Label_nit.Visible = False '14
        Label_region.Visible = False '15
        Combo10.Visible = False '16
        Combo11.Visible = False '17
         Combo12.Visible = False '18
        'CCG XINTEC PER/FAOR
        Text_numcta.Visible = False
        Lab_formPago.Visible = False
        Lab_numcta.Visible = False
        Lab_cci.Visible = False
        Text_numcta.Visible = False
        Combo13.Visible = False
        Combo14.Visible = False
        Combo15.Visible = False

        
        If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónCertificadosValeCredito) Then
           Cmd_grabar.Visible = True
        Else
          Cmd_grabar.Visible = False
        End If
     Case "10" ' Atesora y Dotacion
     
        
        Text_secuencia.Width = 1500
        Text_secuencia.MaxLength = 15
        Labelsecuencia.Caption = "Vendedor"
        Labelsecuencia.Visible = True
        Text_secuencia.Visible = True
        
        Label1.Caption = ""
        Label1.Visible = True
        Label_monto.Visible = True
        Text_monto_total.Visible = True
        
        Label_descripcion.Visible = True
        Label_descripcion = "Descripción "
        Text_descri.MaxLength = 50
        Text_descri.Width = 5100
        Text_descri.Visible = True
        Label_folio.Caption = "N° Nota Crédito"
        Label_folio.Visible = True
        Text_folio.Text = ""
        Text_folio.Visible = True
        Label_codigo1.Caption = "Medio de pago "
        Label_codigo1.Visible = True
        Combo4.Visible = True
        
        'XINTEC CCG (Ocultar campos para ACH)
        '------------------------------------
        Label_tratamiento.Visible = False '1
        Label_nombre.Visible = False '2
        Label_calle.Visible = False '3
        Label_poblacion.Visible = False '4
        Label_email.Visible = False '5
        Label_id_banco.Visible = False '6
        Label_cuenta_bco.Visible = False '7
        Label_ident_rut.Visible = False '8
        '------------------------------------
        Combo5.Visible = False '1
        Text_nombre_co.Visible = False '2
        Text_calle_co.Visible = False '3
        Text_poblacion_co.Visible = False '4
        Text_email_co.Visible = False '5
        'Text_id_banco.Visible = False '6
        Combo12.Visible = False '7
        Text_rut_co.Visible = False '8
        Lab2_id_banco.Visible = False '9
        'id_banco_co.Visible = False '9
        Combo5.Visible = False '10
        'CCG XINTEC PER/FAOR
        Text_numcta.Visible = False
        Lab_formPago.Visible = False
        Lab_numcta.Visible = False
        Lab_cci.Visible = False
        Text_numcta.Visible = False
        Combo13.Visible = False
        Combo14.Visible = False
        Combo15.Visible = False

        
        If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónCertificadosNotaCredito) Then
           Cmd_grabar.Visible = True
        Else
          Cmd_grabar.Visible = False
        End If
 Case "11" ' Anulación SOAP
     
        
          Text_terminal.Width = 1000
        Text_local.Width = 1000
        Text_secuencia.Width = 1500
        Text_local.MaxLength = 4
        Text_terminal.MaxLength = 5
       ' Text_secuencia.MaxLength = 10
        Text_secuencia.MaxLength = 15
        Labelsecuencia.Caption = "Vendedor"
        Labelsecuencia.Visible = True
        Text_secuencia.Visible = True
        Label_codigo1.Caption = "Tipo"
        Label_codigo1.Visible = True
        Combo4.Visible = True
        Label_codigo.Caption = "Local"
        Label_seguro.Caption = "Terminal"
       ' Labelsecuencia.Caption = "Secuencia"
        Label_descripcion = "Glosa"
        Text_descri.MaxLength = 50
        Text_descri.Width = 5100
        Label_folio.Caption = "Secuencia"
        Label_seguro.Visible = True
        Label_codigo.Visible = True
        Labe_fecha.Visible = True
        Label_folio.Visible = True
        Label_descripcion.Visible = True
        Labelsecuencia.Visible = True
        Label_monto.Visible = True
        Text_monto_total.Visible = True
        DTP_fecha_txs.Visible = True
        Text_folio.Visible = True
        Text_terminal.Visible = True
        Text_local.Visible = True
        Text_secuencia.Visible = True
        Text_descri.Visible = False
        Label_descripcion.Visible = False
 
        'XINTEC CCG (Ocultar campos para ACH)
        '------------------------------------
        Label_tratamiento.Visible = False '1
        Label_nombre.Visible = False '2
        Label_calle.Visible = False '3
        Label_poblacion.Visible = False '4
        Label_email.Visible = False '5
        Label_id_banco.Visible = False '6
        Label_cuenta_bco.Visible = False '7
        Label_ident_rut.Visible = False '8
        '------------------------------------
        Combo5.Visible = False '1
        Text_nombre_co.Visible = False '2
        Text_calle_co.Visible = False '3
        Text_poblacion_co.Visible = False '4
        Text_email_co.Visible = False '5
        'Text_id_banco.Visible = False '6
        Combo12.Visible = False '7
        Text_rut_co.Visible = False '8
        Lab2_id_banco.Visible = False '9
        'id_banco_co.Visible = False '9
        Combo6.Visible = False '10
        Combo7.Visible = False '11
        Combo8.Visible = False '12
        Combo9.Visible = False '13
        Label_nit.Visible = False '14
        Label_region.Visible = False '15
        Combo10.Visible = False '16
        Combo11.Visible = False '17
         Combo12.Visible = False '18
        'CCG XINTEC PER/FAOR
        Text_numcta.Visible = False
        Lab_formPago.Visible = False
        Lab_numcta.Visible = False
        Lab_cci.Visible = False
        Text_numcta.Visible = False
        Combo13.Visible = False
        Combo14.Visible = False
        Combo15.Visible = False

        
        If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónOpciónCertificadoAnulacionSOAP) Then
           Cmd_grabar.Visible = True
        Else
          Cmd_grabar.Visible = False
        End If
  Case "15"  ' gift Card
        Text_terminal.Width = 1000
        Text_local.Width = 1000
        Text_secuencia.Width = 1500
        Text_local.MaxLength = 4
        Text_terminal.MaxLength = 5
        Text_secuencia.MaxLength = 10
        
        Label_codigo.Caption = "Local"
        Label_seguro.Caption = "Terminal"
        Labelsecuencia.Caption = "Secuencia"
        Label_descripcion = "Descripción "
        
        Text_descri.MaxLength = 50
        Text_descri.Width = 5100
       
 
        DTP_fecha_txs.Value = Trim(FormVariable.DTPicker1.Value) ' fecha
        Text_local.Text = Trim(FormVariable.Combo2.Text)  'local
        Text_terminal.Text = Trim(FormVariable.Combo3.Text) ' terminal
         
        DTP_fecha_txs.Visible = True
        Text_terminal.Visible = True
        Text_local.Visible = True
        
        DTP_fecha_txs.Enabled = False
        Text_terminal.Enabled = False
        Text_local.Enabled = False
        
        Text_secuencia.Visible = True
        
        Text_descri.Visible = True
        Label_monto.Visible = True
        Text_monto_total.Visible = True
        Labe_fecha.Visible = True
        Label_codigo.Visible = True
        Label_seguro.Visible = True
        Labelsecuencia.Visible = True
        Label_descripcion.Visible = True
        If Text_monto_total.Enabled Then
          Text_monto_total.Enabled = False
        End If
        
        'XINTEC CCG (Ocultar campos para ACH)
        '------------------------------------
        Label_tratamiento.Visible = False '1
        Label_nombre.Visible = False '2
        Label_calle.Visible = False '3
        Label_poblacion.Visible = False '4
        Label_email.Visible = False '5
        Label_id_banco.Visible = False '6
        Label_cuenta_bco.Visible = False '7
        Label_ident_rut.Visible = False '8
        '------------------------------------
        Combo5.Visible = False '1
        Text_nombre_co.Visible = False '2
        Text_calle_co.Visible = False '3
        Text_poblacion_co.Visible = False '4
        Text_email_co.Visible = False '5
        'Text_id_banco.Visible = False '6
        Combo12.Visible = False '7
        Text_rut_co.Visible = False '8
        Lab2_id_banco.Visible = False '9
        'id_banco_co.Visible = False '9
        Combo6.Visible = False '10
        Combo7.Visible = False '11
        Combo8.Visible = False '12
        Combo9.Visible = False '13
        Label_nit.Visible = False '14
        Label_region.Visible = False '15
        Combo10.Visible = False '16
        Combo11.Visible = False '17
         Combo12.Visible = False '18
        'CCG XINTEC PER/FAOR
        Text_numcta.Visible = False
        Lab_formPago.Visible = False
        Lab_numcta.Visible = False
        Lab_cci.Visible = False
        Text_numcta.Visible = False
        Combo13.Visible = False
        Combo14.Visible = False
        Combo15.Visible = False

        
        If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónCertificadosGiftCard) Then
           Cmd_grabar.Visible = True
        Else
          Cmd_grabar.Visible = False
        End If
  Case "53" ' Regalo
        If (Flg_Pais$ = "FACO") Then
             Label_codigo.Visible = False
             Label_codigo1.Visible = True
             
             Label_seguro.Caption = ""
             Labelsecuencia.Caption = ""
             Text_terminal.Width = 2175
             Text_local.Width = 2175
             Text_secuencia.Width = 2175
             Combo4.Width = 5100
             
             
             Text_local.MaxLength = 15
             Text_terminal.MaxLength = 4
             Text_secuencia.MaxLength = 15
             
             Text_local.Text = ""
             Text_terminal.Text = ""
             
             'CCG XINTEC
             Call Combo_3y4_Faco
             Combo4.ListIndex = 0
             Combo3.ListIndex = Combo4.ListIndex
            
             
             Text_descri.MaxLength = 50
             Text_descri.Width = 5100
             
             Label_descripcion = "Descripción "
             Label_codigo1 = "Centro Beneficio"
             Combo4.Visible = True
             
             Label_seguro.Visible = False
             Label_codigo.Visible = False
             Labelsecuencia.Visible = False
             Label_descripcion.Visible = True
             Label_monto.Visible = True
             Text_monto_total.Visible = True
             Text_terminal.Visible = False
             Text_local.Visible = False
             Text_secuencia.Visible = False
             Text_descri.Visible = True
             Text_numcta.Visible = False 'PER/FAOR
             'XINTEC CCG (Ocultar campos para ACH)
        '------------------------------------
        Label_tratamiento.Visible = False '1
        Label_nombre.Visible = False '2
        Label_calle.Visible = False '3
        Label_poblacion.Visible = False '4
        Label_email.Visible = False '5
        Label_id_banco.Visible = False '6
        Label_cuenta_bco.Visible = False '7
        Label_ident_rut.Visible = False '8
        '------------------------------------
        Combo5.Visible = False '1
        Text_nombre_co.Visible = False '2
        Text_calle_co.Visible = False '3
        Text_poblacion_co.Visible = False '4
        Text_email_co.Visible = False '5
        'Text_id_banco.Visible = False '6
        Combo12.Visible = False '7
        Text_rut_co.Visible = False '8
        Lab2_id_banco.Visible = False '9
        'id_banco_co.Visible = False '9
        Combo6.Visible = False '10
        Combo7.Visible = False '11
        Combo8.Visible = False '12
        Combo9.Visible = False '13
        Label_nit.Visible = False '14
        Label_region.Visible = False '15
        Combo10.Visible = False '16
        Combo11.Visible = False '17
         Combo12.Visible = False '18
         'CCG XINTEC PER/FAOR
        Text_numcta.Visible = False
        Lab_formPago.Visible = False
        Lab_numcta.Visible = False
        Lab_cci.Visible = False
        Text_numcta.Visible = False
        Combo13.Visible = False
        Combo14.Visible = False
        Combo15.Visible = False

        
             If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónCertificadosRegalo) Then
                Cmd_grabar.Visible = True
             Else
               Cmd_grabar.Visible = False
             End If
       Else
            Label_codigo.Visible = False
            Label_seguro.Caption = ""
            Labelsecuencia.Caption = ""
            Text_terminal.Width = 2175
            Text_local.Width = 2175
            Text_secuencia.Width = 2175
            
            Text_local.MaxLength = 15
            Text_terminal.MaxLength = 15
            Text_secuencia.MaxLength = 15
            
            Text_local.Text = ""
            Text_terminal.Text = ""
            
            
            
            Text_descri.MaxLength = 50
            Text_descri.Width = 5100
            
            Label_descripcion = "Descripción "
            
            Label_seguro.Visible = False
            Label_codigo.Visible = False
            Labelsecuencia.Visible = False
            Label_descripcion.Visible = True
            Label_monto.Visible = True
            Text_monto_total.Visible = True
            Text_terminal.Visible = False
            Text_local.Visible = False
            Text_secuencia.Visible = False
            Text_descri.Visible = True
            
            'XINTEC CCG (Ocultar campos para ACH)
        '------------------------------------
        Label_tratamiento.Visible = False '1
        Label_nombre.Visible = False '2
        Label_calle.Visible = False '3
        Label_poblacion.Visible = False '4
        Label_email.Visible = False '5
        Label_id_banco.Visible = False '6
        Label_cuenta_bco.Visible = False '7
        Label_ident_rut.Visible = False '8
        '------------------------------------
        Combo5.Visible = False '1
        Text_nombre_co.Visible = False '2
        Text_calle_co.Visible = False '3
        Text_poblacion_co.Visible = False '4
        Text_email_co.Visible = False '5
        'Text_id_banco.Visible = False '6
        Combo12.Visible = False '7
        Text_rut_co.Visible = False '8
        Lab2_id_banco.Visible = False '9
        'id_banco_co.Visible = False '9
        Combo6.Visible = False '10
        Combo7.Visible = False '11
        Combo8.Visible = False '12
        Combo9.Visible = False '13
        Label_nit.Visible = False '14
        Label_region.Visible = False '15
        Combo10.Visible = False '16
        Combo11.Visible = False '17
         Combo12.Visible = False '18
        'CCG XINTEC PER/FAOR
        Text_numcta.Visible = False
        Lab_formPago.Visible = False
        Lab_numcta.Visible = False
        Lab_cci.Visible = False
        Text_numcta.Visible = False
        Combo13.Visible = False
        Combo14.Visible = False
        Combo15.Visible = False

            If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónCertificadosRegalo) Then
               Cmd_grabar.Visible = True
            Else
              Cmd_grabar.Visible = False
            End If
       End If
 Case "61" ' Regalo
        If (Flg_Pais$ = "FACO") Then
            Label_codigo.Visible = False
            Label_codigo1.Visible = True
            
            Label_seguro.Caption = ""
            Labelsecuencia.Caption = ""
            Text_terminal.Width = 2175
            Text_local.Width = 2175
            Text_secuencia.Width = 2175
             Combo4.Width = 5100
            
            Text_local.MaxLength = 15
            Text_terminal.MaxLength = 4
            Text_secuencia.MaxLength = 15
            
            Text_local.Text = ""
            Text_terminal.Text = ""
            
            
            'CCG XINTEC
            Call Combo_3y4_Faco61
            Combo4.ListIndex = 0
            Combo3.ListIndex = Combo4.ListIndex
            
            
            Text_descri.MaxLength = 50
            Text_descri.Width = 5100
            
            Label_descripcion = "Descripción "
            Label_codigo1 = "Centro Beneficio"
            Combo4.Visible = True
            
            Label_seguro.Visible = False
            Label_codigo.Visible = False
            Labelsecuencia.Visible = False
            Label_descripcion.Visible = True
            Label_monto.Visible = True
            Text_monto_total.Visible = True
            Text_terminal.Visible = False
            Text_local.Visible = False
            Text_secuencia.Visible = False
            Text_descri.Visible = True
            
            'XINTEC CCG (Ocultar campos para ACH)
        '------------------------------------
        Label_tratamiento.Visible = False '1
        Label_nombre.Visible = False '2
        Label_calle.Visible = False '3
        Label_poblacion.Visible = False '4
        Label_email.Visible = False '5
        Label_id_banco.Visible = False '6
        Label_cuenta_bco.Visible = False '7
        Label_ident_rut.Visible = False '8
        '------------------------------------
        Combo5.Visible = False '1
        Text_nombre_co.Visible = False '2
        Text_calle_co.Visible = False '3
        Text_poblacion_co.Visible = False '4
        Text_email_co.Visible = False '5
        'Text_id_banco.Visible = False '6
        Combo12.Visible = False '7
        Text_rut_co.Visible = False '8
        Lab2_id_banco.Visible = False '9
        'id_banco_co.Visible = False '9
        Combo6.Visible = False '10
        Combo7.Visible = False '11
        Combo8.Visible = False '12
        Combo9.Visible = False '13
        Label_nit.Visible = False '14
        Label_region.Visible = False '15
        Combo10.Visible = False '16
        Combo11.Visible = False '17
         Combo12.Visible = False '18
        'CCG XINTEC PER/FAOR
        Text_numcta.Visible = False
        Lab_formPago.Visible = False
        Lab_numcta.Visible = False
        Lab_cci.Visible = False
        Text_numcta.Visible = False
        Combo13.Visible = False
        Combo14.Visible = False
        Combo15.Visible = False

        
            If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónCertificadosRegalo) Then
               Cmd_grabar.Visible = True
            Else
              Cmd_grabar.Visible = False
            End If
        Else
            Label_codigo.Visible = False
            Label_seguro.Caption = ""
            Labelsecuencia.Caption = ""
            Text_terminal.Width = 2175
            Text_local.Width = 2175
            Text_secuencia.Width = 2175
            
            Text_local.MaxLength = 15
            Text_terminal.MaxLength = 15
            Text_secuencia.MaxLength = 15
            
            Text_local.Text = ""
            Text_terminal.Text = ""
            
            
            
            Text_descri.MaxLength = 50
            Text_descri.Width = 5100
            
            Label_descripcion = "Descripción "
            
            Label_seguro.Visible = False
            Label_codigo.Visible = False
            Labelsecuencia.Visible = False
            Label_descripcion.Visible = True
            Label_monto.Visible = True
            Text_monto_total.Visible = True
            Text_terminal.Visible = False
            Text_local.Visible = False
            Text_secuencia.Visible = False
            Text_descri.Visible = True
            
            'XINTEC CCG (Ocultar campos para ACH)
        '------------------------------------
        Label_tratamiento.Visible = False '1
        Label_nombre.Visible = False '2
        Label_calle.Visible = False '3
        Label_poblacion.Visible = False '4
        Label_email.Visible = False '5
        Label_id_banco.Visible = False '6
        Label_cuenta_bco.Visible = False '7
        Label_ident_rut.Visible = False '8
        '------------------------------------
        Combo5.Visible = False '1
        Text_nombre_co.Visible = False '2
        Text_calle_co.Visible = False '3
        Text_poblacion_co.Visible = False '4
        Text_email_co.Visible = False '5
        'Text_id_banco.Visible = False '6
        Combo12.Visible = False '7
        Text_rut_co.Visible = False '8
        Lab2_id_banco.Visible = False '9
        'id_banco_co.Visible = False '9
        Combo6.Visible = False '10
        Combo7.Visible = False '11
        Combo8.Visible = False '12
        Combo9.Visible = False '13
        Label_nit.Visible = False '14
        Label_region.Visible = False '15
        Combo10.Visible = False '16
        Combo11.Visible = False '17
         Combo12.Visible = False '18
        'CCG XINTEC PER/FAOR
        Text_numcta.Visible = False
        Lab_formPago.Visible = False
        Lab_numcta.Visible = False
        Lab_cci.Visible = False
        Text_numcta.Visible = False
        Combo13.Visible = False
        Combo14.Visible = False
        Combo15.Visible = False

        
            If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónCertificadosRegalo) Then
               Cmd_grabar.Visible = True
            Else
              Cmd_grabar.Visible = False
            End If
        End If
   Case "56", "66", "67", "68", "69", "70" ' Regalo
        If (Flg_Pais$ = "FACO") Then
            Label_codigo.Visible = False
            Label_seguro.Caption = "N° Tarjeta"
            Labelsecuencia.Caption = "N° Aprobación"
            Text_terminal.Width = 2175
            Text_local.Width = 2175
            Text_secuencia.Width = 2175
             Combo4.Width = 5100
            
            Text_local.MaxLength = 15
            Text_terminal.MaxLength = 4
            Text_secuencia.MaxLength = 6
            
            Text_local.Text = ""
            Text_terminal.Text = ""
        
            
            Text_descri.MaxLength = 50
            Text_descri.Width = 5100
            
            Label_descripcion = "Descripción "
            
            Label_seguro.Visible = True
            Label_codigo.Visible = False
            Labelsecuencia.Visible = True
            Label_descripcion.Visible = True
            Label_monto.Visible = True
            Text_monto_total.Visible = True
            Text_terminal.Visible = True
            Text_local.Visible = False
            Text_secuencia.Visible = True
            Text_descri.Visible = True
            
            'XINTEC CCG (Ocultar campos para ACH)
        '------------------------------------
        Label_tratamiento.Visible = False '1
        Label_nombre.Visible = False '2
        Label_calle.Visible = False '3
        Label_poblacion.Visible = False '4
        Label_email.Visible = False '5
        Label_id_banco.Visible = False '6
        Label_cuenta_bco.Visible = False '7
        Label_ident_rut.Visible = False '8
        '------------------------------------
        Combo5.Visible = False '1
        Text_nombre_co.Visible = False '2
        Text_calle_co.Visible = False '3
        Text_poblacion_co.Visible = False '4
        Text_email_co.Visible = False '5
        'Text_id_banco.Visible = False '6
        Combo12.Visible = False '7
        Text_rut_co.Visible = False '8
        Lab2_id_banco.Visible = False '9
        'id_banco_co.Visible = False '9
        Combo6.Visible = False '10
        Combo7.Visible = False '11
        Combo8.Visible = False '12
        Combo9.Visible = False '13
        Label_nit.Visible = False '14
        Label_region.Visible = False '15
        Combo10.Visible = False '16
        Combo11.Visible = False '17
         Combo12.Visible = False '18
        'CCG XINTEC PER/FAOR
        Text_numcta.Visible = False
        Lab_formPago.Visible = False
        Lab_numcta.Visible = False
        Lab_cci.Visible = False
        Text_numcta.Visible = False
        Combo13.Visible = False
        Combo14.Visible = False
        Combo15.Visible = False

        
            If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónCertificadosRegalo) Then
               Cmd_grabar.Visible = True
            Else
              Cmd_grabar.Visible = False
            End If
        Else
            Label_codigo.Visible = False
            Label_seguro.Caption = ""
            Labelsecuencia.Caption = ""
            Text_terminal.Width = 2175
            Text_local.Width = 2175
            Text_secuencia.Width = 2175
            
            Text_local.MaxLength = 15
            Text_terminal.MaxLength = 15
            Text_secuencia.MaxLength = 15
            
            Text_local.Text = ""
            Text_terminal.Text = ""
            
            
            
            Text_descri.MaxLength = 50
            Text_descri.Width = 5100
            
            Label_descripcion = "Descripción "
            
            Label_seguro.Visible = False
            Label_codigo.Visible = False
            Labelsecuencia.Visible = False
            Label_descripcion.Visible = True
            Label_monto.Visible = True
            Text_monto_total.Visible = True
            Text_terminal.Visible = False
            Text_local.Visible = False
            Text_secuencia.Visible = False
            Text_descri.Visible = True
            
            'XINTEC CCG (Ocultar campos para ACH)
        '------------------------------------
        Label_tratamiento.Visible = False '1
        Label_nombre.Visible = False '2
        Label_calle.Visible = False '3
        Label_poblacion.Visible = False '4
        Label_email.Visible = False '5
        Label_id_banco.Visible = False '6
        Label_cuenta_bco.Visible = False '7
        Label_ident_rut.Visible = False '8
        '------------------------------------
        Combo5.Visible = False '1
        Text_nombre_co.Visible = False '2
        Text_calle_co.Visible = False '3
        Text_poblacion_co.Visible = False '4
        Text_email_co.Visible = False '5
        'Text_id_banco.Visible = False '6
        Combo12.Visible = False '7
        Text_rut_co.Visible = False '8
        Lab2_id_banco.Visible = False '9
        'id_banco_co.Visible = False '9
        Combo6.Visible = False '10
        Combo7.Visible = False '11
        Combo8.Visible = False '12
        Combo9.Visible = False '13
        Label_nit.Visible = False '14
        Label_region.Visible = False '15
        Combo10.Visible = False '16
        Combo11.Visible = False '17
         Combo12.Visible = False '18
         'CCG XINTEC PER/FAOR
        Text_numcta.Visible = False
        Lab_formPago.Visible = False
        Lab_numcta.Visible = False
        Lab_cci.Visible = False
        Text_numcta.Visible = False
        Combo13.Visible = False
        Combo14.Visible = False
        Combo15.Visible = False

        
            If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónCertificadosRegalo) Then
               Cmd_grabar.Visible = True
            Else
              Cmd_grabar.Visible = False
            End If
        End If
    Case "71" ' Regalo
        
        Label_codigo.Visible = False
        Label_seguro.Caption = ""
        Labelsecuencia.Caption = ""
        Text_terminal.Width = 2175
        Text_local.Width = 2175
        Text_secuencia.Width = 2175
        
        Text_local.MaxLength = 15
        Text_terminal.MaxLength = 15
        Text_secuencia.MaxLength = 15
        
        Text_local.Text = ""
        Text_terminal.Text = ""
        'CCG
        Text_numcta.Visible = False
        
        
        Text_descri.MaxLength = 50
        Text_descri.Width = 5100
        
        Label_descripcion = "Descripción "
        
        Label_seguro.Visible = True
        Label_codigo.Visible = False
        Labelsecuencia.Visible = True
        Label_descripcion.Visible = True
        Label_monto.Visible = True
        Text_monto_total.Visible = True
        Text_terminal.Visible = False
        Text_local.Visible = False
        Text_secuencia.Visible = False
        Text_descri.Visible = True
        'CCG XINTEC PER/FAOR
        Text_numcta.Visible = False
        Lab_formPago.Visible = False
        Lab_numcta.Visible = False
        Lab_cci.Visible = False
        Text_numcta.Visible = False
        Combo13.Visible = False
        Combo14.Visible = False
        Combo15.Visible = False

       
            
        
        'CCG XINTEC
                  
         Call Combo_6_Faco
         Combo6.ListIndex = 0
         Combo7.ListIndex = Combo6.ListIndex
         
         Call Combo_8_Faco
         Combo8.ListIndex = 0
         Combo9.ListIndex = Combo8.ListIndex
         
         If (Flg_Pais$ = "FACO") Then
         
             Combo10.Visible = True
             Combo11.Visible = True
             Label_region.Visible = True
             
            Call Combo_10_Faco
            Combo10.ListIndex = 0
            Combo11.ListIndex = Combo10.ListIndex
            
            'xintec-nruz 16-12-2026 FCDVT-66: Control Bancos (01 Corriente / 08 Ahorros) desde vta_facoparam; parte vacío y es obligatorio
            Label_ctrl_bancos.Visible = True
            Combo16.Visible = True
            Call Combo_16_Faco
            Combo16.ListIndex = -1
            
         Else
             Combo10.Visible = False
             Combo11.Visible = False
             Label_region.Visible = False
         End If
         
         
         Call Combo_12_Faco
         'xintec-nruz 15-12-2026 FCDVT-64: en Colombia la Cta Bancaria parte vacía para que se ingrese el número de cuenta (antes quedaba elegido el primer ítem de la lista)
         'Combo12.ListIndex = 0
         If Flg_Pais$ = "FACO" Then
             Combo12.ListIndex = -1
             Combo12.Text = ""
         Else
             Combo12.ListIndex = 0
         End If
         'Xintec 11-05-2020 MAPE,MPAM y SPOR
         If (Flg_Pais$ = "PER" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR") Then
            Call Combo_13
            Combo13.ListIndex = 0
            Combo14.ListIndex = Combo13.ListIndex
            
            Call Combo_15
            Combo15.ListIndex = 0
            
            
            
            If prt_tipo_pago = 71 Then
                Combo4.Visible = False
                Call Combo_3y4_71_PER
                Combo4.ListIndex = 0
                Combo3.ListIndex = Combo4.ListIndex
            End If

            
         End If
        
        'Xintec 11-05-2020 MAPE,MPAM y SPOR
        If (Flg_Pais$ = "FACO" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR") Then
            'XINTEC CCG (Agregar campos para ACH)
            
            'Xintec 11-05-2020 MAPE,MPAM y SPOR
            If (Flg_Pais$ = "PER" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR") Then
              Lab_formPago.Visible = True
              Lab_numcta.Visible = True
              Lab_cci.Visible = True
              Text_numcta.Visible = True
              Combo13.Visible = True
              Combo14.Visible = True
              Label_calle.Caption = "Calle"
              
              Combo10.Visible = False
              Combo11.Visible = False
              Label_region.Visible = False
              
              Label_nit.Caption = "DNI"
              Combo8.Enabled = False
              Combo9.Enabled = False
              
              If Flg_Pais$ = "FACO" Then
                Combo15.Visible = False
              End If
            Else
              Lab_formPago.Visible = False
              Lab_numcta.Visible = False
              Lab_cci.Visible = False
              Text_numcta.Visible = False
              Combo13.Visible = False
              Combo14.Visible = False
              Combo15.Visible = False
            End If
            
            
            
            '------------------------------------
            Label_tratamiento.Visible = True '1
            Label_tratamiento.Left = 120
            
            Label_nombre.Visible = True '2
            Label_calle.Visible = True '3
            Label_poblacion.Visible = True '4
            Label_email.Visible = True '5
            Label_id_banco.Visible = True '6
            Label_cuenta_bco.Visible = True '7
            Label_ident_rut.Visible = True '8
            '------------------------------------
            Combo5.Visible = True '1
            Text_nombre_co.Visible = True '2
            Text_calle_co.Visible = True '3
            Text_poblacion_co.Visible = True '4
            Text_email_co.Visible = True '5
            'Text_id_banco.Visible = True '6
            Text_rut_co.Visible = True '8
            Lab2_id_banco.Visible = True '9
            'id_banco_co.Visible = True '9
            Combo6.Visible = True '10
            Combo7.Visible = True '11
            Combo8.Visible = True '12
            Combo9.Visible = True '13
            Label_nit.Visible = True '14
            
             'Xintec 11-05-2020 MAPE,MPAM y SPOR
             If (Flg_Pais$ = "PER" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR") Then
               Label_region.Visible = False '15
             Else
               Label_region.Visible = True '15
             End If
            
            'Combo10.Visible = True '16
            'Combo11.Visible = True '17
            Combo12.Visible = True '18
            '------------------------------------
             Combo5.AddItem "Sr" 'se cargan valores del combo5
             Combo5.AddItem "Sra"
            '------------------------------------
            'se delimita cantidad de caracteres por campo
            Text_nombre_co.MaxLength = 50
            Text_calle_co.MaxLength = 50
            Text_poblacion_co.MaxLength = 50
            Text_email_co.MaxLength = 50
            'Text_id_banco.MaxLength = 30
            'Text_ctacte_co.MaxLength = 30
            Text_rut_co.MaxLength = 20
            'id_banco_co.MaxLength = 30
            '------------------------------------
        Else
            'XINTEC CCG (Agregar campos para ACH)
            '------------------------------------
            Label_tratamiento.Visible = False '1
            Label_nombre.Visible = False '2
            Label_calle.Visible = False '3
            Label_poblacion.Visible = False '4
            Label_email.Visible = False '5
            Label_id_banco.Visible = False '6
            Label_cuenta_bco.Visible = False '7
            Label_ident_rut.Visible = False '8
            '------------------------------------
            Combo5.Visible = False '1
            Text_nombre_co.Visible = False '2
            Text_calle_co.Visible = False '3
            Text_poblacion_co.Visible = False '4
            Text_email_co.Visible = False '5
            'Text_id_banco.Visible = False '6
            Combo12.Visible = False '7
            Text_rut_co.Visible = False '8
            Lab2_id_banco.Visible = False '9
            'id_banco_co.Visible = False '9
            Combo6.Visible = False '10
            Combo7.Visible = False '11
            Combo8.Visible = False '12
            Combo9.Visible = False '13
            Label_nit.Visible = False '14
            Label_region.Visible = False '15
            Combo10.Visible = False '16
            Combo11.Visible = False '17
            Combo12.Visible = False '18
            'CCG XINTEC PER/FAOR
            Text_numcta.Visible = False
            Lab_formPago.Visible = False
            Lab_numcta.Visible = False
            Lab_cci.Visible = False
            Text_numcta.Visible = False
            Combo13.Visible = False
            Combo14.Visible = False
            Combo15.Visible = False

            '------------------------------------
        End If
        If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónCertificadosRegalo) Then
           Cmd_grabar.Visible = True
        Else
          Cmd_grabar.Visible = False
        End If
        
 Case "50", "51", "52", "54", "55", "57", "58", "59", "60", "62", "63", "64", "65" ' Regalo
        
        Label_codigo.Visible = False
        Label_seguro.Caption = ""
        Labelsecuencia.Caption = ""
        Text_terminal.Width = 2175
        Text_local.Width = 2175
        Text_secuencia.Width = 2175
        
        Text_local.MaxLength = 15
        Text_terminal.MaxLength = 15
        Text_secuencia.MaxLength = 15
        
        Text_local.Text = ""
        Text_terminal.Text = ""
        
        
        
        Text_descri.MaxLength = 50
        Text_descri.Width = 5100
        
        Label_descripcion = "Descripción "
        
        Label_seguro.Visible = False
        Label_codigo.Visible = False
        Labelsecuencia.Visible = False
        Label_descripcion.Visible = True
        Label_monto.Visible = True
        Text_monto_total.Visible = True
        Text_terminal.Visible = False
        Text_local.Visible = False
        Text_secuencia.Visible = False
        Text_descri.Visible = True
        
        'XINTEC CCG (Agregar campos para ACH)
            '------------------------------------
            Label_tratamiento.Visible = False '1
            Label_nombre.Visible = False '2
            Label_calle.Visible = False '3
            Label_poblacion.Visible = False '4
            Label_email.Visible = False '5
            Label_id_banco.Visible = False '6
            Label_cuenta_bco.Visible = False '7
            Label_ident_rut.Visible = False '8
            '------------------------------------
            Combo5.Visible = False '1
            Text_nombre_co.Visible = False '2
            Text_calle_co.Visible = False '3
            Text_poblacion_co.Visible = False '4
            Text_email_co.Visible = False '5
            'Text_id_banco.Visible = False '6
            Combo12.Visible = False '7
            Text_rut_co.Visible = False '8
            Lab2_id_banco.Visible = False '9
            'id_banco_co.Visible = False '9
            Combo6.Visible = False '10
            Combo7.Visible = False '11
            Combo8.Visible = False '12
            Combo9.Visible = False '13
            Label_nit.Visible = False '14
            Label_region.Visible = False '15
            Combo10.Visible = False '16
            Combo11.Visible = False '17
            Combo12.Visible = False '18
            'CCG XINTEC PER/FAOR
            Text_numcta.Visible = False
            Lab_formPago.Visible = False
            Lab_numcta.Visible = False
            Lab_cci.Visible = False
            Text_numcta.Visible = False
            Combo13.Visible = False
            Combo14.Visible = False
            Combo15.Visible = False

            '------------------------------------
        
        If FuncBuscarOpcionCompensa(PERFILUSER, BtoOpciónCertificadosRegalo) Then
           Cmd_grabar.Visible = True
        Else
          Cmd_grabar.Visible = False
        End If
   
   Case Else
        Frame2.Enabled = False
        Cmd_grabar.Enabled = False
        
   End Select
   
 
    
End Sub

 

Sub limpiarObjetos(sw_borrar As Boolean)
          Label1.Caption = ""
          Text_local = ""
          Text_terminal = ""
          Text_secuencia = ""
          Text_monto_total = ""
          Text_descri = ""
          Text_folio = ""
          DTP_fecha_txs.Value = Trim(FormVariable.DTPicker1.Value)
           
   If sw_borrar Then
          Text_local = ""
          Text_terminal = ""
          Text_secuencia = ""
          Text_monto_total = ""
          
          Text_descri = ""
          Text_folio = ""
          
        DTP_fecha_txs.Value = Trim(FormVariable.DTPicker1.Value) ' fecha
        Text_local.Text = Trim(FormVariable.Combo2.Text)  'local
        Text_terminal.Text = Trim(FormVariable.Combo3.Text) ' terminal

   End If
End Sub

Sub limpiarObjetos71(sw_borrar As Boolean)
         
          Label1.Caption = ""
          Text_local = ""
          Text_terminal = ""
          Text_secuencia = ""
          Text_monto_total = ""
          Text_descri = ""
          Text_folio = ""
          DTP_fecha_txs.Value = Trim(FormVariable.DTPicker1.Value)
          
          Text_nombre_co = ""
          Text_calle_co = ""
          Text_poblacion_co = ""
          Text_email_co = ""
          'Text_id_banco = ""
          'Combo12 = ""
          Text_rut_co = ""
          'id_banco_co.Text = ""
           
   If sw_borrar Then
          Text_local = ""
          Text_terminal = ""
          Text_secuencia = ""
          Text_monto_total = ""
          'CCG XINTEC
          Text_numcta = ""
          
          Text_descri = ""
          Text_folio = ""
          
        DTP_fecha_txs.Value = Trim(FormVariable.DTPicker1.Value) ' fecha
        Text_local.Text = Trim(FormVariable.Combo2.Text)  'local
        Text_terminal.Text = Trim(FormVariable.Combo3.Text) ' terminal

   End If
      
   '---------------------------
    Combo1.ListIndex = -1
    Combo5.ListIndex = Combo1.ListIndex
    Screen.MousePointer = 0
    Combo1.SetFocus
   '---------------------------
   
       'XINTEC CCG (Ocultar campos para ACH)
        '------------------------------------
        Label_tratamiento.Visible = False '1
        Label_nombre.Visible = False '2
        Label_calle.Visible = False '3
        Label_poblacion.Visible = False '4
        Label_email.Visible = False '5
        Label_id_banco.Visible = False '6
        Label_cuenta_bco.Visible = False '7
        Label_ident_rut.Visible = False '8
        Lab_cci.Visible = False '9
        Lab_formPago.Visible = False '10
        Lab_numcta.Visible = False '11
        '------------------------------------
        Combo5.Visible = False '1
        Text_nombre_co.Visible = False '2
        Text_calle_co.Visible = False '3
        Text_poblacion_co.Visible = False '4
        Text_email_co.Visible = False '5
        'Text_id_banco.Visible = False '6
        Combo12.Visible = False '7
        Text_rut_co.Visible = False '8
        'id_banco_co.Visible = False '9
        Lab2_id_banco.Visible = False '9
        Combo6.Visible = False '10
        Combo7.Visible = False '11
        Combo8.Visible = False '12
        Combo9.Visible = False '13
        Label_nit.Visible = False '14
        Label_region.Visible = False '15
        Combo10.Visible = False '16
        Combo11.Visible = False '17
        Combo12.Visible = False '18
        Combo15.Visible = False '19
        Combo13.Visible = False '20
        Combo14.Visible = False '21
        Text_numcta.Visible = False '22
        'xintec-nruz 16-12-2026 FCDVT-66: oculta y limpia Control Bancos
        Combo16.Visible = False '23
        Label_ctrl_bancos.Visible = False '24
        Combo16.ListIndex = -1
                
         
End Sub


Private Sub Cmd_grabar_Click()
Dim vlcierrey As String
Dim Mensagge As String
' CHILE
'1   Regalo
'2   CMR
'3   Prosegur
'4   TBK
'6   Rescate cheque
'7   Gift Card

        If Combo1.Text = "" Then
           MsgBox " Ingrese Tipo de Certificado ", vbCritical + vbDefaultButton1, Me.Caption
           Combo1.SetFocus
           Exit Sub
        End If

        Select Case Combo2.Text
        
        Case "1" ' regalo
            
                If Text_local.Text = "" Then
                   MsgBox " Ingrese el " & Label_codigo & " ", vbCritical + vbDefaultButton1, Me.Caption
                   Text_local.SetFocus
                   Exit Sub
                End If
                
                If Text_terminal.Text = "" Then
                   MsgBox " Ingrese el  " & Label_seguro, vbCritical + vbDefaultButton1, Me.Caption
                   Text_terminal.SetFocus
                   Exit Sub
                End If
                
                If Text_secuencia.Text = "" Then
                   MsgBox " Ingrese el " & Labelsecuencia, vbCritical + vbDefaultButton1, Me.Caption
                   Text_secuencia.SetFocus
                   Exit Sub
                End If
             
        Case "2" ' CMR
        
                If DTP_fecha_txs.Value = "" Then
                       MsgBox " Ingrese la Fecha de Transacción", vbCritical + vbDefaultButton1, Me.Caption
                       DTP_fecha_txs.SetFocus
                       Exit Sub
                End If
                If Text_local.Text = "" Then
                   MsgBox " Ingrese el " & Label_codigo & " ", vbCritical + vbDefaultButton1, Me.Caption
                   Text_local.SetFocus
                   Exit Sub
                End If
                If Text_terminal.Text = "" Then
                   MsgBox " Ingrese el  " & Label_seguro, vbCritical + vbDefaultButton1, Me.Caption
                   Text_terminal.SetFocus
                   Exit Sub
                End If
                If Text_secuencia.Text = "" Then
                   MsgBox " Ingrese el " & Labelsecuencia, vbCritical + vbDefaultButton1, Me.Caption
                   Text_secuencia.SetFocus
                   Exit Sub
                End If
                
                If Flg_Pais$ = "CHI" Or Flg_Pais$ = "" Then
                
                        If Not ValidaCartaAvisoxx(DTP_fecha_txs, Text_local, Text_terminal, Text_secuencia, 51, Text_monto_total, Trim(Combo2.Text)) Then
                              MsgBox "No existe transacción Ingresada", vbCritical + vbDefaultButton1, Me.Caption
                              Exit Sub
                        ElseIf Not ValidaCartaAvisoxx(DTP_fecha_txs, Text_local, Text_terminal, Text_secuencia, 52, Text_monto_total, Trim(Combo2.Text)) Then
                              MsgBox "No existe transacción Ingresada", vbCritical + vbDefaultButton1, Me.Caption
                              Exit Sub
                        Else
                            Mensagge = ""
                            Mensagge = ExisteMovCartaAvisoxx(DTP_fecha_txs, Text_local.Text, Text_terminal.Text, Text_secuencia.Text, Trim(Combo2.Text), 0)
                            If Mensagge <> "" Then
                               MsgBox Mensagge, vbCritical + vbDefaultButton1, Me.Caption
                               Cmd_grabar.Enabled = False
                               Exit Sub
                            End If
                        End If
                End If
                
        
        Case "3", "5", "7"  ' Prosegur
        
                If DTP_fecha_txs.Value = "" Then
                       MsgBox " Ingrese la Fecha de Transacción", vbCritical + vbDefaultButton1, Me.Caption
                       DTP_fecha_txs.SetFocus
                       Exit Sub
                End If
                If Text_local.Text = "" Then
                   MsgBox " Ingrese el " & Label_codigo & " ", vbCritical + vbDefaultButton1, Me.Caption
                   Text_local.SetFocus
                   Exit Sub
                End If
                If Text_terminal.Text = "" Then
                   MsgBox " Ingrese el  " & Label_seguro, vbCritical + vbDefaultButton1, Me.Caption
                   Text_terminal.SetFocus
                   Exit Sub
                End If
                If Text_secuencia.Text = "" Then
                   MsgBox " Ingrese el " & Labelsecuencia, vbCritical + vbDefaultButton1, Me.Caption
                   Text_secuencia.SetFocus
                   Exit Sub
                End If
                If Combo2.Text = "7" Then
                    Mensagge = ""
                    Mensagge = ExisteMovCartaAvisoxx(DTP_fecha_txs, Text_local.Text, Text_terminal.Text, Text_secuencia.Text, Trim(Combo2.Text), 0)
                    If Mensagge <> "" Then
                       MsgBox Mensagge, vbCritical + vbDefaultButton1, Me.Caption
                       Cmd_grabar.Enabled = False
            
                       
                       Exit Sub
                    End If
                End If
         'xintec srf 160998 18-12-2019
         Case "4", "6", "18", "19", "20", "21" ' TBK ,6 Rescate cheque,Cornershop,Rappi,Pedidos Ya,Uber Eats
                If Combo2.Text = "4" Or Combo2.Text = "18" Or Combo2.Text = "19" Or Combo2.Text = "20" Or Combo2.Text = "21" Then
                  If Combo3.Text = "" Then
                    MsgBox " Seleccione el  " & Label_codigo1.Caption & " ", vbCritical + vbDefaultButton1, Me.Caption
                    Text_local.Text = Combo3.Text
                    Text_secuencia.SetFocus
                    Exit Sub
                   Else
                     Text_local.Text = Combo3.Text
                   End If
                End If
                If Text_secuencia.Text = "" Then
                   MsgBox " Ingrese   " & Labelsecuencia & " ", vbCritical + vbDefaultButton1, Me.Caption
                   Text_secuencia.SetFocus
                   Exit Sub
                End If
        Case "10"
        
        
        
        
              If Combo3.Text = "" Then
               MsgBox " Seleccione el  " & Label_codigo1.Caption & " ", vbCritical + vbDefaultButton1, Me.Caption
               Combo4.SetFocus
               Exit Sub
             Else
              Text_local.Text = Combo3.Text
            End If
            If Text_secuencia.Text = "" Then
               MsgBox " Ingrese el " & Labelsecuencia, vbCritical + vbDefaultButton1, Me.Caption
               Text_secuencia.SetFocus
               Exit Sub
            End If
            If Text_folio.Text = "" Then
                MsgBox " Ingrese  la " & Label_folio, vbCritical + vbDefaultButton1, Me.Caption
                Text_folio.SetFocus
                Exit Sub
            End If
         Case "11"
                If Combo3.Text = "" Then
                   MsgBox " Seleccione el  " & Label_codigo1.Caption & " ", vbCritical + vbDefaultButton1, Me.Caption
                   Combo4.SetFocus
                   Exit Sub
                Else
                   Text_descri.Text = Text_local.Text
                   Text_local.Text = Combo3.Text
                End If
                If DTP_fecha_txs.Value = "" Then
                       MsgBox " Ingrese la Fecha de Transacción", vbCritical + vbDefaultButton1, Me.Caption
                       DTP_fecha_txs.SetFocus
                       Exit Sub
                End If
                If Text_local.Text = "" Then
                   MsgBox " Ingrese el " & Label_codigo & " ", vbCritical + vbDefaultButton1, Me.Caption
                   Text_local.SetFocus
                   Exit Sub
                End If
                If Text_terminal.Text = "" Then
                   MsgBox " Ingrese el  " & Label_seguro, vbCritical + vbDefaultButton1, Me.Caption
                   Text_terminal.SetFocus
                   Exit Sub
                End If
                If Text_secuencia.Text = "" Then
                   MsgBox " Ingrese el " & Labelsecuencia, vbCritical + vbDefaultButton1, Me.Caption
                   Text_secuencia.SetFocus
                   Exit Sub
                End If

       'CCG XINTEC (se agregan 66,67,68,69,70)
        Case "50", "51", "52", "53", "54", "55", "56", "57", "58", "59", "60", "61", "62", "63", "64", "65", "66", "67", "68", "69", "70", "71" ' Regalo
        End Select
        
        If ((Flg_Pais$ = "FACO") And ((Combo2.Text = "66") Or (Combo2.Text = "67") Or (Combo2.Text = "68") Or (Combo2.Text = "69") Or (Combo2.Text = "70"))) Then
         If Text_terminal.Text = "" Then
                       MsgBox " ingrese N° Tarjeta", vbCritical + vbDefaultButton1, Me.Caption
                       Text_terminal.SetFocus
                       Exit Sub
         End If
         If Text_secuencia.Text = "" Then
                       MsgBox " ingrese N° Aprobación", vbCritical + vbDefaultButton1, Me.Caption
                       Text_secuencia.SetFocus
                       Exit Sub
         End If
         If Text_descri.Text = "" Then
                       MsgBox " ingrese descripción", vbCritical + vbDefaultButton1, Me.Caption
                       Text_descri.SetFocus
                       Exit Sub
         End If
        End If
        
        'CCG XINTEC VALIDACION DE TEXTOS 11-10-2019
        'Xintec 11-05-2020 MAPE,MPAM y SPOR
        If (((Flg_Pais$ = "FACO") Or _
        (Flg_Pais$ = "FAOR") Or _
        (Flg_Pais$ = "PER") Or _
        (Flg_Pais$ = "HTPE") Or (Flg_Pais$ = "MAPE") Or (Flg_Pais$ = "MPAM") Or (Flg_Pais$ = "SPOR")) And (Combo2.Text = "71")) Then
         If Text_calle_co.Text = "" Then
                       MsgBox " ingrese campo (Calle)", vbCritical + vbDefaultButton1, Me.Caption
                       Text_calle_co.SetFocus
                       Exit Sub
         End If
         If Text_poblacion_co.Text = "" Then
                       MsgBox " ingrese población", vbCritical + vbDefaultButton1, Me.Caption
                       Text_poblacion_co.SetFocus
                       Exit Sub
         End If
         If Text_email_co.Text = "" Then
                       MsgBox " ingrese campo (mail)", vbCritical + vbDefaultButton1, Me.Caption
                       Text_email_co.SetFocus
                       Exit Sub
         End If
         'If Combo12.Text = "" Then
         '              MsgBox " ingrese (cuenta bancaria)", vbCritical + vbDefaultButton1, Me.Caption
         '              Combo12.SetFocus
         '              Exit Sub
         'End If
         If Text_descri.Text = "" Then
                       MsgBox " ingrese campo (Descripción)", vbCritical + vbDefaultButton1, Me.Caption
                       Text_descri.SetFocus
                       Exit Sub
         End If
         If Text_rut_co.Text = "" Then
                       MsgBox " ingrese n° identificación", vbCritical + vbDefaultButton1, Me.Caption
                       Text_rut_co.SetFocus
         Exit Sub
         End If
         If Text_nombre_co.Text = "" Then
                       MsgBox " ingrese nombre del tratamiento", vbCritical + vbDefaultButton1, Me.Caption
                       Text_nombre_co.SetFocus
                       Exit Sub
         End If
        End If
        
        'xintec-nruz 15-12-2026 FCDVT-64: en Colombia la Cta Bancaria del Giro ACH es obligatoria, solo dígitos y de hasta 20 (antes era solo selección de lista y no se validaba)
        If (Flg_Pais$ = "FACO") And (Combo2.Text = "71") Then
         If Trim(Combo12.Text) = "" Then
                       MsgBox " ingrese (cuenta bancaria)", vbCritical + vbDefaultButton1, Me.Caption
                       Combo12.SetFocus
                       Exit Sub
         End If
         If (Trim(Combo12.Text) Like "*[!0-9]*") Or (Len(Trim(Combo12.Text)) > 20) Then
                       MsgBox " La Cta Bancaria debe ser numérica, de hasta 20 dígitos", vbCritical + vbDefaultButton1, Me.Caption
                       Combo12.SetFocus
                       Exit Sub
         End If
         'xintec-nruz 16-12-2026 FCDVT-66: el Control Bancos (01 Corriente / 08 Ahorros) es obligatorio en el Giro ACH de Colombia
         If Combo16.ListIndex = -1 Then
                       MsgBox " seleccione (Control Bancos)", vbCritical + vbDefaultButton1, Me.Caption
                       Combo16.SetFocus
                       Exit Sub
         End If
        End If
                
        Dim f As Integer
        Dim contador As Integer
        Const caracterbuscado = "-"
        contador = 0
        For f = 1 To Len(Text_monto_total.Text)
            If Mid$(Text_monto_total.Text, f, 1) = caracterbuscado Then contador = contador + 1
        Next f
               
        If contador > 1 Then
           MsgBox "Caracteres no permitidos en el ingreso del monto total ", vbCritical + vbDefaultButton1, Me.Caption
           Text_monto_total.SetFocus
           Exit Sub
        Else
            If Text_monto_total.Text = "" Then
               MsgBox " Ingrese el monto total  ", vbCritical + vbDefaultButton1, Me.Caption
               Text_monto_total.SetFocus
               Exit Sub
            End If
        End If
         
        If Text_folio.Text = "" And Combo2.Text = "2" Then
           MsgBox " Ingrese el   " & Label_folio & " ", vbCritical + vbDefaultButton1, Me.Caption
           Text_folio.SetFocus
           Exit Sub
        Else
          If Combo2.Text <> "2" And Combo2.Text <> "10" And Combo2.Text <> "11" Then
            Text_folio.Text = ""
          End If
        End If
      
            
          

Screen.MousePointer = 11

 



Txx_Local = Mid(Trim(Label8.Caption), 1, (InStr(1, Trim(Label8.Caption), "-") - 1))
Select Case Combo2.Text
'CCG XINTEC (se agregan 66,67,68,69,70)
Case "50", "51", "52", "53", "54", "55", "56", "57", "58", "59", "60", "61", "62", "63", "64", "65", "66", "67", "68", "69", "70", "71" ' Regalo
 Text_local.Text = Txx_Local
  NUM_TARJETA.Text = Text_terminal.Text
  NUM_APROBACION.Text = Text_secuencia.Text
 
 
 Text_terminal.Text = Label7.Caption
 Text_secuencia.Text = "0"
 
 Text_folio.Text = "0"
End Select
Select Case SobreMOD$
Case 1
   vlcierrey = ""
   If Est_TermStat(Trim(Label9.Caption), Trim(Txx_Local), Trim(Label7.Caption), vlcierrey) = False Then
      Exit Sub
   End If
   Screen.MousePointer = 11
   
   'CCG XINTEC
   If ((Flg_Pais$ = "FACO") And (Combo2.Text = "71")) Then
        If AgregaMovCartaAviso71(Combo2.Text, _
            Trim(Label9.Caption), _
            Trim(Txx_Local), _
            Trim(Label7.Caption), _
            SobreNE$, _
            DTP_fecha_txs.Value, _
            Text_local.Text, _
            Text_terminal.Text, _
            Text_secuencia.Text, _
            Change_Char(CDbl(Text_monto_total.Text), ",", "."), _
            Trim(Text_descri.Text), _
            Trim(Text_folio.Text), _
            Combo5.Text, Text_nombre_co.Text, Text_calle_co.Text, Text_poblacion_co.Text, Text_email_co.Text, _
            Combo7.Text, Trim(Combo12.Text), Text_rut_co.Text, Trim(Combo7.Text), Trim(Combo9.Text), Trim(Combo11.Text)) Then
            
            'Text_id_banco.Text
            'id_banco_co.Text
            
           limpiarObjetos True
           limpiarObjetos71 True
           Combo1.ListIndex = -1
           Combo2.ListIndex = Combo1.ListIndex
           Screen.MousePointer = 0
           Combo1.SetFocus
           
        End If
   Else
        'CCG XINTEC
        'Xintec 11-05-2020 MAPE,MPAM y SPOR
        If (((Flg_Pais$ = "PER") _
        Or (Flg_Pais$ = "FAOR" And PAIS$ = "FAOR") _
        Or (Flg_Pais$ = "HTPE" And PAIS$ = "HTPE") _
        Or (Flg_Pais$ = "HTPE" And PAIS$ = "HTOR") _
        Or (Flg_Pais$ = "FAOR" And PAIS$ = "FAIQ") _
        Or (Flg_Pais$ = "MAPE") Or (Flg_Pais$ = "MPAM") Or (Flg_Pais$ = "SPOR")) _
        And (Combo2.Text = "2")) Then
             If AgregaMovCartaAviso(Combo3.Text, Trim(Label9.Caption), Trim(Txx_Local), Trim(Label7.Caption), SobreNE$, DTP_fecha_txs.Value, Text_local.Text, Text_terminal.Text, Text_secuencia.Text, Change_Char(CDbl(Text_monto_total.Text), ",", "."), Trim(Text_descri.Text), Trim(Text_folio.Text)) Then
                limpiarObjetos True
                Combo1.ListIndex = -1
                Combo2.ListIndex = Combo1.ListIndex
                Screen.MousePointer = 0
                Combo1.SetFocus
             End If
        'Xintec 11-05-2020 MAPE,MPAM y SPOR
        ElseIf (((Flg_Pais$ = "PER") Or _
        (Flg_Pais$ = "FAOR" And PAIS$ = "FAOR") Or _
        (Flg_Pais$ = "HTPE" And PAIS$ = "HTPE") Or _
        (Flg_Pais$ = "HTPE" And PAIS$ = "HTOR") Or _
        (Flg_Pais$ = "FAOR" And PAIS$ = "FAIQ") Or _
        (Flg_Pais$ = "MAPE") Or (Flg_Pais$ = "MPAM") Or (Flg_Pais$ = "SPOR")) _
        And (Combo2.Text = "71")) Then
             If AgregaMovCartaAviso71per(Combo2.Text, _
                 Trim(Label9.Caption), _
                 Trim(Txx_Local), _
                 Trim(Label7.Caption), _
                 SobreNE$, _
                 DTP_fecha_txs.Value, _
                 Text_local.Text, _
                 Text_terminal.Text, _
                 Text_secuencia.Text, _
                 Change_Char(CDbl(Text_monto_total.Text), ",", "."), _
                 Trim(Text_descri.Text), _
                 Trim(Text_folio.Text), _
                 Combo5.Text, Text_nombre_co.Text, Text_calle_co.Text, Text_poblacion_co.Text, Text_email_co.Text, _
                 Combo7.Text, Trim(Combo12.Text), Text_rut_co.Text, Trim(Combo7.Text), Trim(Combo9.Text), Trim(Combo11.Text)) Then
                 
                 'Text_id_banco.Text
                 'id_banco_co.Text
                 
                limpiarObjetos True
                limpiarObjetos71 True
                Combo1.ListIndex = -1
                Combo2.ListIndex = Combo1.ListIndex
                Screen.MousePointer = 0
                Combo1.SetFocus
             End If
        Else
             If AgregaMovCartaAviso(Combo2.Text, Trim(Label9.Caption), Trim(Txx_Local), Trim(Label7.Caption), SobreNE$, DTP_fecha_txs.Value, Text_local.Text, Text_terminal.Text, Text_secuencia.Text, Change_Char(CDbl(Text_monto_total.Text), ",", "."), Trim(Text_descri.Text), Trim(Text_folio.Text)) Then
                limpiarObjetos True
                Combo1.ListIndex = -1
                Combo2.ListIndex = Combo1.ListIndex
                Screen.MousePointer = 0
                Combo1.SetFocus
             End If
        End If
   End If
   
Case 2
   vlcierrey = ""
   If Est_TermStat(Trim(Label9.Caption), Trim(Txx_Local), Trim(Label7.Caption), vlcierrey) = False Then
      Exit Sub
   End If
   Screen.MousePointer = 11
   'CCG XINTEC
      
  If (Flg_Pais$ = "FACO") Then
    If ((Combo2.Text = "56") Or (Combo2.Text = "66") Or (Combo2.Text = "67") Or (Combo2.Text = "68") Or (Combo2.Text = "69") Or (Combo2.Text = "70")) Then
          If ModificarMovCartaAvisoCo(Flg_Frm_56, DTP_fecha_txs.Value, Text_local.Text, NUM_TARJETA.Text, NUM_APROBACION.Text, Change_Char(CDbl(Text_monto_total.Text), ",", "."), Trim(Text_descri.Text), Trim(Text_folio.Text)) Then
           limpiarObjetos True
           Combo1.ListIndex = -1
           Combo2.ListIndex = Combo1.ListIndex
           Screen.MousePointer = 0
           Unload Me
          End If
    Else
        If ((Combo2.Text = "53") Or (Combo2.Text = "61")) Then
              If ModificarMovCartaAvisoCo2(Flg_Frm_56, DTP_fecha_txs.Value, Text_local.Text, NUM_TARJETA.Text, NUM_APROBACION.Text, Change_Char(CDbl(Text_monto_total.Text), ",", "."), Trim(Text_descri.Text), Trim(Text_folio.Text), Combo3.Text) Then
               limpiarObjetos True
               Combo1.ListIndex = -1
               Combo2.ListIndex = Combo1.ListIndex
               Screen.MousePointer = 0
               Unload Me
              End If
        Else
           'XINTEC CCG modificacion FACO cod 71
           If (Combo2.Text = "71") Then
                If ModificarMovCartaAvisoCo3(Flg_Frm_56, _
                    DTP_fecha_txs.Value, _
                    Text_local.Text, _
                    Combo5.Text, _
                    Text_nombre_co.Text, _
                    Text_calle_co.Text, _
                    Text_poblacion_co.Text, _
                    Text_email_co.Text, _
                    Combo7.Text, _
                    Trim(Combo12.Text), _
                    Text_rut_co.Text, _
                    Change_Char(CDbl(Text_monto_total.Text), ",", "."), _
                    Trim(Text_descri.Text), Trim(Text_folio.Text), Trim(Combo7.Text), Trim(Combo9.Text), Trim(Combo11.Text)) Then
                    
                    'Trim(Text_descri.Text), Trim(Text_folio.Text), Trim(id_banco_co.Text)) Then
                    'Text_id_banco.Text, _

                   limpiarObjetos True
                   Combo1.ListIndex = -1
                   Combo2.ListIndex = Combo1.ListIndex
                   Screen.MousePointer = 0
                   Unload Me
                End If
           Else
                If ModificarMovCartaAviso(Flg_Frm_56, DTP_fecha_txs.Value, Text_local.Text, Text_terminal.Text, Text_secuencia.Text, Change_Char(CDbl(Text_monto_total.Text), ",", "."), Trim(Text_descri.Text), Trim(Text_folio.Text)) Then
                   limpiarObjetos True
                   Combo1.ListIndex = -1
                   Combo2.ListIndex = Combo1.ListIndex
                   Screen.MousePointer = 0
                   Unload Me
                End If
           End If
           
        End If
    End If
  Else
    'CCG MODIFICA PARA PER/FAOR/FAIQ
    'Xintec 11-05-2020 MAPE,MPAM y SPOR
    If (Flg_Pais$ = "PER" Or _
        Flg_Pais$ = "FAOR" Or _
        Flg_Pais$ = "HTPE" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR") Then
            If ModificarMovCartaAvisoPe(Flg_Frm_56, _
                    DTP_fecha_txs.Value, _
                    Text_local.Text, _
                    Combo5.Text, _
                    Text_nombre_co.Text, _
                    Text_calle_co.Text, _
                    Text_poblacion_co.Text, _
                    Text_email_co.Text, _
                    Combo7.Text, _
                    Trim(Combo12.Text), _
                    Text_rut_co.Text, _
                    Change_Char(CDbl(Text_monto_total.Text), ",", "."), _
                    Trim(Text_descri.Text), Trim(Text_folio.Text), Trim(Combo7.Text), Trim(Combo9.Text), Trim(Combo11.Text), _
                    Trim(Combo14.Text), _
                    Trim(Text_numcta.Text), _
                    Trim(Combo15.Text)) Then
                    
                    
                   limpiarObjetos True
                   Combo1.ListIndex = -1
                   Combo2.ListIndex = Combo1.ListIndex
                   Screen.MousePointer = 0
                   Unload Me
                End If

        Else
            If ModificarMovCartaAviso(Flg_Frm_56, DTP_fecha_txs.Value, Text_local.Text, Text_terminal.Text, Text_secuencia.Text, Change_Char(CDbl(Text_monto_total.Text), ",", "."), Trim(Text_descri.Text), Trim(Text_folio.Text)) Then
                   limpiarObjetos True
                   Combo1.ListIndex = -1
                   Combo2.ListIndex = Combo1.ListIndex
                   Screen.MousePointer = 0
                   Unload Me
             End If
     End If
  End If
   
End Select
Screen.MousePointer = 0

End Sub

'XINTEC CCG
Private Function AgregaMovCartaAviso71(prt_tipo_pago As String, _
                prt_FECHA As String, _
                prt_LOCAL As String, _
                prt_TERMINAL As String, _
                prt_TIPOMOV As String, _
                prt_FECHACOMPRA As String, _
                prt_LOCAL_TXS As String, _
                prt_TERMINAL_TXS As String, _
                prt_SECUENCIA_TXS As String, _
                prt_MONTO As String, _
                prt_NOMBRE As String, _
                prt_FOlio As String, _
                prt_tratamiento As String, _
                prt_nombre_co As String, _
                prt_calle_co As String, _
                prt_poblacion_co As String, _
                prt_email_co As String, _
                prt_id_banco As String, _
                prt_ctacte_co As String, _
                prt_rut_co As String, _
                prt_claveBanco_co As String, _
                prt_nif_co As String, _
                prt_region_co As String) As Boolean
                
Set ConsultaMovCarta = CreateObject("ADODB.Recordset")
With ConsultaMovCarta
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
' MOV_TIPO_PAGO
AgregaMovCartaAviso71 = False
  sq = "insert into vta_" & Flg_Pais$ & "MOVDET  ("
  sq = sq & "  MOV_FECHA  "
  sq = sq & " ,MOV_LOCAL       "
  sq = sq & " ,MOV_TERMINAL    "
  sq = sq & " ,MOV_TIPOMOV     "
  If Combo2.Text <> "1" Then
     sq = sq & " ,MOV_FECHAVENCHQ "
  End If
  sq = sq & " ,MOV_NUMERO      "
  sq = sq & " ,MOV_ROL         "
  sq = sq & " ,MOV_MONTO       "
  sq = sq & " ,MOV_SECUENCIA   "
  sq = sq & " ,MOV_NOMBRE      "
  sq = sq & " ,MOV_NTARJ       "
  sq = sq & " ,MOV_NUMNC       "
  sq = sq & " ,MOV_TECHKEY     "
  sq = sq & " ,MOV_HECHOPOR    "
 
  If ((Flg_Pais$ = "" Or Flg_Pais$ = "CHI" Or Flg_Pais$ = "CMCL") And Combo2.Text = "7") Then
    sq = sq & " ,  mov_regul "
    sq = sq & " ,  mov_fechareg "
    sq = sq & " ,  mov_vbpor  "
    sq = sq & " ,  MOV_REGULPOR"
    sq = sq & " ,  mov_nomempleado"
  End If
  
  'CCG XINTEC
  If ((Flg_Pais$ = "FACO") And Combo3.Text <> "") Then
    sq = sq & " ,  VTA_CCODIGO_CEBE "
  End If
  
  
  'CCG XINTEC
  If ((Flg_Pais$ = "FACO") And (Combo2.Text = "71")) Then
    sq = sq & " ,  mov_prefijo "
    sq = sq & " ,  mov_nombre_ach "
    sq = sq & " ,  mov_calle "
    sq = sq & " ,  mov_pobl "
    sq = sq & " ,  mov_email "
    sq = sq & " ,  mov_clave_banco "
    'sq = sq & " ,  mov_id_banco "
    sq = sq & " ,  mov_cta_bco "
    sq = sq & " ,  mov_rut "
    sq = sq & " ,  mov_llave_sap "
    sq = sq & " ,  mov_tipo_nif "
    sq = sq & " ,  mov_region "
    'xintec-nruz 16-12-2026 FCDVT-66: Control Bancos del Giro ACH
    sq = sq & " ,  mov_control_bancos "
        
  End If
  
  If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Or FormVariable.Name = VG_CuadraturaY And Trim(LabelY.Caption) <> "" Then
       sq = sq & " ,mov_cierrey  ) "
   Else
       sq = sq & "  )  "
  End If
  
   sq = sq & " values (to_date('" & Format(prt_FECHA, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
   sq = sq & ", " & prt_LOCAL
   sq = sq & ", " & prt_TERMINAL
   sq = sq & ", '" & prt_TIPOMOV & "' "
   If Combo2.Text <> "1" Then
      sq = sq & ", to_date('" & Format(prt_FECHACOMPRA, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
   End If
   
  
   'Xintec nuevos negocios PERU 21-03-2018
   sq = sq & ", " & prt_LOCAL_TXS
   sq = sq & ", " & prt_TERMINAL_TXS
   sq = sq & ", " & prt_MONTO
   sq = sq & ", " & prt_SECUENCIA_TXS
   sq = sq & ", '" & prt_NOMBRE & "' "
   sq = sq & ", " & IIf(prt_FOlio = "", "0", prt_FOlio)
   sq = sq & ", " & prt_tipo_pago
   sq = sq & ", " & IIf((Flg_Pais$ <> "" And Flg_Pais$ <> "CHI" And Flg_Pais$ <> "PER" And Flg_Pais$ <> "HTPE" And Flg_Pais$ <> "FAOR" And Flg_Pais$ <> "SOPE" And Flg_Pais$ <> "MAPE" And Flg_Pais$ <> "SPOR" And Flg_Pais$ <> "MPAM"), "SEQ_VTA_" & Flg_Pais$ & "VEN", "VTA_VEN_SEC") & ".nextval  "
   sq = sq & ", '" & LOGINUSER & "' "
   If ((Flg_Pais$ = "" Or Flg_Pais$ = "CHI" Or Flg_Pais$ = "CMCL") And Combo2.Text = "7") Then
     sq = sq & " ,  'S'"
     sq = sq & " ,   to_date(to_chaR(sysdate,'dd-mm-yyyy'),'dd-mm-yyyy') "
    ' sq = sq & " ,   to_date('" & Format(prt_FECHA, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
     sq = sq & " , '" & LOGINUSER & "' "
     sq = sq & " , '" & LOGINUSER & "' "
     sq = sq & " ,   to_char(sysdate,'dd-mm-yyyy hh:mm:ss') "
  End If
   
  'CCG XINTEC FACO
  If ((Flg_Pais$ = "FACO") And Combo3.Text <> "") Then
    'sq = sq & " ,  VTA_CCODIGO_CEBE "
    sq = sq & ", " & Combo3.Text
  End If
  
  'CCG XINTEC FACO 2.0
  If ((Flg_Pais$ = "FACO") And (Combo2.Text = "71")) Then
    
    sq = sq & " , '" & prt_tratamiento & "' "
    sq = sq & " , '" & prt_nombre_co & "' "
    sq = sq & " , '" & prt_calle_co & "' "
    sq = sq & " , '" & prt_poblacion_co & "' "
    sq = sq & " , '" & prt_email_co & "' "
    sq = sq & " , '" & prt_claveBanco_co & "' "
    'sq = sq & " , '" & prt_id_banco & "' "
    sq = sq & " , '" & prt_ctacte_co & "' "
    sq = sq & " , '" & prt_rut_co & "' "
    'sq = sq & " , '" & prt_nif_co & "' "
    sq = sq & " ,  SEQ_MOV_LLAVE_SAP.Nextval "
    sq = sq & " , '" & prt_nif_co & "' "
    'sq = sq & ", " & Combo8.Text
    sq = sq & " , '" & prt_region_co & "' "
    'sq = sq & ", " & Combo11.Text
    'xintec-nruz 16-12-2026 FCDVT-66: Control Bancos del Giro ACH (código de vta_facoparam tipo 50219)
    sq = sq & " , '" & CodCtrlBancos() & "' "
                        
  End If
   
   If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Or FormVariable.Name = VG_CuadraturaY And Trim(LabelY.Caption) <> "" Then
       sq = sq & ", " & Trim(LabelY.Caption) & ")  "
   Else
       sq = sq & "  )  "
   End If
   On Error GoTo oraerror
   Call ConsultaMovCarta.Open(sq)
   AgregaMovCartaAviso71 = True
   Set ConsultaMovCarta.ActiveConnection = Nothing
   Exit Function
oraerror:
   AgregaMovCartaAviso71 = False
   SystemMsg = "No pudo Agregar Movimiento "
   frmLogOraError.Show 1
End Function


'XINTEC CCG
Private Function AgregaMovCartaAviso71per(prt_tipo_pago As String, _
                prt_FECHA As String, _
                prt_LOCAL As String, _
                prt_TERMINAL As String, _
                prt_TIPOMOV As String, _
                prt_FECHACOMPRA As String, _
                prt_LOCAL_TXS As String, _
                prt_TERMINAL_TXS As String, _
                prt_SECUENCIA_TXS As String, _
                prt_MONTO As String, _
                prt_NOMBRE As String, _
                prt_FOlio As String, _
                prt_tratamiento As String, _
                prt_nombre_co As String, _
                prt_calle_co As String, _
                prt_poblacion_co As String, _
                prt_email_co As String, _
                prt_id_banco As String, _
                prt_ctacte_co As String, _
                prt_rut_co As String, _
                prt_claveBanco_co As String, _
                prt_nif_co As String, _
                prt_region_co As String) As Boolean
                
Set ConsultaMovCarta = CreateObject("ADODB.Recordset")
With ConsultaMovCarta
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
' MOV_TIPO_PAGO
AgregaMovCartaAviso71per = False
  sq = "insert into vta_" & Flg_Pais$ & "MOVDET  ("
  sq = sq & "  MOV_FECHA  "
  sq = sq & " ,MOV_LOCAL       "
  sq = sq & " ,MOV_TERMINAL    "
  sq = sq & " ,MOV_TIPOMOV     "
  If Combo2.Text <> "1" Then
     sq = sq & " ,MOV_FECHAVENCHQ "
  End If
  sq = sq & " ,MOV_NUMERO      "
  sq = sq & " ,MOV_ROL         "
  sq = sq & " ,MOV_MONTO       "
  sq = sq & " ,MOV_SECUENCIA   "
  sq = sq & " ,MOV_NOMBRE      "
  sq = sq & " ,MOV_NTARJ       "
  sq = sq & " ,MOV_NUMNC       "
  sq = sq & " ,MOV_TECHKEY     "
  sq = sq & " ,MOV_HECHOPOR    "
 
  If ((Flg_Pais$ = "" Or Flg_Pais$ = "CHI" Or Flg_Pais$ = "CMCL") And Combo2.Text = "7") Then
    sq = sq & " ,  mov_regul "
    sq = sq & " ,  mov_fechareg "
    sq = sq & " ,  mov_vbpor  "
    sq = sq & " ,  MOV_REGULPOR"
    sq = sq & " ,  mov_nomempleado"
  End If
  
 
  'Xintec 11-05-2020 MAPE,MPAM y SPOR
  If ((Flg_Pais$ = "PER") Or _
      (Flg_Pais$ = "HTPE") Or _
      (Flg_Pais$ = "FAOR") Or _
      (Flg_Pais$ = "MAPE") Or (Flg_Pais$ = "MPAM") Or (Flg_Pais$ = "SPOR")) And (Combo2.Text = "71") Then
    sq = sq & " ,  mov_prefijo "
    sq = sq & " ,  mov_nombre_ach "
    sq = sq & " ,  mov_calle "
    sq = sq & " ,  mov_pobl "
    sq = sq & " ,  mov_email "
    sq = sq & " ,  mov_clave_banco "
    sq = sq & " ,  mov_id_banco "
    sq = sq & " ,  mov_cta_bco "
    sq = sq & " ,  mov_rut "
    sq = sq & " ,  mov_llave_sap "
    sq = sq & " ,  mov_tipo_nif "
    sq = sq & " ,  mov_region "
    sq = sq & " ,  MOV_FORMAPAGO "
    sq = sq & " ,  MOV_NUMCUENTA "
    sq = sq & " ,  MOV_CCI "
        
  End If
  
  If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Or FormVariable.Name = VG_CuadraturaY And Trim(LabelY.Caption) <> "" Then
       sq = sq & " ,mov_cierrey  ) "
   Else
       sq = sq & "  )  "
  End If
  
   sq = sq & " values (to_date('" & Format(prt_FECHA, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
   sq = sq & ", " & prt_LOCAL
   sq = sq & ", " & prt_TERMINAL
   sq = sq & ", '" & prt_TIPOMOV & "' "
   If Combo2.Text <> "1" Then
      sq = sq & ", to_date('" & Format(prt_FECHACOMPRA, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
   End If
   
  
   'Xintec nuevos negocios PERU 21-03-2018
   sq = sq & ", " & prt_LOCAL_TXS
   sq = sq & ", " & prt_TERMINAL_TXS
   sq = sq & ", " & prt_MONTO
   sq = sq & ", " & prt_SECUENCIA_TXS
   sq = sq & ", '" & prt_NOMBRE & "' "
   sq = sq & ", " & IIf(prt_FOlio = "", "0", prt_FOlio)
   sq = sq & ", " & prt_tipo_pago
   sq = sq & ", " & IIf((Flg_Pais$ <> "" And Flg_Pais$ <> "CHI" And Flg_Pais$ <> "PER" And Flg_Pais$ <> "HTPE" And Flg_Pais$ <> "SOPE" And Flg_Pais$ <> "MAPE" And Flg_Pais$ <> "SPOR" And Flg_Pais$ <> "MPAM"), "SEQ_VTA_" & Flg_Pais$ & "VEN", "VTA_VEN_SEC") & ".nextval  "
   sq = sq & ", '" & LOGINUSER & "' "
   If ((Flg_Pais$ = "" Or Flg_Pais$ = "CHI" Or Flg_Pais$ = "CMCL") And Combo2.Text = "7") Then
     sq = sq & " ,  'S'"
     sq = sq & " ,   to_date(to_chaR(sysdate,'dd-mm-yyyy'),'dd-mm-yyyy') "
    ' sq = sq & " ,   to_date('" & Format(prt_FECHA, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
     sq = sq & " , '" & LOGINUSER & "' "
     sq = sq & " , '" & LOGINUSER & "' "
     sq = sq & " ,   to_char(sysdate,'dd-mm-yyyy hh:mm:ss') "
  End If
   
    
  'CCG XINTEC FACO 2.0
  'Xintec 11-05-2020 MAPE,MPAM y SPOR
  If ((Flg_Pais$ = "PER") Or (Flg_Pais$ = "FAOR") Or (Flg_Pais$ = "HTPE") Or (Flg_Pais$ = "MAPE") Or (Flg_Pais$ = "MPAM") Or (Flg_Pais$ = "SPOR")) And (Combo2.Text = "71") Then
    
    sq = sq & " , '" & prt_tratamiento & "' "
    sq = sq & " , '" & prt_nombre_co & "' "
    sq = sq & " , '" & prt_calle_co & "' "
    sq = sq & " , '" & prt_poblacion_co & "' "
    sq = sq & " , '" & prt_email_co & "' "
    sq = sq & " , '" & prt_claveBanco_co & "' "
    sq = sq & " , '" & prt_id_banco & "' "
    sq = sq & " , '" & prt_ctacte_co & "' "
    sq = sq & " , '" & prt_rut_co & "' "
    'sq = sq & " , '" & prt_nif_co & "' "
    sq = sq & " ,  SEQ_MOV_LLAVE_SAP.Nextval "
    sq = sq & " , '" & prt_nif_co & "' "
    'sq = sq & ", " & Combo8.Text
    sq = sq & " , '" & prt_region_co & "' "
    sq = sq & ", '" & Combo14.Text & "' "
    sq = sq & ", '" & Text_numcta.Text & "' "
    sq = sq & ", '" & Combo15.Text & "' "
                        
  End If
   
   If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Or FormVariable.Name = VG_CuadraturaY And Trim(LabelY.Caption) <> "" Then
       sq = sq & ", " & Trim(LabelY.Caption) & ")  "
   Else
       sq = sq & "  )  "
   End If
   On Error GoTo oraerror
   Call ConsultaMovCarta.Open(sq)
   AgregaMovCartaAviso71per = True
   Set ConsultaMovCarta.ActiveConnection = Nothing
   Exit Function
oraerror:
   AgregaMovCartaAviso71per = False
   SystemMsg = "No pudo Agregar Movimiento "
   frmLogOraError.Show 1
End Function


Private Function AgregaMovCartaAviso(prt_tipo_pago As String, prt_FECHA As String, prt_LOCAL As String, prt_TERMINAL As String, prt_TIPOMOV As String, prt_FECHACOMPRA As String, prt_LOCAL_TXS As String, prt_TERMINAL_TXS As String, prt_SECUENCIA_TXS As String, prt_MONTO As String, prt_NOMBRE As String, prt_FOlio As String) As Boolean
Set ConsultaMovCarta = CreateObject("ADODB.Recordset")
With ConsultaMovCarta
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

'xintec 03-02-2019 srf 160998
If (Flg_Pais$ = "" And prt_TIPOMOV = "CR") Then
    'If (prt_tipo_pago = "18") Then
        'prt_NOMBRE = "Cornershop - " & prt_NOMBRE
    'ElseIf (prt_tipo_pago = "19") Then
        'prt_NOMBRE = "Rappi - " & prt_NOMBRE
    'Else
    If (prt_tipo_pago = "20") Then
        'prt_NOMBRE = "Pedidos Ya - " & prt_NOMBRE
        prt_NOMBRE = "Justo - " & prt_NOMBRE
    End If
End If

' MOV_TIPO_PAGO
AgregaMovCartaAviso = False
  sq = "insert into vta_" & Flg_Pais$ & "MOVDET  ("
  sq = sq & "  MOV_FECHA  "
  sq = sq & " ,MOV_LOCAL       "
  sq = sq & " ,MOV_TERMINAL    "
  sq = sq & " ,MOV_TIPOMOV     "
  If Combo2.Text <> "1" Then
     sq = sq & " ,MOV_FECHAVENCHQ "
  End If
  sq = sq & " ,MOV_NUMERO      "
  sq = sq & " ,MOV_ROL         "
  sq = sq & " ,MOV_MONTO       "
  sq = sq & " ,MOV_SECUENCIA   "
  sq = sq & " ,MOV_NOMBRE      "
  sq = sq & " ,MOV_NTARJ       "
  sq = sq & " ,MOV_NUMNC       "
  sq = sq & " ,MOV_TECHKEY     "
  sq = sq & " ,MOV_HECHOPOR    "
 
  If ((Flg_Pais$ = "" Or Flg_Pais$ = "CHI" Or Flg_Pais$ = "CMCL") And Combo2.Text = "7") Then
    sq = sq & " ,  mov_regul "
    sq = sq & " ,  mov_fechareg "
    sq = sq & " ,  mov_vbpor  "
    sq = sq & " ,  MOV_REGULPOR"
    sq = sq & " ,  mov_nomempleado"
  End If
  
  'CCG XINTEC
  If ((Flg_Pais$ = "FACO") And Combo3.Text <> "") Then
    sq = sq & " ,  VTA_CCODIGO_CEBE "
  End If
  
  
  'CCG XINTEC
  If ((Flg_Pais$ = "FACO") And ((Combo2.Text = "56") Or (Combo2.Text = "66") Or (Combo2.Text = "67") Or (Combo2.Text = "68") Or (Combo2.Text = "69") Or (Combo2.Text = "70"))) Then
    sq = sq & " ,  MOV_NUMTARJETA_CO "
    sq = sq & " ,  MOV_NUMAPROBACION_CO "
    sq = sq & " ,  MOV_LLAVE_SAP "
  End If
  
  If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Or FormVariable.Name = VG_CuadraturaY And Trim(LabelY.Caption) <> "" Then
       sq = sq & " ,mov_cierrey  ) "
   Else
       sq = sq & "  )  "
  End If
  
   sq = sq & " values (to_date('" & Format(prt_FECHA, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
   sq = sq & ", " & prt_LOCAL
   sq = sq & ", " & prt_TERMINAL
   sq = sq & ", '" & prt_TIPOMOV & "' "
   If Combo2.Text <> "1" Then
      sq = sq & ", to_date('" & Format(prt_FECHACOMPRA, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
   End If
   
  
   'Xintec nuevos negocios PERU 21-03-2018
   sq = sq & ", " & prt_LOCAL_TXS
   sq = sq & ", " & prt_TERMINAL_TXS
   sq = sq & ", " & prt_MONTO
   sq = sq & ", " & prt_SECUENCIA_TXS
   sq = sq & ", '" & prt_NOMBRE & " ' "
   sq = sq & ", " & IIf(prt_FOlio = "", "0", prt_FOlio)
   sq = sq & ", " & prt_tipo_pago
   sq = sq & ", " & IIf((Flg_Pais$ <> "" And Flg_Pais$ <> "CHI" And Flg_Pais$ <> "PER" And Flg_Pais$ <> "HTPE" And Flg_Pais$ <> "SOPE" And Flg_Pais$ <> "MAPE" And Flg_Pais$ <> "SPOR" And Flg_Pais$ <> "MPAM"), "SEQ_VTA_" & Flg_Pais$ & "VEN", "VTA_VEN_SEC") & ".nextval  "
   sq = sq & ", '" & LOGINUSER & "' "
   If ((Flg_Pais$ = "" Or Flg_Pais$ = "CHI" Or Flg_Pais$ = "CMCL") And Combo2.Text = "7") Then
     sq = sq & " ,  'S'"
     sq = sq & " ,   to_date(to_chaR(sysdate,'dd-mm-yyyy'),'dd-mm-yyyy') "
    ' sq = sq & " ,   to_date('" & Format(prt_FECHA, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
     sq = sq & " , '" & LOGINUSER & "' "
     sq = sq & " , '" & LOGINUSER & "' "
     sq = sq & " ,   to_char(sysdate,'dd-mm-yyyy hh:mm:ss') "
  End If
   
  'CCG XINTEC FACO
  If ((Flg_Pais$ = "FACO") And Combo3.Text <> "") Then
    'sq = sq & " ,  VTA_CCODIGO_CEBE "
    sq = sq & ", " & Combo3.Text
  End If
  
  'CCG XINTEC FACO
  If ((Flg_Pais$ = "FACO") And ((Combo2.Text = "56") Or (Combo2.Text = "66") Or (Combo2.Text = "67") Or (Combo2.Text = "68") Or (Combo2.Text = "69") Or (Combo2.Text = "70"))) Then
    sq = sq & " , " & NUM_TARJETA.Text
    sq = sq & " , " & NUM_APROBACION.Text
    sq = sq & " , SEQ_MOV_LLAVE_SAP.Nextval "
  End If
   
   If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Or FormVariable.Name = VG_CuadraturaY And Trim(LabelY.Caption) <> "" Then
       sq = sq & ", " & Trim(LabelY.Caption) & ")  "
   Else
       sq = sq & "  )  "
   End If
   On Error GoTo oraerror
   Call ConsultaMovCarta.Open(sq)
   AgregaMovCartaAviso = True
   Set ConsultaMovCarta.ActiveConnection = Nothing
   Exit Function
oraerror:
   AgregaMovCartaAviso = False
   SystemMsg = "No pudo Agregar Movimiento "
   frmLogOraError.Show 1
End Function
Private Function ModificarMovCartaAviso(ByVal sw_rowid As String, prt_FECHACOMPRA As String, prt_LOCAL_TXS As String, prt_TERMINAL_TXS As String, prt_SECUENCIA_TXS As String, prt_MONTO As String, prt_NOMBRE As String, prt_FOlio As String) As Boolean
Set ConsultamodMovCarta = CreateObject("ADODB.Recordset")
With ConsultamodMovCarta
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
ModificarMovCartaAviso = False
   sq = "UPDATE  vta_" & Flg_Pais$ & "MOVDET m  set "
   
   If Combo2.Text <> "1" Then
      sq = sq & "  MOV_FECHAVENCHQ   =     to_date('" & Format(prt_FECHACOMPRA, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
      sq = sq & " ,m.mov_numero     = " & prt_LOCAL_TXS
   Else
      sq = sq & " m.mov_numero     = " & prt_LOCAL_TXS
   End If
   
   sq = sq & " ,m.MOV_ROL        = " & prt_TERMINAL_TXS
   sq = sq & " ,m.MOV_NOMBRE     = '" & prt_NOMBRE & "' "
   sq = sq & " ,m.MOV_MONTO      = " & prt_MONTO
   sq = sq & " ,m.MOV_SECUENCIA  = " & prt_SECUENCIA_TXS
   sq = sq & " ,m.MOV_NTARJ          = " & IIf(prt_FOlio = "", "0", prt_FOlio)
   sq = sq & " ,m.MOV_HECHOPOR      =  '" & LOGINUSER & "' "
   
 
   sq = sq & " where  m.rowid = '" & Trim(sw_rowid) & "' "
    
   If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Or FormVariable.Name = VG_CuadraturaY And Trim(LabelY.Caption) <> "" Then
       sq = sq & " AND m.mov_cierrey    = " & Trim(LabelY.Caption)

   End If
 
   
 
   On Error GoTo oraerror
   Call ConsultamodMovCarta.Open(sq)
   ModificarMovCartaAviso = True
   Set ConsultamodMovCarta.ActiveConnection = Nothing
   Exit Function
oraerror:
   ModificarMovCartaAviso = False
   SystemMsg = "No pudo Agregar Movimiento "
   frmLogOraError.Show 1
End Function
'CCG XINTEC
Private Function ModificarMovCartaAvisoCo(ByVal sw_rowid As String, prt_FECHACOMPRA As String, prt_LOCAL_TXS As String, prt_TERMINAL_TXS As String, prt_SECUENCIA_TXS As String, prt_MONTO As String, prt_NOMBRE As String, prt_FOlio As String) As Boolean
Set ConsultamodMovCarta = CreateObject("ADODB.Recordset")
With ConsultamodMovCarta
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
ModificarMovCartaAvisoCo = False
   sq = "UPDATE  vta_" & Flg_Pais$ & "MOVDET m  set "
   
   If Combo2.Text <> "1" Then
      sq = sq & "  MOV_FECHAVENCHQ   =     to_date('" & Format(prt_FECHACOMPRA, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
      sq = sq & " ,m.mov_numero     = " & prt_LOCAL_TXS
   Else
      sq = sq & " m.mov_numero     = " & prt_LOCAL_TXS
   End If
   
   sq = sq & " ,m.MOV_NUMTARJETA_CO        = " & prt_TERMINAL_TXS
   sq = sq & " ,m.MOV_NOMBRE     = '" & prt_NOMBRE & "' "
   sq = sq & " ,m.MOV_MONTO      = " & prt_MONTO
   sq = sq & " ,m.MOV_NUMAPROBACION_CO  = " & prt_SECUENCIA_TXS
   sq = sq & " ,m.MOV_NTARJ          = " & IIf(prt_FOlio = "", "0", prt_FOlio)
   sq = sq & " ,m.MOV_HECHOPOR      =  '" & LOGINUSER & "' "
   
 
   sq = sq & " where  m.rowid = '" & Trim(sw_rowid) & "' "
    
   If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Or FormVariable.Name = VG_CuadraturaY And Trim(LabelY.Caption) <> "" Then
       sq = sq & " AND m.mov_cierrey    = " & Trim(LabelY.Caption)

   End If
 
   
 
   On Error GoTo oraerror
   Call ConsultamodMovCarta.Open(sq)
   ModificarMovCartaAvisoCo = True
   Set ConsultamodMovCarta.ActiveConnection = Nothing
   Exit Function
oraerror:
   ModificarMovCartaAvisoCo = False
   SystemMsg = "No pudo Agregar Movimiento "
   frmLogOraError.Show 1
End Function

'CCG XINTEC
Private Function ModificarMovCartaAvisoCo2(ByVal sw_rowid As String, prt_FECHACOMPRA As String, prt_LOCAL_TXS As String, prt_TERMINAL_TXS As String, prt_SECUENCIA_TXS As String, prt_MONTO As String, prt_NOMBRE As String, prt_FOlio As String, prt_combo3 As String) As Boolean
Set ConsultamodMovCarta = CreateObject("ADODB.Recordset")
With ConsultamodMovCarta
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
ModificarMovCartaAvisoCo2 = False
   sq = "UPDATE  vta_" & Flg_Pais$ & "MOVDET m  set "
   
   If Combo2.Text <> "1" Then
      sq = sq & "  MOV_FECHAVENCHQ   =     to_date('" & Format(prt_FECHACOMPRA, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
      sq = sq & " ,m.mov_numero     = " & prt_LOCAL_TXS
   Else
      sq = sq & " m.mov_numero     = " & prt_LOCAL_TXS
   End If
   
   sq = sq & " ,m.MOV_NUMTARJETA_CO        = " & "0"
   sq = sq & " ,m.MOV_NOMBRE     = '" & prt_NOMBRE & "' "
   sq = sq & " ,m.MOV_MONTO      = " & prt_MONTO
   sq = sq & " ,m.MOV_NUMAPROBACION_CO  = " & "0"
   sq = sq & " ,m.MOV_NTARJ          = " & IIf(prt_FOlio = "", "0", prt_FOlio)
   sq = sq & " ,m.VTA_CCODIGO_CEBE   = " & prt_combo3
   sq = sq & " ,m.MOV_HECHOPOR      =  '" & LOGINUSER & "' "
   
 
   sq = sq & " where  m.rowid = '" & Trim(sw_rowid) & "' "
    
   If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Or FormVariable.Name = VG_CuadraturaY And Trim(LabelY.Caption) <> "" Then
       sq = sq & " AND m.mov_cierrey    = " & Trim(LabelY.Caption)

   End If
 
   
 
   On Error GoTo oraerror
   Call ConsultamodMovCarta.Open(sq)
   ModificarMovCartaAvisoCo2 = True
   Set ConsultamodMovCarta.ActiveConnection = Nothing
   Exit Function
oraerror:
   ModificarMovCartaAvisoCo2 = False
   SystemMsg = "No pudo Agregar Movimiento "
   frmLogOraError.Show 1
End Function


'CCG XINTEC
Private Function ModificarMovCartaAvisoCo3(ByVal sw_rowid As String, _
prt_FECHACOMPRA As String, _
prt_LOCAL_TXS As String, _
prt_tratamiento As String, _
prt_nombre_co As String, _
prt_calle_co As String, _
prt_poblacion_co As String, _
prt_email_co As String, _
prt_id_banco As String, _
prt_ctacte_co As String, _
prt_rut_co As String, _
prt_MONTO As String, _
prt_NOMBRE As String, _
prt_FOlio As String, _
prt_ClaveBancoCo As String, _
prt_ClaveNifCo As String, _
prt_ClaveRegionCo As String) As Boolean
Set ConsultamodMovCarta = CreateObject("ADODB.Recordset")
With ConsultamodMovCarta
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
ModificarMovCartaAvisoCo3 = False
   sq = "UPDATE  vta_" & Flg_Pais$ & "MOVDET m  set "
   
   If Combo2.Text <> "1" Then
      sq = sq & "  MOV_FECHAVENCHQ   =     to_date('" & Format(prt_FECHACOMPRA, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
      sq = sq & " ,m.mov_numero     = " & prt_LOCAL_TXS
   Else
      sq = sq & " m.mov_numero     = " & prt_LOCAL_TXS
   End If
   
   sq = sq & " ,m.mov_prefijo     = '" & prt_tratamiento & "' "
   sq = sq & " ,m.mov_nombre_ach     = '" & prt_nombre_co & "' "
   sq = sq & " ,m.mov_calle     = '" & prt_calle_co & "' "
   sq = sq & " ,m.mov_pobl     = '" & prt_poblacion_co & "' "
   sq = sq & " ,m.mov_email     = '" & prt_email_co & "' "
   sq = sq & " ,m.mov_clave_banco     = RTRIM('" & prt_ClaveBancoCo & "')"
   sq = sq & " ,m.mov_tipo_nif     = '" & prt_ClaveNifCo & "' "
   sq = sq & " ,m.mov_region     = '" & prt_ClaveRegionCo & "' "
   'xintec-nruz 16-12-2026 FCDVT-66: Control Bancos del Giro ACH
   sq = sq & " ,m.mov_control_bancos     = '" & CodCtrlBancos() & "' "
   sq = sq & " ,m.mov_id_banco     = RTRIM('" & prt_ClaveBancoCo & "')"
   sq = sq & " ,m.mov_cta_bco     = '" & prt_ctacte_co & "' "
   sq = sq & " ,m.mov_rut     = '" & prt_rut_co & "' "
   
   sq = sq & " ,m.MOV_NOMBRE     = '" & prt_NOMBRE & "' "
   sq = sq & " ,m.MOV_MONTO      = " & prt_MONTO
   sq = sq & " ,m.MOV_NTARJ          = " & IIf(prt_FOlio = "", "0", prt_FOlio)
   
   sq = sq & " ,m.MOV_HECHOPOR      =  '" & LOGINUSER & "' "
   
 
   sq = sq & " where  m.rowid = '" & Trim(sw_rowid) & "' "
    
   If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Or FormVariable.Name = VG_CuadraturaY And Trim(LabelY.Caption) <> "" Then
       sq = sq & " AND m.mov_cierrey    = " & Trim(LabelY.Caption)

   End If
 
   
 
   On Error GoTo oraerror
   Call ConsultamodMovCarta.Open(sq)
   ModificarMovCartaAvisoCo3 = True
   Set ConsultamodMovCarta.ActiveConnection = Nothing
   Exit Function
oraerror:
   ModificarMovCartaAvisoCo3 = False
   SystemMsg = "No pudo Agregar Movimiento "
   frmLogOraError.Show 1
End Function

'CCG XINTEC 09-03-2020
Private Function ModificarMovCartaAvisoPe(ByVal sw_rowid As String, _
prt_FECHACOMPRA As String, _
prt_LOCAL_TXS As String, _
prt_tratamiento As String, _
prt_nombre_co As String, _
prt_calle_co As String, _
prt_poblacion_co As String, _
prt_email_co As String, _
prt_id_banco As String, _
prt_ctacte_co As String, _
prt_rut_co As String, _
prt_MONTO As String, _
prt_NOMBRE As String, _
prt_FOlio As String, _
prt_ClaveBancoCo As String, _
prt_ClaveNifCo As String, _
prt_ClaveRegionCo As String, _
prt_FormaPago As String, _
prt_NumCuenta As String, _
prt_CCI As String) As Boolean
Set ConsultamodMovCarta = CreateObject("ADODB.Recordset")
With ConsultamodMovCarta
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
ModificarMovCartaAvisoPe = False

'xintec 02-09-2020
If (prt_NOMBRE = "") Then
    prt_NOMBRE = "-"
End If

   sq = "UPDATE  vta_" & Flg_Pais$ & "MOVDET m  set "
   
   If Combo2.Text <> "1" Then
      sq = sq & "  MOV_FECHAVENCHQ   =     to_date('" & Format(prt_FECHACOMPRA, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
      sq = sq & " ,m.mov_numero     = " & prt_LOCAL_TXS
   Else
      sq = sq & " m.mov_numero     = " & prt_LOCAL_TXS
   End If
   
   sq = sq & " ,m.mov_prefijo     = '" & prt_tratamiento & "' "
   sq = sq & " ,m.mov_nombre_ach     = '" & prt_nombre_co & "' "
   sq = sq & " ,m.mov_calle     = '" & prt_calle_co & "' "
   sq = sq & " ,m.mov_pobl     = '" & prt_poblacion_co & "' "
   sq = sq & " ,m.mov_email     = '" & prt_email_co & "' "
   sq = sq & " ,m.mov_clave_banco     = RTRIM('" & prt_ClaveBancoCo & "')"
   sq = sq & " ,m.mov_tipo_nif     = '" & prt_ClaveNifCo & "' "
   'sq = sq & " ,m.mov_region     = '" & prt_ClaveRegionCo & "' "
   sq = sq & " ,m.mov_id_banco     = RTRIM('" & prt_ClaveBancoCo & "')"
   sq = sq & " ,m.mov_cta_bco     = '" & prt_ctacte_co & "' "
   sq = sq & " ,m.mov_rut     = '" & prt_rut_co & "' "
   
   sq = sq & " ,m.MOV_NOMBRE     = '" & prt_NOMBRE & "' "
   sq = sq & " ,m.MOV_MONTO      = " & prt_MONTO
   sq = sq & " ,m.MOV_NTARJ          = " & IIf(prt_FOlio = "", "0", prt_FOlio)
   
   sq = sq & " ,m.MOV_HECHOPOR      =  '" & LOGINUSER & "' "
   
   'Xintec 21-08-2020
   sq = sq & " ,MOV_SECUENCIA = " & Text_secuencia.Text
   sq = sq & " ,MOV_NUMNC     = " & Combo3.Text
   
   'CCG XINTEC
    sq = sq & " ,m.mov_formapago     = '" & prt_FormaPago & "' "
    sq = sq & " ,m.mov_numcuenta     = '" & prt_NumCuenta & "' "
    sq = sq & " ,m.mov_cci     = '" & prt_CCI & "' "
    
 
   sq = sq & " where  m.rowid = '" & Trim(sw_rowid) & "' "
    
   If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Or FormVariable.Name = VG_CuadraturaY And Trim(LabelY.Caption) <> "" Then
       sq = sq & " AND m.mov_cierrey    = " & Trim(LabelY.Caption)

   End If
 
   
 
   On Error GoTo oraerror
   Call ConsultamodMovCarta.Open(sq)
   ModificarMovCartaAvisoPe = True
   Set ConsultamodMovCarta.ActiveConnection = Nothing
   Exit Function
oraerror:
   ModificarMovCartaAvisoPe = False
   SystemMsg = "No pudo Agregar Movimiento "
   frmLogOraError.Show 1
End Function






Private Sub Cmd_salir_Click()
Unload Me
End Sub


Private Sub Combo1_Click()
   If Carga = "SI" Then Exit Sub
 
   Combo2.ListIndex = Combo1.ListIndex
   
   limpiarObjetos IIf(Combo2.Text > "1", True, False)
   
   HabilitaSegunPago Combo2.Text
   'xintec srf 160998 18-12-2019
   If (Combo2.Text <> "" And (Combo2.Text = "4" Or Combo2.Text = "10" Or Combo2.Text = "11" Or Combo2.Text = "18" Or Combo2.Text = "19" Or Combo2.Text = "20" Or Combo2.Text = "21")) Then
        If Combo2.Text = "4" Or Combo2.Text = "18" Or Combo2.Text = "19" Or Combo2.Text = "20" Or Combo2.Text = "21" Then
           X = 2001
        Else
           X = 5000 + Combo2.Text
        End If
        
        Y = ComboparametroTipo(X, Combo4, Combo3)
        Y = ComboparametroTipo(X, Combo7, Combo6)
   End If
   
   
   
   
   
   
End Sub


Private Sub Combo4_Click()
 If Carga = "SI" Then Exit Sub
 
   Combo3.ListIndex = Combo4.ListIndex
   If Flg_Pais$ = "SFCL" Then
        If Combo3.Text = "93" Or Combo2.Text = "11" Then
           Label_descripcion.Visible = False
           Text_descri.Visible = False
           Text_descri.Text = " "
        Else
           Label_descripcion.Visible = True
           Text_descri.Visible = True
           Text_descri.Text = "0"
        End If
   End If
End Sub

Private Sub Combo6_Click()
 If Carga = "SI" Then Exit Sub
 
   Combo7.ListIndex = Combo6.ListIndex
   'Xintec Correcion Colombia
   If Flg_Pais$ <> "FACO" Then
      Call Combo_15
      Combo15.ListIndex = 0
   End If
   
   If Combo14.Text = "02" Then
        Lab_cci.Visible = False
        Combo15.Visible = False
   Else
        If Combo7.ListIndex = 1 Then
            Lab_cci.Visible = False
            Combo15.Visible = False
        Else
            If Flg_Pais$ = "FACO" Then
            Lab_cci.Visible = False
            Combo15.Visible = False
          Else
            Lab_cci.Visible = True
            Combo15.Visible = True
          End If
        End If
   End If
   
   
End Sub

Private Sub Combo7_Click()
 If Carga = "SI" Then Exit Sub
 
   Combo6.ListIndex = Combo7.ListIndex
   'Xintec Correcion Colombia
   If Flg_Pais$ <> "FACO" Then
    Call Combo_15
    Combo15.ListIndex = 0
   End If
   
   If Combo14.Text = "02" Then
            Lab_cci.Visible = False
            Combo15.Visible = False
   Else
        If Combo6.ListIndex = 1 Then
            Lab_cci.Visible = False
            Combo15.Visible = False
        Else
        'CCI CCG
          If Flg_Pais$ = "FACO" Then
            Lab_cci.Visible = False
            Combo15.Visible = False
          Else
            Lab_cci.Visible = True
            Combo15.Visible = True
          End If
        End If
   End If
   
   
   

End Sub

Private Sub Combo8_Click()
 If Carga = "SI" Then Exit Sub
 
   Combo9.ListIndex = Combo8.ListIndex
   
End Sub

Private Sub Combo9_Click()
 If Carga = "SI" Then Exit Sub
 
   Combo8.ListIndex = Combo9.ListIndex
   
End Sub

Private Sub Combo10_Click()
 If Carga = "SI" Then Exit Sub
 
   Combo11.ListIndex = Combo10.ListIndex
   
End Sub

Private Sub Combo11_Click()
 If Carga = "SI" Then Exit Sub
 
   Combo10.ListIndex = Combo11.ListIndex
   
End Sub

'xintec-nruz 15-12-2026 FCDVT-64: la Cta Bancaria (Combo12) pasa a lista + escritura (Style 0). En Colombia se escriben solo dígitos, hasta 20, con autocompletado contra la lista; en el resto de los países sigue siendo solo selección
Private Sub Combo12_KeyPress(KeyAscii As Integer)
Dim vEscrito As String
Dim vResto As String
Dim i As Integer

    If Flg_Pais$ <> "FACO" Then
        KeyAscii = 0
        Exit Sub
    End If
    
    'Backspace, Ctrl+C, Ctrl+X y Ctrl+V pasan; lo pegado se valida al grabar
    If KeyAscii = 8 Or KeyAscii = 3 Or KeyAscii = 24 Or KeyAscii = 22 Then Exit Sub
    
    If KeyAscii < 48 Or KeyAscii > 57 Then
        KeyAscii = 0
        Exit Sub
    End If
    
    'texto como quedaría con la tecla: lo de antes del cursor + la tecla + lo de después de la selección
    vEscrito = Left$(Combo12.Text, Combo12.SelStart) & Chr$(KeyAscii)
    vResto = Mid$(Combo12.Text, Combo12.SelStart + Combo12.SelLength + 1)
    If Len(vEscrito & vResto) > 20 Then
        KeyAscii = 0
        Exit Sub
    End If
    
    'autocompletado: solo si se escribe al final; el resto del ítem queda seleccionado y se reemplaza si se sigue escribiendo
    If vResto = "" Then
        For i = 0 To Combo12.ListCount - 1
            If Len(Combo12.List(i)) > Len(vEscrito) And Left$(Combo12.List(i), Len(vEscrito)) = vEscrito Then
                Combo12.Text = Combo12.List(i)
                Combo12.SelStart = Len(vEscrito)
                Combo12.SelLength = Len(Combo12.List(i)) - Len(vEscrito)
                KeyAscii = 0
                Exit Sub
            End If
        Next i
    End If
End Sub

'xintec-nruz 15-12-2026 FCDVT-64: fuera de Colombia la Cta Bancaria sigue siendo solo selección: no se borra con Supr ni se pega con Shift+Insert
Private Sub Combo12_KeyDown(KeyCode As Integer, Shift As Integer)
    If Flg_Pais$ <> "FACO" Then
        If KeyCode = vbKeyDelete Or (KeyCode = vbKeyInsert And (Shift And vbShiftMask) <> 0) Then
            KeyCode = 0
        End If
    End If
End Sub

Private Sub Combo13_Click()
 If Carga = "SI" Then Exit Sub
   
   Combo14.ListIndex = Combo13.ListIndex
   If Combo14.ListIndex = 1 Then
        Call Combo_6_Scotiabank
        Combo6.ListIndex = 0
        Combo7.ListIndex = Combo6.ListIndex
        Lab_cci.Visible = False
        Combo15.Visible = False
   Else
        Call Combo_6_Faco
        Combo6.ListIndex = 0
        Combo7.ListIndex = Combo6.ListIndex
        Lab_cci.Visible = True
        Combo15.Visible = True
   End If
   
End Sub

Private Sub Combo14_Click()
 If Carga = "SI" Then Exit Sub
 
   Combo13.ListIndex = Combo14.ListIndex
   
End Sub

Private Sub DTP_fecha_txs_LostFocus()

If DTP_fecha_txs.Value = "" Then
   MsgBox " Ingrese la Fecha de Transacción", vbCritical + vbDefaultButton1, Me.Caption
   DTP_fecha_txs.SetFocus
   Exit Sub
End If

If Trim(Label9.Caption) <> "" Then

  If Format(DTP_fecha_txs, "yyyymmdd") > Format(Label9.Caption, "yyyymmdd") Then
    MsgBox " Ingrese una fecha igual o menor a la fecha del movimiento : " & Label9.Caption, vbCritical + vbDefaultButton1, Me.Caption
    DTP_fecha_txs.SetFocus
  End If
Else
      MsgBox " Error, con fecha de movimiento, Favor comunicarse con sistema ", vbCritical + vbDefaultButton1, Me.Caption
End If
End Sub

Private Sub Form_Load()
'CCG XINTEC
 NUM_TARJETA.Visible = False
 NUM_APROBACION.Visible = False
 

Dim VL_FechaMovReg, VL_FechaMov As String
    If Flg_Frm_56 = "" And SobreMOD$ = 2 Then Exit Sub
Frame2.Enabled = False

'Xintec 11-05-2020 MAPE,MPAM y SPOR
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Or FormVariable.Name = VG_CuadraturaY And (Flg_Pais$ = "ARG" Or Flg_Pais$ = "SFCL" Or Flg_Pais$ = "FACO" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR") Then
      LabelDY.Visible = True
      LabelY.Visible = True
      LabelY.Caption = Trim(FormVariable.Combo4.Text)
End If
Combo1.Enabled = True

If Flg_Pais$ = "SOAR" Or Flg_Pais$ = "SOUY" Then
    Label5.Caption = "Vendedor"
End If

Call ComboTipoPago

If GOrigenNC = True Then
Combo1.ListIndex = 1
Combo2.ListIndex = Combo1.ListIndex
ElseIf GOrigenTBK = True Then
Combo1.ListIndex = 5
Combo2.ListIndex = Combo1.ListIndex
Else
Combo1.ListIndex = 0
Combo2.ListIndex = Combo1.ListIndex
End If

Label9.Caption = Trim(FormVariable.DTPicker1.Value) ' fecha
Label8.Caption = Trim(FormVariable.Combo1.Text) 'local
Label7.Caption = Trim(FormVariable.Combo3.Text) ' terminal
'xintec srf 160998 18-12-2019
If (Combo2.Text <> "" And (Combo2.Text = "4" Or Combo2.Text = "10" Or Combo2.Text = "11" Or Combo2.Text = "18" Or Combo2.Text = "19" Or Combo2.Text = "20" Or Combo2.Text = "21")) Then
    'xintec 18-07-2019 srf 160998
    If Combo2.Text = "4" Or Combo2.Text = "18" Or Combo2.Text = "19" Or Combo2.Text = "20" Or Combo2.Text = "21" Then
       X = 2001
    Else
       X = 5000 + Combo2.Text
    End If
    
    X = ComboparametroTipo(X, Combo4, Combo3)
  End If

Me.Caption = " Ingreso/Modificacion de Certificados"

Select Case SobreMOD$
Case 1
     If Combo2.Text > "1" Then
         DTP_fecha_txs.Value = Trim(FormVariable.DTPicker1.Value) ' fecha
         Text_local.Text = Trim(FormVariable.Combo2.Text)  'local
         Text_terminal.Text = Trim(FormVariable.Combo3.Text) ' terminal
     Else
         DTP_fecha_txs.Value = Trim(FormVariable.DTPicker1.Value) ' fecha
         Text_local.Text = ""  'local
         Text_terminal.Text = "" ' terminal
     End If
Case 2
     DTP_fecha_txs.Value = Trim(FormVariable.DTPicker1.Value) ' fecha
     Text_local.Text = Trim(FormVariable.Combo2.Text)  'local
     Text_terminal.Text = Trim(FormVariable.Combo3.Text) ' terminal
     Combo1.Enabled = False
     Call DetalleMovCartaAviso(Flg_Frm_56)
     If flg_comp_ok$ = "1" Then
        Cmd_grabar.Enabled = False
     End If
End Select

If FormVariable.lblEstado.Tag > 0 Then
   Frame2.Enabled = False
   Cmd_grabar.Enabled = False
   
End If
 
End Sub
Private Function ComboTipoPago() As Boolean
Dim Vl_max, Vl_min As String
Dim cod As String
Dim VLverdadero As Boolean

VLverdadero = FuncBuscarOpcionCompensa(PERFILUSER, btoBotonCertificado)
On Error GoTo salir
Set ConsultaTipoPago = CreateObject("ADODB.Recordset")
With ConsultaTipoPago
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

If Flg_Pais$ = "FACO" Then
   cod = 60
Else
   cod = 6
End If

   'CCG XINTEC
    
         'Xintec 11-05-2020 MAPE,MPAM y SPOR
         If Flg_Pais$ = "PER" Or _
         (Flg_Pais$ = "HTPE" And PAIS$ = "HTPE") Or _
         (Flg_Pais$ = "HTPE" And PAIS$ = "HTOR") Or _
         (Flg_Pais$ = "FAOR" And PAIS$ = "FAOR") Or _
         (Flg_Pais$ = "FAOR" And PAIS$ = "FAIQ") Or _
         (Flg_Pais$ = "MAPE") Or (Flg_Pais$ = "MPAM") Or (Flg_Pais$ = "SPOR") Then
            sq = " Select  t.vta_ccodigo  " & _
                 "       , trim(t.vta_xglosa) " & _
                 " From vta_" & Flg_Pais$ & "param t  "
            'sq = sq & " Where  (t.vta_ccodtipo = " & cod & " or t.vta_ccodtipo = '2005') and t.vta_ccodigo <> '0'  "
            sq = sq & " Where  (t.vta_ccodtipo = " & cod & ") and t.vta_ccodigo <> '0'  "
            sq = sq & " and t.vta_ccodigo NOT IN ('SB','SC','SM','SV','SA','54','55','56','57','58') "
            
                'Xintec 11-05-2020 MAPE,MPAM y SPOR
                If (Flg_Pais$ = "PER" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "HTOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "FAOR") Then
                     sq = sq & " and t.vta_ccodigo NOT IN ('SG','SP','SQ','7001','7002') "
                End If
            
            Else
            
            sq = " Select  t.vta_ccodigo  " & _
                 "       , trim(t.vta_xglosa) " & _
                 " From vta_" & Flg_Pais$ & "param t  " & _
                 " Where  t.vta_ccodtipo = " & cod & "  and t.vta_ccodigo <> '0'  "
            
         End If

       sq = sq & " Order by t.vta_ccodigo "
                            
ComboTipoPago = False
    Call ConsultaTipoPago.Open(sq)

max_fila = 1
Carga = "SI"
Combo1.Clear
Combo2.Clear
 
Do While Not ConsultaTipoPago.EOF
 
      cod = Trim(CStr(ConsultaTipoPago.Fields(0).Value))
      nombre = Trim(ConsultaTipoPago.Fields(1).Value)
        If cod = 5 Then
           If VLverdadero Then
               Combo1.AddItem nombre
               Combo2.AddItem cod
 
           End If
        Else
             Combo1.AddItem nombre
             Combo2.AddItem cod
             
             
        End If
        ComboTipoPago = True
        ConsultaTipoPago.MoveNext

Loop

 

Set ConsultaTipoPago.ActiveConnection = Nothing
ConsultaTipoPago.Close
Carga = ""
Exit Function

salir:
    
    Set ConsultaTipoPago.ActiveConnection = Nothing
    ComboTipoPago = False
    SystemMsg = "Problemas de comunicación con servidor,Información de tarjeta "
    frmLogOraError.Show 1
    Exit Function
End Function


Private Function Existe_tipo_pago71(ByVal sw_rowid As String) As Boolean
Dim Vl_max, Vl_min As String
Dim cod As String
Dim VLverdadero As Boolean

VLverdadero = FuncBuscarOpcionCompensa(PERFILUSER, btoBotonCertificado)
On Error GoTo salir
Set ConsultaTipoPago71 = CreateObject("ADODB.Recordset")
With ConsultaTipoPago71
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

   'CCG XINTEC
                 ' sq = " Select  t.vta_ccodigo " & _
                 '      " , trim(t.vta_xglosa) " & _
                 '      " From vta_PERparam t " & _
                 '      " Where  t.vta_ccodigo = '71' "
                       
                       
        sq = "select m.mov_numnc "
        sq = sq & " from   vta_" & Flg_Pais$ & "movdet m "
        sq = sq & " where m.mov_numnc = '71' and m.rowid = '" & Trim(sw_rowid) & "' "
                       
               
                 
    Existe_tipo_pago71 = False
    Call ConsultaTipoPago71.Open(sq)

 
Do While Not ConsultaTipoPago71.EOF
      'cod = Trim(CStr(ConsultaTipoPago.Fields(0).Value))
      'nombre = Trim(ConsultaTipoPago.Fields(1).Value)
        Existe_tipo_pago71 = True
        ConsultaTipoPago71.MoveNext
Loop
 

Set ConsultaTipoPago71.ActiveConnection = Nothing
ConsultaTipoPago71.Close
Exit Function

salir:
    
    Set ConsultaTipoPago71.ActiveConnection = Nothing
    Existe_tipo_pago71 = False
    SystemMsg = "Problemas de comunicación con servidor,Información de tarjeta "
    frmLogOraError.Show 1
    Exit Function
End Function


'CCG
'XINTEC

Private Function Combo_3y4_Faco() As Boolean
Dim Vl_max, Vl_min As String
Dim cod As String
Dim cc As String
Dim VLverdadero As Boolean

VLverdadero = FuncBuscarOpcionCompensa(PERFILUSER, btoBotonCertificado)
On Error GoTo salir
Set ConsultaTipoPago = CreateObject("ADODB.Recordset")
With ConsultaTipoPago
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

If Flg_Pais$ = "FACO" Then
   cod = 60
Else
   cod = 6
End If

   
  sq = " Select  t.vta_ccodigo, " & _
       " Trim (t.vta_xglosa), " & _
       " t.VTA_CC " & _
       " From vta_facocebe t " & _
       " Where   t.vta_ccodigo <> '0' and t.vta_ccodigo <> '4' Order by Trim(t.vta_xglosa) asc "
      
                            
Combo_3y4_Faco = False
    Call ConsultaTipoPago.Open(sq)

max_fila = 1
Carga = "SI"
Combo3.Clear
Combo4.Clear
 
Do While Not ConsultaTipoPago.EOF
 
      cod = Trim(CStr(ConsultaTipoPago.Fields(0).Value))
      nombre = Trim(ConsultaTipoPago.Fields(1).Value)
      cc = Trim(ConsultaTipoPago.Fields(2).Value)
      
      Combo4.AddItem cc & "-->" & nombre
      Combo3.AddItem cod
                      
      Combo_3y4_Faco = True
      ConsultaTipoPago.MoveNext

Loop

 

Set ConsultaTipoPago.ActiveConnection = Nothing
ConsultaTipoPago.Close
Carga = ""
Exit Function

salir:
    
    Set ConsultaTipoPago.ActiveConnection = Nothing
    Combo_3y4_Faco = False
    SystemMsg = "Problemas de comunicación con servidor,Información de tarjeta "
    frmLogOraError.Show 1
    Exit Function
End Function

'Xintec
'CCG

Private Function Combo_3y4_Faco61() As Boolean
Dim Vl_max, Vl_min As String
Dim cod As String
Dim cc As String
Dim VLverdadero As Boolean

VLverdadero = FuncBuscarOpcionCompensa(PERFILUSER, btoBotonCertificado)
On Error GoTo salir
Set ConsultaTipoPago = CreateObject("ADODB.Recordset")
With ConsultaTipoPago
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

If Flg_Pais$ = "FACO" Then
   cod = 60
Else
   cod = 6
End If

   
  sq = " Select  t.vta_ccodigo, " & _
       " Trim (t.vta_xglosa), " & _
       " t.VTA_CC " & _
       " From vta_facocebe t " & _
       " Where   t.vta_ccodigo = '4' Order by Trim(t.vta_cc) asc "
   
                              
Combo_3y4_Faco61 = False
    Call ConsultaTipoPago.Open(sq)

max_fila = 1
Carga = "SI"
Combo3.Clear
Combo4.Clear
 
Do While Not ConsultaTipoPago.EOF
 
      cod = Trim(CStr(ConsultaTipoPago.Fields(0).Value))
      nombre = Trim(ConsultaTipoPago.Fields(1).Value)
      cc = Trim(ConsultaTipoPago.Fields(2).Value)
      
      Combo4.AddItem cc & "-->" & nombre
      Combo3.AddItem cod
                      
      Combo_3y4_Faco61 = True
      ConsultaTipoPago.MoveNext

Loop

 

Set ConsultaTipoPago.ActiveConnection = Nothing
ConsultaTipoPago.Close
Carga = ""
Exit Function

salir:
    
    Set ConsultaTipoPago.ActiveConnection = Nothing
    Combo_3y4_Faco61 = False
    SystemMsg = "Problemas de comunicación con servidor,Información de tarjeta "
    frmLogOraError.Show 1
    Exit Function
End Function

'CCG
'XINTEC

Private Function Combo_6_Faco() As Boolean
Dim Vl_max, Vl_min As String
Dim cod As String
Dim cc As String
Dim VLverdadero As Boolean

VLverdadero = FuncBuscarOpcionCompensa(PERFILUSER, btoBotonCertificado)
On Error GoTo salir
Set ConsultaTipoPago = CreateObject("ADODB.Recordset")
With ConsultaTipoPago
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

If Flg_Pais$ = "FACO" Then

   
 ' sq = " Select  t.vta_ccodigo, " & _
 '      " Trim (t.vta_xglosa), " & _
 '      " t.VTA_CC " & _
 '      " From vta_facocebe t " & _
 '      " Where   t.vta_ccodigo <> '0' and t.vta_ccodigo <> '4' Order by Trim(t.vta_cc) asc "
 
  sq = " select t.vta_ccodigo, " & _
       " Trim(t.vta_xglosa) " & _
       " from vta_facoparam t " & _
       " Where t.vta_ccodtipo > 50151 " & _
       "  and t.vta_ccodtipo < 50175 " & _
       " Order by Trim(t.vta_xglosa) asc "
       
'Xintec 11-05-2020 MAPE,MPAM y SPOR
ElseIf Flg_Pais$ = "PER" _
       Or Flg_Pais$ = "FAOR" _
       Or Flg_Pais$ = "HTPE" _
       Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR" Then
              
         sq = "  select t.vta_ccodigo, " & _
              " Trim (t.vta_xglosa) " & _
              " from vta_" & Flg_Pais$ & "param t " & _
              " Where t.vta_ccodtipo = 50152 " & _
              " and t.vta_ccodigo NOT IN '09' " & _
              " Order by Trim(t.vta_xglosa) asc "
    
End If

    
                            
Combo_6_Faco = False
    Call ConsultaTipoPago.Open(sq)

max_fila = 1
Carga = "SI"
Combo6.Clear
Combo7.Clear
 
Do While Not ConsultaTipoPago.EOF
 
      cod = Trim(CStr(ConsultaTipoPago.Fields(0).Value))
      nombre = Trim(ConsultaTipoPago.Fields(1).Value)
      'cc = Trim(ConsultaTipoPago.Fields(2).Value)
      
      'Combo6.AddItem cc & "-->" & nombre
      Combo6.AddItem nombre
      Combo7.AddItem cod
                      
      Combo_6_Faco = True
      ConsultaTipoPago.MoveNext

Loop

 

Set ConsultaTipoPago.ActiveConnection = Nothing
ConsultaTipoPago.Close
Carga = ""
Exit Function

salir:
    
    Set ConsultaTipoPago.ActiveConnection = Nothing
    Combo_6_Faco = False
    SystemMsg = "Problemas de comunicación con servidor,Información de tarjeta "
    frmLogOraError.Show 1
    Exit Function
End Function

'CCG
'XINTEC

Private Function Combo_8_Faco() As Boolean
Dim Vl_max, Vl_min As String
Dim cod As String
Dim cc As String
Dim VLverdadero As Boolean

VLverdadero = FuncBuscarOpcionCompensa(PERFILUSER, btoBotonCertificado)
On Error GoTo salir
Set ConsultaTipoPago = CreateObject("ADODB.Recordset")
With ConsultaTipoPago
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

If Flg_Pais$ = "FACO" Then
   cod = 60
Else
   cod = 6
End If

   sq = " select t.vta_ccodigo, " & _
        " Trim (t.vta_xglosa) " & _
        " from vta_facoparam t " & _
        " Where t.vta_ccodtipo > 50174 " & _
        " and t.vta_ccodtipo < 50184 " & _
        " Order by Trim(t.vta_xglosa) asc "
                            
Combo_8_Faco = False
    Call ConsultaTipoPago.Open(sq)

max_fila = 1
Carga = "SI"
Combo8.Clear
Combo9.Clear
 
Do While Not ConsultaTipoPago.EOF
 
      cod = Trim(CStr(ConsultaTipoPago.Fields(0).Value))
      nombre = Trim(ConsultaTipoPago.Fields(1).Value)
      
      Combo8.AddItem nombre
      Combo9.AddItem cod
                      
      Combo_8_Faco = True
      ConsultaTipoPago.MoveNext

Loop

 

Set ConsultaTipoPago.ActiveConnection = Nothing
ConsultaTipoPago.Close
Carga = ""
Exit Function

salir:
    
    Set ConsultaTipoPago.ActiveConnection = Nothing
    Combo_8_Faco = False
    SystemMsg = "Problemas de comunicación con servidor,Información de tarjeta "
    frmLogOraError.Show 1
    Exit Function
End Function

'CCG
'XINTEC

Private Function Combo_10_Faco() As Boolean
Dim Vl_max, Vl_min As String
Dim cod As String
Dim cc As String
Dim VLverdadero As Boolean

VLverdadero = FuncBuscarOpcionCompensa(PERFILUSER, btoBotonCertificado)
On Error GoTo salir
Set ConsultaTipoPago = CreateObject("ADODB.Recordset")
With ConsultaTipoPago
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

If Flg_Pais$ = "FACO" Then
   cod = 60
Else
   cod = 6
End If

   sq = " select t.vta_ccodigo, " & _
        " Trim (t.vta_xglosa) " & _
        " from vta_facoparam t " & _
        " Where t.vta_ccodtipo > 50183 " & _
        "  and t.vta_ccodtipo <= 50216 " & _
        " Order by Trim(t.vta_xglosa) asc "
   
                            
Combo_10_Faco = False
    Call ConsultaTipoPago.Open(sq)

max_fila = 1
Carga = "SI"
Combo10.Clear
Combo11.Clear
 
Do While Not ConsultaTipoPago.EOF
 
      cod = Trim(CStr(ConsultaTipoPago.Fields(0).Value))
      nombre = Trim(ConsultaTipoPago.Fields(1).Value)
      
      Combo10.AddItem nombre
      Combo11.AddItem cod
                      
      Combo_10_Faco = True
      ConsultaTipoPago.MoveNext

Loop

 
Set ConsultaTipoPago.ActiveConnection = Nothing
ConsultaTipoPago.Close
Carga = ""
Exit Function

salir:
    
    Set ConsultaTipoPago.ActiveConnection = Nothing
    Combo_10_Faco = False
    SystemMsg = "Problemas de comunicación con servidor,Información de tarjeta "
    frmLogOraError.Show 1
    Exit Function
End Function



'CCG
'XINTEC 15-10-2019

Private Function Combo_12_Faco() As Boolean
Dim Vl_max, Vl_min As String
Dim cod As String
Dim cc As String
Dim VLverdadero As Boolean

VLverdadero = FuncBuscarOpcionCompensa(PERFILUSER, btoBotonCertificado)
On Error GoTo salir
Set ConsultaTipoPago = CreateObject("ADODB.Recordset")
With ConsultaTipoPago
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

If Flg_Pais$ = "FACO" Then
   cod = 60
Else
   cod = 6
End If


If Flg_Pais$ = "FACO" Then
   sq = " select t.vta_ccodigo, " & _
        " Trim (t.vta_xglosa) " & _
        " from vta_facoparam t " & _
        " Where t.vta_ccodtipo > 50216 " & _
        "  and t.vta_ccodtipo <= 50218 " & _
        " Order by Trim(t.vta_xglosa) asc "
        
'Xintec 11-05-2020 MAPE,MPAM y SPOR
ElseIf Flg_Pais$ = "PER" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR" Then
   sq = " select t.vta_ccodigo, " & _
        " Trim (t.vta_xglosa) " & _
        " from vta_" & Flg_Pais$ & "param t " & _
        " Where t.vta_ccodtipo = 50217 " & _
        " Order by Trim(t.vta_xglosa) asc "
        
Else
      sq = " select t.vta_ccodigo, " & _
        " Trim (t.vta_xglosa) " & _
        " from vta_facoparam t " & _
        " Where t.vta_ccodtipo > 50216 " & _
        "  and t.vta_ccodtipo <= 50218 " & _
        " Order by Trim(t.vta_xglosa) asc "
End If
   
                                    
Combo_12_Faco = False
    Call ConsultaTipoPago.Open(sq)

max_fila = 1
Carga = "SI"
Combo12.Clear

 
Do While Not ConsultaTipoPago.EOF
 
      cod = Trim(CStr(ConsultaTipoPago.Fields(0).Value))
      nombre = Trim(ConsultaTipoPago.Fields(1).Value)
      
      Combo12.AddItem cod
                            
      Combo_12_Faco = True
      ConsultaTipoPago.MoveNext

Loop

 
Set ConsultaTipoPago.ActiveConnection = Nothing
ConsultaTipoPago.Close
Carga = ""
Exit Function

salir:
    
    Set ConsultaTipoPago.ActiveConnection = Nothing
    Combo_12_Faco = False
    SystemMsg = "Problemas de comunicación con servidor,Información de tarjeta "
    frmLogOraError.Show 1
    Exit Function
End Function

'xintec-nruz 16-12-2026 FCDVT-66: llena Control Bancos (Combo16) con vta_facoparam tipo 50219, como "01 Corriente"; el código queda en mCodCtrlBancos
Private Function Combo_16_Faco() As Boolean
Dim cod As String
Dim nombre As String
Dim n As Integer

On Error GoTo salir
Set ConsultaTipoPago = CreateObject("ADODB.Recordset")
With ConsultaTipoPago
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

   sq = " select t.vta_ccodigo, " & _
        " Trim (t.vta_xglosa) " & _
        " from vta_facoparam t " & _
        " Where t.vta_ccodtipo = 50219 " & _
        " Order by t.vta_ccodigo asc "

Combo_16_Faco = False
Combo16.Clear
ReDim mCodCtrlBancos(0)
n = 0
    Call ConsultaTipoPago.Open(sq)

Carga = "SI"
Do While Not ConsultaTipoPago.EOF
      cod = Trim(CStr(ConsultaTipoPago.Fields(0).Value))
      nombre = Trim("" & ConsultaTipoPago.Fields(1).Value)
      
      Combo16.AddItem Trim(cod & " " & nombre)
      ReDim Preserve mCodCtrlBancos(n)
      mCodCtrlBancos(n) = cod
      n = n + 1
      
      Combo_16_Faco = True
      ConsultaTipoPago.MoveNext
Loop

Set ConsultaTipoPago.ActiveConnection = Nothing
ConsultaTipoPago.Close
Carga = ""
Exit Function

salir:
    Set ConsultaTipoPago.ActiveConnection = Nothing
    Carga = ""
    Combo_16_Faco = False
    SystemMsg = "Problemas de comunicación con servidor, Control Bancos "
    frmLogOraError.Show 1
    Exit Function
End Function

'xintec-nruz 16-12-2026 FCDVT-66: código de Control Bancos elegido en Combo16 ("" si no hay selección)
Private Function CodCtrlBancos() As String
    CodCtrlBancos = ""
    If Combo16.ListIndex >= 0 Then
        If Combo16.ListIndex <= UBound(mCodCtrlBancos) Then
            CodCtrlBancos = mCodCtrlBancos(Combo16.ListIndex)
        End If
    End If
End Function

'xintec-nruz 16-12-2026 FCDVT-66: deja elegido en Combo16 el código grabado; vacío o fuera de la lista, queda sin selección (sin error 383)
Private Sub SelCtrlBancos(ByVal prt_cod As String)
Dim i As Integer
    Combo16.ListIndex = -1
    If Trim(prt_cod) = "" Then Exit Sub
    For i = 0 To Combo16.ListCount - 1
        If mCodCtrlBancos(i) = Trim(prt_cod) Then
            Combo16.ListIndex = i
            Exit Sub
        End If
    Next i
End Sub

'CCG
'XINTEC 02-03-2020
Private Function Combo_15() As Boolean
Dim Vl_max, Vl_min As String
Dim cod As String
Dim cc As String
Dim VLverdadero As Boolean
Dim cc_banco As String
VLverdadero = FuncBuscarOpcionCompensa(PERFILUSER, btoBotonCertificado)
On Error GoTo salir
Set ConsultaTipoPago = CreateObject("ADODB.Recordset")
With ConsultaTipoPago
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With


  cc_banco = Combo7.Text
  If Combo7.Text = "" Then
            cc_banco = "0"
  End If


If Flg_Pais$ = "PER" Then
   sq = " select VTA_CCI from vta_homologactactesap where VTA_EMPRESA = " & "'" & Flg_Pais$ & "'" & " and VTA_BANCO = ltrim(" & "'" & cc_banco & "'" & ",'0')"
   'sq = " select VTA_CCI from vta_homologactactesap where VTA_EMPRESA = " & "'" & Flg_Pais$ & "'"
ElseIf Flg_Pais$ = "FAOR" Or PAIS$ = "FAIQ" Then
     If PAIS$ = "FAIQ" Then
        sq = " select VTA_CCI from vta_homologactactesap where VTA_EMPRESA = " & "'" & PAIS$ & "'" & " and VTA_BANCO = ltrim(" & "'" & cc_banco & "'" & ",'0')"
     Else
        sq = " select VTA_CCI from vta_homologactactesap where VTA_EMPRESA = " & "'" & Flg_Pais$ & "'" & " and VTA_BANCO = ltrim(" & "'" & cc_banco & "'" & ",'0')"
     End If
'Xintec 11-05-2020 MAPE,MPAM y SPOR
ElseIf Flg_Pais$ = "HTPE" Or PAIS$ = "HTOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR" Then
     If PAIS$ = "HTOR" Then
        sq = " select VTA_CCI from vta_homologactactesap where VTA_EMPRESA = " & "'" & PAIS$ & "'" & " and VTA_BANCO = ltrim(" & "'" & cc_banco & "'" & ",'0')"
     Else
        sq = " select VTA_CCI from vta_homologactactesap where VTA_EMPRESA = " & "'" & Flg_Pais$ & "'" & " and VTA_BANCO = ltrim(" & "'" & cc_banco & "'" & ",'0')"
     End If
     
End If
                                   
Combo_15 = False
Call ConsultaTipoPago.Open(sq)

max_fila = 1
Carga = "SI"
Combo15.Clear
Combo15.AddItem "0"
 
Do While Not ConsultaTipoPago.EOF
 
      nombre = Trim(ConsultaTipoPago.Fields(0).Value)
      Combo15.AddItem nombre
                            
      Combo_15 = True
      ConsultaTipoPago.MoveNext

Loop

 
Set ConsultaTipoPago.ActiveConnection = Nothing
ConsultaTipoPago.Close
Carga = ""
Exit Function

salir:
    
    Set ConsultaTipoPago.ActiveConnection = Nothing
    Combo_15 = False
    SystemMsg = "Problemas de comunicación con servidor,Información de tarjeta "
    frmLogOraError.Show 1
    Exit Function
End Function




'CCG
'XINTEC 20-02-2020
Private Function Combo_13() As Boolean
Dim Vl_max, Vl_min As String
Dim cod As String
Dim cc As String
Dim VLverdadero As Boolean

VLverdadero = FuncBuscarOpcionCompensa(PERFILUSER, btoBotonCertificado)
On Error GoTo salir
Set ConsultaTipoPago = CreateObject("ADODB.Recordset")
With ConsultaTipoPago
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

'Xintec 11-05-2020 MAPE,MPAM y SPOR
If Flg_Pais$ = "PER" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR" Then
        
       sq = " select t.vta_ccodigo, " & _
            " Trim (t.vta_xglosa) " & _
            " from vta_" & Flg_Pais$ & "param t " & _
            " Where t.vta_ccodtipo = 50219 " & _
            " Order by Trim(t.vta_xglosa) desc "
        
        
'ElseIf Flg_Pais$ = "FAOR" Then
'    sq = " select t.vta_ccodigo, " & _
'            " Trim (t.vta_xglosa) " & _
'            " from vta_FAORparam t " & _
'            " Where t.vta_ccodtipo > 50218 " & _
'            "  and t.vta_ccodtipo <= 50220 " & _
'            " Order by Trim(t.vta_xglosa) desc "
End If


    
                                    
Combo_13 = False
Call ConsultaTipoPago.Open(sq)

max_fila = 1
Carga = "SI"
Combo13.Clear
Combo14.Clear
 
Do While Not ConsultaTipoPago.EOF
 
      cod = Trim(CStr(ConsultaTipoPago.Fields(0).Value))
      nombre = Trim(ConsultaTipoPago.Fields(1).Value)
      
      Combo13.AddItem nombre
      Combo14.AddItem cod
      
      Combo_13 = True
      ConsultaTipoPago.MoveNext

Loop

 
Set ConsultaTipoPago.ActiveConnection = Nothing
ConsultaTipoPago.Close
Carga = ""
Exit Function

salir:
    
    Set ConsultaTipoPago.ActiveConnection = Nothing
    Combo_13 = False
    SystemMsg = "Problemas de comunicación con servidor,Información de tarjeta "
    frmLogOraError.Show 1
    Exit Function
End Function

'CCG
'XINTEC 20-02-2020
Private Function Combo_6_Scotiabank() As Boolean
Dim Vl_max, Vl_min As String
Dim cod As String
Dim cc As String
Dim VLverdadero As Boolean

VLverdadero = FuncBuscarOpcionCompensa(PERFILUSER, btoBotonCertificado)
On Error GoTo salir
Set ConsultaTipoPago = CreateObject("ADODB.Recordset")
With ConsultaTipoPago
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

'Xintec 11-05-2020 MAPE,MPAM y SPOR
If Flg_Pais$ = "PER" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR" Then

        sq = "   select t.vta_ccodigo, " & _
             " Trim (t.vta_xglosa) " & _
             " from vta_" & Flg_Pais$ & "param t " & _
             " Where t.vta_ccodtipo = 50152 " & _
             " and t.vta_ccodigo = '09' " & _
             " Order by Trim(t.vta_xglosa) asc "
End If
    
                            
Combo_6_Scotiabank = False
Call ConsultaTipoPago.Open(sq)

max_fila = 1
Carga = "SI"
Combo6.Clear
Combo7.Clear
 
Do While Not ConsultaTipoPago.EOF
 
      cod = Trim(CStr(ConsultaTipoPago.Fields(0).Value))
      nombre = Trim(ConsultaTipoPago.Fields(1).Value)
 
      Combo6.AddItem nombre
      Combo7.AddItem cod
                      
      Combo_6_Scotiabank = True
      ConsultaTipoPago.MoveNext

Loop

 

Set ConsultaTipoPago.ActiveConnection = Nothing
ConsultaTipoPago.Close
Carga = ""
Exit Function

salir:
    
    Set ConsultaTipoPago.ActiveConnection = Nothing
    Combo_6_Scotiabank = False
    SystemMsg = "Problemas de comunicación con servidor,Información de tarjeta "
    frmLogOraError.Show 1
    Exit Function
End Function



'CCG
'XINTEC
Private Function Combo_3y4_CMR_PER() As Boolean
Dim Vl_max, Vl_min As String
Dim cod As String
Dim cc As String
Dim VLverdadero As Boolean

'VLverdadero = FuncBuscarOpcionCompensa(PERFILUSER, btoBotonCertificado)
On Error GoTo salir
Set ConsultaTipoPago = CreateObject("ADODB.Recordset")
With ConsultaTipoPago
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

  sq = "  select d.vta_cod_tarj, " & _
         "  d.vta_glo_traj " & _
         " from vta_" & Flg_Pais$ & "dettarj d " & _
         " Where  d.vta_cod_tarj IN (7002,7001) " & _
         " Order by d.vta_cod_tarj asc "
                            
Combo_3y4_CMR_PER = False
    Call ConsultaTipoPago.Open(sq)

max_fila = 1
Carga = "SI"
Combo3.Clear
Combo4.Clear
 
Do While Not ConsultaTipoPago.EOF
 
      cod = Trim(CStr(ConsultaTipoPago.Fields(0).Value))
      nombre = Trim(ConsultaTipoPago.Fields(1).Value)
     ' cc = Trim(ConsultaTipoPago.Fields(2).Value)
      
      Combo4.AddItem nombre
      Combo3.AddItem cod
                      
      Combo_3y4_CMR_PER = True
      ConsultaTipoPago.MoveNext

Loop

 

Set ConsultaTipoPago.ActiveConnection = Nothing
ConsultaTipoPago.Close
Carga = ""
Exit Function

salir:
    
    Set ConsultaTipoPago.ActiveConnection = Nothing
    Combo_3y4_CMR_PER = False
    SystemMsg = "Problemas de comunicación con servidor,Información de tarjeta "
    frmLogOraError.Show 1
    Exit Function
End Function



'CCG
'XINTEC
Private Function Combo_3y4_71_PER() As Boolean
Dim Vl_max, Vl_min As String
Dim cod As String
Dim cc As String
Dim VLverdadero As Boolean

'VLverdadero = FuncBuscarOpcionCompensa(PERFILUSER, btoBotonCertificado)
On Error GoTo salir
Set ConsultaTipoPago = CreateObject("ADODB.Recordset")
With ConsultaTipoPago
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

  sq = "  select  TO_NUMBER(d.vta_ccodigo) as vta_cod, " & _
        "   d.vta_xglosa " & _
        "  from vta_" & Flg_Pais$ & "param d " & _
        "  Where  d.vta_ccodigo = '71' " & _
        "  Order by vta_cod asc "


                            
Combo_3y4_71_PER = False
    Call ConsultaTipoPago.Open(sq)

max_fila = 1
Carga = "SI"
Combo3.Clear
Combo4.Clear
 
Do While Not ConsultaTipoPago.EOF
 
      cod = Trim(CStr(ConsultaTipoPago.Fields(0).Value))
      nombre = Trim(ConsultaTipoPago.Fields(1).Value)
     ' cc = Trim(ConsultaTipoPago.Fields(2).Value)
      
      Combo4.AddItem nombre
      Combo3.AddItem cod
                      
      Combo_3y4_71_PER = True
      ConsultaTipoPago.MoveNext

Loop

 

Set ConsultaTipoPago.ActiveConnection = Nothing
ConsultaTipoPago.Close
Carga = ""
Exit Function

salir:
    
    Set ConsultaTipoPago.ActiveConnection = Nothing
    Combo_3y4_71_PER = False
    SystemMsg = "Problemas de comunicación con servidor,Información de tarjeta "
    frmLogOraError.Show 1
    Exit Function
End Function






'XINTEC CCG MODIFICACION DE CAMPOS NUEVOS A CONSULTAR ANTES DE MODIFICAR
Private Function DetalleMovCartaAviso(ByVal sw_rowid As String) As Double
Dim Monto As Double
Dim V_texto7
Dim V_Existe71 As Boolean

Dim indice3
Dim indice4

Set ConsultaCartaAviso = CreateObject("ADODB.Recordset")
With ConsultaCartaAviso
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
ReDim lp_EstadoTRX(0)
   DetalleMovCartaAviso = 0
   'CCG XINTEC
   
   V_Existe71 = Existe_tipo_pago71(sw_rowid)
   
   'Xintec 11-05-2020 MAPE,MPAM y SPOR
   If (Flg_Pais$ = "FACO" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR") And (V_Existe71 = True) Then
        sq = "select m.mov_numnc "        '  tipo_cert"
        sq = sq & ", m.mov_secuencia "    ' folio  / secuencia
        sq = sq & ", m.mov_numero  "      ' codigo / local_txs
        sq = sq & ", m.mov_rol "          ' seguro / terminal txs
        sq = sq & ", m.mov_monto  "       '  monto
        sq = sq & ", m.mov_fechavenchq     as fecha_txs "
        sq = sq & ", nvl(m.MOV_REGUL,'N') as MOV_REGUL  "
        sq = sq & ", nvl(m.mov_nombre,' ') as descripcion "
        sq = sq & ", m.MOV_NTARJ          as folio"
        sq = sq & ", m.rowid "
        sq = sq & ", m.MOV_FECHA "
        sq = sq & ", m.MOV_LOCAL "
        sq = sq & ", m.MOV_TERMINAL "
        sq = sq & ", trim(m.mov_local) || '-' || (select trim(l.vta_alias) from vta_" & Flg_Pais$ & "locales l where l.vta_cod_local =m.mov_local )  "
        sq = sq & ", m.VTA_CCODIGO_CEBE "
        If Flg_Pais$ = "FACO" Then
            sq = sq & ", m.Mov_Numtarjeta_Co "
            sq = sq & ", m.mov_numaprobacion_co "
            
        'Xintec 11-05-2020 MAPE,MPAM y SPOR
        ElseIf Flg_Pais$ = "PER" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR" Then
            sq = sq & ", m.Mov_Numtarjeta_pe "
            sq = sq & ", m.mov_numaprobacion_pe "
        End If
        sq = sq & ", m.mov_prefijo " '17
        sq = sq & ", m.mov_nombre_ach " '18
        sq = sq & ", m.mov_calle " '19
        sq = sq & ", m.mov_pobl " '20
        sq = sq & ", m.mov_email " '21
        sq = sq & ", trim(m.mov_id_banco) " '22
        sq = sq & ", trim(m.mov_cta_bco) " '23
        sq = sq & ", m.mov_rut " '24
        sq = sq & ", trim(m.mov_clave_banco) " '25
        sq = sq & ", trim(m.MOV_TIPO_NIF) " '26
        sq = sq & ", trim(m.MOV_REGION) " '27
        'xintec-nruz 16-12-2026 FCDVT-66: Control Bancos del Giro ACH de Colombia (campo 28; Perú usa 28 a 30 en su propia rama)
        If Flg_Pais$ = "FACO" Then
            sq = sq & ", trim(m.mov_control_bancos) " '28
        End If
        
        'Xintec 11-05-2020 MAPE,MPAM y SPOR
        If Flg_Pais$ = "PER" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR" Then
            sq = sq & ", m.mov_formapago " '28
            sq = sq & ", m.mov_numcuenta " '29
            sq = sq & ", m.mov_cci " '30
        End If
        
        sq = sq & " from   vta_" & Flg_Pais$ & "movdet m "
        sq = sq & " where  m.rowid = '" & Trim(sw_rowid) & "' "
           
    If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Or FormVariable.Name = VG_CuadraturaY And Trim(LabelY.Caption) <> "" Then
           sq = sq & "and    m.mov_cierrey = " & Trim(LabelY.Caption) & " "
    End If
Else
        sq = "select m.mov_numnc "        '  tipo_cert"
        sq = sq & ", m.mov_secuencia "    ' folio  / secuencia
        sq = sq & ", m.mov_numero  "      ' codigo / local_txs
        sq = sq & ", m.mov_rol "          ' seguro / terminal txs
        sq = sq & ", m.mov_monto  "       '  monto
        sq = sq & ", m.mov_fechavenchq     as fecha_txs "
        sq = sq & ", nvl(m.MOV_REGUL,'N') as MOV_REGUL  "
        sq = sq & ", nvl(m.mov_nombre,' ') as descripcion "
        sq = sq & ", m.MOV_NTARJ          as folio"
        sq = sq & ", m.rowid "
        sq = sq & ", m.MOV_FECHA "
        sq = sq & ", m.MOV_LOCAL "
        sq = sq & ", m.MOV_TERMINAL "
        sq = sq & ", trim(m.mov_local) || '-' || (select trim(l.vta_alias) from vta_" & Flg_Pais$ & "locales l where l.vta_cod_local =m.mov_local )  "
        sq = sq & " from   vta_" & Flg_Pais$ & "movdet m "
        sq = sq & " where  m.rowid = '" & Trim(sw_rowid) & "' "
    
    If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Or FormVariable.Name = VG_CuadraturaY And Trim(LabelY.Caption) <> "" Then
           sq = sq & "and    m.mov_cierrey = " & Trim(LabelY.Caption) & " "
    End If

End If


On Error GoTo oraerror
   Call ConsultaCartaAviso.Open(sq)
   totfil = ConsultaCartaAviso.RecordCount
 
   For i = 1 To totfil
   
          'Xintec 11-05-2020 MAPE,MPAM y SPOR
          If Flg_Pais$ = "PER" Or _
          (Flg_Pais$ = "HTPE" And PAIS$ = "HTPE") Or _
          (Flg_Pais$ = "HTPE" And PAIS$ = "HTOR") Or _
          (Flg_Pais$ = "FAOR" And PAIS$ = "FAOR") Or _
          (Flg_Pais$ = "FAOR" And PAIS$ = "FAIQ") Or _
          (Flg_Pais$ = "MAPE") Or (Flg_Pais$ = "MPAM") Or (Flg_Pais$ = "SPOR") Then
          
            If (ConsultaCartaAviso.Fields(0).Value = "7001" Or ConsultaCartaAviso.Fields(0).Value = "7002" Or ConsultaCartaAviso.Fields(0).Value = "71") Then
              'XINTEC CCG SE MODIFICARAN LAS NUEVAS APERTURAS
              If ConsultaCartaAviso.Fields(0).Value = "71" Then
              
                Call Combo_3y4_71_PER
                Combo4.ListIndex = 0
                Combo3.ListIndex = Combo4.ListIndex
                
              
                Combo3.Text = ConsultaCartaAviso.Fields(0).Value
                Combo4.ListIndex = Combo3.ListIndex
                Combo2.Text = "71"
                Combo1.ListIndex = Combo2.ListIndex
              Else
                Combo3.Text = ConsultaCartaAviso.Fields(0).Value
                Combo4.ListIndex = Combo3.ListIndex
                Combo2.Text = "2"
                Combo1.ListIndex = Combo2.ListIndex
              End If
              
            Else
              'XINTEC CCG SE MANTEDRIAN LOS REGISTROS DE CERTIFICADOS CREADOS ANTERIOR A LAS APERTURAS
              Combo2.Text = ConsultaCartaAviso.Fields(0).Value
              Combo1.ListIndex = Combo2.ListIndex
            End If
          Else
              Combo2.Text = ConsultaCartaAviso.Fields(0).Value
              Combo1.ListIndex = Combo2.ListIndex
          End If
            
          
          DTP_fecha_txs = ConsultaCartaAviso.Fields(5).Value
          Text_local = ConsultaCartaAviso.Fields(2).Value
          Text_terminal = ConsultaCartaAviso.Fields(3).Value
          Text_secuencia = ConsultaCartaAviso.Fields(1).Value
          If Combo2.Text = "5" Or Combo2.Text = "10" Or Combo2.Text = "11" Then
             Text_secuencia_LostFocus
          End If
          'xintec 18-07-2019 srf 160998
          If Combo2.Text = "4" Or Combo2.Text = "10" Or Combo2.Text = "11" Or Combo2.Text = "18" Or Combo2.Text = "19" Or Combo2.Text = "20" Or Combo2.Text = "21" Then
             Combo3.Text = ConsultaCartaAviso.Fields(2).Value
              Combo4.ListIndex = Combo3.ListIndex
          End If
          Text_monto_total = Format(CDbl(ConsultaCartaAviso.Fields(4).Value), gFormat)
          
          Text_descri = ConsultaCartaAviso.Fields(7).Value
          Text_folio = ConsultaCartaAviso.Fields(8).Value
           If Combo2.Text = "11" Then
          Text_local = ConsultaCartaAviso.Fields(7).Value
          End If
          Label9.Caption = Trim(ConsultaCartaAviso.Fields(10).Value)  ' fecha
          Label8.Caption = Trim(ConsultaCartaAviso.Fields(13).Value)  'local
          Label7.Caption = Trim(ConsultaCartaAviso.Fields(12).Value)  ' terminal
          flg_comp_ok$ = IIf(ConsultaCartaAviso.Fields(6).Value = "S", 1, 0)
          If Combo2.Text = "4" Or Combo2.Text = "10" Or Combo2.Text = "11" Then
             Combo3.Text = ConsultaCartaAviso.Fields(2).Value
             Combo4.ListIndex = Combo3.ListIndex
          End If
          'CCG CARTA
          'Xintec 11-05-2020 MAPE,MPAM y SPOR
        If (Flg_Pais$ = "FACO" Or _
            Flg_Pais$ = "PER" Or _
            Flg_Pais$ = "HTPE" Or _
            Flg_Pais$ = "FAOR" Or _
            Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR") Then
             If Combo2.Text = "53" Or Combo2.Text = "61" Then
              Combo3.Text = ConsultaCartaAviso.Fields(14).Value
              Combo4.ListIndex = Combo3.ListIndex
             End If
        End If
        
        'Xintec 11-05-2020 MAPE,MPAM y SPOR
        If (Flg_Pais$ = "FACO" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR") Then
             If Combo2.Text = "56" Or Combo2.Text = "66" Or Combo2.Text = "67" Or Combo2.Text = "68" Or Combo2.Text = "69" Or Combo2.Text = "70" Then
                NUM_TARJETA.Text = ConsultaCartaAviso.Fields(15).Value
                NUM_APROBACION.Text = ConsultaCartaAviso.Fields(16).Value
                Text_terminal.Text = ConsultaCartaAviso.Fields(15).Value
                Text_secuencia.Text = ConsultaCartaAviso.Fields(16).Value
             End If
             If Combo2.Text = "71" Then
                Combo5.Text = ConsultaCartaAviso.Fields(17).Value
                Text_nombre_co.Text = ConsultaCartaAviso.Fields(18).Value
                Text_calle_co.Text = ConsultaCartaAviso.Fields(19).Value
                Text_poblacion_co.Text = ConsultaCartaAviso.Fields(20).Value
                Text_email_co.Text = ConsultaCartaAviso.Fields(21).Value
                'Combo6.Text = ConsultaCartaAviso.Fields(22).Value
                'Combo12.Text = ConsultaCartaAviso.Fields(23).Value
                'xintec-nruz 15-12-2026 FCDVT-64: "" & evita el error 94 si mov_cta_bco viene nulo; con Style 0 se carga aunque la cuenta no esté en la lista (antes error 383)
                'Combo12.Text = ConsultaCartaAviso.Fields(23).Value
                Combo12.Text = "" & ConsultaCartaAviso.Fields(23).Value
                Text_rut_co.Text = ConsultaCartaAviso.Fields(24).Value
                prueba = ConsultaCartaAviso.Fields(25).Value
                
                V_texto7 = ConsultaCartaAviso.Fields(25).Value
                
                If V_texto7 = "09" Then
                    Call Combo_6_Scotiabank
                    Combo6.ListIndex = 0
                    Combo7.ListIndex = Combo6.ListIndex
                End If
                
                
                Combo7.Text = V_texto7
                Combo6.ListIndex = Combo7.ListIndex
                
                Combo9.Text = ConsultaCartaAviso.Fields(26).Value
                Combo8.ListIndex = Combo9.ListIndex
                
                If (Flg_Pais$ = "FACO") Then
                    'xintec-nruz 16-12-2026 FCDVT-66: deja elegido el Control Bancos grabado (vacío si el registro es anterior y Grabar lo pide)
                    Call SelCtrlBancos("" & ConsultaCartaAviso.Fields(28).Value)
                    Combo11.Text = ConsultaCartaAviso.Fields(27).Value
                    Combo10.ListIndex = Combo11.ListIndex
                End If
                
                'Xintec 11-05-2020 MAPE,MPAM y SPOR
                If (Flg_Pais$ = "PER" Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "HTPE" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR") Then
                    Combo14.Text = ConsultaCartaAviso.Fields(28).Value
                    Combo13.ListIndex = Combo14.ListIndex
                    
                    Text_numcta.Text = ConsultaCartaAviso.Fields(29).Value
                                       
                    Combo15.Text = ConsultaCartaAviso.Fields(30).Value
                   
                End If
                
             End If
        End If

      ConsultaCartaAviso.MoveNext
   Next i
   Set ConsultaCartaAviso.ActiveConnection = Nothing

   Exit Function
oraerror:
End Function
 
 
 


















 

Private Sub Label2_Click()

End Sub

Private Sub Text_calle_co_KeyPress(KeyAscii As Integer)
If Not ((KeyAscii >= 48 And KeyAscii <= 57) _
Or (KeyAscii >= 64 And KeyAscii <= 90) _
Or (KeyAscii >= 97 And KeyAscii <= 122) _
Or (KeyAscii >= 160 And KeyAscii <= 165) _
Or (KeyAscii >= 181 And KeyAscii <= 144) _
Or (KeyAscii = 8) _
Or (KeyAscii = 214) _
Or (KeyAscii = 224) _
Or (KeyAscii = 233) _
Or (KeyAscii = 32)) Then
KeyAscii = 0
End If
'MsgBox KeyAscii
End Sub

Private Sub Text_descri_KeyPress(KeyAscii As Integer)
If Not ((KeyAscii >= 48 And KeyAscii <= 57) _
Or (KeyAscii >= 64 And KeyAscii <= 90) _
Or (KeyAscii >= 97 And KeyAscii <= 122) _
Or (KeyAscii >= 160 And KeyAscii <= 165) _
Or (KeyAscii >= 181 And KeyAscii <= 144) _
Or (KeyAscii = 8) _
Or (KeyAscii = 47) _
Or (KeyAscii = 46) _
Or (KeyAscii = 45) _
Or (KeyAscii = 95) _
Or (KeyAscii = 150) _
Or (KeyAscii = 151) _
Or (KeyAscii = 214) _
Or (KeyAscii = 224) _
Or (KeyAscii = 233) _
Or (KeyAscii = 32)) Then
KeyAscii = 0
End If
End Sub

Private Sub Text_email_co_KeyPress(KeyAscii As Integer)
If Not ((KeyAscii >= 48 And KeyAscii <= 57) _
Or (KeyAscii >= 64 And KeyAscii <= 90) _
Or (KeyAscii >= 97 And KeyAscii <= 122) _
Or (KeyAscii >= 160 And KeyAscii <= 165) _
Or (KeyAscii >= 181 And KeyAscii <= 144) _
Or (KeyAscii = 8) _
Or (KeyAscii = 47) _
Or (KeyAscii = 46) _
Or (KeyAscii = 45) _
Or (KeyAscii = 95) _
Or (KeyAscii = 150) _
Or (KeyAscii = 151) _
Or (KeyAscii = 214) _
Or (KeyAscii = 224) _
Or (KeyAscii = 233) _
Or (KeyAscii = 32)) Then
KeyAscii = 0
End If
End Sub

Private Sub Text_folio_Change()
Call ValidaLargoDecimales(Text_terminal, 0)
End Sub


Private Sub Text_folio_KeyPress(KeyAscii As Integer)
If KeyAscii = 45 Then KeyAscii = 0
 KeyAscii = ValidaIngresoNumrosDecimales(Text_terminal, KeyAscii)
End Sub


Private Sub Text_local_Change()

   Call ValidaLargoDecimales(Text_local, 0)
 
End Sub


Private Sub Text_local_KeyPress(KeyAscii As Integer)
If KeyAscii = 45 Then KeyAscii = 0
    
        KeyAscii = ValidaIngresoNumrosDecimales(Text_local, KeyAscii)
    
End Sub


Private Sub Text_monto_total_Change()
'CCG XINTEC
'Xintec 11-05-2020 MAPE,MPAM y SPOR
If (((Flg_Pais$ = "FACO") Or (Flg_Pais$ = "PER") Or _
     (Flg_Pais$ = "HTPE" And PAIS$ = "HTPE") Or _
     (Flg_Pais$ = "HTPE" And PAIS$ = "HTOR") Or _
     (Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR")) And _
     ((Combo2.Text = "51") Or (Combo2.Text = "59") Or (Combo2.Text = "52") Or _
     (Combo2.Text = "54") Or (Combo2.Text = "62") Or (Combo2.Text = "66") Or _
     (Combo2.Text = "67") Or (Combo2.Text = "68") Or (Combo2.Text = "69") Or _
     (Combo2.Text = "70") Or (Combo2.Text = "71") Or (Combo2.Text = "58"))) Then
    If (Trim(Text_monto_total.Text) <> "") Then
     If (Combo2.Text <> "5" And Combo2.Text <> "6" And Combo2.Text <> "8" And Combo2.Text <> "59" And Combo2.Text <> "63" And Combo2.Text <> "64") Then
        If Combo2.Text = "10" And Combo3.Text = "2" Then
            'If CDbl(Trim(Text_monto_total.Text)) < 0 Then
                'Text_monto_total.Text = CDbl(Trim(Text_monto_total.Text))
            'End If
        Else
           'If CDbl(Trim(Text_monto_total.Text)) > 0 Then
               'Text_monto_total.Text = CDbl(Trim(Text_monto_total.Text))
           'End If
        End If
     
     '********
     Else
        If (Combo2.Text = "59") Then
           If Combo2.Text = "10" And Combo3.Text = "2" Then
               If CDbl(Trim(Text_monto_total.Text)) < 0 Then
                   Text_monto_total.Text = CDbl(Trim(Text_monto_total.Text)) * -1
               End If
           Else
              If Text_monto_total.Text = "-" Then
                  Text_monto_total.Text = ""
              End If
              On Error GoTo oraerror
              If CDbl(Trim(Text_monto_total.Text)) > 0 Then
                  Text_monto_total.Text = CDbl(Trim(Text_monto_total.Text)) * -1
              End If
oraerror:
SystemMsg = Err.Number & " " & Err.Description
'Text_monto_total.Text = ""
Exit Sub

           End If
        End If
     '********
     End If
    End If
Else
    If (Trim(Text_monto_total.Text) <> "" And Trim(Text_monto_total.Text) <> "-") Then
     If (Combo2.Text <> "5" And Combo2.Text <> "6" And Combo2.Text <> "8" And Combo2.Text <> "59" And Combo2.Text <> "63" And Combo2.Text <> "64") Then
        If Combo2.Text = "10" And Combo3.Text = "2" Then
            If CDbl(Trim(Text_monto_total.Text)) < 0 Then
                Text_monto_total.Text = CDbl(Trim(Text_monto_total.Text)) * -1
            End If
        Else
            'xintec srf 160998
            If ((Flg_Pais$ = "") And (Combo2.Text = "18" Or Combo2.Text = "19" Or Combo2.Text = "20" Or Combo2.Text = "21")) Then
                 Text_monto_total.Text = CDbl(Trim(Text_monto_total.Text))
            Else
                
                'Xintec 11-05-2020 MAPE,MPAM y SPOR
                If (Flg_Pais$ <> "HTPE" And Flg_Pais$ <> "FAOR" And Flg_Pais$ <> "FAIQ" And Flg_Pais$ <> "MAPE" And Flg_Pais$ <> "MPAM" And Flg_Pais$ <> "SPOR" And Flg_Pais$ <> "PER") Then
                   If CDbl(Trim(Text_monto_total.Text)) > 0 Then
                       Text_monto_total.Text = CDbl(Trim(Text_monto_total.Text)) * -1
                   End If
                End If
            End If
        End If
     End If
    End If
End If
Call ValidaLargoDecimales(Text_monto_total, Val(gDecimal))
End Sub

Private Sub Text_monto_total_GotFocus()
Dim posicion

    'xintec srf 160998
    If ((Flg_Pais$ = "") And (Combo2.Text = "18" Or Combo2.Text = "19" Or Combo2.Text = "20" Or Combo2.Text = "21")) Then
        Text_monto_total.Text = Text_monto_total.Text
        Else
            posicion = InStr(1, Text_monto_total.Text, "-")
            'CCG XINTEC posicion
            
            Dim i As Integer, num As Integer
            Dim Cadena As String, caracter As String
        
            Cadena = Text_monto_total.Text
            caracter = "-"
            
            For i = 1 To Len(Cadena)
            If Mid(Cadena, i, 1) = caracter Then
                num = num + 1
            End If
            Next

    End If
    
    If posicion > 1 Then
        MsgBox "el caracter (-) solo puede ir al inicio nunca despues", vbCritical + vbDefaultButton1, Me.Caption
    Else
       If num > 1 Then
           MsgBox "los valores ingresados no son validos en el campo (monto)", vbCritical + vbDefaultButton1, Me.Caption
       Else
           Text_monto_total.Text = Format(Text_monto_total, "#################")
       End If
    End If
End Sub

Private Sub Text_monto_total_KeyPress(KeyAscii As Integer)
'If KeyAscii = 45 Then KeyAscii = 0
'CCG XINTEC
If ((Flg_Pais$ = "FACO") And ((Combo2.Text = "51") Or (Combo2.Text = "54") Or (Combo2.Text = "62") Or (Combo2.Text = "52") Or (Combo2.Text = "66") Or (Combo2.Text = "67") Or (Combo2.Text = "68") Or (Combo2.Text = "69") Or (Combo2.Text = "70") Or (Combo2.Text = "71") Or (Combo2.Text = "58"))) Then
    If ((Combo2.Text = "6") And (KeyAscii = 45 Or KeyAscii = 43)) Then
      KeyAscii = 0
      Exit Sub
    End If
    If ((Combo2.Text = "59" Or Combo2.Text = "63" Or Combo2.Text = "64") And (KeyAscii = 45 Or KeyAscii = 43)) Then
        'If (KeyAscii = 45 Or KeyAscii = 43) Then KeyAscii = 0
    Else
        'If (KeyAscii = 45 Or KeyAscii = 43) Then KeyAscii = 0
    End If
Else
    If ((Combo2.Text = "6") And KeyAscii = 45) Then
      KeyAscii = 0
      Exit Sub
    End If
   'app justo cbr
    If ((Combo2.Text = "59" Or Combo2.Text = "63" Or Combo2.Text = "64" Or Combo2.Text = "20") And KeyAscii = 45) Then
         
    Else
        'Xintec 11-05-2020 MAPE,MPAM y SPOR
        If (Flg_Pais$ <> "HTPE" And Flg_Pais$ <> "FAIQ" And Flg_Pais$ <> "FAOR" And Flg_Pais$ <> "MAPE" And Flg_Pais$ <> "MPAM" And Flg_Pais$ <> "SPOR" And Flg_Pais$ <> "PER") Then
           If KeyAscii = 45 Then KeyAscii = 0
        End If
    End If
End If

 KeyAscii = ValidaIngresoNumrosDecimales(Text_monto_total, KeyAscii)
 
End Sub




Private Sub Text_monto_total_LostFocus()

If Trim(Text_monto_total.Text) <> "" Then  '1
 
'
'    If CDbl(Trim(Text_monto_total.Text)) > 0 Then
'       Text_monto_total.Text = CDbl(Trim(Text_monto_total.Text)) * -1
'   End If

'CCG XINTEC ERROR
Dim posicion
Dim i As Integer, num As Integer
    Dim Cadena As String, caracter As String

    Cadena = Text_monto_total.Text
    caracter = "-"
    
    For i = 1 To Len(Cadena)
    If Mid(Cadena, i, 1) = caracter Then
        num = num + 1
    End If
    Next
    
'Xintec 11-05-2020 MAPE,MPAM y SPOR
If (((Flg_Pais$ = "FACO") Or (Flg_Pais$ = "PER") Or (Flg_Pais$ = "FAOR") Or (Flg_Pais$ = "HTPE") Or (Flg_Pais$ = "MAPE") Or (Flg_Pais$ = "MPAM") Or (Flg_Pais$ = "SPOR")) And ((Combo2.Text = "51") Or (Combo2.Text = "59") Or (Combo2.Text = "54") Or (Combo2.Text = "62") Or (Combo2.Text = "52") Or (Combo2.Text = "66") Or (Combo2.Text = "67") Or (Combo2.Text = "68") Or (Combo2.Text = "69") Or (Combo2.Text = "70") Or (Combo2.Text = "71") Or (Combo2.Text = "58"))) Then '2

    posicion = InStr(1, Text_monto_total.Text, "-")
    If posicion > 1 Then '3
        MsgBox "el caracter (-) solo puede ir al inicio nunca despues", vbCritical + vbDefaultButton1, Me.Caption
        Text_monto_total.Text = ""
    Else
      If num > 1 Then
        MsgBox "line de texto invalida : " & Cadena, vbCritical + vbDefaultButton1, Me.Caption
      Else
        If (Combo2.Text <> "5" And Combo2.Text <> "6" And Combo2.Text <> "59" And Combo2.Text <> "63" And Combo2.Text <> "64") Then
           If Combo2.Text = "10" And Combo3.Text = "2" Then
               If CDbl(Trim(Text_monto_total.Text)) < 0 Then
                   Text_monto_total.Text = CDbl(Trim(Text_monto_total.Text))
               End If
           Else
               If CDbl(Trim(Text_monto_total.Text)) > 0 Then
                   Text_monto_total.Text = CDbl(Trim(Text_monto_total.Text))
               End If
            
           End If
           '************
        Else
            If (Combo2.Text = "59") Then
                If Combo2.Text = "10" And Combo3.Text = "2" Then
                    If CDbl(Trim(Text_monto_total.Text)) < 0 Then
                        Text_monto_total.Text = CDbl(Trim(Text_monto_total.Text)) * -1
                    End If
                Else
                    If Text_monto_total.Text = "-" Then
                        Text_monto_total.Text = ""
                    End If
                   ' If CDbl(Trim(Text_monto_total.Text)) > 0 Then
                   '     Text_monto_total.Text = CDbl(Trim(Text_monto_total.Text)) * -1
                   ' End If
              On Error GoTo oraerror
              'xintec srf 160998
              If ((Flg_Pais$ = "") And (Combo2.Text = "18" Or Combo2.Text = "19" Or Combo2.Text = "20" Or Combo2.Text = "21")) Then
                 Text_monto_total.Text = CDbl(Trim(Text_monto_total.Text))
              Else
                  'xintec srf 160998
                  If ((Flg_Pais$ = "") And (Combo2.Text = "18" Or Combo2.Text = "19" Or Combo2.Text = "20" Or Combo2.Text = "21")) Then
                    Text_monto_total.Text = CDbl(Trim(Text_monto_total.Text))
                  Else
                    If CDbl(Trim(Text_monto_total.Text)) > 0 Then
                        Text_monto_total.Text = CDbl(Trim(Text_monto_total.Text)) * -1
                    End If
                  End If
              End If
oraerror:
'Text_monto_total.Text = ""

Exit Sub
                End If
            End If
           '************
        End If
      End If
     End If
Else
    If (Combo2.Text <> "5" And Combo2.Text <> "6" And Combo2.Text <> "59" And Combo2.Text <> "63" And Combo2.Text <> "64") Then
       If Combo2.Text = "10" And Combo3.Text = "2" Then
           If CDbl(Trim(Text_monto_total.Text)) < 0 Then
               Text_monto_total.Text = CDbl(Trim(Text_monto_total.Text)) * -1
           End If
       Else
            If Text_monto_total.Text = "-" Then
             Text_monto_total.Text = ""
            End If
            'xintec srf
            If ((Flg_Pais$ = "") And (Combo2.Text = "18" Or Combo2.Text = "19" Or Combo2.Text = "20" Or Combo2.Text = "21")) Then
                 Text_monto_total.Text = CDbl(Trim(Text_monto_total.Text))
            Else
                'Xintec 11-05-2020 MAPE,MPAM y SPOR
                If (Flg_Pais$ <> "HTPE" And Flg_Pais$ <> "FAOR" And Flg_Pais$ <> "FAIQ" And Flg_Pais$ <> "MAPE" And Flg_Pais$ <> "MPAM" And Flg_Pais$ <> "SPOR" And Flg_Pais$ <> "PER") Then
                    If CDbl(Trim(Text_monto_total.Text)) > 0 Then
                        Text_monto_total.Text = CDbl(Trim(Text_monto_total.Text)) * -1
                    End If
                End If
            End If
            
           
      End If
    End If
End If




   Text_monto_total.Text = Format(Text_monto_total, gFormat)
   
   

End If


End Sub

 
 


 


 


 



Private Sub Text_nombre_co_KeyPress(KeyAscii As Integer)
If Not ((KeyAscii >= 48 And KeyAscii <= 57) _
Or (KeyAscii >= 64 And KeyAscii <= 90) _
Or (KeyAscii >= 97 And KeyAscii <= 122) _
Or (KeyAscii >= 160 And KeyAscii <= 165) _
Or (KeyAscii >= 181 And KeyAscii <= 144) _
Or (KeyAscii = 8) _
Or (KeyAscii = 214) _
Or (KeyAscii = 224) _
Or (KeyAscii = 233) _
Or (KeyAscii = 32)) Then
KeyAscii = 0
End If
End Sub

Private Sub Text_poblacion_co_KeyPress(KeyAscii As Integer)
If Not ((KeyAscii >= 48 And KeyAscii <= 57) _
Or (KeyAscii >= 64 And KeyAscii <= 90) _
Or (KeyAscii >= 97 And KeyAscii <= 122) _
Or (KeyAscii >= 160 And KeyAscii <= 165) _
Or (KeyAscii >= 181 And KeyAscii <= 144) _
Or (KeyAscii = 8) _
Or (KeyAscii = 214) _
Or (KeyAscii = 224) _
Or (KeyAscii = 233) _
Or (KeyAscii = 32)) Then
KeyAscii = 0
End If
End Sub

Private Sub Text_rut_co_KeyPress(KeyAscii As Integer)
If Not ((KeyAscii >= 48 And KeyAscii <= 57) _
Or (KeyAscii >= 64 And KeyAscii <= 90) _
Or (KeyAscii >= 97 And KeyAscii <= 122) _
Or (KeyAscii >= 160 And KeyAscii <= 165) _
Or (KeyAscii >= 181 And KeyAscii <= 144) _
Or (KeyAscii = 8) _
Or (KeyAscii = 214) _
Or (KeyAscii = 224) _
Or (KeyAscii = 233) _
Or (KeyAscii = 32)) Then
KeyAscii = 0
End If
End Sub

Private Sub Text_secuencia_Change()
Call ValidaLargoDecimales(Text_secuencia, 0)
End Sub

Private Sub Text_secuencia_KeyPress(KeyAscii As Integer)
If KeyAscii = 45 Then KeyAscii = 0
 KeyAscii = ValidaIngresoNumrosDecimales(Text_secuencia, KeyAscii)
End Sub


Private Sub Text_secuencia_LostFocus()
Dim monto_total As String
Dim Mensagge As String
 If Combo2.Text = "5" Or Combo2.Text = "10" Or Combo2.Text = "11" Then
        Label1.Visible = True
        Label1.Caption = ""
        Label1 = NombreVend(Text_secuencia.Text)
        Label1 = Replace(Label1, "'", " ")
        Label1 = Replace(Label1, "'", " ")
        If Label1 = "" Then
             MsgBox "No existe Vendedor Ingresado", vbCritical + vbDefaultButton1, Me.Caption
             Text_secuencia.Text = ""
              ' Text_secuencia.SetFocus
         
         End If
 ElseIf Combo2.Text = "7" Then
    Screen.MousePointer = 11
    If Not ValidaCartaAvisoxx(DTP_fecha_txs, Text_local, Text_terminal, Text_secuencia, 55, monto_total, 5) Then
       MsgBox "No existe transacción Ingresada", vbCritical + vbDefaultButton1, Me.Caption
       If Text_monto_total.Enabled = False Then
          Text_monto_total.Enabled = True
       End If
       Text_secuencia.Text = ""
       Screen.MousePointer = 0
       Text_monto_total.Text = ""
       Text_monto_total.Enabled = False
     '  Text_secuencia.SetFocus
    Else
       If Text_monto_total.Enabled = False Then
          Text_monto_total.Enabled = True
       End If
       Text_monto_total.Text = monto_total
       Text_monto_total.Enabled = False
       Mensagge = ""
       Mensagge = ExisteMovCartaAvisoxx(DTP_fecha_txs, Text_local.Text, Text_terminal.Text, Text_secuencia.Text, Trim(Combo2.Text), 0)
       If Mensagge <> "" Then
        Screen.MousePointer = 0
           MsgBox Mensagge, vbCritical + vbDefaultButton1, Me.Caption
           Text_monto_total.Text = ""
           
           Exit Sub
       End If
    End If
    Screen.MousePointer = 0
 
 End If
 
 
End Sub


Private Function NombreVend(ByVal uNombreVend As String) As String
Set Consulta = CreateObject("ADODB.Recordset")
With Consulta
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
   NombreVend = ""

       sq = " select  a_apepaterno " & _
           " ,      a_apematerno " & _
           " ,      a_nombres     " & _
           " ,      c_rutpersona " & _
           " ,      a_dvpersona  " & _
           " from   vis_adm_personas   " & _
           " WHERE    C_CODPAIS =  '" & VG_COD_PAIS & "'"
        '   " AND   C_ROLEMPLEAD  = " & uNombreVend & " "
        If Flg_Pais$ = "SFCL" Then
          sq = sq + " and    c_rutpersona  = " & uNombreVend & " "
       Else
          sq = sq + " and   C_ROLEMPLEAD   = " & uNombreVend & " "
       End If
           
       If VG_COD_PAIS = "CO" Then
          sq = sq + "  and  c_codempresa in (    "
          sq = sq + " select to_number(nvl(trim(p.vta_xglosa) ,0) )"
          sq = sq + " from vta_" & Flg_Pais$ & "param p"
          sq = sq + " Where p.vta_ccodtipo = 515"
          sq = sq + " and p.vta_ccodigo <> 0  ) "
       End If
    If Not (PERFILUSER = PERFIL_USER_ONCE Or PERFILUSER = PERFIL_USER_DIEZ Or PERFILUSER = PERFIL_USER_OCHO Or PERFILUSER = PERFIL_USER_NEWADMIN) Then
           
            
            If VG_COD_PAIS = "CL" Then
             sq = sq + "  and  ( not ( a_nomcargo   like  '%' || (select t.vta_xglosa from vta_" & Flg_Pais$ & "param t     Where t.vta_ccodtipo = 500     and t.vta_ccodigo=1) || '%' ) "
             sq = sq + "  and   not ( a_nomcargo   like  '%' || (select t.vta_xglosa from vta_" & Flg_Pais$ & "param t     Where t.vta_ccodtipo = 500     and t.vta_ccodigo=2) || '%' ) "
             sq = sq + "  and   not ( a_nomcargo   like  '%' || (select t.vta_xglosa from vta_" & Flg_Pais$ & "param t     Where t.vta_ccodtipo = 500     and t.vta_ccodigo=3) || '%' ) "
             sq = sq + "  and   not ( a_nomcargo   like  '%' || (select t.vta_xglosa from vta_" & Flg_Pais$ & "param t     Where t.vta_ccodtipo = 500     and t.vta_ccodigo=4) || '%' ) "
             sq = sq + "  and   not ( a_nomcargo   like  '%' || (select t.vta_xglosa from vta_" & Flg_Pais$ & "param t     Where t.vta_ccodtipo = 500     and t.vta_ccodigo=5) || '%' ) "
             sq = sq + "  and   not ( a_nomcargo   like  '%' || (select t.vta_xglosa from vta_" & Flg_Pais$ & "param t     Where t.vta_ccodtipo = 500     and t.vta_ccodigo=6) || '%' ) "
             sq = sq + "  and   not ( a_nomcargo   like  '%' || (select t.vta_xglosa from vta_" & Flg_Pais$ & "param t     Where t.vta_ccodtipo = 500     and t.vta_ccodigo=7) || '%' ) "
             sq = sq + "  and   not ( a_nomcargo   like  '%' || (select t.vta_xglosa from vta_" & Flg_Pais$ & "param t     Where t.vta_ccodtipo = 500     and t.vta_ccodigo=8) || '%' ) "
             sq = sq + "  and   not ( a_nomcargo   like  '%' || (select t.vta_xglosa from vta_" & Flg_Pais$ & "param t     Where t.vta_ccodtipo = 500     and t.vta_ccodigo=9) || '%' ) "
             sq = sq + "  and   not ( a_nomcargo   like  '%' || (select t.vta_xglosa from vta_" & Flg_Pais$ & "param t     Where t.vta_ccodtipo = 500     and t.vta_ccodigo=10) || '%' ) "
              sq = sq + " )              "
             
             
            '  sq = sq + " and (a_nomcargo like '%CAJ%' or  a_nomcargo like '%VEND%' ) and a_nomcargo not like '%TESOR%' "
            End If
  
    End If
  
  
  
  
   On Error GoTo oraerror
   Call Consulta.Open(sq)
   If Consulta.RecordCount <> 0 Then
      NombreVend = Trim(Consulta.Fields(0).Value) & " " & Trim(Consulta.Fields(1).Value) & " " & Trim(Consulta.Fields(2).Value)
      Text3.Text = Consulta.Fields(3).Value
      Text4.Text = Consulta.Fields(4).Value
   End If
   Set Consulta.ActiveConnection = Nothing
   Exit Function
oraerror:
End Function

Private Sub Text_secuencia_Validate(Cancel As Boolean)
'If Trim(Text_secuencia.Text) <> "" Then
''   If Trim(Combo2.Text) <> "" Then
''       If Trim(Combo2.Text) = "51" Or Trim(Combo2.Text) = "52" Or Trim(Combo2.Text) = "73" Or Trim(Combo2.Text) = "89" Then
''          FuncValidacion
''       End If
''   End If
'End If
End Sub

Private Sub Text_terminal_Change()
If Label_seguro.Caption <> "Rut" Then
     Call ValidaLargoDecimales(Text_terminal, 0)
End If
End Sub


Private Sub Text_terminal_KeyPress(KeyAscii As Integer)
If KeyAscii = 45 Then KeyAscii = 0
If Label_seguro.Caption <> "Rut" Then
 KeyAscii = ValidaIngresoNumrosDecimales(Text_terminal, KeyAscii)
End If
End Sub


 


 


 


 


 


 


Private Sub Text1_Change()

End Sub

Private Sub Text2_Change()

End Sub
