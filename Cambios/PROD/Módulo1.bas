Attribute VB_Name = "Módulo1"

' Objetos para conectarme Login/Password

'*** OBJETOS CONECCION ADO **********
Global Ado_Conn As ADODB.Connection
Global Ado_Comm As ADODB.Command
Global Consulta As New ADODB.Recordset
Global mAdoUPD As New ADODB.Recordset
'*************************************

' Objetos para los Querys
Global OraSession  As Object
Global OraDatabase As Object
'Global Consulta As Object
'Global Consulta As Object
'------------------------------------
Global Gnumdoc As Variant


'*** OBJETOS CONECCION ADO **********
Global Ado_Conn_apps As ADODB.Connection
Global Ado_Comm_apps As ADODB.Command
Global Consulta_apps As New ADODB.Recordset
Global mAdoUPD_apps As New ADODB.Recordset
'*************************************
Type registro_usuario
   estado As String
   p_rut  As String
   DUM_NOMBRE As String
   C_CODEMPRESA As String
   A_RAZSOCIAL As String
   A_NOMEMPRESA As String
   C_CODCARGO As String
   A_NOMCARGO As String
   C_CODORIGEN As String
   A_ORIGEN As String
   C_CODPAIS As String
   C_TIPODOCU As String
   A_NUMDOCU As String
   A_NUMDV As String
   C_NUMUSER As String
   UCU_DETALLE_EMAIL As String
   p_clave As String
End Type


Global VG_registro_usuario As registro_usuario

'--------- habilitacion de botones de compensaciones fmt
Global Const BtnVendedorCajero = 401
Global Const BtnCartaAvisoTienda = 402
Global Const BtnCartaAvisoCentral = 403
Global Const BtnDifNoImputable = 404
Global Const BtnDifPrestadora = 405
Global Const BtnDevolucionCheque = 406
Global Const BtnCertifRegalo = 407
Global Const BtnSobresNoEnviado = 408
Global Const BtnBilletesFalsos = 409
Global Const BtnNCPublicidad = 410
Global Const BtnDotaciones = 411
Global Const InfConsultaCuadratura = 1516
Global Const BtnDotacionentreterm = 412
Global Const BtnAdminVenta = 413
Global Const BtnAtesoramientoFF = 414
Global Const BtnDevdeIntereses = 415
Global Const BtnRegalosPromo = 416
Global Const GEfectivo = "1"
Global Const GTarjInterna = "2"
Global Const GtarjExterna = "3"
Global Const Gcheque = "4"
Global Const GGift = "5"
Global Const GContadoCheque_CCE = "6"
Global Const GFactXCobrar = "7"
Global Const GConvenio = "8"
Global Const GSif = "9"
Global Const GTarjDevolEvento = "10"
Global Const GTarjSodimac = "11"
Global Const GValeCredit_CanjeMercad = "12"
Global Const Gnotacredito = "13"
Global Const GBonoCMR = "14"
Global Const GTicket = "15"
Global Const GValeAlimento = "16"

Global Const GIdPc = 972725

Global GOrigenTBK As Boolean
Global GOrigenNC As Boolean
Global GTesActiva As Boolean

' Objetos para los Querys
Global OraSession_apps  As Object
Global OraDatabase_apps As Object
'Global Consulta As Object
'Global Consulta As Object

Global SystemMsg As String
Global VG_TARJETATICKET As String
Global VG_MONEDA As String
Global VG_IDREGISTRO As String
Global VG_montoreal As String

Global VG_TESOR As String
Global VG_LecturaTabla As String
Global FormVariable As Object
Global FormVar As Object
Global montoDistribuido As String
'Connection Information
Global UserName$
Global Flg_Pais$
Global Flg_Frm_34$
Global Password$
Global DatabaseName$
Global Connect$
Global SobreNE$
Global SobreMOD$
Global flg_comp_ok$
Global flg_haycambios$
Global Flg_Frm_56
Global GB_validador_inicio As String
Global GB_validador_grabar As String
Global GB_limitesDeDias As String
Global VG_Nom_Pc As String

' Show parameters
'constantes
Global VARFECHAPROSEGUR As String
Global Const MODAL = 1
Global Const MODALES = 0
Global Const EUROS = "304"   ' "233"  '
Global Const DOLAR = "305"     '"262"
Global Const DOLARCOMP = "302"     '"262"
Global Const DOLARVEND = "303"     '"262"
Global Const REAL = "36"
Global Const PESOARG = "12"     '"262"
Global Const PESOUY = "264"
Global Const CTARJ = "TARJ"
Global Const CTICKET = "TICKET"
Global Const CCMR = "CMR"
Global Const VG_PantaForm3 = "Form3"
Global Const VG_PantaForm3Y = "Form3Y"
Global Const VG_CuadraturaY = "Form104"

' Otras Constantes
Global Const MAXLOCALES = 60
Global Const K_DEL = 46
Global Const K_INS = 45
Global Const K_F12 = 123
Global Const K_UP = 38
Global Const K_DOWN = 40
Global Const K_LEFT = 37
Global Const K_RIGHT = 39
Global Const K_ENTER = 13
Global Const gFAIL = -2
Global Const gCANCEL = -1
Global Const gOK = 1

' Arreglos y variables de trabajo comunes
' Global Const PERFIL_USER_CSLTA_GRP = 4

Global LOGINUSER As String
Global PERFILUSER As String
Global Const PERFIL_USER_LOCAL = 0
Global Const PERFIL_USER_GRP = 1
Global Const PERFIL_USER_CSLTA_LOCAL = 3
Global Const PERFIL_JEFEUSER_LOCAL = 4
Global Const PERFIL_JEFEUSER_GRP = 5
'Global Const PERFIL_USER_CSLTA_LOCAL = 3
' Global Const PERFIL_USER_CSLTA_GRP = 4
Global Const PERFIL_USER_TDO = 6
Global Const PERFIL_USER_SIETE = 7
Global Const PERFIL_USER_OCHO = 8
Global Const PERFIL_USER_ADM = 9
Global Const PERFIL_USER_DIEZ = 10
Global Const PERFIL_USER_ONCE = 11
 
Global Const PERFIL_USER_NEWADMIN = 12
Global Const PERFIL_USER_COCILIA = 13
Global Const PERFIL_USER_CTRCAJACENTRAL = -14
Global Const PERFIL_USER_CTRPREVLOCAL = -15
Global LOCALUSER As Integer
Global GRUPOUSER As Integer
Global PAIS$
'6   9   Administrador   F8
'3   6   Perfil  de consulta F8
'7   10  Super Administrador F8
'4   7   Tesoreria Analista  F8
'5   8   Tesoreria Central   F8
'2   1   Tesoreria Grupal    F8
'8   0   Tesoreria Local F8
'1   11  Tesorero Administrador  F8
'Global VG_CIERREY As String

Global SwInicio As String
Global swform3 As String
Global swActiva As String
Global FechaActual As Date
Global LocalActual As String
Global TermActual As String
Global PeriodoActual As String
Global FechaHasta As Date
Global Const FechaLimiteCheque = "01-11-2008"
Global Const Gversion = "3.4.9"   'xintec-nruz 23-11-2026 FCDVT-1: carga masiva de Z Chile (se mantiene 3.4.9; subir a 3.4.10 + vta_ultversion de todos los paises al desplegar)
' "3.4.9" '  "3.1.1" '  "3.4.9" ' "3.1.1" ' "3.4.9" '  "3.1.1" ' "3.1.1" ' "3.4.9" ' "3.1.1" ' "3.4.9" ' "3.4.7" ' "3.4.6" ' "3.1.1" ' ' "3.4.6" '  "3.4.6" '  '"3.4.0" '  "3.3.8" ' "3.1.1" '  "3.3.9" ' "3.1.1" ' "3.3.9" ' '"3.3.9" ' "3.3.8"    '"3.3.9" ' "3.3.8" '"3.3.9" ' "3.1.1" '"3.3.9" '"3.3.8" ' "3.3.9" ' "3.3.8" ' "3.1.1" ' "3.3.8" '"3.1.1" ' "3.3.8" '  "3.1.1" ' "3.3.8" ' "3.1.1" '"3.3.8" '"3.1.1" '  "3.3.8" ' "3.1.1"  '"3.3.8" ''   "3.1.1" ' "3.3.8" ' "3.1.1" '"3.3.8" ' "3.1.1" ' "3.3.7" ' "3.3.8" '  "3.3.8" ' "3.1.1" ' "3.3.8" '  "3.1.1" ' "3.3.8" ' "3.1.1" ' "3.3.8" '"3.1.1" '"3.3.8" ' "3.1.1" '"3.3.8" ' "3.1.1" '"3.3.8" '  "3.3.7" '"3.1.1" ' "3.3.7" '  "3.1.1" ' "3.3.7" ' "3.1.1" '"3.3.7" '"3.1.1" ' "3.3.7" '"3.1.1" ' "3.3.7" ' "3.1.1" '"3.3.7" '  "3.1.1" ' "3.3.7" '   "3.3.7" ' "3.1.1" ' "3.3.7" '"3.1.1" ' "3.3.7" '"3.1.1"  '"3.3.7" '"3.1.1"  '"3.3.7" ' "3.1.1" '"3.3.7" ' ' "3.1.1" '"3.3.6" '"3.1.1" '"3.3.6" ' "3.1.1" ' "3.3.6" ' "3.3.6" ' "3.1.1"' "3.3.6"  '"3.1.1" '"3.3.4"
'"3.1.1" ' "3.2.5" ' "3.1.1" '"3.2.4" ' "3.1.1" '"3.0.9"     '"3.1.1" '"3.2.4" ' "3.1.1" '"3.2.4" '"3.0.9"     ' "3.2.4" ' "3.0.9" '"3.1.1" '"3.2.3"  '"3.1.1" '"3.0.9" ' "3.1.1" ' "3.2.3" '"3.1.1" '"3.0.9" ' "3.1.1" '"3.0.9" ' "3.1.1" ' "3.0.9" '  "3.1.1" ' "3.2.3" ' "3.1.1" '"3.2.3" '"3.1.1" '"3.2.2" ' "3.1.1" '  "3.2.2" '"3.1.1" ' "3.2.2" '"3.1.1" '' "3.1.1" '"3.0.9" '"3.2.3" ' ''"3.2.1" '"3.1.1" '"3.0.9" ' "3.1.1" ' "3.0.9" ' "3.1.1" ' "3.0.9" ' "3.1.1" ' "3.0.9"  '"3.1.1" '"3.0.9"  '"3.1.1" ' "3.0.9"  '"3.1.1" '"3.0.9"  '"3.1.1" ' "3.0.9"  ' "3.1.1" ' "3.0.9" ' "3.1.1" ' "3.0.9"  '"3.1.1" '"3.0.9"  ' "3.0.9"  '"3.1.1"  ' "3.0.9"  '"3.1.1" ' "3.0.9" '  "3.0.9" ' "3.1.1" ' "3.0.9"  ' "3.1.1"  ' "3.0.9"  ' "3.1.1"  ' "3.1.1"   ' "3.0.9"  ' "3.1.1"  ' "3.0.9" '  "3.1.1"  ' "3.0.9" '  "3.1.1"  ' "3.0.9" '  "3.1.1" ' "3.1.1" ' "3.0.9" ' "3.1.1" ' "3.0.9" '  "3.1.1" ' "3.0.9" ' "3.1.1" '   "3.0.9"     '"3.1.1" '  "3.1.1" '  "3.1.1" '    "3.1.0"   '  "3.1.0"   '   "3.1.1" ' '  "3.1.0" '
Global Glocal As Variant
Global GlocalOrig As Variant
Global GlocalVO As Variant
Global Gid_trx As Variant
Global Gid_Cajero As Variant
Global Gregistros As Variant
Global Gnom_Cajero As Variant
Global GnumSobre As Variant
Global GTipo As Variant
Global GhoraRetiro As Variant
Global GfechaRevision As Variant
Global GidCajero As Variant
Global GcierreY As String
Global Gfecha As Date
Global flg_comp$
Global Gterminal As Variant
Global GterminalVO As Variant
Global Gestado As Integer
Global Gtipo_trx As Integer
Global Gtipo_sobre As Integer
Global Gopcion As Variant
Global Gpcname As Variant
Global gFormat As Variant
Global gDecimal As Variant
Global HayCambios As Variant
Global VG_codigo_tarjeta As String
Global VG_nombre_tarjeta As String
Global VG_numero_Codigobarra As String
Global VG_Funcion As String


Public Function FuncNombreVendHisto(ByVal codigo As String) As String
Set ConsultaNombreVend = CreateObject("ADODB.Recordset")
With ConsultaNombreVend
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
   FuncNombreVendHisto = ""
   
   sq = "select  per_a_apellpater "
   sq = sq & " , per_a_apellmater "
   sq = sq & " , per_a_nombre "
   sq = sq & " from   mae_personas_falabella p "
  ' sq = sq & " where p.spr_c_rolempleado = " & codigo & " "
   
   If Flg_Pais$ = "SFCL" Then
       sq = sq + " where p.per_c_rutpersona = " & codigo & " "
   Else
       sq = sq + " where  p.spr_c_rolempleado  =  " & codigo & " "
   End If
   
   
   
   sq = sq & "   and p.PER_C_CODPAIS =  '" & VG_COD_PAIS & "'"
   sq = sq & "   and p.PER_F_TERMICONTR = "
   sq = sq & " ("
   sq = sq & "    select max(PER_F_TERMICONTR) "
   sq = sq & "    from   mae_personas_falabella "
   
  ' sq = sq & "    where  spr_c_rolempleado = " & codigo & " "
  If Flg_Pais$ = "SFCL" Then
       sq = sq + " where per_c_rutpersona = " & codigo & " "
   Else
       sq = sq + " where  spr_c_rolempleado  =  " & codigo & " "
   End If
   
   sq = sq & "      and  PER_C_CODPAIS =  '" & VG_COD_PAIS & "'"
   sq = sq & " )"

    If VG_COD_PAIS = "CO" Then
          sq = sq + "  and  p.spr_c_empresa in (    "
          sq = sq + " select to_number(nvl(trim(p.vta_xglosa) ,0) )"
          sq = sq + " from vta_" & Flg_Pais$ & "param p"
          sq = sq + " Where p.vta_ccodtipo = 515"
          sq = sq + " and p.vta_ccodigo <> 0  ) "
   End If
           
           
           On Error GoTo oraerror
   Call ConsultaNombreVend.Open(sq)
   If ConsultaNombreVend.RecordCount <> 0 Then
      FuncNombreVendHisto = Trim(ConsultaNombreVend.Fields(0).Value) & " " & Trim(ConsultaNombreVend.Fields(1).Value) & " " & Trim(ConsultaNombreVend.Fields(2).Value)
   End If
   
   Set ConsultaNombreVend.ActiveConnection = Nothing
   Exit Function
oraerror:
    FuncNombreVendHisto = ""
    
End Function
Sub SubNombreVendValido(ByVal NumeroEmpleado As String, ByRef FNombreVendValido As String, ByRef Centrocosto As String, ByRef NombreCentrocosto As String)
Set ConsultaVendedorval = CreateObject("ADODB.Recordset")
With ConsultaVendedorval
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
   
  
          sq = " select  a_apepaterno " & _
           " ,      a_apematerno " & _
           " ,      a_nombres      ,c_codccosto , a_nomccosto " & _
           " from   vis_adm_personas   " & _
           " WHERE  C_CODPAIS =  '" & VG_COD_PAIS & "'"
      '     " AND   C_ROLEMPLEAD  = " & NumeroEmpleado & " "
       
          sq = sq + " and    c_rutpersona  = " & NumeroEmpleado & " "
       
       If VG_COD_PAIS = "CO" Then
          sq = sq + "  and  c_codempresa in (    "
          sq = sq + " select to_number(nvl(trim(p.vta_xglosa) ,0) )"
          sq = sq + " from vta_" & Flg_Pais$ & "param p"
          sq = sq + " Where p.vta_ccodtipo = 515"
          sq = sq + " and p.vta_ccodigo <> 0  ) "
       End If
'   If Not (PERFILUSER = PERFIL_USER_ONCE Or PERFILUSER = PERFIL_USER_DIEZ Or PERFILUSER = PERFIL_USER_OCHO) Then
'
'
'            If VG_COD_PAIS = "CL" Then
'               sq = sq + " and (a_nomcargo like '%CAJ%' or  a_nomcargo like '%VEND%' ) and a_nomcargo not like '%TESOR%' "
'            End If
'   End If
      FNombreVendValido = ""
      Centrocosto = ""
      NombreCentrocosto = ""
   
   On Error GoTo oraerror
   Call ConsultaVendedorval.Open(sq)
   If ConsultaVendedorval.RecordCount <> 0 Then
      FNombreVendValido = Trim(ConsultaVendedorval.Fields(0).Value) & " " & Trim(ConsultaVendedorval.Fields(1).Value) & " " & Trim(ConsultaVendedorval.Fields(2).Value)
      Centrocosto = Trim(ConsultaVendedorval.Fields(3).Value)
      NombreCentrocosto = Trim(ConsultaVendedorval.Fields(4).Value)
   End If
      
Set ConsultaVendedorval.ActiveConnection = Nothing
Exit Sub
oraerror:
 
End Sub

Function VerificaUsuarioMultiPerfil() As Integer
Set Consulta = CreateObject("ADODB.Recordset")
With Consulta
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

   On Error GoTo NoOraConnection
   st = "select  count(*) " & _
        "from   vta_users u " & _
        "where  u.vta_loginname = '" & LOGINUSER & "' "
        
   Call Consulta.Open(st)
   If Consulta.EOF Then
      VerificaUsuarioMultiPerfil = Consulta.Fields(0)
   Else
      VerificaUsuarioMultiPerfil = Consulta.Fields(0)
      
   End If
   Set Consulta.ActiveConnection = Nothing
   Exit Function
NoOraConnection:
   VerificaUsuarioMulti = 0
   frmLogOraError.Show 1
End Function

Function FuncNombreVendValido(ByVal NumeroEmpleado As String)
Set ConsultaVendedorval = CreateObject("ADODB.Recordset")
With ConsultaVendedorval
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
   FuncNombreVendValido = ""
  
          sq = " select  a_apepaterno " & _
           " ,      a_apematerno " & _
           " ,      a_nombres   " & _
           " from   vis_adm_personas   " & _
           " WHERE  C_CODPAIS =  '" & VG_COD_PAIS & "'"
      '     " AND   C_ROLEMPLEAD  = " & NumeroEmpleado & " "
      If Flg_Pais$ = "SFCL" Then
          sq = sq + " and    c_rutpersona  = " & NumeroEmpleado & " "
       ElseIf Flg_Pais$ = "SOAR" Then
            sq = sq + " and  a_numdocu   = (select v.vta_numdoc from vta_" & Flg_Pais$ & "relvendedor v"
            sq = sq + " Where v.vta_local = " & FormVariable.Combo2.Text
            sq = sq + " and v.vta_cod = " & NumeroEmpleado & ")"
       Else
          sq = sq + " and  C_ROLEMPLEAD   = " & NumeroEmpleado & " "
       End If
       If VG_COD_PAIS = "CO" Then
          sq = sq + "  and  c_codempresa in (    "
          sq = sq + " select to_number(nvl(trim(p.vta_xglosa) ,0) )"
          sq = sq + " from vta_" & Flg_Pais$ & "param p"
          sq = sq + " Where p.vta_ccodtipo = 515"
          sq = sq + " and p.vta_ccodigo <> 0  ) "
       End If
'   If Not (PERFILUSER = PERFIL_USER_ONCE Or PERFILUSER = PERFIL_USER_DIEZ Or PERFILUSER = PERFIL_USER_OCHO) Then
'
'
'            If VG_COD_PAIS = "CL" Then
'               sq = sq + " and (a_nomcargo like '%CAJ%' or  a_nomcargo like '%VEND%' ) and a_nomcargo not like '%TESOR%' "
'            End If
'   End If
   On Error GoTo oraerror
   Call ConsultaVendedorval.Open(sq)
   If ConsultaVendedorval.RecordCount <> 0 Then
      FuncNombreVendValido = Trim(ConsultaVendedorval.Fields(0).Value) & " " & Trim(ConsultaVendedorval.Fields(1).Value) & " " & Trim(ConsultaVendedorval.Fields(2).Value)
     
   End If
   
Set ConsultaVendedorval.ActiveConnection = Nothing
Exit Function
oraerror:
  FuncNombreVendValido = ""
End Function

Function FormatoRut(xVar As String) As String
Dim vCuerpo As String
Dim xDigito As String
Dim xFormato As String

If xVar <> "Sin Información" Then

    xVar = Replace(Replace(xVar, ".", ""), "-", "")

    If xVar <> "" Then
        vCuerpo = Mid(xVar, 1, Len(xVar) - 1)
        xDigito = Right(xVar, 1)

        If Len(xVar) > 1 Then
            xFormato = CStr(Format(CDbl(vCuerpo), gFormat)) & "-" & xDigito
        Else
            xFormato = xVar
        End If
    End If
Else
    xFormato = xVar
End If

FormatoRut = xFormato
End Function

Function FuncNombreRutValido(ByVal NumeroEmpleado As String) As String
Set ConsultaVendedorval = CreateObject("ADODB.Recordset")
With ConsultaVendedorval
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
   FuncNombreRutValido = ""
  
          sq = " select  a_apepaterno " & _
           " ,      a_apematerno " & _
           " ,      a_nombres     " & _
           " from   vis_adm_personas   " & _
           " WHERE  C_CODPAIS =  '" & VG_COD_PAIS & "'"
      '     " AND   C_ROLEMPLEAD  = " & NumeroEmpleado & " "
       
          sq = sq + " and c_rutpersona  = " & NumeroEmpleado & " "
       
       If VG_COD_PAIS = "CO" Then
          sq = sq + "  and  c_codempresa in (    "
          sq = sq + " select to_number(nvl(trim(p.vta_xglosa) ,0) )"
          sq = sq + " from vta_" & Flg_Pais$ & "param p"
          sq = sq + " Where p.vta_ccodtipo = 515"
          sq = sq + " and p.vta_ccodigo <> 0  ) "
       End If
'   If Not (PERFILUSER = PERFIL_USER_ONCE Or PERFILUSER = PERFIL_USER_DIEZ Or PERFILUSER = PERFIL_USER_OCHO) Then
'
'
'            If VG_COD_PAIS = "CL" Then
'               sq = sq + " and (a_nomcargo like '%CAJ%' or  a_nomcargo like '%VEND%' ) and a_nomcargo not like '%TESOR%' "
'            End If
'   End If
   On Error GoTo oraerror
   Call ConsultaVendedorval.Open(sq)
   If ConsultaVendedorval.RecordCount <> 0 Then
      FuncNombreRutValido = Trim(ConsultaVendedorval.Fields(0).Value) & " " & Trim(ConsultaVendedorval.Fields(1).Value) & " " & Trim(ConsultaVendedorval.Fields(2).Value)
   End If
   
Set ConsultaVendedorval.ActiveConnection = Nothing
Exit Function
oraerror:
  FuncNombreRutValido = ""
End Function


Public Function LeePeractual()
Set ConsultaPeractual = CreateObject("ADODB.Recordset")
With ConsultaPeractual
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With


   LeePeractual = "SI"
   sq = "select max(vta_stfecha) " & _
    "From   vta_" & IIf(Flg_Pais$ = "" Or Flg_Pais$ = "CHI", "", Flg_Pais$) & "estatus "

   Call ConsultaPeractual.Open(sq)
   If ConsultaPeractual.RecordCount = 0 Then
      Gfecha = (Date)
   Else
     
     Gfecha = ConsultaPeractual.Fields(0)
   End If
   FechaActual = Gfecha
   FechaHasta = Gfecha
   Gopcion = "T"
   Gpcname = infopc
   Set ConsultaPeractual.ActiveConnection = Nothing
   Exit Function
oraerror:
    Set ConsultaPeractual.ActiveConnection = Nothing
   LeePeractual = "NO"
End Function

Public Function LeeFechaServidor() As String
Set ConsultaPeractual = CreateObject("ADODB.Recordset")
With ConsultaPeractual
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With


   
   sq = "   select to_date(sysdate) as fecha  From   Dual  "

   Call ConsultaPeractual.Open(sq)
   If ConsultaPeractual.RecordCount = 0 Then
      LeeFechaServidor = Format((Date), "dd/mm/yyyy")
   Else
     LeeFechaServidor = Format(ConsultaPeractual.Fields(0), "dd/mm/yyyy")
   End If
 
   Set ConsultaPeractual.ActiveConnection = Nothing
   Exit Function
oraerror:
    Set ConsultaPeractual.ActiveConnection = Nothing
   LeePeractual = "NO"
End Function
Public Function LeeFechasumadiahabil(strFecha As String) As String
Set ConsultaPeractual = CreateObject("ADODB.Recordset")
With ConsultaPeractual
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
 
  ' sq = "   select to_char(sysdate,'dd-mm-yyyy') as fecha  From   Dual  "
   'sol CR 20120614 sq = "   pkg_cmnfpi2.fec_sumadiahabilcursor('" & strFecha & "','2','dd-mm-yyyy')  "
   sq = " select   pkg_cmnfpi2.func_fec_addiahabil('" & strFecha & "','1','dd-mm-yyyy')  from dual "
   Call ConsultaPeractual.Open(sq)
   If ConsultaPeractual.RecordCount = 0 Then
      LeeFechasumadiahabil = Format((Date), "dd-mm-yyyy")
   Else
     LeeFechasumadiahabil = Format(ConsultaPeractual.Fields(0), "dd-mm-yyyy")
   End If
 
   Set ConsultaPeractual.ActiveConnection = Nothing
   Exit Function
oraerror:
    Set ConsultaPeractual.ActiveConnection = Nothing
   LeePeractual = "NO"
End Function

Function FucBusqudaSecuencia() As Double
  
Set BusqudaSecuencia = CreateObject("ADODB.Recordset")
With BusqudaSecuencia
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With



sq = " select SEQ_VTA_" & Flg_Pais$ & "SOBREPRD.Nextval from dual  "
   

On Error GoTo oraerror
Call BusqudaSecuencia.Open(sq)
   
 If BusqudaSecuencia.RecordCount > 0 Then
   FucBusqudaSecuencia = CDbl(BusqudaSecuencia.Fields(0).Value)
End If
      
Set BusqudaSecuencia.ActiveConnection = Nothing




Exit Function
oraerror:
    Set BusqudaSecuencia.ActiveConnection = Nothing
    FucBusqudaSecuencia = 0
End Function
Public Function FValorCompensacion() As String
'Set Consulta = CreateObject("ADODB.Recordset")
'With Consulta
'    .ActiveConnection = Ado_Conn
'    .CursorLocation = adUseClient
'    .CursorType = adOpenForwardOnly
'    .LockType = adLockReadOnly
'End With
'   ValorCompensacion = 0
'   sq = "select decode(sum(com_compensa),null,0,sum(com_compensa))  " & _
'        "From   vta_" & Flg_Pais$ & "compensacion " & _
'        "where  com_fecha = to_date('" & Format(FormVariable.DTPicker1.Value, "yyyy/mm/dd") & "','yyyy/mm/dd') " & _
'        "and    com_local = " & FormVariable.Combo2.Text & " " & _
'        "and    com_terminal = " & FormVariable.Combo3.Text & " "
'
'   On Error GoTo oraerror
'   Call Consulta.Open(sq)
'   FValorCompensacion = Consulta.Fields(0).Value
'   Set Consulta.ActiveConnection = Nothing
'   Consulta.Close
FValorCompensacion = 0
   Exit Function
oraerror:
Set Consulta.ActiveConnection = Nothing
End Function
Public Function ValorCompensacion() As String
Dim SumaConceptos  As Double
Dim totcon  As Integer
Dim nombreObjeto, vl_cierrey As String

Set ConsultaCompensacion = CreateObject("ADODB.Recordset")
With ConsultaCompensacion
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
   ValorCompensacion = 0
   SumaConceptos = 0
   
   If FormVariable.Name <> VG_CuadraturaY Then
    vl_cierrey = "0"
   End If
   
   If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
        If Trim(FormVariable.Combo4.Text) <> "" Then
           vl_cierrey = FormVariable.Combo4.Text
         End If
         
   End If
 
   sq = StrSumCompensado(FormVariable.DTPicker1.Value, FormVariable.Combo2.Text, FormVariable.Combo3.Text, vl_cierrey)
   On Error GoTo oraerror
   Call ConsultaCompensacion.Open(sq)
       totcon = ConsultaCompensacion.RecordCount
  
   For i = 0 To totcon - 1
      SumaConceptos = SumaConceptos + CDbl(Change_Char(ConsultaCompensacion.Fields(0).Value, ".", ","))
      ConsultaCompensacion.MoveNext
   Next i
   
   Set ConsultaCompensacion.ActiveConnection = Nothing
   
   ValorCompensacion = SumaConceptos
   Exit Function
oraerror:
Set ConsultaCompensacion.ActiveConnection = Nothing
SystemMsg = "Error al leer Datos del terminal de tabla Compensacion"
frmLogOraError.Show 1
End Function

Public Function ValorPorCompensar() As String
Dim SumaConceptos  As Double
Dim totcon  As Integer
Dim nombreObjeto, vl_cierrey As String

Set ConsultaCompensacion = CreateObject("ADODB.Recordset")
With ConsultaCompensacion
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
   ValorPorCompensar = 0
   SumaConceptos = 0
   
   If FormVariable.Name <> VG_CuadraturaY Then
    vl_cierrey = "0"
   End If
   
   If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
        If Trim(FormVariable.Combo4.Text) <> "" Then
           vl_cierrey = FormVariable.Combo4.Text
         End If
         
   End If
 
   sq = StrPorCompensado(FormVariable.DTPicker1.Value, FormVariable.Combo2.Text, FormVariable.Combo3.Text, vl_cierrey)
   On Error GoTo oraerror
   Call ConsultaCompensacion.Open(sq)
       totcon = ConsultaCompensacion.RecordCount
  
   For i = 0 To totcon - 1
      SumaConceptos = SumaConceptos + CDbl(Change_Char(ConsultaCompensacion.Fields(2).Value, ".", ","))
      ConsultaCompensacion.MoveNext
   Next i
   
   Set ConsultaCompensacion.ActiveConnection = Nothing
   
   ValorPorCompensar = SumaConceptos
   Exit Function
oraerror:
Set ConsultaCompensacion.ActiveConnection = Nothing
SystemMsg = "Error al leer Datos del terminal de tabla Compensacion"
frmLogOraError.Show 1
End Function

Public Function LeeTerminalesFacturero(ByVal vLocal As String, ByVal vTerminal As String) As Boolean
Dim lterminal As String
Set ConsultaFacturero = CreateObject("ADODB.Recordset")
With ConsultaFacturero
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
   
   
   sq = "select min(ter_terminal) " & _
        "From   vta_" & Flg_Pais$ & "terminales " & _
        "where  ter_local = " & vLocal & " " & _
         " and   (ter_fechabaja >= to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "') or ter_fechabaja is null  )" & _
        "order by ter_terminal "
    
   On Error GoTo oraerror
   LeeTerminalesFacturero = False
   Call ConsultaFacturero.Open(sq)
 
   While Not ConsultaFacturero.EOF
      lterminal = ConsultaFacturero.Fields(0).Value
      ConsultaFacturero.MoveNext
   Wend
   If vTerminal = lterminal Then
       LeeTerminalesFacturero = True
   End If
   Set ConsultaFacturero.ActiveConnection = Nothing
   Exit Function
oraerror:
   LeeTerminalesFacturero = False
   Set ConsultaFacturero.ActiveConnection = Nothing
   SystemMsg = "Error al leer Datos del terminal facturero"
   frmLogOraError.Show 1
End Function

Public Function LeeParametros()
'If Trim(PAIS$) = "" Then Exit Function

Set ConsultaParametros = CreateObject("ADODB.Recordset")
With ConsultaParametros
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
   'PAIS$
   LeeParametros = "SI"
   
   sq = "select vta_ultversion, vta_numformat, vta_decround " & _
        "From   vta_parametros where vta_localiz = '" & PAIS$ & "'"
   On Error GoTo oraerror
   Call ConsultaParametros.Open(sq)
   If ConsultaParametros.RecordCount = 0 Then
      GoTo oraerror
   Else
      If ConsultaParametros.Fields(0).Value = Gversion Then
         gFormat = ConsultaParametros.Fields(1).Value
         gDecimal = ConsultaParametros.Fields(2).Value
      Else
         iret = Shell(App.Path & "\actuf8.exe " & App.Path & "\f8a.exe", 1)
         End
      End If
   End If
   'Set ConsultaParametros.ActiveConnection = Nothing
   
Set ConsultaParametros.ActiveConnection = Nothing
   Exit Function
oraerror:
  Set ConsultaParametros.ActiveConnection = Nothing
   SystemMsg = "No Encontro Parametros -proceso no puede continuar"
   frmLogOraError.Show 1
   LeeParametros = "NO"
   End
End Function

Public Function ValEstado(vefecha) As String

Set ConsultaEstado = CreateObject("ADODB.Recordset")
With ConsultaEstado
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With


   sq = "select vta_stestado " & _
        "From   vta_" & Flg_Pais$ & "estatus " & _
        "where  vta_stfecha = to_date('" & Format(vefecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "') " & _
        "and    vta_stlocal = " & Glocal & " "
   On Error GoTo oraerror
   'Call ConsultaEstado.Open(sq)
   Call ConsultaEstado.Open(sq)
   If ConsultaEstado.RecordCount > 0 Then
      ValEstado = ConsultaEstado.Fields(0)
   End If
   Set ConsultaEstado.ActiveConnection = Nothing
   Exit Function
oraerror:
   ValEstado = 9
   Set ConsultaEstado.ActiveConnection = Nothing
End Function

Public Function ConsultaContabilizado(vFecha As String, vTipoCompensa As String, NroLocal As String) As Boolean
Dim tipoTerm1  As String
Dim Vl_String As String
Dim Consulta_cmp, sq, estado, ilocal

Set Consulta = CreateObject("ADODB.Recordset")
On Error GoTo salir
With Consulta
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

ConsultaContabilizado = False

sq = "   "
 
sq = sq & " select *"
    Rem RMOYAG 20170424 F8 SOUY - Tema Envio a Foso contable
    Rem Problema: No se esta controlando el doble envio por tipo de moneda.
    Rem Respaldo
    'sq = sq & " from  vta_" & Flg_Pais$ & "enviofoso "
    
    If PAIS$ = "SOUY" Then
        sq = sq & " from  vta_SOUYenviofoso "
    Else
        sq = sq & " from  vta_" & Flg_Pais$ & "enviofoso "
    End If


sq = sq & " where VTA_DFECHAVENTA  =  to_date('" & Format(vFecha, "dd-mm-yyyy") & "','dd-mm-yyyy')"
sq = sq & " and VTA_TIPOENVIO = 3"
sq = sq & " and VTA_TIPO = '" & vTipoCompensa & "'"
sq = sq & " and VTA_NLOCAL = " & NroLocal

Call Consulta.Open(sq)

If Consulta.RecordCount <> 0 Then
    ConsultaContabilizado = True
End If
   
Set Consulta.ActiveConnection = Nothing

Exit Function

salir:
    ConsultaRegistroEnvio = True
Set Consulta.ActiveConnection = Nothing
 
End Function

Public Function ConeccionBaseCmp(ByVal prt_ccodtipo As String) As String

Set ConsultaBaseCmp = CreateObject("ADODB.Recordset")
With ConsultaBaseCmp
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With


  
ConeccionBaseCmp = ""
sq = "   select trim(p.vta_xglosa)"
sq = sq & "  from vta_" & Flg_Pais$ & "param p"
sq = sq & " Where p.vta_ccodtipo =  " & prt_ccodtipo
sq = sq & " and p.vta_ccodigo <> 0 "
sq = sq & " order by p.vta_ccodigo "

   On Error GoTo oraerror
 
   Call ConsultaBaseCmp.Open(sq)
   
   
   While Not ConsultaBaseCmp.EOF
      ConeccionBaseCmp = ConeccionBaseCmp & ConsultaBaseCmp.Fields(0)
      ConsultaBaseCmp.MoveNext
   Wend
   
   Set ConsultaBaseCmp.ActiveConnection = Nothing
   Exit Function
oraerror:
   ConeccionBaseCmp = Ado_Conn
   Set ConsultaBaseCmp.ActiveConnection = Nothing
End Function


Public Sub FuncionFechas(ByVal strFecha As String, ByRef StrFechaini As String, ByRef StrFechaFin As String)

Set ConsultaFecha = CreateObject("ADODB.Recordset")
With ConsultaFecha
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

 
   sq = "   pkg_cmnfpi2.proc_busFechaHabilIniFin('" & strFecha & "','dd-mm-yyyy' ) "
   On Error GoTo oraerror
   
   Call ConsultaFecha.Open(sq)
   If ConsultaFecha.RecordCount > 0 Then
      StrFechaFin = ConsultaFecha.Fields(0)
      StrFechaini = ConsultaFecha.Fields(1)
   End If
   Set ConsultaFecha.ActiveConnection = Nothing
   Exit Sub
oraerror:
   Set ConsultaFecha.ActiveConnection = Nothing
   SystemMsg = "Error en proceso de busqueda de datos "
   frmLogOraError.Show 1
End Sub

Public Function FunCerradoLocalF8(sFecha As String, Slocal As String) As Boolean
FunCerradoLocalF8 = False
Set ConsultaLocalF8 = CreateObject("ADODB.Recordset")
With ConsultaLocalF8
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With


   sq = "select vta_estadof8 " & _
        "From   vta_" & Flg_Pais$ & "estatus " & _
        "where  vta_stfecha = to_date('" & Format(sFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "') " & _
        "and    vta_stlocal = " & Slocal & " "
   On Error GoTo oraerror
  
   Call ConsultaLocalF8.Open(sq)
   If ConsultaLocalF8.RecordCount > 0 Then
     FunCerradoLocalF8 = IIf(ConsultaLocalF8.Fields(0) = 1, True, False)
   End If
   Set ConsultaLocalF8.ActiveConnection = Nothing
   Exit Function
oraerror:
   FunCerradoLocalF8 = False
   Set ConsultaLocalF8.ActiveConnection = Nothing
   SystemMsg = "No existe informacion, error de comunicacion"
   frmLogOraError.Show 1
End Function
Public Function FunCerradoLocalF8FV(sFecha As String, Slocal As String) As Boolean
FunCerradoLocalF8FV = True
Set ConsultaLocalF8FV = CreateObject("ADODB.Recordset")
With ConsultaLocalF8FV
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With


   sq = "select vta_estadof8 " & _
        "From   vta_" & Flg_Pais$ & "estatus " & _
        "where  vta_stfecha = to_date('" & Format(sFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "') " & _
        "and    vta_stlocal = " & Slocal & " "
   On Error GoTo oraerror
  
   Call ConsultaLocalF8FV.Open(sq)
   If ConsultaLocalF8FV.RecordCount > 0 Then
     FunCerradoLocalF8FV = IIf(ConsultaLocalF8FV.Fields(0) = 1, True, False)
   End If
   Set ConsultaLocalF8FV.ActiveConnection = Nothing
   Exit Function
oraerror:
   FunCerradoLocalF8FV = True
   Set ConsultaLocalF8FV.ActiveConnection = Nothing
   SystemMsg = "No existe informacion, error de comunicacion"
   frmLogOraError.Show 1
End Function

Public Sub GrabaTesoreria()


'Set Consulta = CreateObject("ADODB.Recordset")
'With Consulta
'    .ActiveConnection = Ado_Conn
'    .CursorLocation = adUseClient
'    .CursorType = adOpenForwardOnly
'    .LockType = adLockReadOnly
'End With


'   sq = "select count(*) " & _
'        "From   vta_" & Flg_Pais$ & "tes " & _
'        "where  tes_fecha = to_date('" & Format(FormVariable.DTPicker1.Value, "yyyy/mm/dd") & "', 'yyyy/mm/dd') " & _
'        "and    tes_local = " & FormVariable.Combo2.Text & " " & _
'        "and    tes_terminal = " & FormVariable.Combo3.Text & " "
'
'   On Error GoTo oraerror
'   Call Consulta.Open(sq)
'If FormVariable.lblEstado.Tag <> 1 Then
'    If FuncTesoreria = 0 Then
'       sq = "insert into vta_" & Flg_Pais$ & "tes " & _
'           "       (tes_fecha, tes_local, tes_terminal, tes_chefecha, tes_tbk, tes_amex, " & _
'           "        tes_numchefe, tes_numtbk, tes_numamex, tes_dolar1, tes_tc1, tes_monto1, " & _
'           "        tes_dolar2, tes_tc2, tes_monto2, tes_dolar3, tes_tc3, tes_monto3, tes_ingresadopor,tes_mtarj "
'
'
'       If PAIS$ = "ARG" Then
'          sq = sq & " ,tes_cierrey ) "
'       Else
'          sq = sq & " )"
'       End If
'
'
'       sq = sq & "values (to_date('" & Format(FormVariable.DTPicker1.Value, VgFormatoFecha) & "','yyyymmdd') " & _
'           ",      " & FormVariable.Combo2.Text & " " & _
'           ",      " & FormVariable.Combo3.Text & " " & _
'           ",      " & Change_Char(Round(CDbl(FormVariable.Text24.Text), 2), ",", ".") & " " & _
'           ",      " & Change_Char(Round(CDbl(FormVariable.Text25.Text), 2), ",", ".") & " " & _
'           ",      " & Change_Char(Round(CDbl(IIf(Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "FAOR" Or  Flg_Pais$ = "HTPE", FormVariable.Label40, FormVariable.Text26)), 2), ",", ".") & " " & _
'           ",      " & Change_Char(Round(CDbl(FormVariable.Label28.Caption), 2), ",", ".") & " " & _
'           ",      " & Change_Char(Round(CDbl(FormVariable.Label29.Caption), 2), ",", ".") & " " & _
'           ",      " & Change_Char(Round(CDbl(FormVariable.Label30.Caption), 2), ",", ".") & " " & _
'           ",      0,0,0,0,0,0,0,0,0,'" & LOGINUSER & "' " & _
'           ",      " & Change_Char(CDbl(FormVariable.Label51), ",", ".")
'
'       If PAIS$ = "ARG" Then
'          sq = sq & "," & GcierreY & "  ) "
'       Else
'          sq = sq & " )"
'       End If
'
'
'
'
'    Else
'      sq = "update vta_" & Flg_Pais$ & "tes " & _
'           "set    tes_chefecha = " & Change_Char(Round(CDbl(FormVariable.Text24.Text), 2), ",", ".") & " " & _
'           ",      tes_tbk      = " & Change_Char(Round(CDbl(FormVariable.Text25.Text), 2), ",", ".") & " " & _
'           ",      tes_amex     = " & Change_Char(Round(CDbl(IIf(Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "FAOR" Or  Flg_Pais$ = "HTPE", FormVariable.Label40, FormVariable.Text26)), 2), ",", ".") & " " & _
'           ",      tes_numchefe = " & Change_Char(Round(CDbl(FormVariable.Label28.Caption), 2), ",", ".") & " " & _
'           ",      tes_numtbk   = " & Change_Char(Round(CDbl(FormVariable.Label29.Caption), 2), ",", ".") & " " & _
'           ",      tes_numamex  = " & Change_Char(Round(CDbl(FormVariable.Label30.Caption), 2), ",", ".") & " " & _
'           ",      tes_ingresadopor  = '" & LOGINUSER & "' " & _
'           ",      tes_mtarj  = " & Change_Char(CDbl(FormVariable.Label51), ",", ".") & " " & _
'           "where  tes_fecha = to_date('" & Format(FormVariable.DTPicker1.Value, VgFormatoFecha) & "','yyyymmdd') " & _
'           "and    tes_local = " & FormVariable.Combo2.Text & " " & _
'           "and    tes_terminal = " & FormVariable.Combo3.Text
'
'       If PAIS$ = "ARG" Then
'          sq = sq & " and  Tes_Cierrey =     " & GcierreY
'       End If
'
'
'    End If
'    On Error GoTo oraerror
'    Set Consulta = CreateObject("ADODB.Recordset")
'    With Consulta
'        .ActiveConnection = Ado_Conn
'        .CursorLocation = adUseClient
'        .CursorType = adOpenForwardOnly
'        .LockType = adLockReadOnly
'    End With
'
'
'    Call Consulta.Open(sq)
'    Set Consulta.ActiveConnection = Nothing
'    Exit Sub
'Else
'   Exit Sub
'End If
'oraerror:
'   Set Consulta.ActiveConnection = Nothing
'   SystemMsg = "Error Actualizado tabla VTA_TES"
'   frmLogOraError.Show 1
End Sub
Public Function FuncBuscarOpcionCompensa(ByVal CodigoPerfil As String, ByVal CodigoMenu As Integer) As Boolean

On Error GoTo salir
Set BuscarOpcionCompensa = CreateObject("ADODB.Recordset")
With BuscarOpcionCompensa
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

    sq = " select p.mnu_codigo  ,p.rel_estado  " & _
         " from VTA_" & Flg_Pais$ & "relpermen p " & ",VTA_" & Flg_Pais$ & "menu m " & _
         " where p.mnu_codigo = m.mnu_codigo    " & _
         "   and p.per_codigo = " & CodigoPerfil & " " & _
         "   and p.mnu_codigo = " & CodigoMenu & " " & _
         " Order by 1,2 "

 
Call BuscarOpcionCompensa.Open(sq)

FuncBuscarOpcionCompensa = False

If BuscarOpcionCompensa.RecordCount <> 0 Then
 
While Not BuscarOpcionCompensa.EOF
 
  If BuscarOpcionCompensa.Fields(1) < 0 Then
      FuncBuscarOpcionCompensa = True
  Else
      FuncBuscarOpcionCompensa = False
  End If
    BuscarOpcionCompensa.MoveNext
Wend

End If
 
Set BuscarOpcionCompensa.ActiveConnection = Nothing
BuscarOpcionCompensa.Close
Exit Function

salir:
    FuncBuscarOpcionCompensa = False
    Set BuscarOpcionCompensa.ActiveConnection = Nothing
    SystemMsg = "Problemas de comunicacion con servidor, buscando informaciï¿½n de perfiles"
    frmLogOraError.Show 1
    Exit Function
End Function

Public Function MontoRegularizaVC() As Double
Set adoo = CreateObject("ADODB.Recordset")
With adoo
        .ActiveConnection = Ado_Conn
        .CursorLocation = adUseClient
        .CursorType = adOpenForwardOnly
        .LockType = adLockReadOnly
End With

sq = " select ma.vta_xglosa from vta_" & Flg_Pais$ & "param ma"
sq = sq & " Where ma.vta_ccodtipo = 2000"
sq = sq & " and ma.vta_ccodigo <> 0"

Call adoo.Open(sq)

If adoo.RecordCount <> 0 Then
    MontoRegularizaVC = adoo.Fields(0).Value
Else
    MontoRegularizaVC = "0"
End If

Set adoo.ActiveConnection = Nothing
Exit Function
oraerror:
    Set adoo.ActiveConnection = Nothing
End Function

Public Function FuncBuscarOpcionCompensarango(ByVal MinimoCodigoPerfil As String, ByVal MaximoCodigoPerfil As String, ByVal CodigoMenu As Integer) As String
Dim vlnumreg As Integer
On Error GoTo salir
Set BuscarOpcionCompensa = CreateObject("ADODB.Recordset")
With BuscarOpcionCompensa
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

 

   
    sq = " select  to_number(substr(p.mnu_codigo,3,2)) , p.mnu_codigo   " & _
         " from VTA_" & Flg_Pais$ & "relpermen p " & ",VTA_" & Flg_Pais$ & "menu m " & _
         " where p.mnu_codigo = m.mnu_codigo    " & _
         "   and p.mnu_codigo between " & MinimoCodigoPerfil & " and " & MaximoCodigoPerfil & " " & _
         "   and p.per_codigo = " & CodigoMenu & "  and p.rel_estado < 0 " & _
         " Order by 1  "

 
Call BuscarOpcionCompensa.Open(sq)
vlnumreg = 0
FuncBuscarOpcionCompensarango = ""
 
While Not BuscarOpcionCompensa.EOF
 
    If vlnumreg >= 1 Then
       FuncBuscarOpcionCompensarango = FuncBuscarOpcionCompensarango & ","
    End If
    FuncBuscarOpcionCompensarango = FuncBuscarOpcionCompensarango & BuscarOpcionCompensa.Fields(0)
    vlnumreg = vlnumreg + 1
    BuscarOpcionCompensa.MoveNext
Wend
If vlnumreg = 0 Then
  FuncBuscarOpcionCompensarango = "99999"
End If
 
Set BuscarOpcionCompensa.ActiveConnection = Nothing
BuscarOpcionCompensa.Close
Exit Function

salir:
    If vlnumreg = 0 Then
       FuncBuscarOpcionCompensarango = "99999"
    End If
    Set BuscarOpcionCompensa.ActiveConnection = Nothing
    SystemMsg = "Problemas de comunicacion con servidor, buscando informacion de perfiles"
    frmLogOraError.Show 1
    Exit Function
End Function

Public Function FuncBuscarOpcionHabilitadoComp(ByVal CodigoPerfil As String, ByVal Codrelpermen As String, ByVal CodEstMenHab As String, ByRef Combo1 As Object, ByRef Combo2 As Object) As Boolean

On Error GoTo salir
Set OpcionHabilitadoComp = CreateObject("ADODB.Recordset")
With OpcionHabilitadoComp
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

sq = " select p.mnu_codigo,m.mnu_descripcion "
sq = sq & "  from VTA_" & Flg_Pais$ & "relpermen p, VTA_" & Flg_Pais$ & "menu m"
sq = sq & "  where p.mnu_codigo = m.mnu_codigo "
sq = sq & "  and   p.per_codigo = " & CodigoPerfil & " "
sq = sq & "  and   p.rel_estado <    " & Codrelpermen
sq = sq & "  and   m.mnu_tipomenu = 'opcion'  "
sq = sq & "  and   m.mnu_habilitar =  " & CodEstMenHab
sq = sq & "  Order by 1, 2"
sq = sq & ""
 
Call OpcionHabilitadoComp.Open(sq)

FuncOpcionHabilitadoComp = False
While Not OpcionHabilitadoComp.EOF
   Combo1.AddItem OpcionHabilitadoComp.Fields(1)
   Combo2.AddItem OpcionHabilitadoComp.Fields(0)
   OpcionHabilitadoComp.MoveNext
Wend


 
Set OpcionHabilitadoComp.ActiveConnection = Nothing
OpcionHabilitadoComp.Close
Exit Function

salir:
    FuncOpcionHabilitadoComp = False
    Set OpcionHabilitadoComp.ActiveConnection = Nothing
    SystemMsg = "Problemas de comunicacion con servidor, buscando informacion de perfiles"
    frmLogOraError.Show 1
    Exit Function
End Function
Public Function FuncTesoreria() As Long
'Set Consulta = CreateObject("ADODB.Recordset")
'With Consulta
'    .ActiveConnection = Ado_Conn
'    .CursorLocation = adUseClient
'    .CursorType = adOpenForwardOnly
'    .LockType = adLockReadOnly
'End With
'
'FuncTesoreria = 0
'   sq = "select count(*) " & _
'        "From   vta_" & Flg_Pais$ & "tesor " & _
'        "where  tes_fecha = to_date('" & Format(FormVariable.DTPicker1.Value, "yyyy/mm/dd") & "', 'yyyy/mm/dd') " & _
'        "and    tes_local = " & FormVariable.Combo2.Text & " " & _
'        "and    tes_terminal = " & FormVariable.Combo3.Text & " "
'
'
'   If PAIS$ = "ARG" Then
'      sq = sq & " and  Tes_Cierrey =     " & GcierreY
'   End If
'
'
'
'   On Error GoTo oraerror
'   Call Consulta.Open(sq)
'
'   If Consulta.RecordCount >= 0 Then
'      FuncTesoreria = Consulta.Fields(0).Value
'   Else
'      FuncTesoreria = 0
'   End If
'
'   Set Consulta.ActiveConnection = Nothing
'   Consulta.Close
'   Exit Function
'oraerror:
'Set Consulta.ActiveConnection = Nothing
'   Exit Function
End Function
Public Function FuncBusParamTipoReg() As String
Set Consulta = CreateObject("ADODB.Recordset")
With Consulta
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

FuncBusParamTipoReg = ""
   sq = " Select trim(p.vta_xglosa)  " & _
        " From   vta_" & Flg_Pais$ & "param " & _
        " Where p.vta_ccodtipo = 171    and p.vta_ccodigo <> '0' "

 


   On Error GoTo oraerror
   Call Consulta.Open(sq)

    While Not Consulta.EOF
      FuncBusParamTipoReg = Consulta.Fields(0).Value
   
   
    Wend

   Set Consulta.ActiveConnection = Nothing
   Consulta.Close
   Exit Function
oraerror:
FuncBusParamTipoReg = ""
Set Consulta.ActiveConnection = Nothing
   Exit Function
End Function
Public Sub SubGrabarTesoreria(Campo As String, valor As String, vFecha As String, vLocal As String, vTerminal As String)
 
End Sub


Public Function StrCompensado(ByVal strFecha As String, ByVal StrLocal As String, ByVal strTERMINAL As String, ByVal StrCierrey As String) As String
Dim sq As String
StrCompensado = ""


' subquery para mov TC calcula la diferencia entre los compensado y por compensar

sq = "SELECT A.VTA_CODDIF ,A.VTA_GLOSADIF ,SUM(A.MOV_MONTO)   ,A.VTA_ORDER    ,A.MOV_TIPOMOV FROM (  "

sq = sq & "     select " & _
"  d.vta_coddif " & _
"  ,d.vta_glosadif" & _
"  ,(  nvl(( select  sum(m.mov_monto)" & _
"            from   vta_" & Flg_Pais$ & "movdet m" & _
"            where m.MOV_FECHA      = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "     and m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "    and m.mov_terminal  = " & strTERMINAL & " "
End If
sq = sq & "   and m.mov_tipomov = 'TC' ),0)   - " & _
"      nvl((  select  sum(mov.mov_monto)" & _
"             from   vta_" & Flg_Pais$ & "movdet mov" & _
"             where mov.MOV_FECHAREG = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and mov.mov_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "     and mov.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and mov.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "     and mov.mov_terminal  = " & strTERMINAL & " "
End If
sq = sq & "     and mov.MOV_REGUL = 'S' and   mov.mov_tipomov = 'TC'),0) )" & _
"  as mov_monto" & _
"  ,d.vta_order" & _
"  ,d.mov_tipomov" & _
" from  vta_" & Flg_Pais$ & "concepdif d" & _
" where d.mov_tipomov = 'TC'" & _
" union "



' subquery para mov SN calcula la diferencia entre los compensado y por compensar
sq = sq & " select " & _
" d.vta_coddif " & _
" ,d.vta_glosadif" & _
" ,( nvl(( select  sum(m.mov_monto)" & _
"          from   vta_" & Flg_Pais$ & "movdet m" & _
"          where   m.MOV_FECHA      = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
'If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Flg_Pais$ = "ARG" or Flg_Pais$ = "SOAR" or  Flg_Pais$ = "SOUY" or Flg_Pais$ = "SOAR" or  Flg_Pais$ = "SOUY" Then
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and   m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "  and   m.mov_terminal  = " & strTERMINAL & " "
End If
sq = sq & "  and   m.MOV_REGUL = 'S'" & _
"            and   m.mov_tipomov in ('SN') ),0)    -" & _
"    nvl(( select  sum(mov.mov_monto)" & _
"          from   vta_" & Flg_Pais$ & "movdet mov" & _
"          where mov.MOV_FECHAREG   = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and mov.mov_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and mov.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and mov.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "  and mov.mov_terminal  = " & strTERMINAL & " "
End If
sq = sq & "  and mov.MOV_REGUL = 'S'" & _
"            and mov.mov_tipomov in( 'SN')),0) )" & _
" as mov_monto" & _
" ,d.vta_order" & _
" ,d.mov_tipomov" & _
" from  vta_" & Flg_Pais$ & "concepdif d" & _
" where  d.mov_tipomov in ('SN')   " & _
" union "



' subquery para mov AF calcula la diferencia entre los compensado y por compensar
'sq = sq & " select " & _
'" d.vta_coddif " & _
'" ,d.vta_glosadif" & _
'" ,( nvl(( select  sum(m.mov_monto)" & _
'"          from   vta_" & Flg_Pais$ & "movdet m" & _
'"          where   m.MOV_FECHA      = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
''If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Flg_Pais$ = "ARG" or Flg_Pais$ = "SOAR" or  Flg_Pais$ = "SOUY" or Flg_Pais$ = "SOAR" or  Flg_Pais$ = "SOUY" Then
'If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
'    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
'End If
'If Gopcion = "T" Or Gopcion = "G" Then
'    sq = sq & "  and   m.mov_local  = " & StrLocal & " "
'End If
'If Gopcion = "T" Then
'    sq = sq & "  and   m.mov_terminal  = " & StrTerminal & " "
'End If
'sq = sq & "  and   m.MOV_REGUL = 'S' and m.mov_vbpor='S'  " & _
'"            and   m.mov_tipomov in ('AF') ),0)    -" & _
'"    nvl(( select  sum(mov.mov_monto)" & _
'"          from   vta_" & Flg_Pais$ & "movdet mov" & _
'"          where mov.MOV_FECHAREG   = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
'If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
''If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Flg_Pais$ = "ARG" or Flg_Pais$ = "SOAR" or  Flg_Pais$ = "SOUY" or Flg_Pais$ = "SOAR" or  Flg_Pais$ = "SOUY" Then
'    sq = sq & "    and mov.mov_cierrey  = " & StrCierrey & " "
'End If
'If Gopcion = "T" Or Gopcion = "G" Then
'    sq = sq & "  and mov.mov_local  = " & StrLocal & " "
'End If
'If Gopcion = "T" Then
'    sq = sq & "  and mov.mov_terminal  = " & StrTerminal & " "
'End If
'sq = sq & "  and mov.MOV_REGUL = 'S' and mov.mov_vbpor='S' " & _
'"            and mov.mov_tipomov in( 'AF')),0) )" & _
'" as mov_monto" & _
'" ,d.vta_order" & _
'" ,d.mov_tipomov" & _
'" from  vta_" & Flg_Pais$ & "concepdif d" & _
'" where  d.mov_tipomov in ('AF')   " & _
'" union "

'' subquery para mov DV calcula la diferencia entre los compensado y por compensar
'sq = sq & " select " & _
'" d.vta_coddif " & _
'" ,d.vta_glosadif" & _
'" ,( nvl(( select  sum(m.mov_monto)" & _
'"          from   vta_" & Flg_Pais$ & "movdet m" & _
'"          where   m.MOV_FECHA      = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
'If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Flg_Pais$ = "ARG" or Flg_Pais$ = "SOAR" or  Flg_Pais$ = "SOUY" or Flg_Pais$ = "SOAR" or  Flg_Pais$ = "SOUY" Then
'    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
'End If
'If Gopcion = "T" Or Gopcion = "G" Then
'    sq = sq & "  and   m.mov_local  = " & StrLocal & " "
'End If
'If Gopcion = "T" Then
'    sq = sq & "  and   m.mov_terminal  = " & StrTerminal & " "
'End If
'sq = sq & "  and   m.MOV_REGUL = 'S'" & _
'"            and   m.mov_tipomov in ('DV') ),0)    -" & _
'"    nvl(( select  sum(mov.mov_monto)" & _
'"          from   vta_" & Flg_Pais$ & "movdet mov" & _
'"          where mov.MOV_FECHAREG   = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
'If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Flg_Pais$ = "ARG" or Flg_Pais$ = "SOAR" or  Flg_Pais$ = "SOUY" or Flg_Pais$ = "SOAR" or  Flg_Pais$ = "SOUY" Then
'    sq = sq & "    and mov.mov_cierrey  = " & StrCierrey & " "
'End If
'If Gopcion = "T" Or Gopcion = "G" Then
'    sq = sq & "  and mov.mov_local  = " & StrLocal & " "
'End If
'If Gopcion = "T" Then
'    sq = sq & "  and mov.mov_terminal  = " & StrTerminal & " "
'End If
'sq = sq & "  and mov.MOV_REGUL = 'S'" & _
'"            and mov.mov_tipomov in( 'DV')),0) )" & _
'" as mov_monto" & _
'" ,d.vta_order" & _
'" ,d.mov_tipomov" & _
'" from  vta_" & Flg_Pais$ & "concepdif d" & _
'" where  d.mov_tipomov in ('DV')   " & _
'" union "
' subquery para mov ND calcula la diferencia entre los compensado y por compensar
sq = sq & " select " & _
" d.vta_coddif " & _
" ,d.vta_glosadif" & _
" ,( nvl(( select  sum(m.mov_monto)" & _
"          from   vta_" & Flg_Pais$ & "movdet m" & _
"          where   m.MOV_FECHA      = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
'If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Flg_Pais$ = "ARG" or Flg_Pais$ = "SOAR" or  Flg_Pais$ = "SOUY" or Flg_Pais$ = "SOAR" or  Flg_Pais$ = "SOUY" Then
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and   m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "  and   m.mov_terminal  = " & strTERMINAL & " "
End If
sq = sq & "  and   m.MOV_REGUL = 'S'" & _
"            and   m.mov_tipomov in ('ND') ),0)    -" & _
"    nvl(( select  sum(mov.mov_monto)" & _
"          from   vta_" & Flg_Pais$ & "movdet mov" & _
"          where mov.MOV_FECHAREG   = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and mov.mov_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and mov.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and mov.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "  and mov.mov_terminal  = " & strTERMINAL & " "
End If
sq = sq & "  and mov.MOV_REGUL = 'S'" & _
"            and mov.mov_tipomov in( 'ND')),0) )" & _
" as mov_monto" & _
" ,d.vta_order" & _
" ,d.mov_tipomov" & _
" from  vta_" & Flg_Pais$ & "concepdif d" & _
" where  d.mov_tipomov in ('ND')   " & _
" union "

' subquery para mov FN calcula la diferencia entre los compensado y por compensar
sq = sq & " select " & _
" d.vta_coddif " & _
" ,d.vta_glosadif" & _
" ,( nvl(( select  sum(m.mov_monto)" & _
"          from   vta_" & Flg_Pais$ & "movdet m" & _
"          where   m.MOV_FECHA      = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and   m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "  and   m.mov_terminal  = " & strTERMINAL & " "
End If
sq = sq & "  and   m.MOV_REGUL = 'S'" & _
"            and   m.mov_tipomov in ('FN') ),0)    -" & _
"    nvl(( select  sum(mov.mov_monto)" & _
"          from   vta_" & Flg_Pais$ & "movdet mov" & _
"          where mov.MOV_FECHAREG   = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and mov.mov_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and mov.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and mov.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "  and mov.mov_terminal  = " & strTERMINAL & " "
End If
sq = sq & "  and mov.MOV_REGUL = 'S'" & _
"            and mov.mov_tipomov in( 'FN')),0) )" & _
" as mov_monto" & _
" ,d.vta_order" & _
" ,d.mov_tipomov" & _
" from  vta_" & Flg_Pais$ & "concepdif d" & _
" where  d.mov_tipomov in ('FN')   " & _
" union "

' subquery para mov BF calcula la diferencia entre los compensado y por compensar
sq = sq & " select  " & _
"  d.vta_coddif" & _
" ,d.vta_glosadif" & _
" ,(  nvl((select  sum(m.mov_monto)" & _
"          from   vta_" & Flg_Pais$ & "movdet m" & _
"          where  m.MOV_FECHA      = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and  m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "  and  m.mov_terminal  = " & strTERMINAL & " "
End If
sq = sq & "  and  m.MOV_REGUL = 'S'" & _
"            and  m.mov_tipomov = 'BF' ),0)     " & _
" ) as mov_monto" & _
" ,d.vta_order" & _
" ,d.mov_tipomov" & _
" from  vta_" & Flg_Pais$ & "concepdif d" & _
" where d.mov_tipomov = 'BF'" & _
" union "



'"     nvl((select sum(mov.mov_monto)" & _
'"          from   vta_" & Flg_Pais$ & "movdet mov" & _
'"          where  mov.MOV_FECHAREG   = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
'If Gopcion = "T" Or Gopcion = "G" Then
'    sq = sq & "  and  mov.mov_local  = " & StrLocal & " "
'End If
'If Gopcion = "T" Then
'    sq = sq & "  and  mov.mov_terminal  = " & StrTerminal & " "
'End If
'sq = sq & "  and  mov.MOV_REGUL = 'S'" & _
'"            and  mov.mov_tipomov = 'BF'),0) )" & _


' subquery para mov NP calcula la diferencia entre los compensado y por compensar
sq = sq & " select " & _
"  d.vta_coddif" & _
" ,d.vta_glosadif" & _
" ,( nvl(( select  sum(m.mov_monto)" & _
"          from   vta_" & Flg_Pais$ & "movdet m" & _
"          where  m.MOV_FECHA      = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and  m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "  and  m.mov_terminal  = " & strTERMINAL & " "
End If
sq = sq & "  and  m.MOV_REGUL = 'S'" & _
"            and  m.mov_tipomov in ( 'NP','FT' ) ),0)      ) "
''& _ "    nvl(( select sum(mov.mov_monto)" & _
"          from   vta_" & Flg_Pais$ & "movdet mov" & _
"          where  mov.MOV_FECHAREG   = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
'If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Flg_Pais$ = "ARG" or Flg_Pais$ = "SOAR" or  Flg_Pais$ = "SOUY" or Flg_Pais$ = "SOAR" or  Flg_Pais$ = "SOUY" Then
'    sq = sq & "    and mov.mov_cierrey  = " & StrCierrey & " "
'End If
'If Gopcion = "T" Or Gopcion = "G" Then
'    sq = sq & "  and  mov.mov_local  = " & StrLocal & " "
'End If
'If Gopcion = "T" Then
'    sq = sq & "  and  mov.mov_terminal  = " & StrTerminal & " "
'End If
'sq = sq & "  and  mov.MOV_REGUL = 'S'" & _
'"            and  mov.mov_tipomov   in ( 'NP','FT' ) ),0) )"
sq = sq & "  as mov_monto" & _
" ,d.vta_order" & _
" ,d.mov_tipomov" & _
" from  vta_" & Flg_Pais$ & "concepdif d" & _
" where  d.mov_tipomov in ( 'NP','FT' ) " & _
" union "


' subquery para  el resto de los movimientos 'P1','P2''CT','CA','RE','CR','PC','DN','P1','P2','DI','RP','DP','DE'
sq = sq & " select " & _
"  d.vta_coddif" & _
" ,d.vta_glosadif" & _
" ,sum(m.mov_monto) as mov_monto" & _
" ,d.vta_order" & _
" ,m.mov_tipomov" & _
" from  vta_" & Flg_Pais$ & "movdet m" & _
"      ,vta_" & Flg_Pais$ & "concepdif d" & _
" where      m.mov_fecha  = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "  and m.mov_terminal  = " & strTERMINAL & " "
End If

sq = sq & "  and m.MOV_REGUL = 'S'" & _
"   and m.MOV_FECHAREG  is not null" & _
"   and m.mov_tipomov = d.mov_tipomov" & _
"   and d.mov_tipomov in  ('TU','DV','P1','P2','CM','CB','CC','SB' ,'SC','SV','CP','CF','CT','RE','CR','PC','PC','DN','AF','DD','AA','DI','AV','RP','DP'" & IIf(Flg_Pais$ = "CHI" Or Flg_Pais$ = "KFCL" Or Flg_Pais$ = "SOAR" Or Flg_Pais$ = "ARG" Or Flg_Pais$ = "SOAR" Or Flg_Pais$ = "SOUY" Or Flg_Pais$ = "", " ", ",'CA' ") & ",'DE','PM') " & _
" group by d.vta_coddif,d.vta_glosadif,d.vta_order,m.mov_tipomov" & _
" union "


'' fue eliminado  de query ,'CA' y se agrego en nuevo query
If (Flg_Pais$ = "CHI" Or Flg_Pais$ = "ARG" Or Flg_Pais$ = "SOAR" Or Flg_Pais$ = "SOUY" Or Flg_Pais$ = "" Or Flg_Pais$ = "FACO" Or Flg_Pais$ = "KFCL" Or Flg_Pais$ = "SFCL") Then
    sq = sq & " select " & _
    "  d.vta_coddif" & _
    " ,d.vta_glosadif" & _
    " ,sum(m.mov_monto) as mov_monto" & _
    " ,d.vta_order" & _
    " ,m.mov_tipomov" & _
    " from  vta_" & Flg_Pais$ & "cartaaviso m" & _
    "      ,vta_" & Flg_Pais$ & "concepdif d" & _
    " where      m.mov_fecha  = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
    If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
        sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
    End If
    If Gopcion = "T" Or Gopcion = "G" Then
        sq = sq & "  and m.mov_local  = " & StrLocal & " "
    End If
    'SRF 167735 - F8 Sodimac ARG
    If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
        sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
    End If
    If Gopcion = "T" Then
        sq = sq & "  and m.mov_terminal  = " & strTERMINAL & " "
    End If
    
    sq = sq & "  and m.MOV_REGUL = 'S'" & _
    "   and m.MOV_FECHAREG  is not null" & _
    "   and m.mov_tipomov = d.mov_tipomov" & _
    "   and d.mov_tipomov ='CA' " & _
    " group by d.vta_coddif,d.vta_glosadif,d.vta_order,m.mov_tipomov" & _
    " union "
    sq = sq & " select /*+ (d,IND_VTA_" & Flg_Pais$ & "CONCEPDIF_ALT01)*/  " & _
"  d.vta_coddif" & _
" ,d.vta_glosadif" & _
" ,0 as mov_monto" & _
" ,d.vta_order" & _
" ,d.mov_tipomov" & _
" from   vta_" & Flg_Pais$ & "concepdif d" & _
" where  vta_coddif  <> 1" & _
"   and  d.mov_tipomov = 'CA' " & _
"   and  d.mov_tipomov not in (select m.mov_tipomov" & _
"                              from   vta_" & Flg_Pais$ & "cartaaviso m" & _
"                              where  m.mov_fecha = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "                and  m.mov_local = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "                and  m.mov_terminal = " & strTERMINAL & " "
End If

sq = sq & "                    and  m.MOV_REGUL =  'S'" & _
"                              and  m.MOV_FECHAREG is not null" & _
"                              and  m.mov_tipomov =  'CA'   " & _
" group by m.mov_tipomov )" & _
" union "

End If
'('DV','P1','P2','CM','CB','SB' ,'SC','SV','CP','CF','CC','CT','CA','RE','CR','PC','DN','DI','RP','DP','DE')" & _
' sacamos esta condicion "   and m.MOV_REGULPOR is not null" & _
' subquery para los movimientos 'CT','CA','RE','CR','PC','DN','P1','P2','DI','RP','DP','DE' que no tienen valor segun filtro

sq = sq & " select /*+ (d,IND_VTA_" & Flg_Pais$ & "CONCEPDIF_ALT01)*/  " & _
"  d.vta_coddif" & _
" ,d.vta_glosadif" & _
" ,0 as mov_monto" & _
" ,d.vta_order" & _
" ,d.mov_tipomov" & _
" from   vta_" & Flg_Pais$ & "concepdif d" & _
" where  vta_coddif  <> 1" & _
"   and  d.mov_tipomov not in (" & IIf(Flg_Pais$ = "ARG" Or Flg_Pais$ = "SOAR" Or Flg_Pais$ = "SOUY" Or Flg_Pais$ = "KFCL" Or Flg_Pais$ = "CHI" Or Flg_Pais$ = "CMCL" Or Flg_Pais$ = "", "'CA',", " ") & "'NP','FT', 'TC',  'BF','SN','DT','NC' ,'ND','FN')" & _
"   and  d.mov_tipomov not in (select m.mov_tipomov" & _
"                              from   vta_" & Flg_Pais$ & "movdet m" & _
"                              where  m.mov_fecha = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "                and  m.mov_local = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "                and  m.mov_terminal = " & strTERMINAL & " "
End If

sq = sq & "                    and  m.MOV_REGUL =  'S'" & _
"                              and  m.MOV_FECHAREG is not null" & _
"                              and  m.mov_tipomov in (" & IIf(Flg_Pais$ = "ARG" Or Flg_Pais$ = "SOAR" Or Flg_Pais$ = "SOUY" Or Flg_Pais$ = "KFCL" Or Flg_Pais$ = "CHI" Or Flg_Pais$ = "CMCL" Or Flg_Pais$ = "", " ", "'CA',") & "'TU','DV','P1','P2','CM','CB','CC','SB' ,'SC','SV','CP','CF','CT','RE','CR','PC','PC','DN','AF','DD','AA','DI','AV','RP','DP','DE','PM') " & _
" group by m.mov_tipomov )" & _
" union "
''AF', le sacamos
' sacamos esta con "                              and  m.MOV_REGULPOR is not null" & _

' mov de venta VC
sq = sq & " select " & _
"  d.VTA_CODDIF" & _
" ,d.VTA_GLOSADIF" & _
" ,( select nvl(sum(m.VEN_MONTO),0)" & _
"    from   vta_" & Flg_Pais$ & "difvend m" & _
"    where  m.ven_fecha = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"

If (Flg_Pais$ = "CHI" Or Flg_Pais$ = "") Then
    sq = sq & " and m.ven_regul = 'S' "
End If

If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.ven_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & " and    m.ven_local = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.ven_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & " and    m.ven_terminal = " & strTERMINAL
End If

sq = sq & " )" & _
" as MOV_MONTO" & _
" ,d.vta_order" & _
" , 'VC'  as mov_tipomov" & _
" from vta_" & Flg_Pais$ & "concepdif d" & _
" where vta_coddif=1" & _
" union "

' mov   'DT' cuando no existe movimiento
sq = sq & " select " & _
"  d.VTA_CODDIF" & _
" ,d.VTA_GLOSADIF" & _
" ,0 as mov_monto" & _
" ,d.vta_order" & _
" ,d.mov_tipomov" & _
" from   vta_" & Flg_Pais$ & "concepdif d" & _
" where  d.mov_tipomov  in ('DT','NC') and" & _
"        d.mov_tipomov not in (select m.mov_tipomov" & _
"                              from   vta_" & Flg_Pais$ & "movdet m , vta_" & Flg_Pais$ & "concepdif d" & _
"                              where  m.mov_fecha  = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
" " & _
"                              and m.mov_tipomov = d.mov_tipomov "
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If

If Gopcion = "T" Or Gopcion = "G" Then
sq = sq & "                    and m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
sq = sq & "                    and m.mov_terminal  = " & strTERMINAL
End If
sq = sq & "                    and d.mov_tipomov in ('DT','NC')  " & _
"                              and m.mov_monto <> 0 " & _
"                              group by m.mov_tipomov)" & _
" union "

'' and m.MOV_ROL   <> 0
'' mov   'DT' NC
'sq = sq & " select " & _
'"  d.VTA_CODDIF" & _
'" ,d.VTA_GLOSADIF" & _
'" ,sum(m.mov_monto) as mov_monto" & _
'" ,d.vta_order" & _
'" ,m.mov_tipomov" & _
'" from   vta_" & Flg_Pais$ & "movdet m , vta_" & Flg_Pais$ & "concepdif d" & _
'" where  m.mov_fecha  = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
'"     and m.mov_numero <> m.mov_terminal  "
'If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Flg_Pais$ = "ARG" or Flg_Pais$ = "SOAR" or  Flg_Pais$ = "SOUY" or Flg_Pais$ = "SOAR" or  Flg_Pais$ = "SOUY" Then
'    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
'End If
'If Gopcion = "T" Or Gopcion = "G" Then
'    sq = sq & "   and m.mov_local  = " & StrLocal & " "
'End If
'If Gopcion = "T" Then
'    sq = sq & "   and m.mov_terminal  = " & StrTerminal & " "
'End If
'sq = sq & "       and  m.mov_tipomov = d.mov_tipomov   " & _
'"                 and d.mov_tipomov  in ('DT','NC')  " & _
'" group by d.vta_coddif,d.vta_glosadif,m.mov_tipomov,d.vta_order" & _
'" union"

' mov   'DT' and    m.mov_numero = m.mov_terminal
sq = sq & " select " & _
"  d.VTA_CODDIF" & _
" ,d.VTA_GLOSADIF" & _
" ,sum(m.mov_monto) as mov_monto" & _
" ,d.vta_order" & _
" ,m.mov_tipomov" & _
" from   vta_" & Flg_Pais$ & "movdet m , vta_" & Flg_Pais$ & "concepdif d" & _
" where  m.mov_fecha  = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
" "
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "   and m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "   and   m.mov_terminal  = " & strTERMINAL & " "
End If
sq = sq & "       and  m.mov_tipomov = d.mov_tipomov   " & _
"                 and  d.mov_tipomov  in ('DT','NC')  " & _
" group by d.vta_coddif,d.vta_glosadif,m.mov_tipomov,d.vta_order" & _
" union "
sq = sq & " select " & _
"  d.VTA_CODDIF" & _
" ,d.VTA_GLOSADIF" & _
" ,sum(m.mov_monto) as mov_monto" & _
" ,d.vta_order" & _
" ,m.mov_tipomov" & _
" from   vta_" & Flg_Pais$ & "movdet m , vta_" & Flg_Pais$ & "concepdif d , vta_" & Flg_Pais$ & "libvta l , vta_" & Flg_Pais$ & "zzz  z " & _
" where  m.mov_fecha  = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
" and    m.mov_numero = m.mov_terminal  " & _
"  and  m.mov_fecha= l.vta_fecha_venta  " & _
"  and  m.mov_local = l.vta_local   " & _
"  and m.mov_terminal=l.vta_terminal  " & _
"  and l.vta_techkey=z.rec_techkey and l.vta_estado = 'A'  "
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " " & _
    "   and l.vta_tiporeg='Y'   "
    sq = sq & "  and  m.mov_secuencia=l.vta_secuencia  "
Else
   sq = sq & "   and l.vta_tiporeg = 'F8'   "
   If Flg_Pais$ <> "SFCL" Then
      sq = sq & "  and  m.mov_secuencia=l.vta_secuencia  "
   End If
   

End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "   and m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "   and   m.mov_terminal  = " & strTERMINAL & " "
End If
sq = sq & "       and  m.mov_tipomov = d.mov_tipomov   " & _
"                 and  d.mov_tipomov  = 'AL'   " & _
" group by d.vta_coddif,d.vta_glosadif,m.mov_tipomov,d.vta_order" & _
" union "                   ' Xintec Nuevo codigo Concepto "TB - Devolucion Inet" 21-12-2017
sq = sq & " select " & _
"  d.VTA_CODDIF" & _
" ,d.VTA_GLOSADIF" & _
" ,sum(m.mov_monto) as mov_monto" & _
" ,d.vta_order" & _
" ,m.mov_tipomov" & _
" from   vta_" & Flg_Pais$ & "movdet m , vta_" & Flg_Pais$ & "concepdif d" & _
" where  m.mov_fecha  = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
" "
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "   and m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "   and   m.mov_terminal  = " & strTERMINAL & " "
End If
sq = sq & "       and  m.mov_tipomov = d.mov_tipomov   " & _
"                 and  d.mov_tipomov  in ('TB')  " & _
" group by d.vta_coddif,d.vta_glosadif,m.mov_tipomov,d.vta_order" & _
"  "


sq = sq & " ) A  GROUP BY A.VTA_CODDIF ,A.VTA_GLOSADIF     ,A.VTA_ORDER    ,A.MOV_TIPOMOV  "
sq = sq & " Order by 4 "


StrCompensado = sq
End Function
Public Function StrorDetMovComp(ByVal strFecha As String, ByVal strTipo) As String
    Dim StrFechaini As String
Dim StrFechaFin As String



If Flg_Pais$ = "" Or Flg_Pais$ = "CHI" Or Flg_Pais$ = "CMCL" Then

        sq = sq & " select  x.PLOCAL  ,x.PNOMLOCAL  ,sum(MONTOBANCO),sum(MONTOPROSEGUR),sum(MONTOCAD),sum(DIFERENCIA) "
        sq = sq & "from ( select   case gr.vta_grupo when 0 then  a.XLOCAL  else gr.vta_grupo end  as  PLOCAL "
        sq = sq & " ,case gr.vta_grupo when 0 then a.XNOMLOCAL   else gr.vta_descripcion  end as  PNOMLOCAL "
        sq = sq & " ,a.MONTOBANCO     , a.MONTOPROSEGUR    , a.MONTOCAD     , a.DIFERENCIA "
        sq = sq & " from ( "

End If

sq = sq & " select piv.XLOCAL, "
sq = sq & "  piv.XNOMLOCAL,"
sq = sq & "  nvl(bco.XMONTO, 0) as MontoBanco,"
sq = sq & "  nvl(prd.XMONTO, 0) as MontoProsegur,"
sq = sq & "  nvl(prs.XMONTO, 0) as MontoCad,"
sq = sq & "  (nvl(bco.XMONTO, 0) - "
If strTipo = "2" Then
    sq = sq & "       (nvl(prd.XMONTO, 0)    )) as Diferencia"
Else
    sq = sq & "       (nvl(prd.XMONTO, 0) + nvl(prs.XMONTO, 0) )) as Diferencia"
End If
sq = sq & "    from (select /*+ index (t,IND_VTA_DEPBANCO_ALT_01)*/ t.vta_local AS XLOCAL, sum(t.dep_mmontopagado) as XMONTO"
sq = sq & "    from vta_" & Flg_Pais$ & "DEPBANCO t"
sq = sq & "    where t.dep_dfechapago = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')"
sq = sq & "    and t.dep_nmoneda =   " & (CInt(strTipo) - 1)
sq = sq & "    group by t.vta_local) bco,"
sq = sq & ""

' Dim StrFechaini, StrFechafin As String
Call FuncionFechas(strFecha, StrFechaini, StrFechaFin)
'PRV_FECHACONTABLE
sq = sq & "  (select /*+ index(p, IND_VTA_" & Flg_Pais$ & "PRD_ALT_10)*/   p.prv_local as XLOCAL," '/*+ index(p, IND_VTA_" & Flg_Pais$ & "PRD_ALT_07)*/
sq = sq & "  sum(p.prv_montosobre + p.prv_montodif) As Xmonto"
sq = sq & "  From vta_" & Flg_Pais$ & "prd p"
sq = sq & "  where p.PRV_FECHACONTABLE  =  to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and p.PRV_LOCAL IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If

'sq = sq & "  where p.prv_fechavta  between  to_date('" & Format(StrFechaini, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
'sq = sq & "    and  to_date('" & Format(StrFechaFin, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
If Flg_Pais$ = "ARG" Or Flg_Pais$ = "SOAR" Or Flg_Pais$ = "SOUY" Then
    sq = sq & "    and  p.prv_tiporec = 'F8' and p.prv_tiposobre in (  'EFE')"
Else
    If strTipo = "1" Then
       sq = sq & "    and  p.prv_tiporec = 'F8' and p.prv_tiposobre in ('CHE', 'EFE')"
    Else
       sq = sq & "    and  p.prv_tiporec = 'DOL' and p.prv_tiposobre in ('OTR')"
    End If
    
End If
sq = sq & "  group by p.prv_local) prd,"

'sq = sq & "  (select /*+ index(s,IND_VTA_" & Flg_Pais$ & "PRS_ALT_03) */ s.prs_nlocal AS XLOCAL, sum(s.prs_mmontodep) as XMONTO"
'sq = sq & "  from vta_" & Flg_Pais$ & "prs s"
'sq = sq & "  where s.prs_dfecctb = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "') and"
'sq = sq & "  s.prv_tiporec = 'CAD'"
'sq = sq & "  group by s.prs_nlocal) prs,"
If strTipo = "2" Then
'        sq = sq & "  ( select p.mex_local AS XLOCAL  ,  sum(p.mex_monto )  as XMONTO "
'        sq = sq & " from vta_" & Flg_Pais$ & "recmex p "
'        sq = sq & " where  p.mex_fecha   =  to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
'        sq = sq & "  group by  p.mex_local  )  prs,  "

    sq = sq & "(select r.mex_local AS XLOCAL"
    sq = sq & "    ,sum(r.mex_cantidad)  as XMONTO "
    sq = sq & " from vta_" & Flg_Pais$ & "recmex r "
    sq = sq & "  , vta_" & Flg_Pais$ & "sobreprd s "
    sq = sq & "  , vta_" & Flg_Pais$ & "prd p "
    sq = sq & "  Where r.mex_secuencia  = s.sob_secuencia"
    sq = sq & "  and r.mex_local        = s.sob_local"
    sq = sq & "  and r.mex_fecha        = s.sob_fecha_venta"
    sq = sq & "  and s.sob_tipo_sobre   = 2   "
    sq = sq & " and r.id_mdareg        = 305  "
    'SRF 167735 - F8 Sodimac ARG
    If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
        sq = sq & " and r.mex_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
    End If
    sq = sq & "    and  p.prv_tiporec = 'DOL' and p.prv_tiposobre in ('OTR')"
  '  sq = sq & "  and  s.prv_sobre = p.prv_sobre  "
    sq = sq & "  and  s.sob_codigobarra=p.sob_codigobarra  "
'   sq = sq & " and p.prv_tiporec      = 'DOL'"
' ---and s.prv_sobre        = p.prv_sobre
    sq = sq & " and s.sob_fecha_venta = p.prv_fechavta"
    sq = sq & "  and s.sob_local       = p.prv_local"
    sq = sq & " and p.prv_fechacontable =  to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
    sq = sq & "  group by r.mex_local ) prs, "

Else
        sq = sq & "  ( select /*+ index(s,IND_TES_CCHEQUE_N02 ) */  "
        sq = sq & "  s.c_local_srx AS XLOCAL  "
        sq = sq & "  ,sum(s.m_monto) as XMONTO"
        sq = sq & " from tes_ccheque  s "
        sq = sq & " where s.d_fecvencto  between  to_date('" & Format(StrFechaini, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
        sq = sq & "    and  to_date('" & Format(StrFechaFin, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
        'sq = sq & " and s.c_local_srx ="
        sq = sq & " and s.c_estado = 3  "  '  estado depositado
        sq = sq & " and s.a_pais = '" & VG_COD_PAIS & "'"
        sq = sq & " and s.c_idempresa =  " & IIf(Flg_Pais$ = "" Or Flg_Pais$ = "CHI" Or Flg_Pais$ = "CMCL", "971878", VG_COD_EMPRESA)
        sq = sq & " and s.A_CODMONEDA = 'CLP'   "
        sq = sq & "group by s.c_local_srx  )  prs, "
End If


'sq = sq & "  (select m.mov_local AS XLOCAL, sum(m.mov_monto) as XMONTO"
'sq = sq & "  from vta_" & Flg_Pais$ & "movdet m"
'sq = sq & "  where m.mov_fecha = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "') and"
'sq = sq & "  m.mov_tipomov = 'CR'"
'sq = sq & "  group by m.mov_local) mov,"

sq = sq & "  (select /*+ index (t,IND_VTA_" & Flg_Pais$ & "DEPBANCO_ALT_01)*/ t.vta_local AS XLOCAL,"
sq = sq & "  nvl((select l.vta_alias"
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & "  from vta_" & Flg_Pais$ & "locales2 l"
Else
    sq = sq & "  from vta_" & Flg_Pais$ & "locales l"
End If
sq = sq & "  where l.vta_cod_local = t.vta_local),"
sq = sq & "  to_char(t.vta_local) || ' LOCAL DESCONOCIDO') as XNOMLOCAL"
sq = sq & "  from vta_" & Flg_Pais$ & "DEPBANCO t"
sq = sq & "  where t.dep_dfechapago = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')"
sq = sq & "    and t.dep_nmoneda  =   " & (CInt(strTipo) - 1)
sq = sq & "  group by t.vta_local"

sq = sq & "  Union"
sq = sq & "  select /*+ index(p, IND_VTA_" & Flg_Pais$ & "PRD_ALT_10)*/   p.prv_local as XLOCAL," '/*+ index(p, IND_VTA_" & Flg_Pais$ & "PRD_ALT_07)*/
sq = sq & "  nvl((select l.vta_alias"
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & "  from vta_" & Flg_Pais$ & "locales2 l"
Else
    sq = sq & "  from vta_" & Flg_Pais$ & "locales l"
End If
sq = sq & "  where l.vta_cod_local = p.prv_local),"
sq = sq & "  to_char(p.prv_local) || 'LOCAL DESCONOCIDO') as XNOMLOCAL"
sq = sq & "  From vta_" & Flg_Pais$ & "prd p"
sq = sq & "  where p.PRV_FECHACONTABLE  =  to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and p.PRV_LOCAL IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If

'sq = sq & "  where p.prv_fechavta  between  to_date('" & Format(StrFechaini, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
'sq = sq & "    and  to_date('" & Format(StrFechaFin, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "

If Flg_Pais$ = "ARG" Or Flg_Pais$ = "SOAR" Or Flg_Pais$ = "SOUY" Then
    sq = sq & "    and  p.prv_tiporec = 'F8' and p.prv_tiposobre in (  'EFE')"
Else
    'sq = sq & "    and  p.prv_tiporec = 'F8' and p.prv_tiposobre in ('CHE', 'EFE')"
    If strTipo = "1" Then
       sq = sq & "    and  p.prv_tiporec = 'F8' and p.prv_tiposobre in ('CHE', 'EFE')"
    Else
       sq = sq & "    and  p.prv_tiporec = 'DOL' and p.prv_tiposobre in ('OTR')"
    End If
    
End If


 
sq = sq & "  group by p.prv_local"
sq = sq & "  Union"


'sq = sq & "  select /*+ index(s,IND_" & Flg_Pais$ & "VTA_PRS_ALT_03) */ s.prs_nlocal AS XLOCAL,"
'sq = sq & "  nvl((select l.vta_alias"
'sq = sq & "  from vta_" & Flg_Pais$ & "locales l"
'sq = sq & "  where l.vta_cod_local = s.prs_nlocal),"
'sq = sq & "  to_char(s.prs_nlocal) || ' LOCAL DESCONOCIDO') as XNOMLOCAL"
'sq = sq & "  from vta_" & Flg_Pais$ & "prs s"
'sq = sq & "  where s.prs_dfecctb = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "') and"
'sq = sq & "  s.prv_tiporec = 'CAD'"
'sq = sq & "  group by s.prs_nlocal"

If strTipo = "2" Then
    
'    sq = sq & " select   "
'    sq = sq & "  s.mex_local AS  XLOCAL, "
'    sq = sq & "  nvl((select l.vta_alias"
'    sq = sq & "  from vta_" & Flg_Pais$ & "locales l"
'    sq = sq & "  where l.vta_cod_local = s.mex_local),"
'    sq = sq & "  to_char(s.mex_local) || ' LOCAL DESCONOCIDO') as XNOMLOCAL"
'    sq = sq & " from vta_" & Flg_Pais$ & "recmex s "
'    sq = sq & " where s.mex_fecha  =  to_date('" & Format(StrFechaini, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
'    sq = sq & "group by s.mex_local    "
    
  
    
    sq = sq & "  select r.mex_local AS XLOCAL,"
    sq = sq & "      nvl((select l.vta_alias"
    'SRF 167735 - F8 Sodimac ARG
    If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
        sq = sq & " from vta_" & Flg_Pais$ & "locales2 l"
    Else
        sq = sq & " from vta_" & Flg_Pais$ & "locales l"
    End If
    sq = sq & " where l.vta_cod_local =  r.mex_local ),"
    sq = sq & " to_char(r.mex_local) || ' LOCAL DESCONOCIDO') as XNOMLOCAL"
    sq = sq & " from vta_" & Flg_Pais$ & "recmex r"
    sq = sq & "  , vta_" & Flg_Pais$ & "sobreprd s"
    sq = sq & "  , vta_" & Flg_Pais$ & "prd p"
    sq = sq & "  Where r.mex_secuencia  = s.sob_secuencia"
    sq = sq & "  and r.mex_local        = s.sob_local"
    sq = sq & "  and r.mex_fecha        = s.sob_fecha_venta"
    sq = sq & "  and s.sob_tipo_sobre   = 2   "
    sq = sq & " and r.id_mdareg        = 305  "
    'sq = sq & " and p.prv_tiporec      = 'DOL'"
    sq = sq & " and  p.prv_tiporec = 'DOL' and p.prv_tiposobre in ('OTR')"
' ---and s.prv_sobre        = p.prv_sobre
    sq = sq & " and s.sob_fecha_venta = p.prv_fechavta"
    sq = sq & "  and s.sob_local       = p.prv_local"
    sq = sq & " and p.prv_fechacontable =  to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
    'SRF 167735 - F8 Sodimac ARG
    If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
        sq = sq & " and p.PRV_LOCAL IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
    End If
    sq = sq & "  group by r.mex_local "
Else
    sq = sq & "    select /*+ index(s,IND_TES_CCHEQUE_N02 ) */  "
    sq = sq & "  s.c_local_srx AS  XLOCAL, "
    sq = sq & "  nvl((select l.vta_alias"
    'SRF 167735 - F8 Sodimac ARG
    If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
        sq = sq & "  from vta_" & Flg_Pais$ & "locales2 l"
    Else
        sq = sq & "  from vta_" & Flg_Pais$ & "locales l"
    End If
    sq = sq & "  where l.vta_cod_local = s.c_local_srx),"
    sq = sq & "  to_char(s.c_local_srx) || ' LOCAL DESCONOCIDO') as XNOMLOCAL"
    sq = sq & " from tes_ccheque  s "
    sq = sq & " where s.d_fecvencto  between  to_date('" & Format(StrFechaini, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
    sq = sq & "    and  to_date('" & Format(StrFechaFin, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
    sq = sq & " and s.c_estado = 3  "  '  estado depositado
    sq = sq & " and s.a_pais = '" & VG_COD_PAIS & "'"
    sq = sq & " and s.c_idempresa =    " & IIf(Flg_Pais$ = "" Or Flg_Pais$ = "CHI" Or Flg_Pais$ = "CMCL", "971878", VG_COD_EMPRESA)
    sq = sq & " and s.A_CODMONEDA = 'CLP'   "
    'SRF 167735 - F8 Sodimac ARG
    If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
        sq = sq & " and s.c_local_srx IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
    End If
    sq = sq & "group by s.c_local_srx    "
End If


'sq = sq & "  Union"
'sq = sq & "  select m.mov_local AS XLOCAL,"
'sq = sq & "  nvl((select l.vta_alias"
'sq = sq & "  from vta_" & Flg_Pais$ & "locales l"
'sq = sq & "  where l.vta_cod_local = m.mov_local),"
'sq = sq & "  to_char(m.mov_local) || ' LOCAL DESCONOCIDO') as XNOMLOCAL"
'sq = sq & "  from vta_" & Flg_Pais$ & "movdet m"
'sq = sq & "  where m.mov_fecha = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "') and"
'sq = sq & "  m.mov_tipomov = 'CR'"
'sq = sq & "  group by m.mov_local"
sq = sq & "  ) piv"
sq = sq & " where prd.XLOCAL(+) = piv.XLOCAL"
sq = sq & "   and prs.XLOCAL(+) = piv.XLOCAL"
sq = sq & "   and bco.XLOCAL(+) = piv.XLOCAL"
'sq = sq & "   and mov.XLOCAL(+) = piv.XLOCAL"


If Flg_Pais$ = "" Or Flg_Pais$ = "CHI" Or Flg_Pais$ = "CMCL" Then

        sq = sq & " ) a , vta_gruposprd gr     where  a.XLOCAL = gr.vta_cod_local  ) x  group by     x.PLOCAL  ,x.PNOMLOCAL  order by  x.PLOCAL "
 

End If

'sq = sq & " order by 2"
   
StrorDetMovComp = sq
 
End Function
Public Function StrContableCco(ByVal strFecha As String, ByVal strTipo As String) As String


sq = " select t.vta_nlocal"
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " ,nvl((select distinct l.vta_alias from vta_" & Flg_Pais$ & "locales2 l where l.vta_cod_local = t.vta_nlocal), t.vta_nlocal || '- No-Definido') as alias "
Else
    sq = sq & " ,nvl((select distinct l.vta_alias from vta_" & Flg_Pais$ & "locales l where l.vta_cod_local = t.vta_nlocal), t.vta_nlocal || '- No-Definido') as alias "
End If
sq = sq & " , t.vta_nmonto_bco "
sq = sq & " , t.vta_nmonto_prd "
sq = sq & " , t.vta_nmonto_cad "
sq = sq & " , t.vta_nmonto_dif "
sq = sq & "  from vta_" & Flg_Pais$ & "conciliacion t "
sq = sq & "  where  t.vta_dfecha   = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')"
sq = sq & "    and  t.vta_ctipomov = " & strTipo
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and t.VTA_NLOCAL IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
 
sq = sq & " order by 2"
   
StrContableCco = sq
 
End Function
Public Function StrContabledatos(ByVal strFecha As String, ByVal SrtCTIPOMOV As String) As String
   
sq = "   "
sq = sq & " select"
sq = sq & "  ' '  as STATUS"
sq = sq & " ,' ' as RECORD_TYPE"
sq = sq & " ,(select p.vta_xglosa from vta_" & Flg_Pais$ & "param p where p.vta_ccodtipo=300 and p.vta_ccodigo=3 ) as LOCKBOX_NUMBER"
sq = sq & " ,1                    as ITEM_NUMBER"
sq = sq & " ,a.VTA_DFECHACONTABLE as DEPOSIT_DATE"
sq = sq & " ,a.MONTO                as REMITTANCE_AMOUNT"
sq = sq & " ,((select p.vta_xglosa from vta_" & Flg_Pais$ & "param p where p.vta_ccodtipo=300 and p.vta_ccodigo=7 ) || to_char(a.VTA_DFECHACONTABLE ,'yyyymmdd')"
sq = sq & "  || '-' || to_char(a.NUMEROTXR )  ) as CHECK_NUMBER"
sq = sq & " ,'CLP' as CURRENCY_CODE"
sq = sq & ", ' '  as CUSTOMER_NUMBER"
sq = sq & " ,a.VTA_DFECHACONTABLE as RECEIPT_DATE"
sq = sq & " ,' ' as INVOICE1"
sq = sq & " ,' ' as AMOUNT_APPLIED1"
sq = sq & " ,' ' as INVOICE2"
sq = sq & " ,' ' as AMOUNT_APPLIED2"
sq = sq & " ,' ' as A_ADICIONAL1"
sq = sq & " ,(select p.vta_xglosa from vta_" & Flg_Pais$ & "param p where p.vta_ccodtipo=300 and p.vta_ccodigo=16 ) as  A_ADICIONAL2"
sq = sq & " ,(select p.vta_xglosa from vta_" & Flg_Pais$ & "param p where p.vta_ccodtipo=300 and p.vta_ccodigo=17 ) as A_ADICIONAL3"
sq = sq & " ,' ' as A_ADICIONAL4"
sq = sq & " ,' ' as A_ADICIONAL5"
sq = sq & " ,(select p.vta_xglosa from vta_" & Flg_Pais$ & "param p where p.vta_ccodtipo=300 and p.vta_ccodigo=20 )    as A_ADICIONAL6"
sq = sq & " ,' ' as A_ADICIONAL7"
sq = sq & " ,' ' as A_ADICIONAL8"
sq = sq & " ,' ' as A_ADICIONAL9"
sq = sq & " ,' ' as A_ADICIONAL10"
sq = sq & " ,' ' as A_ADICIONAL11"
sq = sq & " ,' ' as A_ADICIONAL12"
sq = sq & " ,((select p.vta_xglosa from vta_" & Flg_Pais$ & "param p where p.vta_ccodtipo=300 and p.vta_ccodigo=27 )"
sq = sq & " || to_char(a.VTA_DFECHACONTABLE ,'yyyymmdd')"
sq = sq & " || to_char(a.NUMEROTXR ))"
sq = sq & " as C_ID_PROCESO"
sq = sq & " , (select p.vta_xglosa from vta_" & Flg_Pais$ & "param p where p.vta_ccodtipo=300 and p.vta_ccodigo=28 )   C_ORIGEN_CARGA"
sq = sq & " , 'CARGADO' as C_ESTADO"
sq = sq & ", sysdate as D_FECHA_CREACION"
sq = sq & " ,(select p.vta_xglosa from vta_" & Flg_Pais$ & "param p where p.vta_ccodtipo=300 and p.vta_ccodigo=31 )  as C_TIPO"
sq = sq & " from       ("
sq = sq & "    select"
sq = sq & "    c.vta_dfechacontable"
sq = sq & "    , sum(c.vta_nmonto_cad) as monto"
sq = sq & "    ,count(*) as Numerotxr"
sq = sq & "     from vta_" & Flg_Pais$ & "conciliacion c"
sq = sq & "    where c.vta_dfecha   = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')"
sq = sq & "    group by c.vta_dfechacontable"
sq = sq & "   ) a"

sq = sq & "  Union  "
 
sq = sq & " select"
sq = sq & " ' '  as STATUS"
sq = sq & "  "
sq = sq & " ,' ' as RECORD_TYPE"
sq = sq & " ,(select p.vta_xglosa from vta_" & Flg_Pais$ & "param p where p.vta_ccodtipo=301 and p.vta_ccodigo=3 ) as LOCKBOX_NUMBER"
sq = sq & " ,1       as ITEM_NUMBER"
sq = sq & " "
sq = sq & " ,a.VTA_DFECHACONTABLE as DEPOSIT_DATE"
sq = sq & " ,a.MONTO                as REMITTANCE_AMOUNT"
sq = sq & " ,((select p.vta_xglosa from vta_" & Flg_Pais$ & "param p where p.vta_ccodtipo=301 and p.vta_ccodigo=7 ) || to_char(a.VTA_DFECHACONTABLE ,'yyyymmdd')"
sq = sq & " || '-' || to_char(a.NUMEROTXR )  ) as CHECK_NUMBER"
sq = sq & " ,'CLP' as CURRENCY_CODE"
sq = sq & " , (select p.vta_xglosa from vta_" & Flg_Pais$ & "param p where p.vta_ccodtipo=301 and p.vta_ccodigo=9 )  as CUSTOMER_NUMBER"
sq = sq & " ,a.VTA_DFECHACONTABLE as RECEIPT_DATE"

sq = sq & "  "

sq = sq & " ,' ' as INVOICE1"
sq = sq & " ,' ' as AMOUNT_APPLIED1"
sq = sq & " ,' ' as INVOICE2"
sq = sq & " ,' ' as AMOUNT_APPLIED2"
sq = sq & " ,' ' as A_ADICIONAL1"
sq = sq & " ,(select p.vta_xglosa from vta_" & Flg_Pais$ & "param p where p.vta_ccodtipo=300 and p.vta_ccodigo=16 ) as  A_ADICIONAL2"
sq = sq & " ,(select p.vta_xglosa from vta_" & Flg_Pais$ & "param p where p.vta_ccodtipo=301 and p.vta_ccodigo=17 ) as A_ADICIONAL3"
sq = sq & " ,' ' as A_ADICIONAL4"
sq = sq & " ,' ' as A_ADICIONAL5"
sq = sq & " "
sq = sq & " ,(select p.vta_xglosa from vta_param p where p.vta_ccodtipo=301 and p.vta_ccodigo=20 ) as A_ADICIONAL6 "
sq = sq & " "
sq = sq & " ,' ' as A_ADICIONAL7"
sq = sq & " ,' ' as A_ADICIONAL8"
sq = sq & " ,' ' as A_ADICIONAL9"
sq = sq & " ,' ' as A_ADICIONAL10"
sq = sq & " ,' ' as A_ADICIONAL11"
sq = sq & " ,' ' as A_ADICIONAL12"
sq = sq & ""
sq = sq & " ,((select p.vta_xglosa from vta_param p where p.vta_ccodtipo=301 and p.vta_ccodigo=27 ) "
sq = sq & " || to_char(a.VTA_DFECHACONTABLE ,'yyyymmdd')"
sq = sq & " || to_char(a.NUMEROTXR ))"
sq = sq & "as C_ID_PROCESO"
sq = sq & " , (select p.vta_xglosa from vta_" & Flg_Pais$ & "param p where p.vta_ccodtipo=301 and p.vta_ccodigo=28 )   C_ORIGEN_CARGA"
sq = sq & " , 'CARGADO' as C_ESTADO"
sq = sq & " , sysdate as D_FECHA_CREACION"
sq = sq & " ,(select p.vta_xglosa from vta_" & Flg_Pais$ & "param p where p.vta_ccodtipo=301 and p.vta_ccodigo=31 )  as C_TIPO"
sq = sq & " from       ("
sq = sq & "  select "
sq = sq & "   c.vta_dfechacontable "
sq = sq & " , (sum(c.vta_nmonto_bco) - sum(c.vta_nmonto_cad)) as monto "
sq = sq & " ,count(*) as Numerotxr "
sq = sq & " from vta_conciliacion c "
sq = sq & " where c.vta_dfecha = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "') "
sq = sq & " group by c.vta_dfechacontable "
sq = sq & "   ) a "
   
   
   
   
   
   
   
   
   
   
   
StrContabledatos = sq
 
End Function

Public Function StrBanco(ByVal strFecha As String, ByVal StrLocal As String, ByVal strTipo As String) As String

sq = "  select /*+ index (t,IND_VTA_" & Flg_Pais$ & "DEPBANCO_ALT_01)*/"
sq = sq & "  t.dep_dfechapago"
sq = sq & " ,t.dep_dfechaenvio"
sq = sq & " ,t.vta_codprs"
sq = sq & " ,t.vta_local"
sq = sq & " ,t.DEP_NNUMCONTRATO"
sq = sq & " ,t.dep_crutdeudor"
sq = sq & " ,t.dep_cnombredeudor"
sq = sq & " ,t.dep_mmontopagado  "
sq = sq & "  from vta_" & Flg_Pais$ & "DEPBANCO t "
sq = sq & "  where t.dep_dfechapago  = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')"
sq = sq & "   and  t.vta_local =  " & StrLocal
If strTipo = "Dolar" Then
    sq = sq & "    and t.dep_nmoneda = 1 "
Else
    sq = sq & "    and t.dep_nmoneda = 0 "
End If
   
StrBanco = sq
 
End Function
Public Function StrPrd(ByVal strFecha As String, ByVal StrLocal As String, ByVal strTipo As String) As String


sq = "  select /*+ index(p, IND_" & Flg_Pais$ & "VTA_ARGPRD_ALT_10)*/"
sq = sq & "  p.PRV_FECHACONTABLE"
sq = sq & " ,p.prv_fechavta"
sq = sq & " ,p.prv_prsloc"
sq = sq & " ,p.prv_local"
sq = sq & " ,p.prv_sobre"
sq = sq & " ,p.prv_numdeposito"
sq = sq & " ,p.prv_nomcta"
sq = sq & " ,(p.prv_montosobre + p.prv_montodif) As Xmonto"
sq = sq & "  From vta_" & Flg_Pais$ & "prd p"
sq = sq & " where p.PRV_FECHACONTABLE = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')"

If Flg_Pais$ = "ARG" Or Flg_Pais$ = "SOAR" Or Flg_Pais$ = "SOUY" Then
    sq = sq & "  and    p.prv_tiporec = 'F8'  "
    sq = sq & "  and p.prv_tiposobre in ('EFE')"
Else
    If strTipo = "Dolar" Then
        sq = sq & "  and    p.prv_tiporec = 'DOL'  "
        sq = sq & "  and p.prv_tiposobre = 'OTR' "
    Else
        sq = sq & "  and    p.prv_tiporec = 'F8'  "
        sq = sq & "  and p.prv_tiposobre   in ('CHE', 'EFE')"
   End If


    
End If
 sq = sq & " and  p.prv_local =  " & StrLocal
          
 
   
StrPrd = sq
 
End Function
Public Function StrContableCcolocal(ByVal strFecha As String, ByVal StrLocal As String, ByVal strTipo As String) As String


sq = " select t.vta_dfecha ,t.vta_nlocal"
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " ,nvl((select distinct l.vta_alias from vta_" & Flg_Pais$ & "locales2 l where l.vta_cod_local = t.vta_nlocal),'Local - ' || t.vta_nlocal)  as alias "
Else
    sq = sq & " ,nvl((select distinct l.vta_alias from vta_" & Flg_Pais$ & "locales l where l.vta_cod_local = t.vta_nlocal),'Local - ' || t.vta_nlocal)  as alias "
End If
sq = sq & " , t.vta_nmonto_bco "
sq = sq & " , t.vta_nmonto_prd "
sq = sq & " , t.vta_nmonto_cad "
sq = sq & " , ( t.vta_nmonto_dif + "
sq = sq & "   (select  nvl(  sum(m.mov_monto) ,0) "
sq = sq & "    from vta_" & Flg_Pais$ & "movdet m  "
sq = sq & "    where m.mov_fecha = t.vta_dfecha "
sq = sq & "      and m.mov_tipomov = 'CD' "
sq = sq & "      and m.mov_numnc =   " & strTipo
sq = sq & "      and m.mov_local  = t.vta_nlocal  "
sq = sq & "  ) )  as vta_nmonto_dif   "
sq = sq & "  from vta_" & Flg_Pais$ & "conciliacion t "
sq = sq & "  where t.vta_dfecha   = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')"
sq = sq & "   and  t.vta_ctipomov = " & strTipo
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and t.vta_nlocal IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If StrLocal <> "" Then
   sq = sq & "    and t.vta_nlocal  = " & StrLocal
End If
 
sq = sq & " order by 2"
   
StrContableCcolocal = sq
 
End Function
Public Function FuncGlosaTarjeta(ByVal codigo_tarjeta As String) As String
FuncGlosaTarjeta = ""
On Error GoTo salir
Set InforDetTarjeta = CreateObject("ADODB.Recordset")
With InforDetTarjeta
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
 
'If Flg_Pais$ = "ARG" or Flg_Pais$ = "SOAR" or  Flg_Pais$ = "SOUY" or Flg_Pais$ = "SOAR" or  Flg_Pais$ = "SOUY" Then
'
'    sq = " select d.vta_cod_tarj, " & _
'         "        d.vta_glo_traj  " & _
'         " from vta_" & Flg_Pais$ & "dettarj d  " & _
'         " Where d.vta_cod_tarj = " & codigo_tarjeta
'
'
'
'ElseIf Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM"  Or Flg_Pais$ = "FAOR" Or Flg_Pais$ = "HTPE" Then

    sq = " select d.vta_cod_tarj, " & _
         "        d.vta_glo_traj " & _
         " from vta_" & Flg_Pais$ & "dettarj d  " & _
         " Where d.vta_cod_tarj = " & codigo_tarjeta & _
         " Order by d.vta_cod_tarj"

'End If
                            
                            
FuncGlosaTarjeta = ""
Call InforDetTarjeta.Open(sq)
 
Do While Not InforDetTarjeta.EOF

   FuncGlosaTarjeta = Trim(InforDetTarjeta.Fields(1))
   InforDetTarjeta.MoveNext
   Exit Do
Loop
   
Set InforDetTarjeta.ActiveConnection = Nothing
InforDetTarjeta.Close
Exit Function

salir:
    
    Set InforDetTarjeta.ActiveConnection = Nothing
    FuncGlosaTarjeta = ""
    SystemMsg = "Problemas de comunicacion con servidor,Informacion de tarjeta "
    frmLogOraError.Show 1
    Exit Function
End Function
Public Function StrSumCompensado(ByVal strFecha As String, ByVal StrLocal As String, ByVal strTERMINAL As String, ByVal StrCierrey As String) As String
Dim sq As String
StrSumCompensado = ""

' subquery para mov TC calcula la diferencia entre los compensado y por compensar
sq = " select " & _
" " & _
" " & _
" (  nvl(( select  sum(m.mov_monto)" & _
"            from   vta_" & Flg_Pais$ & "movdet m" & _
"            where m.MOV_FECHA      = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "     and m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "    and m.mov_terminal  = " & strTERMINAL & " "
End If

If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If


'sq = sq & "    and m.MOV_REGUL = 'S'" & _

sq = sq & "   and m.mov_tipomov = 'TC' ),0)   - " & _
"      nvl((  select  sum(mov.mov_monto)" & _
"             from   vta_" & Flg_Pais$ & "movdet mov" & _
"             where mov.MOV_FECHAREG = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "     and mov.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and mov.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "     and mov.mov_terminal  = " & strTERMINAL & " "
End If
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and mov.mov_cierrey  = " & StrCierrey & " "
End If

sq = sq & "     and mov.MOV_REGUL = 'S' and   mov.mov_tipomov = 'TC'),0) )" & _
"  as mov_monto" & _
" ,d.mov_tipomov " & _
" " & _
" from  vta_" & Flg_Pais$ & "concepdif d" & _
" where d.mov_tipomov = 'TC'" & _
" union "



' subquery para mov SN calcula la diferencia entre los compensado y por compensar
sq = sq & " select " & _
" " & _
" " & _
" ( nvl(( select  sum(m.mov_monto)" & _
"          from   vta_" & Flg_Pais$ & "movdet m" & _
"          where   m.MOV_FECHA      = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and   m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "  and   m.mov_terminal  = " & strTERMINAL & " "
End If
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If

sq = sq & "  and   m.MOV_REGUL = 'S'" & _
"            and   m.mov_tipomov = 'SN' ),0)    -" & _
"    nvl(( select  sum(mov.mov_monto)" & _
"          from   vta_" & Flg_Pais$ & "movdet mov" & _
"          where mov.MOV_FECHAREG   = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and mov.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and mov.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "  and mov.mov_terminal  = " & strTERMINAL & " "
End If
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and mov.mov_cierrey  = " & StrCierrey & " "
End If

sq = sq & "  and mov.MOV_REGUL = 'S'" & _
"            and mov.mov_tipomov = 'SN'),0) )" & _
" as mov_monto" & _
" ,d.mov_tipomov " & _
" " & _
" from  vta_" & Flg_Pais$ & "concepdif d" & _
" where  d.mov_tipomov = 'SN'" & _
" union "

' subquery para mov AF calcula la diferencia entre los compensado y por compensar
'sq = sq & " select " & _
'" " & _
'" " & _
'" ( nvl(( select  sum(m.mov_monto)" & _
'"          from   vta_" & Flg_Pais$ & "movdet m" & _
'"          where   m.MOV_FECHA      = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
'If Gopcion = "T" Or Gopcion = "G" Then
'    sq = sq & "  and   m.mov_local  = " & StrLocal & " "
'End If
'If Gopcion = "T" Then
'    sq = sq & "  and   m.mov_terminal  = " & StrTerminal & " "
'End If
'If FormVariable.Name = VG_PantaForm3Y And Trim(StrCierrey) <> "" Then
'    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
'End If
'
'sq = sq & "  and   m.MOV_REGUL = 'S'   and m.mov_vbpor='S'  " & _
'"            and   m.mov_tipomov = 'AF' ),0)    -" & _
'"    nvl(( select  sum(mov.mov_monto)" & _
'"          from   vta_" & Flg_Pais$ & "movdet mov" & _
'"          where mov.MOV_FECHAREG   = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
'If Gopcion = "T" Or Gopcion = "G" Then
'    sq = sq & "  and mov.mov_local  = " & StrLocal & " "
'End If
'If Gopcion = "T" Then
'    sq = sq & "  and mov.mov_terminal  = " & StrTerminal & " "
'End If
'If FormVariable.Name = VG_PantaForm3Y And Trim(StrCierrey) <> "" Then
'    sq = sq & "    and mov.mov_cierrey  = " & StrCierrey & " "
'End If
'
'sq = sq & "  and mov.MOV_REGUL = 'S'   and mov.mov_vbpor='S' " & _
'"            and mov.mov_tipomov = 'AF'),0) )" & _
'" as mov_monto" & _
'" ,d.mov_tipomov " & _
'" " & _
'" from  vta_" & Flg_Pais$ & "concepdif d" & _
'" where  d.mov_tipomov = 'AF'" & _
'" union "

'' subquery para mov DV calcula la diferencia entre los compensado y por compensar
'sq = sq & " select " & _
'" " & _
'" " & _
'" ( nvl(( select  sum(m.mov_monto)" & _
'"          from   vta_" & Flg_Pais$ & "movdet m" & _
'"          where   m.MOV_FECHA      = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
'If Gopcion = "T" Or Gopcion = "G" Then
'    sq = sq & "  and   m.mov_local  = " & StrLocal & " "
'End If
'If Gopcion = "T" Then
'    sq = sq & "  and   m.mov_terminal  = " & StrTerminal & " "
'End If
'If FormVariable.Name = VG_PantaForm3Y And Trim(StrCierrey) <> "" Then
'    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
'End If
'
'sq = sq & "  and   m.MOV_REGUL = 'S'" & _
'"            and   m.mov_tipomov = 'DV' ),0)    -" & _
'"    nvl(( select  sum(mov.mov_monto)" & _
'"          from   vta_" & Flg_Pais$ & "movdet mov" & _
'"          where mov.MOV_FECHAREG   = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
'If Gopcion = "T" Or Gopcion = "G" Then
'    sq = sq & "  and mov.mov_local  = " & StrLocal & " "
'End If
'If Gopcion = "T" Then
'    sq = sq & "  and mov.mov_terminal  = " & StrTerminal & " "
'End If
'If FormVariable.Name = VG_PantaForm3Y And Trim(StrCierrey) <> "" Then
'    sq = sq & "    and mov.mov_cierrey  = " & StrCierrey & " "
'End If
'
'sq = sq & "  and mov.MOV_REGUL = 'S'" & _
'"            and mov.mov_tipomov = 'DV'),0) )" & _
'" as mov_monto" & _
'" ,d.mov_tipomov " & _
'" " & _
'" from  vta_" & Flg_Pais$ & "concepdif d" & _
'" where  d.mov_tipomov = 'DV'" & _
'" union "

' subquery para mov ND calcula la diferencia entre los compensado y por compensar
sq = sq & " select " & _
" " & _
" " & _
" ( nvl(( select  sum(m.mov_monto)" & _
"          from   vta_" & Flg_Pais$ & "movdet m" & _
"          where   m.MOV_FECHA      = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and   m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "  and   m.mov_terminal  = " & strTERMINAL & " "
End If
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If

sq = sq & "  and   m.MOV_REGUL = 'S'" & _
"            and   m.mov_tipomov = 'ND' ),0)    -" & _
"    nvl(( select  sum(mov.mov_monto)" & _
"          from   vta_" & Flg_Pais$ & "movdet mov" & _
"          where mov.MOV_FECHAREG   = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and mov.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and mov.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "  and mov.mov_terminal  = " & strTERMINAL & " "
End If
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and mov.mov_cierrey  = " & StrCierrey & " "
End If

sq = sq & "  and mov.MOV_REGUL = 'S'" & _
"            and mov.mov_tipomov = 'ND'),0) )" & _
" as mov_monto" & _
" ,d.mov_tipomov " & _
" " & _
" from  vta_" & Flg_Pais$ & "concepdif d" & _
" where  d.mov_tipomov = 'ND'" & _
" union "

' subquery para mov FN calcula la diferencia entre los compensado y por compensar
sq = sq & " select " & _
" " & _
" " & _
" ( nvl(( select  sum(m.mov_monto)" & _
"          from   vta_" & Flg_Pais$ & "movdet m" & _
"          where   m.MOV_FECHA      = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and   m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "  and   m.mov_terminal  = " & strTERMINAL & " "
End If
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If

sq = sq & "  and   m.MOV_REGUL = 'S'" & _
"            and   m.mov_tipomov = 'FN' ),0)    -" & _
"    nvl(( select  sum(mov.mov_monto)" & _
"          from   vta_" & Flg_Pais$ & "movdet mov" & _
"          where mov.MOV_FECHAREG   = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and mov.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and mov.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "  and mov.mov_terminal  = " & strTERMINAL & " "
End If
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and mov.mov_cierrey  = " & StrCierrey & " "
End If

sq = sq & "  and mov.MOV_REGUL = 'S'" & _
"            and mov.mov_tipomov = 'FN'),0) )" & _
" as mov_monto" & _
" ,d.mov_tipomov " & _
" " & _
" from  vta_" & Flg_Pais$ & "concepdif d" & _
" where  d.mov_tipomov = 'FN'" & _
" union "
' subquery para mov BF calcula la diferencia entre los compensado y por compensar
sq = sq & " select  " & _
" " & _
" " & _
" (  nvl((select  sum(m.mov_monto)" & _
"          from   vta_" & Flg_Pais$ & "movdet m" & _
"          where  m.MOV_FECHA      = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and  m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "  and  m.mov_terminal  = " & strTERMINAL & " "
End If
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If

sq = sq & "  and  m.MOV_REGUL = 'S'" & _
"            and  m.mov_tipomov = 'BF' ),0)     " & _
" ) as mov_monto" & _
" ,d.mov_tipomov " & _
" " & _
" from  vta_" & Flg_Pais$ & "concepdif d" & _
" where d.mov_tipomov = 'BF'" & _
" union "

' SACADOS

''"     nvl((select sum(mov.mov_monto)" & _
''"          from   vta_" & Flg_Pais$ & "movdet mov" & _
''"          where  mov.MOV_FECHAREG   = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
''If Gopcion = "T" Or Gopcion = "G" Then
''    sq = sq & "  and  mov.mov_local  = " & StrLocal & " "
''End If
''If Gopcion = "T" Then
''    sq = sq & "  and  mov.mov_terminal  = " & StrTerminal & " "
''End If
''sq = sq & "  and  mov.MOV_REGUL = 'S'" & _
''"            and  mov.mov_tipomov = 'BF'),0) )" & _



' subquery para mov NP calcula la diferencia entre los compensado y por compensar
sq = sq & " select " & _
" " & _
" " & _
" ( nvl(( select  sum(m.mov_monto)" & _
"          from   vta_" & Flg_Pais$ & "movdet m" & _
"          where  m.MOV_FECHA      = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and  m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "  and  m.mov_terminal  = " & strTERMINAL & " "
End If
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If

sq = sq & "  and  m.MOV_REGUL = 'S'" & _
"            and  m.mov_tipomov in ( 'NP','FT' ) ),0)      ) "
sq = sq & " as mov_monto" & _
" ,d.mov_tipomov " & _
" " & _
" from  vta_" & Flg_Pais$ & "concepdif d" & _
" where  d.mov_tipomov   in ( 'NP','FT' )" & _
" union "

sq = sq & " select " & _
"  " & _
" " & _
" nvl(sum(m.mov_monto),0) as mov_monto" & _
" ,d.mov_tipomov  " & _
" " & _
" from  vta_" & Flg_Pais$ & "movdet m" & _
"      ,vta_" & Flg_Pais$ & "concepdif d" & _
" where      m.mov_fecha  = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "  and m.mov_terminal  = " & strTERMINAL & " "
End If
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If

sq = sq & "  and m.MOV_REGUL = 'S'" & _
"   and m.MOV_FECHAREG  is not null" & _
"   and m.mov_tipomov = d.mov_tipomov" & _
"   and d.mov_tipomov in ('TU','DV','P1','P2','CM','CB','CC','SB' ,'SC','SV','CP','CF','CT','RE','CR','PC','PC','DN','AF','DD','AA','DI','AV','RP','DP'" & IIf(Flg_Pais$ = "CHI" Or Flg_Pais$ = "ARG" Or Flg_Pais$ = "SOAR" Or Flg_Pais$ = "SOUY" Or Flg_Pais$ = "KFCL" Or Flg_Pais$ = "", " ", ",'CA' ") & ",'DE','PM')" & _
" group by d.mov_tipomov  "
sq = sq & " union "

If (Flg_Pais$ = "CHI" Or Flg_Pais$ = "ARG" Or Flg_Pais$ = "SOAR" Or Flg_Pais$ = "SOUY" Or Flg_Pais$ = "" Or Flg_Pais$ = "KFCL" Or Flg_Pais$ = "FACO" Or Flg_Pais$ = "SFCL") Then
' subquery para  el resto de los movimientos 'CT','CA','RE','CR','PC','DN','DI','RP','DP','DE'
    sq = sq & " select " & _
    "  " & _
    " " & _
    " nvl(sum(m.mov_monto),0) as mov_monto" & _
    " ,d.mov_tipomov  " & _
    " " & _
    " from  vta_" & Flg_Pais$ & "cartaaviso m" & _
    "      ,vta_" & Flg_Pais$ & "concepdif d" & _
    " where      m.mov_fecha  = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
    If Gopcion = "T" Or Gopcion = "G" Then
        sq = sq & "  and m.mov_local  = " & StrLocal & " "
    End If
    'SRF 167735 - F8 Sodimac ARG
    If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
        sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
    End If
    If Gopcion = "T" Then
        sq = sq & "  and m.mov_terminal  = " & strTERMINAL & " "
    End If
    If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
        sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
    End If
    
    sq = sq & "  and m.MOV_REGUL = 'S'" & _
    "   and m.MOV_FECHAREG  is not null" & _
    "   and m.mov_tipomov = d.mov_tipomov" & _
    "   and d.mov_tipomov = 'CA'  " & _
    " group by d.mov_tipomov  "
    sq = sq & " union "
End If
sq = sq & " select " & _
" " & _
" " & _
" ( select nvl(sum(m.VEN_MONTO),0)" & _
"    from   vta_" & Flg_Pais$ & "difvend m" & _
"    where  m.ven_fecha = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"

If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & " and    m.ven_local = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.ven_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & " and    m.ven_terminal = " & strTERMINAL
End If
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and m.ven_cierrey  = " & StrCierrey & " "
End If

If Flg_Pais$ = "" Or Flg_Pais$ = "CHI" Then
    sq = sq & " AND M.VEN_REGUL = 'S'"
    'sq = sq & " AND M.VEN_REFHKEY <> 0"
End If

sq = sq & " )" & _
" as MOV_MONTO" & _
" ,d.mov_tipomov " & _
" " & _
" from vta_" & Flg_Pais$ & "concepdif d" & _
" where vta_coddif=1" & _
" union "

'' mov   'DT' cuando no existe movimiento
'sq = sq & " select " & _
'" " & _
'" " & _
'" ,0 as mov_monto" & _
'" " & _
'" " & _
'" from   vta_" & Flg_Pais$ & "concepdif d" & _
'" where  d.mov_tipomov ='DT' and" & _
'"        d.mov_tipomov not in (select m.mov_tipomov" & _
'"                              from   vta_" & Flg_Pais$ & "movdet m , vta_" & Flg_Pais$ & "concepdif d" & _
'"                              where  m.mov_fecha  = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "','yyyy/mm/dd')" & _
'"                              and m.MOV_ROL   <> 0  " & _
'"                              and m.mov_tipomov = d.mov_tipomov "
'If Gopcion = "T" Or Gopcion = "G" Then
'sq = sq & "                    and m.mov_local  = " & StrLocal & " "
'End If
'If Gopcion = "T" Then
'sq = sq & "                    and m.mov_terminal  = " & StrTerminal
'End If
'sq = sq & "             and d.mov_tipomov ='DT'  " & _
'"                              and m.mov_monto > 0 " & _
'"                              group by m.mov_tipomov)" & _
'" union "
'
'and m.MOV_ROL   <> 0
' mov   'DT'
sq = sq & " select " & _
" " & _
" " & _
" nvl(sum(m.mov_monto),0) as mov_monto" & _
" , d.mov_tipomov  " & _
" " & _
" from   vta_" & Flg_Pais$ & "movdet m , vta_" & Flg_Pais$ & "concepdif d" & _
" where  m.mov_fecha  = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
"   and m.mov_numero <> m.mov_terminal  "
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "   and m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "   and m.mov_terminal  = " & strTERMINAL & " "
End If
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If


sq = sq & "       and  m.mov_tipomov = d.mov_tipomov   " & _
"                 and d.mov_tipomov in('DT','NC')  " & _
" group by  d.mov_tipomov  " & _
" union "
' mov   'DT'
sq = sq & " select " & _
" " & _
" " & _
" nvl(sum(m.mov_monto),0) as mov_monto" & _
" , d.mov_tipomov  " & _
" " & _
" from   vta_" & Flg_Pais$ & "movdet m , vta_" & Flg_Pais$ & "concepdif d" & _
" where  m.mov_fecha  = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
" and    m.mov_numero = m.mov_terminal  "
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "   and m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "   and    m.mov_terminal  = " & strTERMINAL & " "
End If
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If

sq = sq & "       and  m.mov_tipomov = d.mov_tipomov   " & _
"                 and d.mov_tipomov in('DT','NC')  " & _
" group by  d.mov_tipomov  " & _
" union "
' mov   'AL'
sq = sq & " select " & _
" " & _
" " & _
" nvl(sum(m.mov_monto),0) as mov_monto" & _
" , d.mov_tipomov  " & _
" " & _
" from   vta_" & Flg_Pais$ & "movdet m , vta_" & Flg_Pais$ & "concepdif d , vta_" & Flg_Pais$ & "libvta l , vta_" & Flg_Pais$ & "zzz  z " & _
" where  m.mov_fecha  = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
" and    m.mov_numero = m.mov_terminal  " & _
"  and  m.mov_fecha= l.vta_fecha_venta  " & _
"  and  m.mov_local = l.vta_local   " & _
"  and m.mov_terminal=l.vta_terminal  " & _
"  and l.vta_techkey=z.rec_techkey and l.vta_estado = 'A'  "

If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "   and m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "   and    m.mov_terminal  = " & strTERMINAL & " "
End If
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " " & _
    "   and l.vta_tiporeg='Y'   "
    sq = sq & "    and  m.mov_secuencia=l.vta_secuencia  "
Else
   sq = sq & "   and l.vta_tiporeg='F8'   "
   If Flg_Pais$ <> "SFCL" Then
      sq = sq & "    and  m.mov_secuencia=l.vta_secuencia  "
   End If
End If

sq = sq & "       and  m.mov_tipomov = d.mov_tipomov   " & _
"                 and d.mov_tipomov = 'AL'  " & _
" group by  d.mov_tipomov  " & _
" union "

' Xintec informe Concepto "Devolucion Inet" 21-12-2017
' subquery para mov TB calcula la valor compensado
sq = sq & " select " & _
" " & _
" " & _
" nvl(sum(m.mov_monto),0) as mov_monto" & _
" , d.mov_tipomov  " & _
" " & _
" from   vta_" & Flg_Pais$ & "movdet m , vta_" & Flg_Pais$ & "concepdif d" & _
" where  m.mov_fecha  = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
" and    m.mov_numero = m.mov_terminal  "
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "   and m.mov_local  = " & StrLocal & " "
End If
'SRF 167735 - F8 Sodimac ARG
If PAIS$ = "SOAR" Or PAIS$ = "SOUY" Then
    sq = sq & " and m.mov_local IN (select l2.vta_cod_local from vta_soarlocales2 l2 where l2.vta_empresa = '" & PAIS$ & "')  "
End If
If Gopcion = "T" Then
    sq = sq & "   and    m.mov_terminal  = " & strTERMINAL & " "
End If
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If

sq = sq & "       and  m.mov_tipomov = d.mov_tipomov   " & _
"                 and d.mov_tipomov in('TB')  " & _
" group by  d.mov_tipomov  "

StrSumCompensado = sq
End Function
Public Function StrSumCompensadoMdaExtAF(ByVal strFecha As String, ByVal StrLocal As String, ByVal strTERMINAL As String, ByVal StrCierrey As String, ByVal StrTipoMoneda As String) As String
Dim sq As String
StrSumCompensadoMdaExtAF = ""


sq = " "
sq = sq & " select " & _
" " & _
" " & _
" ( nvl(( select  sum(m.mov_montomda)" & _
"          from   vta_" & Flg_Pais$ & "movdet m" & _
"          where   m.MOV_FECHA      = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
"             and  m.mov_numnc  = " & StrTipoMoneda
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and   m.mov_local  = " & StrLocal & " "
End If
If Gopcion = "T" Then
    sq = sq & "  and   m.mov_terminal  = " & strTERMINAL & " "
End If
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If

sq = sq & "  and   m.MOV_REGUL = 'S'   and m.mov_vbpor='S'  " & _
"            and   m.mov_tipomov = 'AF' ),0)    -" & _
"    nvl(( select  sum(mov.mov_montomda)" & _
"          from   vta_" & Flg_Pais$ & "movdet mov" & _
"          where mov.MOV_FECHAREG   = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
"             and  mov.mov_numnc  = " & StrTipoMoneda
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and mov.mov_local  = " & StrLocal & " "
End If
If Gopcion = "T" Then
    sq = sq & "  and mov.mov_terminal  = " & strTERMINAL & " "
End If
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and mov.mov_cierrey  = " & StrCierrey & " "
End If

sq = sq & "  and mov.MOV_REGUL = 'S'   and mov.mov_vbpor='S' " & _
"            and mov.mov_tipomov = 'AF'),0) )" & _
" as mov_monto" & _
" ,d.mov_tipomov " & _
" " & _
" from  vta_" & Flg_Pais$ & "concepdif d" & _
" where  d.mov_tipomov = 'AF'" & _
"   "


 

StrSumCompensadoMdaExtAF = sq
End Function
Public Function StrSumCompensadoMdaExtDV(ByVal strFecha As String, ByVal StrLocal As String, ByVal strTERMINAL As String, ByVal StrCierrey As String, StrTipoMoneda) As String
Dim sq As String
StrSumCompensadoMdaExtDV = ""

sq = " "
sq = sq & "   select  nvl(sum(m.mov_montomda),0)" & _
"  from   vta_" & Flg_Pais$ & "movdet m" & _
"  where   m.MOV_FECHA      = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
"     and  m.mov_numnc  = " & StrTipoMoneda
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and   m.mov_local  = " & StrLocal & " "
End If
If Gopcion = "T" Then
    sq = sq & "  and   m.mov_terminal  = " & strTERMINAL & " "
End If
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If

sq = sq & "  and   m.MOV_REGUL = 'S'" & _
"            and   m.mov_tipomov = 'DV'      "










' subquery para mov DV calcula la diferencia entre los compensado y por compensar
'sq = " "
'sq = sq & " select " & _
'" " & _
'" " & _
'" ( nvl(( select  sum(m.mov_montomda)" & _
'"          from   vta_" & Flg_Pais$ & "movdet m" & _
'"          where   m.MOV_FECHA      = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
'"             and  m.mov_numnc  = " & StrTipoMoneda
'If Gopcion = "T" Or Gopcion = "G" Then
'    sq = sq & "  and   m.mov_local  = " & StrLocal & " "
'End If
'If Gopcion = "T" Then
'    sq = sq & "  and   m.mov_terminal  = " & StrTerminal & " "
'End If
'If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
'    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
'End If
'
'sq = sq & "  and   m.MOV_REGUL = 'S'" & _
'"            and   m.mov_tipomov = 'DV' ),0)    -" & _
'"    nvl(( select  sum(mov.mov_montomda)" & _
'"          from   vta_" & Flg_Pais$ & "movdet mov" & _
'"          where mov.MOV_FECHAREG   = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
'"             and  mov.mov_numnc  = " & StrTipoMoneda
'If Gopcion = "T" Or Gopcion = "G" Then
'    sq = sq & "  and mov.mov_local  = " & StrLocal & " "
'End If
'If Gopcion = "T" Then
'    sq = sq & "  and mov.mov_terminal  = " & StrTerminal & " "
'End If
'If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
'    sq = sq & "    and mov.mov_cierrey  = " & StrCierrey & " "
'End If
'
'sq = sq & "  and mov.MOV_REGUL = 'S'" & _
'"            and mov.mov_tipomov = 'DV'),0) )" & _
'" as mov_monto" & _
'" ,d.mov_tipomov " & _
'" " & _
'" from  vta_" & Flg_Pais$ & "concepdif d" & _
'" where  d.mov_tipomov = 'DV'" & _
'"  "

 

StrSumCompensadoMdaExtDV = sq
End Function

Public Function StrPorCompensado(ByVal strFecha As String, ByVal StrLocal As String, ByVal strTERMINAL As String, ByVal StrCierrey As String) As String
Dim sq As String
StrPorCompensado = ""

If strTERMINAL = "*** TODOS ***" Then
    strTERMINAL = 0
End If

'af
'sq = " select  d.vta_coddif   " & _
'"             ,d.vta_glosadif    " & _
'"       ,(     nvl((select          sum(m.mov_monto)   " & _
'"         from   vta_" & Flg_Pais$ & "movdet m" & _
'"         where  m.mov_fecha  =  to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
'
'If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
'    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
'End If
'
'If Gopcion = "T" Or Gopcion = "G" Then
'    sq = sq & "      and m.mov_local  = " & StrLocal & " "
'End If
'
'If Gopcion = "T" Then
'    sq = sq & "      and m.mov_terminal  = " & StrTerminal & " "
'End If
'
'sq = sq & "      and m.mov_tipomov   in ( 'AF')  ),0)    -  " & _
'"  nvl((select          sum(mo.mov_monto)   " & _
'"         from   vta_" & Flg_Pais$ & "movdet mo" & _
'"         where  mo.mov_fechavb  =  to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
'
'If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
'    sq = sq & "    and mo.mov_cierrey  = " & StrCierrey & " "
'End If
'
'If Gopcion = "T" Or Gopcion = "G" Then
'    sq = sq & "      and mo.mov_local  = " & StrLocal & " "
'End If
'
'If Gopcion = "T" Then
'    sq = sq & "      and mo.mov_terminal  = " & StrTerminal & " "
'End If
'sq = sq & "   and mo.mov_vbpor = 'S'     and  mo.mov_tipomov   in ( 'AF')   ),0 )   ) as mov_monto     "
'
'sq = sq & "  ,d.vta_order " & _
'"            ,d.mov_tipomov " & _
'" FROM vta_" & Flg_Pais$ & "concepdif d" & _
'" where  d.mov_tipomov in ('AF')   " & _
'" Union "

sq = " SELECT A.VTA_CODDIF ,A.VTA_GLOSADIF ,SUM(MOV_MONTO) ,A.VTA_ORDER    ,A.MOV_TIPOMOV FROM (  "
sq = sq & " select " & _
"         d.vta_coddif" & _
"        ,d.vta_glosadif" & _
"        ,sum(m.mov_monto) as mov_monto" & _
"        ,d.vta_order" & _
"        ,m.mov_tipomov" & _
"         from   vta_" & Flg_Pais$ & "movdet m" & _
"              , vta_" & Flg_Pais$ & "concepdif d" & _
"         where  m.mov_fecha  = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "      and m.mov_local  = " & StrLocal & " "
End If
If Gopcion = "T" Then
    If strTERMINAL <> 0 Then
    sq = sq & "      and m.mov_terminal  = " & strTERMINAL & " "
    End If
End If
sq = sq & "      and m.mov_tipomov = d.mov_tipomov" & _
"      and d.mov_tipomov not in ( 'AL','VC' " & IIf(Flg_Pais$ = "CHI" Or Flg_Pais$ = "KFCL" Or Flg_Pais$ = "ARG" Or Flg_Pais$ = "SOAR" Or Flg_Pais$ = "SOUY" Or Flg_Pais$ = "", ",'CA'", " ") & " )" & _
"      group by d.vta_coddif,d.vta_glosadif,m.mov_tipomov,d.vta_order" & _
"      union"
sq = sq & " select " & _
"         d.vta_coddif" & _
"        ,d.vta_glosadif" & _
"        ,sum(m.mov_monto) as mov_monto" & _
"        ,d.vta_order" & _
"        ,m.mov_tipomov" & _
"         from   vta_" & Flg_Pais$ & "movdet m" & _
"              , vta_" & Flg_Pais$ & "concepdif d , vta_" & Flg_Pais$ & "libvta l , vta_" & Flg_Pais$ & "zzz  z " & _
"         where  m.mov_fecha  = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"

   sq = sq & "    and    m.mov_numero = m.mov_terminal  " & _
"  and  m.mov_fecha= l.vta_fecha_venta  " & _
"  and  m.mov_local = l.vta_local   " & _
"  and m.mov_terminal=l.vta_terminal  " & _
"  and l.vta_techkey=z.rec_techkey and l.vta_estado = 'A'  "

If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " " & _
    "   and l.vta_tiporeg='Y'   "
    sq = sq & "  and  m.mov_secuencia=l.vta_secuencia  "
Else
   sq = sq & "   and l.vta_tiporeg='F8'   "
      If Flg_Pais$ <> "SFCL" Then
         sq = sq & "  and  m.mov_secuencia=l.vta_secuencia  "
      End If
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "      and m.mov_local  = " & StrLocal & " "
End If
If Gopcion = "T" Then
    If strTERMINAL <> 0 Then
    sq = sq & "      and m.mov_terminal  = " & strTERMINAL & " "
    End If
End If
sq = sq & "      and m.mov_tipomov = d.mov_tipomov" & _
"      and d.mov_tipomov = 'AL' " & _
"      group by d.vta_coddif,d.vta_glosadif,m.mov_tipomov,d.vta_order" & _
"      union"

','AF' le sacamos
If Flg_Pais$ = "CHI" Or Flg_Pais$ = "CMCL" Or Flg_Pais$ = "KFCL" Or Flg_Pais$ = "SOAR" Or Flg_Pais$ = "FACO" Or Flg_Pais$ = "ARG" Or Flg_Pais$ = "SOAR" Or Flg_Pais$ = "SOUY" Or Flg_Pais$ = "" Or Flg_Pais$ = "FACO" Or Flg_Pais$ = "SFCL" Then
    sq = sq & " select " & _
    "         d.vta_coddif" & _
    "        ,d.vta_glosadif" & _
    "        ,sum(m.mov_monto) as mov_monto" & _
    "        ,d.vta_order" & _
    "        ,m.mov_tipomov" & _
    "         from   vta_" & Flg_Pais$ & "cartaaviso m" & _
    "              , vta_" & Flg_Pais$ & "concepdif d" & _
    "         where  m.mov_fecha  = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
    If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
        sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
    End If
    If Gopcion = "T" Or Gopcion = "G" Then
        sq = sq & "      and m.mov_local  = " & StrLocal & " "
    End If
    If Gopcion = "T" Then
        If strTERMINAL <> 0 Then
        sq = sq & "      and m.mov_terminal  = " & strTERMINAL & " "
        End If
    End If
    sq = sq & "      and m.mov_tipomov = d.mov_tipomov" & _
    "      and d.mov_tipomov = 'CA' " & _
    "      group by d.vta_coddif,d.vta_glosadif,m.mov_tipomov,d.vta_order" & _
    "      union"
    
sq = sq & " select " & _
"      d.vta_coddif" & _
"      ,d.vta_glosadif" & _
"      ,0 as mov_monto" & _
"      ,d.vta_order" & _
"      ,d.mov_tipomov" & _
"      From   vta_" & Flg_Pais$ & "concepdif d" & _
"      where  d.mov_tipomov   = 'CA' " & _
"        and d.mov_tipomov not in (select m.mov_tipomov" & _
"                                  from  vta_" & Flg_Pais$ & "cartaaviso m" & _
"                                  where  m.mov_fecha = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "          and    m.mov_local = " & StrLocal & " "
End If
If Gopcion = "T" Then
  If strTERMINAL <> 0 Then
    sq = sq & "          and    m.mov_terminal = " & strTERMINAL & " "
  End If
End If
sq = sq & "              and    m.mov_monto <> 0" & _
"                        group by m.mov_tipomov )" & _
" union "

End If
sq = sq & " select " & _
"      d.vta_coddif" & _
"      ,d.vta_glosadif" & _
"      ,0 as mov_monto" & _
"      ,d.vta_order" & _
"      ,d.mov_tipomov" & _
"      From   vta_" & Flg_Pais$ & "concepdif d" & _
"      where  d.mov_tipomov not in (" & IIf(Flg_Pais$ = "CHI" Or Flg_Pais$ = "KFCL" Or Flg_Pais$ = "ARG" Or Flg_Pais$ = "SOAR" Or Flg_Pais$ = "SOUY" Or Flg_Pais$ = "", "'CA',", " ") & "  'VC')" & _
"        and d.mov_tipomov not in (select m.mov_tipomov" & _
"                                  from  vta_" & Flg_Pais$ & "movdet m" & _
"                                  where  m.mov_fecha = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.mov_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "          and    m.mov_local = " & StrLocal & " "
End If
If Gopcion = "T" Then
    If strTERMINAL <> 0 Then
    sq = sq & "          and    m.mov_terminal = " & strTERMINAL & " "
    End If
End If
sq = sq & "              and    m.mov_monto <> 0" & _
"                        and    m.mov_tipomov not in ( " & IIf(Flg_Pais$ = "CHI" Or Flg_Pais$ = "KFCL" Or Flg_Pais$ = "ARG" Or Flg_Pais$ = "SOAR" Or Flg_Pais$ = "SOUY" Or Flg_Pais$ = "", "'CA',", " ") & " 'AL','VC')" & _
"                        group by m.mov_tipomov )" & _
" union "

sq = sq & " select " & _
"       d.VTA_CODDIF " & _
"      ,d.VTA_GLOSADIF" & _
"      ,(  select nvl(sum(m.VEN_MONTO),0)" & _
"          from   vta_" & Flg_Pais$ & "difvend m" & _
"          where  m.ven_fecha = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
sq = sq & " and  m.VEN_MONTO < 0 "
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    sq = sq & "    and m.ven_cierrey  = " & StrCierrey & " "
End If
If Gopcion = "T" Or Gopcion = "G" Then
    sq = sq & "  and  m.ven_local = " & StrLocal & " "
End If
If Gopcion = "T" Then
    If strTERMINAL <> 0 Then
    sq = sq & "  and  m.ven_terminal = " & strTERMINAL & " "
    End If
End If
sq = sq & "  )   as  MOV_MONTO" & _
"            ,d.vta_order" & _
"            , 'VC'  as mov_tipomov" & _
"      from vta_" & Flg_Pais$ & "concepdif d" & _
"      where vta_coddif=1" & _
"      "
sq = sq & " ) A   GROUP BY A.VTA_CODDIF    ,A.VTA_GLOSADIF , A.VTA_ORDER   ,A.MOV_TIPOMOV "
sq = sq & " order by 4 "

StrPorCompensado = sq
End Function


Public Function CierraGeneralPorLocal() As Boolean
Dim tipovalidar As String
Dim menssaje As String
Dim Vl_MontoChequeDia, Vl_MontoChequeFec
Dim Vl_MontoChequeDiaTer, Vl_MontoChequeFecTer
CierraGeneralPorLocal = False

menssaje = ""
  
   
   menssaje = "El Local se encuentra cerrado o sin datos "
   If FunCerradoLocalF8FV(FormVariable.DTPicker1.Value, FormVariable.Combo2.Text) Then
       MsgBox menssaje, vbCritical, "Cierre General  "
       Exit Function
   End If
  
  
   menssaje = "El Local se encuentra cerrado "
   If FunCerradoLocalF8(FormVariable.DTPicker1.Value, FormVariable.Combo2.Text) Then
       MsgBox menssaje, vbCritical, "Cierre General  "
       Exit Function
   End If
   menssaje = ""
   If Est_TermStatPorlocal(FormVariable.DTPicker1.Value, FormVariable.Combo2.Text, menssaje) Then
      MsgBox menssaje, vbCritical, "Cierre General  "
      Exit Function
   End If
   msg = "¿Esta seguro de realizar el cierre General Del local ° : " & FormVariable.Combo2.Text & ", para este Local ? "
   Estilo = vbYesNo + vbQuestion + vbDefaultButton2
   respuesta = MsgBox(msg, Estilo, "Confirma Cierre General ")
   If respuesta = vbNo Then Exit Function
   
   
 '  Call GrabaTesoreria
   
   On Error GoTo oraerror
   Set ConsultaCierre = CreateObject("ADODB.Recordset")
   With ConsultaCierre
      .ActiveConnection = Ado_Conn
      .CursorLocation = adUseClient
      .CursorType = adOpenForwardOnly
      .LockType = adLockReadOnly
   End With

   
   
   
   sq = " update vta_" & Flg_Pais$ & "ESTATUS   " & _
        " set      VTA_ESTADOF8 = '1' " & _
        " where  vta_stfecha = to_date('" & Format(FormVariable.DTPicker1.Value, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "') " & _
        " and    vta_stlocal = " & FormVariable.Combo2.Text & " "
         
   Call ConsultaCierre.Open(sq)
   CierraGeneralPorLocal = True
   Set ConsultaCierre.ActiveConnection = Nothing
  ' Call Form_Activate
   Exit Function
oraerror:
   SystemMsg = "Actualizacion de estado no realizada"
   CierraGeneralPorLocal = False
   frmLogOraError.Show 1
End Function
Public Function StrPorCompensadoObs(ByVal strFecha As String, ByVal StrLocal As String, ByVal strTERMINAL As String, ByVal StrCierrey As String) As String
Dim sq As String
StrPorCompensadoObs = ""



sq = " select d.MOV_TIPOMOV  ,nvl(a.CPD_OBS ,' ')  ,d.vta_order" & _
" From vta_" & Flg_Pais$ & "compdes a  , VTA_" & Flg_Pais$ & "concepdif d " & _
" where a.cpd_fecha (+) = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
"   and a.cpd_local  (+) = " & StrLocal & " " & _
"   and a.cpd_terminal (+) = " & strTERMINAL & " " & _
"   and a.CPD_TIPMOV (+)  = d.MOV_TIPOMOV   "
If StrCierrey <> "" And (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
      sq = sq & " and    a.cpd_cierrey (+)  =  " & Trim(StrCierrey)
End If
  
sq = sq & " ORDER BY 3 "





StrPorCompensadoObs = sq

End Function
Public Function ConsultaObsCompensacion(ByVal strFecha As String, ByVal StrLocal As String, ByVal strTERMINAL As String, ByVal strMovTip As String, ByVal StrCierrey As String) As Boolean
Dim sq As String
Set ConsultaCompensacion = CreateObject("ADODB.Recordset")
With ConsultaCompensacion
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
 
ConsultaObsCompensacion = False
sq = "  select   " & _
"   CPD_SECUENCIA " & _
" From vta_" & Flg_Pais$ & "compdes " & _
" where cpd_fecha    = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
"   and cpd_local    = " & StrLocal & " " & _
"   and cpd_terminal =  " & strTERMINAL & " " & _
"   and CPD_TIPMOV   = '" & strMovTip & "' "

If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
       sq = sq & " and    cpd_cierrey = " & Trim(StrCierrey) & " "
End If
'StrCierrey

On Error GoTo oraerror
Call ConsultaCompensacion.Open(sq)

If ConsultaCompensacion.RecordCount > 0 Then
   ConsultaObsCompensacion = True
End If



Set ConsultaCompensacion.ActiveConnection = Nothing
Exit Function
oraerror:
   SystemMsg = "Error el lectura de datos "
   frmLogOraError.Show 1
End Function
Public Function FunValNumNCredito(ByVal strFecha As String, ByVal StrNumNC As String, ByVal StrLocal As String) As Boolean
Dim sq As String
Dim fecha, FechaInicio As Date
Dim pfecha As String

Set ConsultaNumNCredito = CreateObject("ADODB.Recordset")
With ConsultaNumNCredito
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
If strFecha = "" Then
   fecha = CDate(Date)
Else
   fecha = CDate(strFecha)
End If

FechaInicio = DateAdd("d", -30, fecha)
pfecha = CStr(Format(FechaInicio, VgFormatoFechaWhere))

FunValNumNCredito = False


    sq = "Select count(*)  " & _
             "From  vta_" & Flg_Pais$ & "movdet " & _
             " where mov_fecha >= to_date('" & pfecha & "','" & VgFormatoFechaWhere & "') " & _
             " and mov_numnc  = " & StrNumNC & " " & _
             " and mov_tipomov = '" & SobreNE$ & "' "
   If (Flg_Pais$ = "ARG" Or Flg_Pais$ = "SOAR" Or Flg_Pais$ = "SOUY" Or Flg_Pais$ = "SFCL" Or Flg_Pais$ = "FACO" Or Flg_Pais$ = "HTPE") Then
         sq = sq & " and  mov_local = " & StrLocal & " "
   End If


On Error GoTo oraerror
Call ConsultaNumNCredito.Open(sq)

If ConsultaNumNCredito.RecordCount > 0 Then
   If ConsultaNumNCredito.Fields(0) > 0 Then
      FunValNumNCredito = True
   End If
End If
Set ConsultaNumNCredito.ActiveConnection = Nothing
Exit Function
oraerror:
   FunValNumNCredito = False
   SystemMsg = "Error el lectura de datos "
   frmLogOraError.Show 1
End Function
Public Sub InsertarRegistroMovDet(strFecha As String, StrLocal As String, strTERMINAL As String, Opcion As String, Monto As String)
Set ConsultaMovDet = CreateObject("ADODB.Recordset")
 
' genera movimientos segun parametros de entradas y los deja en estado regularizados
With ConsultaMovDet
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
   
 sq = "insert into vta_" & Flg_Pais$ & "movdet " & _
            " (mov_fecha, mov_local, mov_terminal, mov_tipomov, mov_rol, mov_nombre, mov_secuencia, " & _
            "  mov_numero, mov_monto, mov_hechopor,MOV_REGUL,MOV_FECHAREG, mov_techkey  "
 
 If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    If Trim(FormVariable.Combo4.Text) <> "" Then
            sq = sq & ", mov_cierrey )  "
    End If
 Else
            sq = sq & "  )  "
 End If
 sq = sq & " values ( to_date('" & Format(strFecha, VgFormatoFecha) & "','" & VgFormatoFecha & "')" & _
            ",      " & StrLocal & " " & _
            ",      " & strTERMINAL & " " & _
            ",      '" & Opcion & "' " & _
            ",      " & 0 & _
            ",      ' ' " & _
            ",      0 " & _
            ",      0 " & _
            ",      " & Change_Char(Round(CDbl(Monto), 2), ",", ".") & " " & _
            ",      '" & LOGINUSER & "' " & _
            ",      'S' "
  If Opcion = "FT" Then
     sq = sq & ",    to_date( to_char(sysdate,'dd-mm-yyyy')  ,'dd-mm-yyyy')  "
  Else
     sq = sq & " ,      to_date('" & Format(strFecha, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
  End If
  sq = sq & ",      " & IIf((Flg_Pais$ <> "" And Flg_Pais$ <> "CHI" And Flg_Pais$ <> "PER" And Flg_Pais$ <> "SOPE" And Flg_Pais$ <> "SPOR" And Flg_Pais$ <> "MAPE" And Flg_Pais$ <> "MPAM"), "SEQ_VTA_" & Flg_Pais$ & "VEN", "VTA_VEN_SEC") & ".nextval  "
 
 If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) Then
    If Trim(FormVariable.Combo4.Text) <> "" Then
       sq = sq & ", " & Trim(FormVariable.Combo4.Text) & ")  "
    End If
 Else
        sq = sq & "  )  "
 End If
        
   On Error GoTo oraerror
   Call ConsultaMovDet.Open(sq)
      
    
    Set ConsultaMovDet.ActiveConnection = Nothing
  Exit Sub
oraerror:
 Set ConsultaMovDet.ActiveConnection = Nothing
 frmLogOraError.Show 1

End Sub
Public Sub SubUpdateObs(ByVal strFecha As String, ByVal StrLocal As String, ByVal strTERMINAL As String, ByVal strMovTip As String, ByVal StrObser As String, ByVal StrCierrey As String)
Dim sql As String
Set ConsultaUpdateObs = CreateObject("ADODB.Recordset")
With ConsultaUpdateObs
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
 
 sql = " Update vta_" & Flg_Pais$ & "compdes " & _
 " SET   CPD_OBS      = '" & StrObser & "' " & _
 " where cpd_fecha    = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
 "   and cpd_local    = " & StrLocal & " " & _
 "   and cpd_terminal =  " & strTERMINAL & " " & _
 "   and CPD_TIPMOV   = '" & strMovTip & "' "
 If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
      sql = sql & " and    cpd_cierrey  =  " & Trim(StrCierrey)
End If
 
On Error GoTo oraerror
Call ConsultaUpdateObs.Open(sql)
Set ConsultaUpdateObs.ActiveConnection = Nothing
Exit Sub
oraerror:
  Set ConsultaUpdateObs.ActiveConnection = Nothing
  frmLogOraError.Show 1
End Sub

Public Function FuncBuscarTasaMda(ByVal vFecha As String, ByVal vmoneda As String) As Double

FuncBuscarTasaMda = 0
On Error GoTo salir
Set TasaMda = CreateObject("ADODB.Recordset")
With TasaMda
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

 
   
    sq = " select TAS_VALOR  "
    sq = sq & " from VTA_" & Flg_Pais$ & "TASAMDA   "
    sq = sq & " Where  ID_MDAREG  = " & vmoneda
    sq = sq & " AND TAS_FECHA    in ( select max(TAS_FECHA) from VTA_" & Flg_Pais$ & "TASAMDA    "
    sq = sq & " Where  ID_MDAREG  = " & vmoneda
    sq = sq & " AND TAS_FECHA  <=   to_date('" & Format(vFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')   )"

 
Call TasaMda.Open(sq)

 

While Not TasaMda.EOF
   FuncBuscarTasaMda = Format(TasaMda.Fields(0), gFormat)
   TasaMda.MoveNext
Wend
 

 
Set TasaMda.ActiveConnection = Nothing
TasaMda.Close
Exit Function

salir:
    
    Set TasaMda.ActiveConnection = Nothing
    FuncBuscarTasaMda = 0
    SystemMsg = "Problemas de comunicacion con servidor,Informacion de la tasa de la moneda"
    frmLogOraError.Show 1
    Exit Function
End Function
Public Function Funcsecuenciacartaaviso() As Double


Funcsecuenciacartaaviso = 0
On Error GoTo salir
Set Secuenciacartaaviso = CreateObject("ADODB.Recordset")
With Secuenciacartaaviso
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

 

   
    sq = " select " & _
         " SEQ_VTA_" & Flg_Pais$ & "CARTAAVISO.NEXTVAL   " & _
         " from dual    "
         
Call Secuenciacartaaviso.Open(sq)

 

While Not Secuenciacartaaviso.EOF
   Funcsecuenciacartaaviso = Secuenciacartaaviso.Fields(0)
   Secuenciacartaaviso.MoveNext
Wend
 

 
Set Secuenciacartaaviso.ActiveConnection = Nothing
Secuenciacartaaviso.Close
Exit Function

salir:
    
    Set Secuenciacartaaviso.ActiveConnection = Nothing
    Funcsecuenciacartaaviso = 0
    SystemMsg = "Problemas de comunicacion con servidor,Informacion de la tasa de la moneda"
    frmLogOraError.Show 1
    Exit Function
End Function

Public Function FuncExisteTasaMda(ByVal vFecha As String, ByVal vmoneda As String) As Boolean

FuncExisteTasaMda = False
On Error GoTo salir
Set ExisteTasaMda = CreateObject("ADODB.Recordset")
With ExisteTasaMda
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

 

   
    sq = " select TAS_VALOR  " & _
         " from VTA_" & Flg_Pais$ & "TASAMDA   " & _
         " Where  ID_MDAREG  = " & vmoneda & _
         " AND TAS_FECHA in ( select max(TAS_FECHA) from VTA_" & Flg_Pais$ & "TASAMDA    Where  ID_MDAREG  = " & vmoneda & "      " & _
         "                       AND TAS_FECHA  <=   to_date('" & Format(vFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')   )"
 
Call ExisteTasaMda.Open(sq)

 

While Not ExisteTasaMda.EOF
   FuncExisteTasaMda = True
   ExisteTasaMda.MoveNext
Wend
 

 
Set ExisteTasaMda.ActiveConnection = Nothing
ExisteTasaMda.Close
Exit Function

salir:
    
    Set ExisteTasaMda.ActiveConnection = Nothing
   FuncExisteTasaMda = False
    SystemMsg = "Problemas de comunicacion con servidor,Informacion de la tasa de la moneda"
    frmLogOraError.Show 1
    Exit Function
End Function
Public Sub SubInsertarObs(ByVal strFecha As String, ByVal StrLocal As String, ByVal strTERMINAL As String, ByVal strMovTip As String, ByVal StrObser As String, ByVal StrCierrey As String)
Dim sql As String
Set ConsultaInsertarObs = CreateObject("ADODB.Recordset")
With ConsultaInsertarObs
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
 
 sql = "  insert into vta_" & Flg_Pais$ & "compdes (CPD_FECHA, CPD_LOCAL, CPD_TERMINAL,CPD_TIPMOV,CPD_OBS "
 If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
     sql = sql & ",cpd_cierrey  ) "
 Else
     sql = sql & ") "
 End If
 sql = sql & " values(  to_date('" & Format(strFecha, VgFormatoFecha) & "','" & VgFormatoFecha & "')" & _
 " , " & StrLocal & " " & _
 " , " & strTERMINAL & " " & _
 " , '" & strMovTip & "' " & _
 " , '" & StrObser & "' "
 
  
If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
      sql = sql & " ," & StrCierrey & ")"
Else
  sql = sql & ") "
End If
 
On Error GoTo oraerror
Call ConsultaInsertarObs.Open(sql)
Set ConsultaInsertarObs.ActiveConnection = Nothing
Exit Sub
oraerror:
  Set ConsultaInsertarObs.ActiveConnection = Nothing
  frmLogOraError.Show 1
End Sub
Public Function StrBancoPorPais() As String
Dim sq  As String
 'SRF 167735 - F8 Sodimac ARG - Sprint2
 If PAIS$ = "SOAR" Then
    sq = " Select  t.vta_ccodigo as cbanco  "
    sq = sq & " , trim(t.vta_xglosa) as xdeslarga "
    sq = sq & " From vta_" & Flg_Pais$ & "param t  "
    sq = sq & " Where  t.vta_ccodtipo = 600  "
    sq = sq & " Order by t.vta_xglosa "
 Else
    sq = " select cbanco , xdeslarga  from cmn_bancosvs " & _
         " where cpaisreg = '" & VG_COD_PAIS & "' " & _
         " order by 2 "
 End If
 StrBancoPorPais = sq
End Function


Public Function StrCamposValidarZZZ(ByVal strTipo As String) As String
Dim sq  As String

'sq = "  select z.vta_cmp_asoc  from vta_paint_z z"
sq = "  select 'sum(nvl(' || z.vta_cmp_asoc || ',0))  '  , z.vta_signo from vta_paint_z z"
sq = sq & " where z.vta_localiz='" & IIf(Flg_Pais$ = "", "CHI", Flg_Pais$) & "'"
sq = sq & "  and z.vta_validadorzzz = " & strTipo
sq = sq & " order by z.vta_order_z"
   
 StrCamposValidarZZZ = sq
End Function
Public Function FuncValidaZZZ(ByVal strTipo As String) As String
Dim StrVar As String
Dim VARBOOLEAN As Boolean

Set Consulta = CreateObject("ADODB.Recordset")
With Consulta
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

   sq = StrCamposValidarZZZ(strTipo)
   
   On Error GoTo oraerror
   Call Consulta.Open(sq)
   VARBOOLEAN = False
   While Not Consulta.EOF
       VARBOOLEAN = True
       strsigno = Consulta.Fields(1).Value
       StrVar = StrVar & Consulta.Fields(0).Value
       
       Consulta.MoveNext
        If Not Consulta.EOF Then
          StrVar = "(" & StrVar & " * " & strsigno & "1 )" & "+"
        End If
   
   Wend
   StrVar = StrVar & " * " & strsigno & "1  " & " "
   If VARBOOLEAN = False Then
    FuncValidaZZZ = "0"
   Else
    FuncValidaZZZ = StrVar
    End If
   Set Consulta.ActiveConnection = Nothing
   Exit Function
oraerror:
    FuncValidaZZZ = ""
      Set Consulta.ActiveConnection = Nothing
End Function

Public Function FuncMontoValidaZZZ(ByVal vFecha As String, ByVal vLocal As String, ByVal vTerminal As String) As String
Dim StrVar As String
Set ConsultaZZZ = CreateObject("ADODB.Recordset")
With ConsultaZZZ
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
   sq0 = "Select "
   sq1 = ""
   For i = 1 To 7
      
      sq1 = sq1 & " (" & FuncValidaZZZ(i) & " ) as Funcion" & Trim(Str(i)) & IIf(i <> 7, ",", " ")
   Next i
'   sq2 = FuncValidaZZZ(2)
'   sq3 = FuncValidaZZZ(3)
'   sq4 = FuncValidaZZZ(4)
'   sq5 = FuncValidaZZZ(5)
'   sq6 = FuncValidaZZZ(6)
'   sq7 = FuncValidaZZZ(7)

   sq = " From   vta_" & Flg_Pais$ & "libvta , vta_" & Flg_Pais$ & "zzz  "
   sq = sq & " where  vta_tiporeg = 'F8' "
   sq = sq & " and  vta_fecha_venta = to_date('" & Format(vFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "') "
   sq = sq & " and  vta_local       =  " & vLocal
   sq = sq & " and  vta_terminal    =  " & vTerminal
   sq = sq & " and  vta_estado = 'A' "
   sq = sq & " and  vta_techkey = rec_techkey "
  
   
   sqZ = sq0 & sq1 & sq
   On Error GoTo oraerror
   Call ConsultaZZZ.Open(sqZ)
   While Not ConsultaZZZ.EOF
  
       X1 = IIf(IsNull(ConsultaZZZ.Fields(0).Value), 0, ConsultaZZZ.Fields(0).Value) ' venta
       X2 = IIf(IsNull(ConsultaZZZ.Fields(1).Value), 0, ConsultaZZZ.Fields(1).Value) 'ConsultaZZZ.Fields(1).Value 'recaudacion
       X3 = IIf(IsNull(ConsultaZZZ.Fields(2).Value), 0, ConsultaZZZ.Fields(2).Value) 'ConsultaZZZ.Fields(2).Value 'recaudacion 3
       X4 = IIf(IsNull(ConsultaZZZ.Fields(3).Value), 0, ConsultaZZZ.Fields(3).Value) ' ConsultaZZZ.Fields(3).Value ' otras operaciones
       X5 = IIf(IsNull(ConsultaZZZ.Fields(4).Value), 0, ConsultaZZZ.Fields(4).Value) 'ConsultaZZZ.Fields(4).Value ' envio dineros
       X6 = IIf(IsNull(ConsultaZZZ.Fields(5).Value), 0, ConsultaZZZ.Fields(5).Value) ' ConsultaZZZ.Fields(5).Value 'activacion gift
       x7 = IIf(IsNull(ConsultaZZZ.Fields(6).Value), 0, ConsultaZZZ.Fields(6).Value) ' ConsultaZZZ.Fields(6).Value ' forma de pagos
       ConsultaZZZ.MoveNext
 
   
   Wend
    FuncMontoValidaZZZ = CStr(x7 - X6 - X5 - X4 - X3 - X2 - X1)
   Set ConsultaZZZ.ActiveConnection = Nothing
   Exit Function
oraerror:
    FuncMontoValidaZZZ = "0"
      Set ConsultaZZZ.ActiveConnection = Nothing
End Function

Public Function FuncMontoValidaZZZYY(ByVal vFecha As String, ByVal vLocal As String, ByVal vTerminal As String, ByVal StrCierrey As String) As String
Dim StrVar As String
Set ConsultaZZZ = CreateObject("ADODB.Recordset")
With ConsultaZZZ
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
   sq0 = "Select "
   sq1 = ""
   For i = 1 To 7
      sq1 = sq1 & " (" & FuncValidaZZZ(i) & " ) as Funcion" & Trim(Str(i)) & IIf(i <> 7, ",", " ")
   Next i
 

   sq = " From   vta_" & Flg_Pais$ & "libvta , vta_" & Flg_Pais$ & "zzz  "
   sq = sq & " where  vta_tiporeg = 'Y' "
   sq = sq & " and  vta_fecha_venta = to_date('" & Format(vFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "') "
   sq = sq & " and  vta_local       =  " & vLocal
   sq = sq & " and  vta_terminal    =  " & vTerminal
   sq = sq & " and  vta_estado = 'A' "
   sq = sq & " and  vta_techkey = rec_techkey "
   sql = sql & " and VTA_SECUENCIA = " & StrCierrey
  
   
   
   sqZ = sq0 & sq1 & sq & sql
   On Error GoTo oraerror
   Call ConsultaZZZ.Open(sqZ)
   While Not ConsultaZZZ.EOF
  
       X1 = ConsultaZZZ.Fields(0).Value ' venta
       X2 = ConsultaZZZ.Fields(1).Value 'recaudacion
       X3 = ConsultaZZZ.Fields(2).Value 'recaudacion 3
       X4 = ConsultaZZZ.Fields(3).Value ' otras operaciones
       X5 = ConsultaZZZ.Fields(4).Value ' envio dineros
       X6 = ConsultaZZZ.Fields(5).Value 'activacion gift
       x7 = ConsultaZZZ.Fields(6).Value ' forma de pagos
       ConsultaZZZ.MoveNext
 
   
   Wend
    FuncMontoValidaZZZYY = CStr(x7 - X6 - X5 - X4 - X3 - X2 - X1)
   Set ConsultaZZZ.ActiveConnection = Nothing
   Exit Function
oraerror:
    FuncMontoValidaZZZYY = "0"
      Set ConsultaZZZ.ActiveConnection = Nothing
End Function


Public Function TraeMontoValidacionZZZ(ByVal vFecha As String, ByVal vLocal As String, ByVal vTerminal As String) As Boolean
Dim StrVar As String
Dim contadorv As Integer
Dim contadorf As Integer
Set ConsultaZZZ = CreateObject("ADODB.Recordset")
With ConsultaZZZ
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
   sq = "Select case REC_MDIFERENCIAZ when 0 then 'true' else 'false' end "
   sq = sq & " From   vta_" & Flg_Pais$ & "libvta , vta_" & Flg_Pais$ & "zzz  "
   sq = sq & " where  vta_tiporeg = 'F8' "
   sq = sq & "   and  vta_fecha_venta = to_date('" & Format(vFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "') "
   sq = sq & "   and  vta_local       =  " & vLocal
   sq = sq & "   and  vta_terminal    =  " & vTerminal
   sq = sq & "   and  vta_estado      = 'A' "
   sq = sq & "   and  vta_techkey     = rec_techkey "
  
   
   
   On Error GoTo oraerror
   Call ConsultaZZZ.Open(sq)
   contadorf = 0
   contadorv = 0
   While Not ConsultaZZZ.EOF
        If ConsultaZZZ.Fields(0).Value Then
           contadorv = contadorv + 1
        Else
           contadorf = contadorf + 1
        End If

        
       ConsultaZZZ.MoveNext
 
   
   Wend
     If contadorf >= 1 Then
          TraeMontoValidacionZZZ = False
     Else
       TraeMontoValidacionZZZ = True
     End If
   Set ConsultaZZZ.ActiveConnection = Nothing
   Exit Function
oraerror:
    TraeMontoValidacionZZZ = False
      Set ConsultaZZZ.ActiveConnection = Nothing
End Function
Public Function StrLocales() As String
Dim sq  As String
   sq = "select vta_cod_local " & _
        ",      vta_Alias " & _
        ",      vta_estado_local " & _
        ",      vta_grupo " & _
        "From   vta_" & Flg_Pais$ & "locales " & _
        "where  (vta_estado_local = 'V' or vta_estado_local = 'X') "
   If PERFILUSER < PERFIL_USER_TDO Then '7
      If PERFILUSER = PERFIL_USER_GRP Or PERFILUSER = PERFIL_JEFEUSER_GRP Then
            sq = sq & " and vta_grupo = " & LOCALUSER & " "
      Else
         sq = sq & " and vta_cod_local = " & LOCALUSER & " "
      End If
      
  
 
   End If
   sq = sq + "order by vta_cod_local "
   
   StrLocales = sq
   
End Function
Public Function Func_ValorChequeDia(ByVal vl_FECHA As String, ByVal vl_LOCAL As String, ByVal vl_TERMINAL As String) As Double
Dim suma As Double
Set Consultamov = CreateObject("ADODB.Recordset")
 
With Consultamov
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
Func_ValorChequeDia = 0
   
   sq = " Select /*+ index(p, IND_VTA_" & Flg_Pais$ & "PRD_ALT_07)*/ NVL(sum(prv_montosobre),0) + NVL(sum(prv_montodif),0)      " & _
        " from vta_" & Flg_Pais$ & "prd     " & _
        " Where  prv_fechavta    =  to_date('" & Format(vl_FECHA, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
        "   and  prv_local       = " & vl_LOCAL & _
        "   and  prv_terminal    = " & vl_TERMINAL & " " & _
        "   and  prv_tiposobre='CHE' " & _
        "   and  (prv_tiporec = 'F8' or prv_tiporec = 'DOL')"




On Error GoTo oraerror
Call Consultamov.Open(sq)
suma = 0
If Consultamov.RecordCount > 0 Then
   While Not Consultamov.EOF
   
      suma = suma + Consultamov.Fields(0)
      Consultamov.MoveNext
   Wend
      Func_ValorChequeDia = CDbl(suma)
Else
  
      Func_ValorChequeDia = 0

End If
   
   
Set Consultamov.ActiveConnection = Nothing
Consultamov.Close
Exit Function

oraerror:
   Set Consultamov.ActiveConnection = Nothing
   SystemMsg = "No existe informacion, error de comunicacion"
   frmLogOraError.Show 1
      Func_ValorChequeDia = 0
   Exit Function
End Function

Private Function ParamDiferenciaSOUY() As Integer
Set cConsu = CreateObject("ADODB.Recordset")
With cConsu
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

sq = " select m.vta_xglosa from vta_" & Flg_Pais$ & "param m"
sq = sq & " Where m.vta_ccodtipo = 94025"
sq = sq & " and m.vta_ccodigo = '1'"

Call cConsu.Open(sq)

If cConsu.RecordCount = 0 Then
    ParamDiferenciaSOUY = 0
Else
    ParamDiferenciaSOUY = CInt(cConsu.Fields(0).Value)
End If

Set cConsu.ActiveConnection = Nothing
cConsu.Close
Exit Function

oraerror:
   Set cConsu.ActiveConnection = Nothing
   SystemMsg = "No existe informacion, error de comunicacion"
   frmLogOraError.Show 1
   ParamDiferenciaSOUY = 0
   Exit Function
End Function

Public Function FuncValidarZoY(ByVal vFecha As String, ByVal vLocal As String, ByVal vTerminal As String, ByVal vcierrey As String, Optional dblMonto As Double = 0) As Boolean
Dim VL_TipoReg As String
FuncValidarZoY = False

If (Flg_Pais$ = "ARG" Or Flg_Pais$ = "SOAR" Or Flg_Pais$ = "SOUY" Or Flg_Pais$ = "SFCL" Or Flg_Pais$ = "FACO" Or Flg_Pais$ = "HTPE") Then
   If vcierrey = "" Or vcierrey = "0" Then
      VL_TipoReg = "F8"
   Else
        VL_TipoReg = "Y"
   End If
Else
   VL_TipoReg = "F8"
End If


On Error GoTo salir
Set ValorZoY = CreateObject("ADODB.Recordset")
With ValorZoY
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With


Select Case Flg_Pais$

Case "ARG"
  sq = "   select      " & _
       "     nvl(sum(VTA_TOTALVTA),0)          as VTA_TOTALVTA  " & _
       "    ,nvl(sum(MEFECTIVO_PESOS),0)       " & _
       "    + nvl(sum(MEFECTIVO_EUROS),0)       " & _
       "    + nvl(sum(MEFECTIVO_DOLARES),0)     " & _
       "    + nvl(sum(MCHEQUE),0)               " & _
       "    + nvl(sum(MCTA_CTE),0)              " & _
       "    +  nvl(sum(mtotal_vtatar_regalo),0) + nvl(sum(MSUM_TRAVELLERS_CHEQUE),0) + nvl(sum(REC_RECTERCEROLINIO), 0) + nvl(sum(MSUM_MEMBERSHIPS_R),0) + nvl(sum(MSUM_BLUE_REWARDS),0) + nvl(sum(MSUM_TICKET_CANASTA),0) + nvl(sum(MSUM_TICKET_UNIFORME),0)   " & _
       "    + nvl(sum(MTARJETA_CMR),0) + nvl(sum(MREALES), 0)          " & _
       "    + nvl(sum(MVALE_CREDITO),0)         " & _
       "   +  nvl(sum(MTOTAL_TRANS_BANCARIA),0)   " & _
       "   + nvl(sum(MTOTAL_PAGOFACIL),0)  " & _
       "   + nvl(sum(MTOTAL_E_GIFT),0 )  " & _
       "    + nvl(sum(MTARJETA_BANCARIA),0)   + nvl(sum(MSUM_MPOSNET),0) "
       
        If vTerminal = vLocal Then
          
            sq = sq & "  + nvl(sum(MNC_AMERICANEX), 0) +"
            sq = sq & "  nvl(sum(MNC_AZUL), 0)       +"
            sq = sq & "  nvl(sum(MNC_CABAL ), 0)     +"
            sq = sq & "  nvl(sum(MNC_CORDOBESA ), 0) +"
            sq = sq & "  nvl(sum(MNC_CREDENCIAL ), 0)+"
            sq = sq & "  nvl(sum(MNC_DATA2000 ), 0)  +"
            sq = sq & "  nvl(sum(MNC_DINNERS  ), 0)  +"
            sq = sq & "  nvl(sum(MNC_EFICAZ   ), 0)  +"
            sq = sq & "  nvl(sum(MNC_FIEL   ), 0)    +"
            sq = sq & "  nvl(sum(MNC_FRANCA  ), 0)   +"
            sq = sq & "  nvl(sum(MNC_KADICARD ), 0)  +"
            sq = sq & "  nvl(sum(MNC_MASTERCARD ), 0)+"
            sq = sq & "  nvl(sum(MNC_MONTEMAR  ), 0) +"
            sq = sq & "  nvl(sum(MNC_NARANJA  ), 0)  +"
            sq = sq & "  nvl(sum(MNC_NATIVA   ), 0)  +"
            sq = sq & "  nvl(sum(MNC_NEVADA   ), 0)  +"
            sq = sq & "  nvl(sum(MNC_PROVENCRED ), 0) +"
            sq = sq & "  nvl(sum(MNC_VISA    ), 0)  +"
            sq = sq & "  nvl(sum(MNC_ELECTRON ), 0) +"
            sq = sq & "  nvl(sum(MNC_MAESTRO  ), 0) +"
            sq = sq & "  nvl(sum(MNC_CABAL24  ), 0) +"
            sq = sq & "  nvl(sum(MNC_OTROS    ), 0) +"
            sq = sq & "  nvl(sum(MNC_SHOPPING  ), 0) +"
            sq = sq & "  nvl(sum(MNC_INTERNET ), 0)"
          
      End If
        sq = sq & "   as MEDIOS_PAGOS "
        
 Case "SOAR", "SOUY"
    'SRF 167735 - F8 Sodimac ARG
    If PAIS$ = "SOUY" Then
        sq = "   select      " & _
             "    nvl(sum(VTA_TOTALVTA),0)          as VTA_TOTALVTA  " & _
             "    ,nvl(sum(MSUM_EFEC_PESOS),0)          " & _
             "    + nvl(sum(MSUM_EFEC_EUROS),0)         " & _
             "    + nvl(sum(MSUM_EFEC_DOLARES),0)       " & _
             "    + nvl(sum(MNC_AZUL),0)                 " & _
             "    + nvl(sum(MCHEQUE),0)       " & _
             "    + nvl(sum(MREALES),0)       " & _
             "    + nvl(sum(MTARJETA_CMR),0)           " & _
             "    + nvl(sum(MCTA_CTE),0)            " & _
             "    + nvl(sum(MNC_CABAL),0)            " & _
             "    + nvl(sum(MNC_CORDOBESA),0)             " & _
             "    + nvl(sum(MNC_CREDENCIAL),0)      " & _
             "    + nvl(sum(MVALE_CREDITO),0)           "
             '"    + nvl(sum(MNC_AMERICANEX),0)       "
             sq = sq & "    + nvl(sum(MNC_DINNERS),0)            " & _
             "    + nvl(sum(MNC_EFICAZ),0)            " & _
             "    + nvl(sum(MNC_FIEL),0)             " & _
             "    + nvl(sum(MTARJETA_BANCARIA),0)      " & _
             "    + nvl(sum(MNC_OTROS),0)           " & _
             "    + nvl(sum(MTOTAL_ACTTRF_EFE),0)       " & _
             "    + nvl(sum(MTICKET_UNIFORME),0)       " & _
             "    + nvl(sum(MNC_DATA2000),0) as MEDIOS_PAGOS "
    ElseIf PAIS$ = "SOAR" Then
        sq = "   select      " & _
             "    nvl(sum(VTA_TOTALVTA),0)          as VTA_TOTALVTA  " & _
             "    ,nvl(sum(MSUM_EFEC_PESOS),0)          " & _
             "    + nvl(sum(MSUM_EFEC_DOLARES),0)       " & _
             "    + nvl(sum(MCHEQUE),0)       " & _
             "    + nvl(sum(MTARJETA_CMR),0)           " & _
             "    + nvl(sum(MCTA_CTE),0)            " & _
             "    + nvl(sum(MVALE_CREDITO),0)           " & _
             "    + nvl(sum(MNC_DATA2000),0)        " & _
             "    + nvl(sum(MNC_FIEL),0)             " & _
             "    + nvl(sum(MTARJETA_BANCARIA),0)      " & _
             "    + nvl(sum(MTOTAL_ACTTRF_EFE),0)       " & _
             "    + nvl(sum(MTICKET_UNIFORME),0) as MEDIOS_PAGOS "
    End If
 Case "PER", "HTPE", "FAOR"
   sq = "   select " & _
       "     nvl(sum(REC_MEFECTIVO ),0)         as Zefectivo  " & _
       "    ,nvl(sum(REC_MCHEQUES),0)           as Zchequedia " & _
       "    ,nvl(sum(REC_MEFECTIVODOLAR ),0)    as Zdolares  " & _
       "    ,0                                  as Zeuros " & _
       "    ,nvl(sum(REC_MVALECREDITO),0)       as Zchequefecha " & _
       "    ,nvl(sum(rec_mtarj),0)              as Ztarjeta" & _
       "    ,nvl(sum(REC_MCUPONES),0)           as Zticketpago " & _
       "    ,0                                  as Ztarjetacmr "
       
 Case "SFCL"
      sq = "  "
      sq = " select    nvl(sum(l.vta_totalvta ),0) as totalventa "
      sq = sq & "  ,nvl(sum(r.rec_mefectivo),0)     "
      sq = sq & "  +nvl(sum(r.rec_mchkdia  ),0)     "
      sq = sq & "  +nvl(sum(r.rec_mtotrecauda ),0) "
      sq = sq & "  +nvl(sum(r.rec_mcmr), 0)       "
      sq = sq & "  +nvl(sum(r.rec_mchkfecha),0)     "
      sq = sq & " +nvl(sum(r.rec_mtransbank ),0)  +  nvl(sum(r.REC_MSODIMAC   ),0)   as Ztarjeta"
       
 Case Else
      sq = " select    nvl(sum(vta_totalvta ),0) as totalventa " & _
       "    ,nvl(sum(rec_mefectivo),0)              " & _
       "    +nvl(sum(rec_mchkdia  ),0)              " & _
       "    +nvl(sum(REC_MRECAUDAEFEC ),0)          " & _
       "    +nvl(sum(r.rec_mcmr), 0)                                      " & _
       "    +nvl(sum(rec_mchkfecha),0)              "
      If Flg_Pais$ = "FACO" Then
            sq = sq & " ,nvl(sum(rec_mtarj),0)  + nvl(sum( REC_MSODIMAC ),0)  as Ztarjeta"
      Else
           sq = sq & " ,nvl(sum(rec_mtarj),0)      as Ztarjeta"
      End If
 End Select
    
    sq = sq & " From   vta_" & Flg_Pais$ & "libvta l, vta_" & Flg_Pais$ & "zzz r " & _
       " where  l.vta_tiporeg = '" & VL_TipoReg & "' " & _
       " and    l.vta_fecha_venta = to_date('" & Format(vFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"

If vcierrey <> "" And vcierrey <> "0" Then
       sq = sq & " and    l.vta_secuencia   =  " & vcierrey
End If
If vTerminal <> "" And vTerminal <> "0" Then
       sq = sq & " and    l.vta_terminal =   " & vTerminal
End If
       sq = sq & " and    l.vta_local =   " & vLocal & _
       " and    l.vta_estado = 'A' " & _
       " and    l.vta_techkey = r.rec_techkey "
      
 
 
Call ValorZoY.Open(sq)

 
ZMONTOTOTAL = 0
ZMEDIODEPAGO = 0
While Not ValorZoY.EOF
   
   ZMONTOTOTAL = ZMONTOTOTAL + ValorZoY.Fields(0)
   ZMEDIODEPAGO = ZMEDIODEPAGO + ValorZoY.Fields(1)
   
   ValorZoY.MoveNext
Wend

If ZMONTOTOTAL = ZMEDIODEPAGO Then
   FuncValidarZoY = True
Else
   FuncValidarZoY = False
   
   If (Flg_Pais$ = "SOAR" Or Flg_Pais$ = "SOUY") Then
        If Abs(ZMONTOTOTAL - ZMEDIODEPAGO) <= ParamDiferenciaSOUY Then
            FuncValidarZoY = True
        End If
   End If
End If

dblMonto = ZMEDIODEPAGO
 
Set ValorZoY.ActiveConnection = Nothing
ValorZoY.Close
Exit Function

salir:
    
    Set ValorZoY.ActiveConnection = Nothing
    FuncValidarZoY = False
    SystemMsg = "Problemas de comunicacion con servidor,Informacion del Z o Y "
    frmLogOraError.Show 1
    Exit Function
End Function
Function CuadraturaZZYY(ByVal strFecha As String, ByVal StrFechaF As String, ByVal StrLocal As String, ByVal strTERMINAL As String, ByVal Todos As String, ByVal StrCierrey As String) As String
Dim sq As String

sq = "  select"
sq = sq & " l.vta_fecha_venta"
sq = sq & " ,l.vta_local"
sq = sq & " ,l.vta_terminal"
sq = sq & " ,0 as venta"
sq = sq & " ,sum( vta_montobol)      as   VENTATICKET"
sq = sq & " ,sum( vta_montofac)      as   VENTA_FACTURA"
sq = sq & " ,sum( vta_mmontotkruc)   as   VENTA_TICKET_RUC"
sq = sq & " ,sum( vta_mmontobolper)  as   VENTA_BOLETA"
sq = sq & " ,sum( rec_mintercambio)  as   INTERCAMBIO"
sq = sq & " ,sum( vta_montoncr)      as   N_CREDITO"
sq = sq & " ,sum( rec_mpagocmr)      as   PAGO_CMR"
sq = sq & " ,sum( rec_avancecmr)     as   AVANCE_CMR"
sq = sq & " ,sum( rec_manulacionavance) as ANU_AVANCE"
sq = sq & " ,sum( rec_msupercash)     as   SUPERCASH"
sq = sq & " ,sum( rec_manulacionsupercash)  as  ANU_SUPERCASH"
sq = sq & " ,sum( rec_mpagosupercash)as   PAGO_SUPERCASH"
sq = sq & " ,sum( rec_mingresos)     as   INGRESOS"
sq = sq & " ,sum( rec_megresos)      as   EGRESOS"
sq = sq & " ,sum( rec_mactivtregalo) as   ACT_TAR_REGALO"
sq = sq & " ,sum( rec_manulatregalo)  as   ANU_TAR_REGALO"
sq = sq & " ,sum( rec_mrecargatregalo) as   REC_TAR_REGALO"
sq = sq & " ,sum( rec_manularecartreg) as   ANU_RECARGA_T_R"
sq = sq & " ,sum( rec_manulapagotelefonica)  as   ANU_TELEFONICA"
sq = sq & " ,sum( rec_mpagotelefonica)  as   PAGO_TELEFONICA"

sq = sq & " ,0 as recaudospagos "
If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
   sq = sq & "  ,sum(REC_MCMRPUNTOS ) as REC_MCMRPUNTOS "
ElseIf Flg_Pais$ = "HTPE" Or Flg_Pais$ = "HTOR" Then
   sq = sq & "  ,sum(REC_CMRPUNTO) as REC_MCMRPUNTOS "
Else
    sq = sq & "  ,0 as REC_MCMRPUNTOS "
End If
sq = sq & " ,sum( rec_mefectivo)  as   EFECTIVO"
sq = sq & " ,sum( rec_mefectivodolar)  as   EFECTIVO_DOLAR"
sq = sq & " ,sum( rec_mvalecredito)  as   VALES_DE_CREDITO"
sq = sq & " ,sum( rec_mcupones)  as   CUPONES"
sq = sq & " ,sum( rec_mcheques)  as   CHEQUES"
sq = sq & " ,sum( rec_mcmr) as   CMR"
sq = sq & " ,sum( rec_mpagodiferido)   as  CMR_PAGO_DIFERIDO"
sq = sq & " ,sum( rec_mcce) as   CCE"
sq = sq & " ,sum( rec_mccc) as   CCC"
sq = sq & " ,sum( rec_mtregalo)  as     TARJETA_REGALO"
sq = sq & " ,sum( rec_mabonocmr)      as   BONO_CMR"
sq = sq & " ,sum( rec_mvisanet)       as   VISANET"
sq = sq & " ,sum( rec_mexpressnet)    as   EXPRESSNET"
sq = sq & " ,sum( rec_mmcperu)        as      MC_PERU"
sq = sq & " ,sum( rec_mjockeyplaza)   as    JOCKEY_PLAZA"
sq = sq & " ,sum( rec_mdinners)       as      DINERS"
sq = sq & " ,sum( rec_mcanjemer)      as   CANJE_MERCADERIA"

If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
    sq = sq & " ,sum( REC_MVISANETDEBITO)       as    REC_MVISANETDEBITO"
    sq = sq & " ,sum( REC_MMASTERDEBITO)      as   REC_MMASTERDEBITO"
    sq = sq & " ,sum(REC_MABONOENCTA ) as    ABONOCUENTA"
Else
    sq = sq & " , 0 as REC_MVISANETDEBITO"
    sq = sq & " , 0 as REC_MMASTERDEBITO"
     sq = sq & " ,sum( REC_MVANETO)          as    REDIMIDO"
End If
 sq = sq & " , sum(REC_MVALECONSUMO ) AS REC_MVALECONSUMO "
 sq = sq & " , sum(REC_MREDONDEOVUELTO) AS REC_MREDONDEOVUELTO "
'If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Then
 sq = sq & " , 0 AS REC_MDONACIONES "
Else
 sq = sq & " , sum(REC_MDONACIONES ) AS REC_MDONACIONES "
End If

sq = sq & " , ( sum( vta_montobol)"
sq = sq & " +sum( vta_montofac)"
sq = sq & " +sum( vta_mmontotkruc)"
sq = sq & " +sum( vta_mmontobolper)"
sq = sq & " +sum( vta_montoncr)"
sq = sq & " +sum( rec_mpagocmr)"
sq = sq & " -sum( rec_avancecmr)"
sq = sq & " +sum( rec_manulacionavance)"
sq = sq & " +sum( rec_mingresos)"
If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
   sq = sq & " - sum( rec_megresos)"
Else
  sq = sq & " + sum( rec_megresos)"
End If
sq = sq & " +sum( rec_mpagotelefonica)"
sq = sq & " +sum( rec_mintercambio)"
sq = sq & " -sum( rec_msupercash)"
sq = sq & " +sum( rec_manulacionsupercash)"
sq = sq & " +sum( rec_mpagosupercash)"
sq = sq & " +sum( rec_mactivtregalo)"
sq = sq & " -sum( rec_manulatregalo)"
sq = sq & " +sum( rec_mrecargatregalo)"
sq = sq & " -sum( rec_manularecartreg)"
sq = sq & " -sum( rec_manulapagotelefonica)"

sq = sq & " ) as total_venta"
sq = sq & " , ("
sq = sq & "  sum (rec_mefectivo)"
sq = sq & " +sum( rec_mefectivodolar)"
sq = sq & " +sum( rec_mvalecredito)"
sq = sq & " +sum( rec_mcupones)"
sq = sq & " +sum( rec_mcheques)"
sq = sq & " +sum( rec_mcmr)"
sq = sq & " +sum( rec_mpagodiferido)"
sq = sq & " +sum( rec_mcce)"
sq = sq & " +sum( rec_mccc)"
sq = sq & " +sum( rec_mtregalo)"
If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
sq = sq & " +sum(nvl(REC_MTDE,0))"
End If
sq = sq & " +sum( rec_mabonocmr)"
sq = sq & " +sum( rec_mvisanet)"
sq = sq & " +sum( rec_mexpressnet)"
sq = sq & " +sum( rec_mmcperu)"
sq = sq & " +sum( rec_mjockeyplaza)"
sq = sq & " +sum( rec_mdinners)"
sq = sq & " +sum( rec_mcanjemer)"


'sq = sq & " +sum( REC_MVANETO)"

If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
   sq = sq & "  + sum(REC_MCMRPUNTOS )   "
ElseIf Flg_Pais$ = "HTPE" Or Flg_Pais$ = "HTOR" Then
    sq = sq & "  + sum (REC_CMRPUNTO)"
End If

If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
    sq = sq & " + sum( REC_MVISANETDEBITO)       "
    sq = sq & " + sum( REC_MMASTERDEBITO)      "
    sq = sq & " + sum(REC_MABONOENCTA ) "
Else
    sq = sq & " +sum( REC_MVANETO)"
End If

sq = sq & " + sum(NVL(REC_MVALECONSUMO,0))   "
 
If Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
 sq = sq & " + SUM(NVL(REC_MRECTERCERO,0))   "
 sq = sq & " + SUM(NVL(REC_MPAGO_CENTREGA,0))"
 sq = sq & " + SUM(NVL(REC_MDEV_PAGO_CENTREGA,0))"
End If

If Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
    sq = sq & " + SUM(NVL(rec_mtransferencias,0))"
End If

'xintec 166069  04-11-2019
If Flg_Pais$ = "PER" Then
    sq = sq & " + SUM(NVL(REC_MPAGO_CENTREGA_EFEC,0))"
    sq = sq & " + SUM(NVL(REC_MDEV_PAGO_CENTREGA_EFEC,0))"
    sq = sq & " + SUM(NVL(REC_MPAGO_CENTREGA_DEB_CRED,0))"
    sq = sq & " + SUM(NVL(REC_MDEV_CENTREGA_DEB_CRED,0))"
End If
 
 sq = sq & " + sum(NVL(REC_MREDONDEOVUELTO,0))  "
'If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Then
 sq = sq & " + 0  "
Else
 sq = sq & " + sum(NVL(REC_MDONACIONES,0))  "
End If
If Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
    sq = sq & " + sum(REC_MQUICKPAYCMR)  "
    sq = sq & " + sum(REC_MQUICKPAYBCO) "
    'AI-WARE GR-157685 LINIO PERU'
    sq = sq & " + sum(rec_rectercerolinio) "

    If Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "PER" Then
        sq = sq & " + sum(REC_MFPAY) "
        sq = sq & " + sum(REC_ECOM) "
    End If
    If Flg_Pais$ = "PER" Then
        sq = sq & " + sum(REC_ECOM) " 'rh fcomperu
    End If
Else
    If Flg_Pais$ = "HTPE" Then
        sq = sq & " + sum(mquickpay)  "
        sq = sq & " + sum(quickpaydebitobf) "
        sq = sq & " + sum(rec_rectercerolinio)"
        sq = sq & " + sum(REC_FPAY) "
        sq = sq & " + sum(REC_FCOM) " ' FCOM TOTTUS PE -- 24-06-2022 RH
        sq = sq & " + sum(rec_pedidosya) " 'FSCC-10876
    ElseIf Flg_Pais$ = "FAOR" Then
        sq = sq & " + sum(REC_FPAY) "
    Else
        sq = sq & " + 0 "
        sq = sq & " + 0 "
    End If
End If



sq = sq & "  ) as total_pago"
sq = sq & " , (( sum( vta_montobol)"
sq = sq & " +sum( vta_montofac)"
sq = sq & " +sum( vta_mmontotkruc)"
sq = sq & " +sum( vta_mmontobolper)"
sq = sq & " +sum( vta_montoncr)"
sq = sq & " +sum( rec_mpagocmr)"
sq = sq & " -sum( rec_avancecmr)"
sq = sq & " +sum( rec_manulacionavance)"
sq = sq & " +sum( rec_mingresos)"
If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
   sq = sq & " - sum( rec_megresos)"
Else
  sq = sq & " + sum( rec_megresos)"
End If

sq = sq & " +sum( rec_mpagotelefonica)"
sq = sq & " +sum( rec_mintercambio)"
sq = sq & " -sum( rec_msupercash)"
sq = sq & " +sum( rec_manulacionsupercash)"
sq = sq & " +sum( rec_mpagosupercash)"
sq = sq & " +sum( rec_mactivtregalo)"
sq = sq & " -sum( rec_manulatregalo)"
sq = sq & " +sum( rec_mrecargatregalo)"
sq = sq & " -sum( rec_manularecartreg)"
sq = sq & " -sum( rec_manulapagotelefonica)"

sq = sq & "  )  - ("
sq = sq & "  sum (rec_mefectivo)"
sq = sq & " +sum( rec_mefectivodolar)"
sq = sq & " +sum( rec_mvalecredito)"
sq = sq & " +sum( rec_mcupones)"
sq = sq & " +sum( rec_mcheques)"
sq = sq & " +sum( rec_mcmr)"
sq = sq & " +sum( rec_mpagodiferido)"
sq = sq & " +sum( rec_mcce)"
sq = sq & " +sum( rec_mccc)"
sq = sq & " +sum( rec_mtregalo)"
If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
sq = sq & " +sum( REC_MTDE)"
End If
sq = sq & " +sum( rec_mabonocmr)"
sq = sq & " +sum( rec_mvisanet)"
sq = sq & " +sum( rec_mexpressnet)"
sq = sq & " +sum( rec_mmcperu)"
sq = sq & " +sum( rec_mjockeyplaza)"
sq = sq & " +sum( rec_mdinners)"
sq = sq & " +sum( rec_mcanjemer)"
If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
   sq = sq & "  + sum(REC_MCMRPUNTOS )   "
ElseIf Flg_Pais$ = "HTPE" Or Flg_Pais$ = "HTOR" Then
    sq = sq & "  + sum (REC_CMRPUNTO)"
End If

If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
    sq = sq & " + sum( REC_MVISANETDEBITO)       "
    sq = sq & " + sum( REC_MMASTERDEBITO)      "
     sq = sq & " + sum(REC_MABONOENCTA ) "
Else
     sq = sq & " +sum( REC_MVANETO)"
End If
sq = sq & " + sum(NVL(REC_MVALECONSUMO,0) )   "
sq = sq & " + sum(NVL(REC_MREDONDEOVUELTO,0))   "


If Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
    sq = sq & " + SUM(NVL(rec_mtransferencias,0))   "
End If

If Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
sq = sq & " + SUM(NVL(REC_MRECTERCERO,0))  "
sq = sq & " + SUM(NVL(REC_MPAGO_CENTREGA,0))"
sq = sq & " + SUM(NVL(REC_MDEV_PAGO_CENTREGA,0))"
End If

If Flg_Pais$ = "PER" Then
'xintec srf 166069 04-11-2019
sq = sq & " + SUM(NVL(REC_MPAGO_CENTREGA_EFEC,0))"
sq = sq & " + SUM(NVL(REC_MDEV_PAGO_CENTREGA_EFEC,0))"
sq = sq & " + SUM(NVL(REC_MPAGO_CENTREGA_DEB_CRED,0))"
sq = sq & " + SUM(NVL(REC_MDEV_CENTREGA_DEB_CRED,0))"
End If

'If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Then
 sq = sq & " + 0  "
Else
 sq = sq & " + sum(NVL(REC_MDONACIONES,0))  "
End If
If Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
    sq = sq & " + sum(REC_MQUICKPAYCMR)  "
    sq = sq & " + sum(REC_MQUICKPAYBCO) "
    
    'AI-WARE GR-157685 LINIO PERU'
    sq = sq & " + sum(rec_rectercerolinio) "
    
    If Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "PER" Then
        sq = sq & " + sum(REC_MFPAY) "
        sq = sq & " + sum(REC_ECOM) "
    End If
    If Flg_Pais$ = "PER" Then
        sq = sq & " + sum(REC_ECOM) "
    End If
Else
     If Flg_Pais$ = "HTPE" Then
        sq = sq & " + sum(mquickpay)  "
        sq = sq & " + sum(quickpaydebitobf) "
        sq = sq & " + sum(rec_rectercerolinio)"
        sq = sq & " + sum(REC_FPAY) "
        sq = sq & " + sum(REC_FCOM) " 'RH ANDES TOTTUS 24-06-2022
        sq = sq & " + sum(rec_pedidosya) " 'FSCC-10876
    ElseIf Flg_Pais$ = "FAOR" Then 'RH FPAY ORIENTE 21-11-2022
        sq = sq & " + sum(REC_FPAY) "
    Else
        sq = sq & " + 0 "
        sq = sq & " + 0 "
    End If
End If



sq = sq & " )  ) as total_venta_menos_total_pago"
sq = sq & " ,0 as OTROSCONCEPTOS"
sq = sq & " ,sum( rec_mdotaciones)      as   DOTACIONES"
sq = sq & " ,sum( rec_mretiros)         as   RETIROS"
sq = sq & " ,sum( rec_mretirotrans)     as   RETIRO_GIRO"
sq = sq & " ,sum( rec_mreversatrans)    as   REVERSA_GIRO"
sq = sq & " ,sum( rec_mtransferencia)   as   GIRO"
If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
    sq = sq & " , 0   as   TOTAL_VALES"
Else
    sq = sq & " ,sum( REC_MVABRUTO)         as   TOTAL_VALES"
End If
If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
    sq = sq & " , 0   as   EXCESO_DE_VALES"
Else
   sq = sq & " ,sum( REC_MVAEXCESO)        as   EXCESO_DE_VALES"
End If

sq = sq & " ,sum( rec_manulacion)       as   ANULACION"
sq = sq & " ,sum( rec_manulacionpago)   as   ANU_PAGO"
sq = sq & " ,sum( rec_qsuspension)      as   SUSPENSION"
sq = sq & " ,sum( rec_qrecuperacion)    as   RECUPERADA"
sq = sq & " ,sum( rec_qabortada)        as   ABORTADA"
If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
sq = sq & " ,sum( REC_MTDE)  as     TARJETA_NOVIOS"
End If
If Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
sq = sq & " ,SUM(REC_MRECTERCERO) As RECTERCERO"
sq = sq & " ,SUM(REC_MPAGO_CENTREGA) As MPAGOCEN"
sq = sq & " ,SUM(REC_MDEV_PAGO_CENTREGA) As DEVPAGOCEN"
End If


If Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
    sq = sq & " , sum(REC_MQUICKPAYCMR) as QCMR  "
    sq = sq & " , sum(REC_MQUICKPAYBCO)  as QDEBITO  "
    
    If Flg_Pais$ = "PER" Then
        'AI-WARE GR-157685 LINIO PERU'
        sq = sq & " , sum(rec_rectercerolinio) as LINIO  "
        'xintec srf 166069 04-11-2019
        sq = sq & " , SUM(NVL(REC_MPAGO_CENTREGA_EFEC,0))"
        sq = sq & " , SUM(NVL(REC_MDEV_PAGO_CENTREGA_EFEC,0))"
        sq = sq & " , SUM(NVL(REC_MPAGO_CENTREGA_DEB_CRED,0))"
        sq = sq & " , SUM(NVL(REC_MDEV_CENTREGA_DEB_CRED,0))"
        sq = sq & " , SUM(NVL(REC_MFPAY,0))"
        sq = sq & " , SUM(NVL(REC_ECOM,0))" 'rh fcomperu
    End If
    
    If Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
        sq = sq & " , sum(rec_mtransferencias)  as TRANSDEP  "
        sq = sq & " , sum(rec_rectercerolinio) as Linio"
        sq = sq & " , sum(REC_MFPAY) as Fpay"
        sq = sq & " , sum(REC_ECOM) as ECOM "
        
        If Flg_Pais$ = "MAPE" Then
            sq = sq & " , sum(NVL(z.REC_PAGO_KIOSKO,0)) as PAGO_KIOSKO"
            sq = sq & " , sum(NVL(z.REC_REV_PAGO_KIOSKO,0)) as REV_PAGO_KIOSKO"
            sq = sq & " , sum(NVL(z.REC_REV_TKT_EFE_KIOSKO,0)) as REV_TKT_EFE_KIOSKO"
            sq = sq & " , sum(NVL(z.REC_USO_TKT_EFE_KIOSKO,0)) as USO_TKT_EFE_KIOSKO"
        End If
    End If
    
Else
  If Flg_Pais$ = "HTPE" Then
        sq = sq & " , sum(mquickpay) as QCMR "
        sq = sq & " , sum(quickpaydebitobf) as QDEBITO  "
        sq = sq & " , sum(rec_rectercerolinio) as linio"
        sq = sq & " , sum(REC_FPAY) as FPAY "
        sq = sq & " , sum(REC_FCOM) as FCOM "
        sq = sq & " , sum(rec_pedidosya) as PEDIDOS_YA " 'FSCC-10876
  Else
         sq = sq & " , 0 as QCMR "
        sq = sq & " , 0 as QDEBITO  "
  If Flg_Pais$ = "FAOR" Then 'RH FPAY ORIENTE 21-11-2022
        sq = sq & " , sum(REC_FPAY) as FPAY "
  End If
  End If
End If


sq = sq & "  from vta_" & Flg_Pais$ & "libvta l, vta_" & Flg_Pais$ & "zzz z"
sq = sq & " where l.vta_fecha_venta between  to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
sq = sq & "    and to_date('" & Format(StrFechaF, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
sq = sq & " and l.vta_techkey=z.rec_techkey"



If (FormVariable.Name = VG_PantaForm3Y Or FormVariable.Name = VG_CuadraturaY) And Trim(StrCierrey) <> "" Then
   ''   sq = sq & "and     m.mov_cierrey = " & Trim(LabelY.Caption) & " "
   sq = sq & " and l.vta_tiporeg='Y'  "
 Else
    sq = sq & " and l.vta_tiporeg='F8'  "
End If



If StrLocal <> "" Then
   If StrLocal <> "0" Then
      sq = sq & " and l.vta_local  = " & StrLocal & " "
   End If
End If


If strTERMINAL <> "" Then
   If strTERMINAL <> "0" Then
      sq = sq & " and l.vta_terminal  = " & strTERMINAL & " "
   End If
End If




sq = sq & " group by l.vta_fecha_venta "
sq = sq & ",l.vta_local "
sq = sq & ",l.vta_terminal "

If Todos = "1" Then
        sq = sq & " having  "
        sq = sq & "   (( sum( vta_montobol)"
        sq = sq & " +sum( vta_montofac)"
        sq = sq & " +sum( vta_mmontotkruc)"
        sq = sq & " +sum( vta_mmontobolper)"
        sq = sq & " +sum( vta_montoncr)"
        sq = sq & " +sum( rec_mpagocmr)"
        sq = sq & " -sum( rec_avancecmr)"
        sq = sq & " +sum( rec_manulacionavance)"
        sq = sq & " +sum( rec_mingresos)"
 
        If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
          sq = sq & " -sum( rec_megresos)"
        Else
          sq = sq & " + sum( rec_megresos)"
        End If

        sq = sq & " +sum( rec_mpagotelefonica)"
        sq = sq & " +sum( rec_mintercambio)"
        sq = sq & " -sum( rec_msupercash)"
        sq = sq & " +sum( rec_manulacionsupercash)"
        sq = sq & " +sum( rec_mpagosupercash)"
        sq = sq & " +sum( rec_mactivtregalo)"
        sq = sq & " -sum( rec_manulatregalo)"
        sq = sq & " +sum( rec_mrecargatregalo)"
        sq = sq & " -sum( rec_manularecartreg)"
        sq = sq & " -sum( rec_manulapagotelefonica)"
        
        sq = sq & "  )  - ("
        sq = sq & "  sum (rec_mefectivo)"
        sq = sq & " +sum( rec_mefectivodolar)"
        sq = sq & " +sum( rec_mvalecredito)"
        sq = sq & " +sum( rec_mcupones)"
        sq = sq & " +sum( rec_mcheques)"
        sq = sq & " +sum( rec_mcmr)"
        sq = sq & " +sum( rec_mpagodiferido)"
        sq = sq & " +sum( rec_mcce)"
        sq = sq & " +sum( rec_mccc)"
        sq = sq & " +sum( rec_mtregalo)"
        If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
        sq = sq & " +sum( REC_MTDE)"
        End If
        sq = sq & " +sum( rec_mabonocmr)"
        sq = sq & " +sum( rec_mvisanet)"
        sq = sq & " +sum( rec_mexpressnet)"
        sq = sq & " +sum( rec_mmcperu)"
        sq = sq & " +sum( rec_mjockeyplaza)"
        sq = sq & " +sum( rec_mdinners)"
        sq = sq & " +sum( rec_mcanjemer)"
        If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
           sq = sq & "  + sum(REC_MCMRPUNTOS )   "
        ElseIf Flg_Pais$ = "HTPE" Or Flg_Pais$ = "HTOR" Then
            sq = sq & "  + sum (REC_CMRPUNTO)"
        End If
        
        If Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
            sq = sq & " +SUM(NVL(rec_mtransferencias,0))"
        End If
        
        If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
            sq = sq & " + sum( REC_MVISANETDEBITO)       "
            sq = sq & " + sum( REC_MMASTERDEBITO)      "
             sq = sq & " +   sum(REC_MABONOENCTA) "
        Else
             sq = sq & " +sum( REC_MVANETO)"
        End If
        sq = sq & " + sum(NVL(REC_MVALECONSUMO,0) )   "
        sq = sq & " + sum(NVL(REC_MREDONDEOVUELTO,0))   "
        'If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
        If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "PER" Then
          sq = sq & " + 0 "
        Else
           sq = sq & " + sum(NVL(REC_MDONACIONES,0))  "
        End If
        
        If Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
        sq = sq & " + sum(NVL(REC_MRECTERCERO,0)) "
        sq = sq & " + sum(NVL(REC_MPAGO_CENTREGA,0))"
        sq = sq & " + sum(NVL(REC_MDEV_PAGO_CENTREGA,0))"
        End If
        If Flg_Pais$ = "PER" Or Flg_Pais$ = "SOPE" Or Flg_Pais$ = "SPOR" Or Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Then
           sq = sq & " + sum(REC_MQUICKPAYCMR)  "
           sq = sq & " + sum(REC_MQUICKPAYBCO) "
           'AI-WARE GR-157685 LINIO PERU'
           sq = sq & " + sum(rec_rectercerolinio) "
           
           If Flg_Pais$ = "PER" Then
                   'xintec srf 166069 04-11-2019
            sq = sq & " + SUM(NVL(REC_MPAGO_CENTREGA_EFEC,0))"
            sq = sq & " + SUM(NVL(REC_MDEV_PAGO_CENTREGA_EFEC,0))"
            sq = sq & " + SUM(NVL(REC_MPAGO_CENTREGA_DEB_CRED,0))"
            sq = sq & " + SUM(NVL(REC_MDEV_CENTREGA_DEB_CRED,0))"
           End If
           
            If Flg_Pais$ = "MAPE" Or Flg_Pais$ = "MPAM" Or Flg_Pais$ = "SPOR" Then
                sq = sq & " + sum(REC_MFPAY) "
                sq = sq & " + sum(REC_ECOM) "
            End If
            
            If Flg_Pais$ = "PER" Then 'RH FIX 06-05-2022 Reporte descuadratura
                sq = sq & " + sum(REC_MFPAY) "
                sq = sq & " + sum(REC_ECOM) "
            End If
        Else
             If Flg_Pais$ = "HTPE" Then
                sq = sq & " + sum(mquickpay)   "
                sq = sq & " + sum(quickpaydebitobf)"
                sq = sq & " + sum(rec_rectercerolinio)"
                sq = sq & " + sum(REC_FPAY)"
                sq = sq & " + sum(REC_FCOM)" 'RH 20220624 FCOM
                sq = sq & " + sum(rec_pedidosya) " 'FSCC-10876
             Else
             If Flg_Pais$ = "FAOR" Then 'RH FIX 21-11-2022 Reporte descuadratura
                sq = sq & " + sum(REC_FPAY) "
             End If
                  sq = sq & " + 0  "
                  sq = sq & " + 0   "
             End If
       End If
         sq = sq & " )  ) "
        
        sq = sq & "  <> 0"
End If
sq = sq & " order by l.vta_fecha_venta "


CuadraturaZZYY = sq
End Function

Function CuadraturaZZYY_FACO(ByVal strFecha As String, ByVal StrFechaF As String, ByVal StrLocal As String, ByVal strTERMINAL As String, ByVal Todos As String, ByVal StrCierrey As String) As String
Dim sq As String
Dim sqTotalVenta As String
Dim sqTotalPago As String

'VTA_PAINT_Z FACO: total a cuadrar = validadores 1 + 2 + 3 + 6
sqTotalVenta = " sum(nvl(l.vta_montobol,0))"
sqTotalVenta = sqTotalVenta & " +sum(nvl(l.vta_montoncr,0))"
sqTotalVenta = sqTotalVenta & " +sum(nvl(l.vta_montofac,0))"
sqTotalVenta = sqTotalVenta & " +sum(nvl(z.rec_mabonocmr,0))"
sqTotalVenta = sqTotalVenta & " +sum(nvl(z.rec_mavancecmr,0))"
sqTotalVenta = sqTotalVenta & " +sum(nvl(z.rec_mtotrevrecauda,0))"
sqTotalVenta = sqTotalVenta & " +sum(nvl(z.REC_MTOTSIF,0))"
sqTotalVenta = sqTotalVenta & " +sum(nvl(z.rec_mtotrecauda,0))"
sqTotalVenta = sqTotalVenta & " +sum(nvl(z.rec_mtotatrf,0))"
sqTotalVenta = sqTotalVenta & " +sum(nvl(z.REC_MREVATOTTRF,0))"

'VTA_PAINT_Z FACO: formas de pago = validador 7
sqTotalPago = " sum(nvl(z.rec_mefectivo,0))"
sqTotalPago = sqTotalPago & " +sum(nvl(z.rec_mchkdia,0))"
sqTotalPago = sqTotalPago & " +sum(nvl(z.rec_mchkfecha,0))"
sqTotalPago = sqTotalPago & " +sum(nvl(z.REC_MTARJ,0))"
sqTotalPago = sqTotalPago & " +sum(nvl(z.REC_MSODIMAC,0))"
sqTotalPago = sqTotalPago & " +sum(nvl(z.rec_mcmr,0))"
sqTotalPago = sqTotalPago & " +sum(nvl(z.rec_mtregalo,0))"
sqTotalPago = sqTotalPago & " +sum(nvl(z.rec_mtotconvenio,0))"
sqTotalPago = sqTotalPago & " +sum(nvl(z.REC_MTRASPASOTDE,0))"
sqTotalPago = sqTotalPago & " +sum(nvl(z.REC_MRENUEVA,0))"
sqTotalPago = sqTotalPago & " +sum(nvl(z.rec_mtotfacxcob,0))"
sqTotalPago = sqTotalPago & " +sum(nvl(z.REC_MRECTERCERO,0))"
sqTotalPago = sqTotalPago & " +sum(nvl(z.REC_MDEVTERCERO,0))"
sqTotalPago = sqTotalPago & " +sum(nvl(z.REC_MQUICKPAYCMR,0))"
sqTotalPago = sqTotalPago & " +sum(nvl(z.REC_MQUICKPAYBCO,0))"
sqTotalPago = sqTotalPago & " +sum(nvl(z.REC_ECOMPAY,0))"
sqTotalPago = sqTotalPago & " +sum(nvl(z.REC_MPAGOPUNTOS,0))"

sq = " select l.vta_fecha_venta"
sq = sq & " ,l.vta_local"
sq = sq & " ,l.vta_terminal"
sq = sq & " ,(" & sqTotalVenta & ") as total_venta"
sq = sq & " ,(" & sqTotalPago & ") as total_pago"
sq = sq & " ,((" & sqTotalVenta & ")-(" & sqTotalPago & ")) as total_venta_menos_total_pago"

sq = sq & "  from vta_FACOlibvta l, vta_FACOzzz z"
sq = sq & " where l.vta_fecha_venta between  to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
sq = sq & "    and to_date('" & Format(StrFechaF, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
sq = sq & " and l.vta_techkey=z.rec_techkey"
sq = sq & " and l.vta_estado='A'"

If Trim(StrCierrey) <> "" And Trim(StrCierrey) <> "0" Then
   sq = sq & " and l.vta_tiporeg='Y'  "
    sq = sq & " and l.vta_secuencia=" & Trim(StrCierrey) & " "
Else
    sq = sq & " and l.vta_tiporeg='F8'  "
End If

If StrLocal <> "" Then
   If StrLocal <> "0" Then
      sq = sq & " and l.vta_local  = " & StrLocal & " "
   End If
End If

If strTERMINAL <> "" Then
   If strTERMINAL <> "0" Then
      sq = sq & " and l.vta_terminal  = " & strTERMINAL & " "
   End If
End If

sq = sq & " group by l.vta_fecha_venta "
sq = sq & ",l.vta_local "
sq = sq & ",l.vta_terminal "

If Todos = "1" Then
   sq = sq & " having ((" & sqTotalVenta & ")-(" & sqTotalPago & ")) <> 0"
End If

sq = sq & " order by l.vta_fecha_venta "

CuadraturaZZYY_FACO = sq
End Function

'DG 129810: Query para traer los gastos compensados en formato pedido
'           20181009: Se cambia orden en descripcion, formato de fecha y separador
Function GastosCompensadosQuery(ByVal strFecha As String, ByVal StrFechaF As String, ByVal StrLocal As String) As String
  Dim sq As String

  Dim tabla_locales As String

  tabla_locales = "LOCALES"

  'Dependiedo del país se consulta la tablas correspondientes
  If Flg_Pais$ = "FAOR" Or Flg_Pais$ = "HTPE" Then
    tabla_locales = "LOCALES2"
  End If

  sq = " SELECT F.TIENDA_ID,"
  sq = sq & "        F.CUENTA,"
  sq = sq & "        F.CENTRO_COSTO,"
  sq = sq & "        F.ANALISIS_IMPUTABLE,"
  sq = sq & "        F.CONSOLIDADOR,"
  sq = sq & "        F.LINEA,"
  sq = sq & "        F.PROYECTO,"
  sq = sq & "        F.USO_FUTURO,"
  sq = sq & "        F.DEBITO,"
  sq = sq & "        F.CREDITO,"
  sq = sq & "        F.DESCRIPCION,"
  sq = sq & "        F.RUBRO"
  sq = sq & " FROM ("
  sq = sq & "         ("
  sq = sq & "           SELECT ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2004 AND VTA_CCODIGO = '" & PAIS$ & "' ) AS TIENDA_ID,"
  sq = sq & "                  D.FECHA,"
  sq = sq & "                  D.LOCAL, "
  sq = sq & "                  D.TIPO_MOVIMIENTO,"
  sq = sq & "                  D.MONTO_TOTAL,"
  sq = sq & "                  CASE"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'VC' THEN"
  sq = sq & "                         CASE"
  sq = sq & "                             WHEN D.MONTO_TOTAL < 0 THEN"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2001 AND VTA_CCODIGO = '1' )"
  sq = sq & "                             ELSE"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2001 AND VTA_CCODIGO = '2' )"
  sq = sq & "                         END"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'CA' THEN "
  sq = sq & "                         CASE"
  sq = sq & "                             WHEN D.MONTO_TOTAL < 0 THEN"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2002 AND VTA_CCODIGO = '1' )"
  sq = sq & "                             ELSE"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2002 AND VTA_CCODIGO = '2' )"
  sq = sq & "                         END"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'DI' THEN "
  sq = sq & "                         CASE"
  sq = sq & "                             WHEN D.MONTO_TOTAL < 0 THEN"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2003 AND VTA_CCODIGO = '1' )"
  sq = sq & "                             ELSE"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2003 AND VTA_CCODIGO = '2' )"
  sq = sq & "                         END"
  sq = sq & "                     ELSE ''"
  sq = sq & "                  END AS CUENTA,"
  sq = sq & "                  L.VTA_CENTROCOSTO AS CENTRO_COSTO,"
  sq = sq & "                  CASE"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'VC' THEN"
  sq = sq & "                         CASE"
  sq = sq & "                             WHEN D.MONTO_TOTAL < 0 THEN"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2001 AND VTA_CCODIGO = '3' )"
  sq = sq & "                             ELSE"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2001 AND VTA_CCODIGO = '4' )"
  sq = sq & "                         END"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'CA' THEN "
  sq = sq & "                         CASE"
  sq = sq & "                             WHEN D.MONTO_TOTAL < 0 THEN"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2002 AND VTA_CCODIGO = '3' )"
  sq = sq & "                             ELSE"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2002 AND VTA_CCODIGO = '4' )"
  sq = sq & "                         END"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'DI' THEN "
  sq = sq & "                         CASE"
  sq = sq & "                             WHEN D.MONTO_TOTAL < 0 THEN"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2003 AND VTA_CCODIGO = '3' )"
  sq = sq & "                             ELSE"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2003 AND VTA_CCODIGO = '4' )"
  sq = sq & "                         END"
  sq = sq & "                     ELSE ''"
  sq = sq & "                  END AS ANALISIS_IMPUTABLE,"
  sq = sq & "                  CASE"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'VC' THEN"
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2001 AND VTA_CCODIGO = '5' )"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'CA' THEN "
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2002 AND VTA_CCODIGO = '5' )"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'DI' THEN "
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2003 AND VTA_CCODIGO = '5' )"
  sq = sq & "                     ELSE ''"
  sq = sq & "                  END AS CONSOLIDADOR,"
  sq = sq & "                  CASE"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'VC' THEN"
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2001 AND VTA_CCODIGO = '6' )"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'CA' THEN "
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2002 AND VTA_CCODIGO = '6' )"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'DI' THEN "
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2003 AND VTA_CCODIGO = '6' )"
  sq = sq & "                     ELSE ''"
  sq = sq & "                  END AS LINEA,"
  sq = sq & "                  CASE"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'VC' THEN"
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2001 AND VTA_CCODIGO = '7' )"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'CA' THEN "
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2002 AND VTA_CCODIGO = '7' )"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'DI' THEN "
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2003 AND VTA_CCODIGO = '7' )"
  sq = sq & "                     ELSE ''"
  sq = sq & "                  END AS PROYECTO,"
  sq = sq & "                  CASE"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'VC' THEN"
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2001 AND VTA_CCODIGO = '8' )"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'CA' THEN "
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2002 AND VTA_CCODIGO = '8' )"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'DI' THEN "
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2003 AND VTA_CCODIGO = '8' )"
  sq = sq & "                     ELSE ''"
  sq = sq & "                  END AS USO_FUTURO,"
  sq = sq & "                  TO_CHAR(ABS(D.MONTO_TOTAL)) AS DEBITO,"
  sq = sq & "                  '' AS CREDITO,"
  sq = sq & "                  CASE"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'VC' THEN"
  sq = sq & "                         TO_CHAR(D.FECHA, 'YYYYMMDD')||' / '||D.LOCAL||' / VENDEDOR CAJERO'"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'CA' THEN "
  sq = sq & "                         TO_CHAR(D.FECHA, 'YYYYMMDD')||' / '||D.LOCAL||' / CARTA AVISO'"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'DI' THEN "
  sq = sq & "                         TO_CHAR(D.FECHA, 'YYYYMMDD')||' / '||D.LOCAL||' / DIF. NO IMPUTABLE'"
  sq = sq & "                     ELSE '' "
  sq = sq & "                  END AS DESCRIPCION,"
  sq = sq & "                  CASE"
  sq = sq & "                       WHEN D.MONTO_TOTAL < 0 THEN"
  sq = sq & "                           ''"
  sq = sq & "                       ELSE"
  sq = sq & "                           'NO APLICA'"
  sq = sq & "                  END AS RUBRO"
  sq = sq & "           FROM ("
  sq = sq & "                   (SELECT M.MOV_FECHA AS FECHA,"
  sq = sq & "                          M.MOV_LOCAL AS LOCAL, "
  sq = sq & "                          M.MOV_TIPOMOV AS TIPO_MOVIMIENTO,"
  sq = sq & "                          SUM(M.MOV_MONTO) AS MONTO_TOTAL"
  sq = sq & "                   FROM VTA_" & Flg_Pais$ & "MOVDET M"
  sq = sq & "                   WHERE M.MOV_FECHA BETWEEN to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "') AND to_date('" & Format(StrFechaF, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
  sq = sq & "                        AND M.MOV_TIPOMOV IN  ('DI','CA') "
  sq = sq & "                        AND M.MOV_REGUL = 'S'"

  If StrLocal <> "" Then
    If StrLocal <> "0" Then
      sq = sq & "                        AND M.MOV_LOCAL = " & StrLocal & " "
    End If
  End If

  sq = sq & "                   GROUP BY M.MOV_FECHA,M.MOV_LOCAL,M.MOV_TIPOMOV)"
  sq = sq & "                   UNION"
  sq = sq & "                   (SELECT M.VEN_FECHA AS FECHA,"
  sq = sq & "                          M.VEN_LOCAL AS LOCAL,"
  sq = sq & "                          'VC' AS TIPO_MOVIMIENTO,"
  sq = sq & "                          SUM(M.VEN_MONTO) AS MONTO_TOTAL "
  sq = sq & "                   FROM VTA_" & Flg_Pais$ & "DIFVEND M    "
  sq = sq & "                   WHERE M.VEN_FECHA BETWEEN to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "') AND to_date('" & Format(StrFechaF, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"

  If StrLocal <> "" Then
    If StrLocal <> "0" Then
      sq = sq & "                         AND M.VEN_LOCAL = " & StrLocal & " "
    End If
  End If

  sq = sq & "                   GROUP BY M.VEN_FECHA,M.VEN_LOCAL)"
  sq = sq & "                ) D"
  sq = sq & "                INNER JOIN VTA_" & Flg_Pais$ & tabla_locales & " L ON L.VTA_COD_LOCAL = D.LOCAL "

  If tabla_locales = "LOCALES2" Then
    sq = sq & "                                                                  AND L.VTA_EMPRESA = '" & PAIS$ & "' "
  End If

  sq = sq & "         )"
  sq = sq & "         UNION"
  sq = sq & "         ("
  sq = sq & "           SELECT ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2004 AND VTA_CCODIGO = '" & PAIS$ & "' ) AS TIENDA_ID,"
  sq = sq & "                  D.FECHA,"
  sq = sq & "                  D.LOCAL, "
  sq = sq & "                  D.TIPO_MOVIMIENTO,"
  sq = sq & "                  D.MONTO_TOTAL,"
  sq = sq & "                  CASE"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'VC' THEN"
  sq = sq & "                         CASE"
  sq = sq & "                             WHEN D.MONTO_TOTAL < 0 THEN"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2001 AND VTA_CCODIGO = '2' )"
  sq = sq & "                             ELSE"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2001 AND VTA_CCODIGO = '1' )"
  sq = sq & "                         END"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'CA' THEN "
  sq = sq & "                         CASE"
  sq = sq & "                             WHEN D.MONTO_TOTAL < 0 THEN"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2002 AND VTA_CCODIGO = '2' )"
  sq = sq & "                             ELSE"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2002 AND VTA_CCODIGO = '1' )"
  sq = sq & "                         END"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'DI' THEN "
  sq = sq & "                         CASE"
  sq = sq & "                             WHEN D.MONTO_TOTAL < 0 THEN"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2003 AND VTA_CCODIGO = '2' )"
  sq = sq & "                             ELSE"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2003 AND VTA_CCODIGO = '1' )"
  sq = sq & "                         END"
  sq = sq & "                     ELSE ''"
  sq = sq & "                  END AS CUENTA,"
  sq = sq & "                  L.VTA_CENTROCOSTO AS CENTRO_COSTO,"
  sq = sq & "                  CASE"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'VC' THEN"
  sq = sq & "                         CASE"
  sq = sq & "                             WHEN D.MONTO_TOTAL < 0 THEN"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2001 AND VTA_CCODIGO = '4' )"
  sq = sq & "                             ELSE"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2001 AND VTA_CCODIGO = '3' )"
  sq = sq & "                         END"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'CA' THEN "
  sq = sq & "                         CASE"
  sq = sq & "                             WHEN D.MONTO_TOTAL < 0 THEN"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2002 AND VTA_CCODIGO = '4' )"
  sq = sq & "                             ELSE"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2002 AND VTA_CCODIGO = '3' )"
  sq = sq & "                         END"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'DI' THEN "
  sq = sq & "                         CASE"
  sq = sq & "                             WHEN D.MONTO_TOTAL < 0 THEN"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2003 AND VTA_CCODIGO = '4' )"
  sq = sq & "                             ELSE"
  sq = sq & "                                 ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2003 AND VTA_CCODIGO = '3' )"
  sq = sq & "                         END"
  sq = sq & "                     ELSE ''"
  sq = sq & "                  END AS ANALISIS_IMPUTABLE,"
  sq = sq & "                  CASE"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'VC' THEN"
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2001 AND VTA_CCODIGO = '5' )"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'CA' THEN "
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2002 AND VTA_CCODIGO = '5' )"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'DI' THEN "
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2003 AND VTA_CCODIGO = '5' )"
  sq = sq & "                     ELSE ''"
  sq = sq & "                  END AS CONSOLIDADOR,"
  sq = sq & "                  CASE"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'VC' THEN"
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2001 AND VTA_CCODIGO = '6' )"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'CA' THEN "
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2002 AND VTA_CCODIGO = '6' )"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'DI' THEN "
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2003 AND VTA_CCODIGO = '6' )"
  sq = sq & "                     ELSE ''"
  sq = sq & "                  END AS LINEA,"
  sq = sq & "                  CASE"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'VC' THEN"
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2001 AND VTA_CCODIGO = '7' )"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'CA' THEN "
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2002 AND VTA_CCODIGO = '7' )"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'DI' THEN "
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2003 AND VTA_CCODIGO = '7' )"
  sq = sq & "                     ELSE ''"
  sq = sq & "                  END AS PROYECTO,"
  sq = sq & "                  CASE"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'VC' THEN"
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2001 AND VTA_CCODIGO = '8' )"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'CA' THEN "
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2002 AND VTA_CCODIGO = '8' )"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'DI' THEN "
  sq = sq & "                         ( SELECT VTA_XGLOSA FROM VTA_" & Flg_Pais$ & "PARAM WHERE VTA_CCODTIPO = 2003 AND VTA_CCODIGO = '8' )"
  sq = sq & "                     ELSE ''"
  sq = sq & "                  END AS USO_FUTURO,"
  sq = sq & "                  '' AS DEBITO,"
  sq = sq & "                  TO_CHAR(ABS(D.MONTO_TOTAL)) AS CREDITO,"
  sq = sq & "                  CASE"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'VC' THEN"
  sq = sq & "                         TO_CHAR(D.FECHA, 'YYYYMMDD')||' / '||D.LOCAL||' / VENDEDOR CAJERO'"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'CA' THEN "
  sq = sq & "                         TO_CHAR(D.FECHA, 'YYYYMMDD')||' / '||D.LOCAL||' / CARTA AVISO'"
  sq = sq & "                     WHEN D.TIPO_MOVIMIENTO = 'DI' THEN "
  sq = sq & "                         TO_CHAR(D.FECHA, 'YYYYMMDD')||' / '||D.LOCAL||' / DIF. NO IMPUTABLE'"
  sq = sq & "                     ELSE '' "
  sq = sq & "                  END AS DESCRIPCION,"
  sq = sq & "                  CASE"
  sq = sq & "                       WHEN D.MONTO_TOTAL < 0 THEN"
  sq = sq & "                           'NO APLICA'"
  sq = sq & "                       ELSE"
  sq = sq & "                           ''"
  sq = sq & "                  END AS RUBRO"
  sq = sq & "           FROM ("
  sq = sq & "                   (SELECT M.MOV_FECHA AS FECHA,"
  sq = sq & "                          M.MOV_LOCAL AS LOCAL, "
  sq = sq & "                          M.MOV_TIPOMOV AS TIPO_MOVIMIENTO,"
  sq = sq & "                          SUM(M.MOV_MONTO) AS MONTO_TOTAL"
  sq = sq & "                   FROM VTA_" & Flg_Pais$ & "MOVDET M"
  sq = sq & "                   WHERE M.MOV_FECHA BETWEEN to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "') AND to_date('" & Format(StrFechaF, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
  sq = sq & "                        AND M.MOV_TIPOMOV IN  ('DI','CA') "
  sq = sq & "                        AND M.MOV_REGUL = 'S'"

  If StrLocal <> "" Then
    If StrLocal <> "0" Then
      sq = sq & "                        AND M.MOV_LOCAL = " & StrLocal & " "
    End If
  End If

  sq = sq & "                   GROUP BY M.MOV_FECHA,M.MOV_LOCAL,M.MOV_TIPOMOV)"
  sq = sq & "                   UNION"
  sq = sq & "                   (SELECT M.VEN_FECHA AS FECHA,"
  sq = sq & "                          M.VEN_LOCAL AS LOCAL,"
  sq = sq & "                          'VC' AS TIPO_MOVIMIENTO,"
  sq = sq & "                          SUM(M.VEN_MONTO) AS MONTO_TOTAL "
  sq = sq & "                   FROM VTA_" & Flg_Pais$ & "DIFVEND M    "
  sq = sq & "                   WHERE M.VEN_FECHA BETWEEN to_date('" & Format(strFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "') AND to_date('" & Format(StrFechaF, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"

  If StrLocal <> "" Then
    If StrLocal <> "0" Then
      sq = sq & "                         AND M.VEN_LOCAL = " & StrLocal & " "
    End If
  End If

  sq = sq & "                   GROUP BY M.VEN_FECHA,M.VEN_LOCAL)"
  sq = sq & "                ) D"
  sq = sq & "                INNER JOIN VTA_" & Flg_Pais$ & tabla_locales & " L ON L.VTA_COD_LOCAL = D.LOCAL "

  If tabla_locales = "LOCALES2" Then
    sq = sq & "                                                                  AND L.VTA_EMPRESA = '" & PAIS$ & "' "
  End If

  sq = sq & "         )"
  sq = sq & "      ) F"
  sq = sq & " ORDER BY F.FECHA,"
  sq = sq & "          F.LOCAL, "
  sq = sq & "          F.TIPO_MOVIMIENTO,"
  sq = sq & "          F.DEBITO"
  
  GastosCompensadosQuery = sq
End Function

Function ValidarCuadraturaZY(ByVal strFecha As String, ByVal StrLocal As String, ByVal strTERMINAL As String, ByVal StrCierrey As String) As Boolean
Dim fila As Integer
Set Consulta = CreateObject("ADODB.Recordset")
Dim sq As String
Dim totcon  As Integer
Dim i           As Integer
 
Screen.MousePointer = 11
 

With Consulta
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
    
   
   If Flg_Pais$ = "FACO" Then
       'FACO debe devolver también la fila cuadrada para distinguirla de una consulta sin datos
       sq = CuadraturaZZYY_FACO(Trim(strFecha), Trim(strFecha), Trim(StrLocal), Trim(strTERMINAL), 0, Trim(StrCierrey))
   Else
       sq = CuadraturaZZYY(Trim(strFecha), Trim(strFecha), Trim(StrLocal), Trim(strTERMINAL), 1, Trim(StrCierrey))
   End If
   
   On Error GoTo oraerror
   Call Consulta.Open(sq)
   totcon = Consulta.RecordCount
   montoVENTA = 0
   montoPAGO = 0
   montodif = 0
   ValidarCuadraturaZY = False
   
    If Flg_Pais$ = "FACO" And totcon = 0 Then
        Set Consulta.ActiveConnection = Nothing
        Screen.MousePointer = 0
        MsgBox "No existe informacion para validar el cierre Y indicado", vbCritical, "Cierre de terminal "
        Exit Function
    End If
   
   For i = 0 To totcon - 1
   
      
            xFecha = Format(Consulta.Fields(0).Value, VgFormatoFechaLectura)
            xlocal = Consulta.Fields(1).Value
            Xterminal = Consulta.Fields(2).Value
         
            Monto = Change_Char(Consulta.Fields("total_venta").Value, ".", ",")
            montoVENTA = Format(Monto, gFormat)
            
            Monto = Change_Char(Consulta.Fields("total_pago").Value, ".", ",")
            montoPAGO = Format(Monto, gFormat)
            
            Monto = Change_Char(Consulta.Fields("total_venta_menos_total_pago").Value, ".", ",")
            montodif = Format(Monto, gFormat)
      
            Consulta.MoveNext
   Next i
   
   
   Set Consulta.ActiveConnection = Nothing
    
   If montodif <> 0 Then
     MsgBox "Existen una diferencia de " & montodif & " entre total de la venta : " & montoVENTA & " y el total de los medio de pagos : " & montoPAGO, vbCritical, "Cierre de terminal "
     ValidarCuadraturaZY = False
     
   Else
      ValidarCuadraturaZY = True
   End If
   Screen.MousePointer = 0
   
   
   Exit Function
oraerror:
Screen.MousePointer = 0
ValidarCuadraturaZY = False
 Set Consulta.ActiveConnection = Nothing
 MsgBox "Error en busquda de informacion", vbCritical + vbInformation
 'frm_wait.Visible = False
  
End Function
Public Function FuncValidarZSumaY(ByVal vFecha As String, ByVal vLocal As String, ByVal vTerminal As String) As Boolean
Dim montoz, MontoY As Double

Set Consulta = CreateObject("ADODB.Recordset")
With Consulta
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

   
 
   
   sq = "select z.vtaglosa_z,z.vta_cmp_asoc,decode(z.VTA_POP_UP,null,0,z.VTA_POP_UP)   " & _
        "as pop_up ,z.vta_order_z  from vta_paint_z z " & _
        "where z.vta_localiz = '" & IIf(Trim(Flg_Pais$) = "", "CHI", Flg_Pais$) & _
        "'  and decode(z.VTA_POP_UP,null,0,z.VTA_POP_UP)=0" & _
        "  order by z.vta_order_z"
   
   On Error GoTo oraerror
   Call Consulta.Open(sq)
   

  Do While Not Consulta.EOF
   If Consulta.Fields("vta_order_z") < 56 Or Consulta.Fields("vta_order_z") > 76 Then
      montoz = FuncBuscaValorCampoLib(Consulta.Fields("vta_cmp_asoc"), vFecha, vLocal, vTerminal, "F8")
      MontoY = FuncBuscaValorCampoLib(Consulta.Fields("vta_cmp_asoc"), vFecha, vLocal, vTerminal, "Y")
      
      If (montoz - MontoY) <> 0 Then
          MsgBox "En el monto " & Consulta.Fields(0) & " Existe diferencia entre el Z y la sumatoria de las Y ", vbCritical + vbDefaultButton1, "Cierre de local"
          Set Consulta.ActiveConnection = Nothing
          FuncValidarZSumaY = False
          Exit Function
      End If
    End If
      Consulta.MoveNext
  Loop
  Set Consulta.ActiveConnection = Nothing
  FuncValidarZSumaY = True
  Exit Function
oraerror:
    FuncValidarZSumaY = False
    Set Consulta.ActiveConnection = Nothing
    SystemMsg = "Problemas de comunicacion con servidor,Informacion del Z o Y "
    frmLogOraError.Show 1
    Exit Function
End Function
 

Function FuncBuscaValorCampoLib(ByVal vCampo As String, ByVal vFecha As String, ByVal vLocal As String, ByVal vTerminal As String, ByVal vtipo As String) As Double
Dim tipoTerm  As String
Dim Vl_String As String
Set BuscaNumSec = CreateObject("ADODB.Recordset")
FuncBuscaValorCampoLib = 0
On Error GoTo salir
With BuscaNumSec
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
If vtipo = "F8" Then
   tipoTerm = ""
Else
  tipoTerm = vtipo
End If
'
sq = "      Select decode(sum( " & vCampo & "),null,0,sum( " & vCampo & "))"
sq = sq & " From   vta_" & Flg_Pais$ & "libvta l, vta_" & Flg_Pais$ & "zzz r  ,vta_" & Flg_Pais$ & "termstat" & tipoTerm & " t"
sq = sq & " where  l.vta_tiporeg     =  '" & vtipo & "'"
sq = sq & "   and  l.vta_fecha_venta = to_date('" & Format(vFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "') "
sq = sq & "   and  l.vta_local       =  " & vLocal
sq = sq & "   and  l.vta_terminal    =  " & vTerminal
sq = sq & "   and  l.vta_estado      = 'A'"
sq = sq & "   and  l.vta_techkey     = r.rec_techkey"
sq = sq & "   and  l.vta_fecha_venta = t.ter_fecha"
sq = sq & "   and  l.vta_local       = t.ter_local"
sq = sq & "   and  l.vta_terminal    = t.ter_terminal"
If vtipo = "Y" Then
   sq = sq & "   and    l.vta_secuencia   = t.ter_cierrey  "
End If
Call BuscaNumSec.Open(sq)

While Not BuscaNumSec.EOF
    FuncBuscaValorCampoLib = FuncBuscaValorCampoLib + BuscaNumSec.Fields(0)
    BuscaNumSec.MoveNext
Wend
 
Set BuscaNumSec.ActiveConnection = Nothing
Exit Function

salir:
    MsgBox "Error en la lectura de informacion", vbCritical + vbDefaultButton1, "Sistema F8"
    FuncBuscaValorCampo = -1
    Set BuscaNumSec.ActiveConnection = Nothing
Exit Function


End Function

Public Function Func_ValorChequeFecha(ByVal vl_FECHA As String, ByVal vl_LOCAL As String, ByVal vl_TERMINAL As String) As Double
Dim suma As Double
Set Consultamov = CreateObject("ADODB.Recordset")
 
With Consultamov
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
Func_ValorChequeFecha = 0
   
   sq = " Select nvl(sum(t.tes_chefecha),0)  " & _
        " from vta_" & Flg_Pais$ & "tesor  t   " & _
        " Where  t.tes_fecha     =  to_date('" & Format(vl_FECHA, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
        "   and t.tes_local      = " & vl_LOCAL & _
        "   and  t.tes_terminal   = " & vl_TERMINAL & " "




On Error GoTo oraerror
Call Consultamov.Open(sq)
suma = 0
If Consultamov.RecordCount > 0 Then
   While Not Consultamov.EOF
   
      suma = suma + Consultamov.Fields(0)
      Consultamov.MoveNext
   Wend
   Func_ValorChequeFecha = suma
Else
  
      Func_ValorChequeFecha = 0

End If
   
   
Set Consultamov.ActiveConnection = Nothing
Consultamov.Close
Exit Function

oraerror:
   Set Consultamov.ActiveConnection = Nothing
   SystemMsg = "No existe informacion, error de comunicacion"
   frmLogOraError.Show 1
   Func_ValorChequeFecha = 0
   Exit Function
End Function
Public Function Func_ValorGestionCheque(ByVal vl_FECHA As String, ByVal vl_LOCAL As String, ByVal vl_TERMINAL As String, ByVal vl_TIPOCheque As String) As Double
Dim suma As Double
Set Consultamov = CreateObject("ADODB.Recordset")
 
With Consultamov
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
Func_ValorGestionCheque = 0
   
   sq = " Select nvl(sum(CHQ_MONTO),0)              " & _
        " from VTA_" & Flg_Pais$ & "CHEQUES  t   " & _
        " Where   CHQ_FECHA     =  to_date('" & Format(vl_FECHA, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')" & _
        "   and   CHQ_LOCAL     = " & vl_LOCAL & _
        "   and   CHQ_TERMINAL  = " & vl_TERMINAL & _
        "   and   CHQ_TIPOCHEQUE  = " & vl_TIPOCheque
'c.CHQ_TIPOCHEQUE,1->'Cheque a Fecha'
      '          ,2->'Cheque al Día'


On Error GoTo oraerror
Call Consultamov.Open(sq)
suma = 0
If Consultamov.RecordCount > 0 Then
   While Not Consultamov.EOF
   
      suma = suma + Consultamov.Fields(0)
      Consultamov.MoveNext
   Wend
      Func_ValorGestionCheque = CDbl(suma)
Else
 
      Func_ValorGestionCheque = 0

End If
   
   
Set Consultamov.ActiveConnection = Nothing
Consultamov.Close
Exit Function

oraerror:
   Set Consultamov.ActiveConnection = Nothing
   SystemMsg = "No existe informacion, error de comunicacion"
   frmLogOraError.Show 1
   Func_ValorGestionCheque = 0
   Exit Function
End Function

Public Function Func_ValidoNumCheque(ByVal vl_FECHA As String, ByVal vl_CBANCO As String, ByVal vl_NUMERO As String, ByVal vl_ctacte As String) As Boolean
Dim suma As Double
Set ValidoNumCheque = CreateObject("ADODB.Recordset")
Func_ValidoNumCheque = False
With ValidoNumCheque
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
   
   sq = " Select count(*)    "
   sq = sq & " From vta_" & Flg_Pais$ & "CHEQUES  t   "
   If Flg_Pais$ = "FACO" Or Flg_Pais$ = "CHI" Or Flg_Pais$ = "CMCL" Or Flg_Pais$ = "" Or Flg_Pais$ = "KFCL" Then
       sq = sq & " Where  chq_fechacheque    =  to_date('" & Format(vl_FECHA, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
   Else
      sq = sq & " Where  chq_fecha     =  to_date('" & Format(vl_FECHA, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "')"
   End If
   sq = sq & "   and  CBANCO        = " & vl_CBANCO
   sq = sq & "   and  CHQ_NUMERO    = " & vl_NUMERO
   sq = sq & "   and  chq_ctacte    = '" & Trim(vl_ctacte) & "' "
  
 

On Error GoTo oraerror
Call ValidoNumCheque.Open(sq)
suma = 0
If ValidoNumCheque.RecordCount > 0 Then
    While Not ValidoNumCheque.EOF
   
      If ValidoNumCheque.Fields(0) > 0 Then
         Func_ValidoNumCheque = True
      End If
      ValidoNumCheque.MoveNext
   Wend
      
Else
      Func_ValidoNumCheque = False
 
End If
   
   
Set ValidoNumCheque.ActiveConnection = Nothing
ValidoNumCheque.Close
Exit Function

oraerror:
   Set ValidoNumCheque.ActiveConnection = Nothing
   SystemMsg = "No existe informacion, error de comunicacion"
   frmLogOraError.Show 1
 Func_ValidoNumCheque = False
   Exit Function
End Function


Public Function Validacliente_infor(strpais As String) As Boolean
Set mAdoVTA = CreateObject("ADODB.Recordset")
With mAdoVTA
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
 On Error GoTo oraerror
   Validacliente_infor = True
  
   Ado_Conn.Execute ("dbms_application_info.set_client_info('" & strpais & "')")
  
  ' Call mAdoVTA.Open(sq)
  
   Set mAdoVTA.ActiveConnection = Nothing
   Exit Function
oraerror:
   Validacliente_infor = False
End Function

Public Function Func_BusquedaNombreCuit(ByVal vl_NUMERO As String) As String
Dim suma As Double
Set NombreCuit = CreateObject("ADODB.Recordset")
Func_BusquedaNombreCuit = ""
With NombreCuit
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
   
   sq = " Select t.mov_nombre   " & _
        " From vta_" & Flg_Pais$ & "movdet t   " & _
        " Where   t.mov_numero   =  " & vl_NUMERO & _
        "   and   t.mov_tipomov  in (  'CC','CB' )" & _
        "   and  rownum =1 "
 
 
' to_date('" & Format(vl_FECHA, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere

On Error GoTo oraerror
Call NombreCuit.Open(sq)

If NombreCuit.RecordCount > 0 Then
    While Not NombreCuit.EOF
       
         Func_BusquedaNombreCuit = NombreCuit.Fields(0)
      
      NombreCuit.MoveNext
   Wend
      
 
End If
   
   
Set NombreCuit.ActiveConnection = Nothing
NombreCuit.Close
Exit Function

oraerror:
   Set NombreCuit.ActiveConnection = Nothing
   SystemMsg = "No existe informacion, error de comunicacion"
   frmLogOraError.Show 1
   Func_BusquedaNombreCuit = ""
   Exit Function
End Function
Public Function Est_TermStatPorlocal(ByVal vFecha As String, ByVal vLocal As String, ByRef vMensaje As String) As Boolean
Dim tipoTerm  As String
Dim Vl_String As String
Dim Consulta_cmp, sq, estado, ilocal

Est_TermStatPorlocal = False
If (Flg_Pais$ = "ARG" Or Flg_Pais$ = "SOAR" Or Flg_Pais$ = "SOUY" Or Flg_Pais$ = "SFCL" Or Flg_Pais$ = "FACO" Or Flg_Pais$ = "HTPE") Then
   tipoTerm = "Y"
Else
   tipoTerm = ""
End If


Set Consulta_cmp = CreateObject("ADODB.Recordset")
On Error GoTo salir
With Consulta_cmp
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With


sq = " select ter_estado, " & IIf(tipoTerm = "", " ter_terminal ,ter_local ", "ter_terminal , ter_cierrey") & " " & _
     " from   vta_" & Flg_Pais$ & "termstat" & tipoTerm & _
     " where  ter_fecha = to_date('" & Format(vFecha, VgFormatoFechaWhere) & "','" & VgFormatoFechaWhere & "') " & _
     " and    ter_local = " & vLocal & " " & _
     " and    ter_estado  <> 1 "
     
Call Consulta_cmp.Open(sq)
vMensaje = "El Local tiene  terminales  no cerrado, Terminal : "

While Not Consulta_cmp.EOF
    estado = IIf(IsNull(Consulta_cmp.Fields(1)), 0, Consulta_cmp.Fields(0))
     
    
        vMensaje = vMensaje & Consulta_cmp.Fields(1) & " " & IIf(tipoTerm = "", "", " ,Cierre de Y : " & Consulta_cmp.Fields(2))
        Est_TermStatPorlocal = True
        Exit Function
    
    Consulta_cmp.MoveNext
Wend

Set Consulta_cmp.ActiveConnection = Nothing
Exit Function

salir:
Est_TermStatPorlocal = True
Set Consulta_cmp.ActiveConnection = Nothing
End Function

Public Function StrInforDetMovComp(ByVal strFecha As String, ByVal StrLocal As String) As String
Dim StrFechaini As String
Dim StrFechaFin  As String

sq = "select  piv.XFECHA ,"
sq = sq & "   piv.XLOCAL,"
sq = sq & "   piv.XNOMLOCAL,"
sq = sq & "   nvl(bco.XMONTO, 0) as MontoBanco,"
sq = sq & "   nvl(prd.XMONTO, 0) as MontoProsegur,"
sq = sq & "   nvl(prs.XMONTO, 0) as MontoCad,"
sq = sq & "   (nvl(bco.XMONTO, 0) -"
sq = sq & "   (nvl(prd.XMONTO, 0) + nvl(prs.XMONTO, 0)-nvl(mov.XMONTO, 0) )) as Diferencia"
sq = sq & " from "
sq = sq & " (select /*+ index (t,IND_VTA_DEPBANCO_ALT_01)*/ "
sq = sq & "  t.dep_dfechapago as XFECHA, "
sq = sq & "  t.vta_local AS XLOCAL, "
sq = sq & "  sum(t.dep_mmontopagado) as XMONTO"
sq = sq & " from vta_" & Flg_Pais$ & "DEPBANCO t"
sq = sq & " where t.dep_dfechapago = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')"
sq = sq & "    and t.dep_nmoneda=0 "
If StrLocal <> "" Then
   sq = sq & "    and t.vta_local  = " & StrLocal
End If
sq = sq & " group by t.vta_local,t.dep_dfechapago) bco,"
sq = sq & ""

 
' Dim StrFechaini, StrFechafin As String
Call FuncionFechas(strFecha, StrFechaini, StrFechaFin)
sq = sq & " (  select XFECHA,XLOCAL,sum(Xmonto) as Xmonto   from  ( "
sq = sq & "   select  /*+ index(p, IND_VTA_" & Flg_Pais$ & "PRD_ALT_10)*/ "
sq = sq & "   to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  as XFECHA,"
sq = sq & "   p.prv_local as XLOCAL,"
sq = sq & "   sum(p.prv_montosobre + p.prv_montodif) As Xmonto"
sq = sq & "  From vta_" & Flg_Pais$ & "prd p"
sq = sq & "  where p.PRV_FECHACONTABLE  =  to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
'sq = sq & "  where p.prv_fechavta  between  to_date('" & Format(StrFechaini, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
'sq = sq & "    and  to_date('" & Format(StrFechaFin, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
sq = sq & "    and p.prv_tiporec = 'F8'    "
sq = sq & "    and p.prv_tiposobre in ('CHE', 'EFE')"
If StrLocal <> "" Then
   sq = sq & "    and p.prv_local  = " & StrLocal
End If
sq = sq & "  group by p.prv_fechavta ,p.prv_local "
sq = sq & "   ) prdrec     group by XFECHA,XLOCAL  ) prd,"

'sq = sq & "  (select /*+ index(s,IND_VTA_" & Flg_Pais$ & "PRS_ALT_03) */  "
'sq = sq & "    s.prs_dfechavta as XFECHA,"
'sq = sq & "    s.prs_nlocal AS XLOCAL "
'sq = sq & "  , sum(s.prs_mmontodep) as XMONTO"
'sq = sq & "  from vta_" & Flg_Pais$ & "prs s"
'sq = sq & "  where s.prs_dfecctb = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "') and"
'sq = sq & "  s.prv_tiporec = 'CAD' "
'If StrLocal <> "" Then
'   sq = sq & "    and s.prs_nlocal  = " & StrLocal
'End If
'sq = sq & "  group by s.prs_nlocal,s.prs_dfechavta ) prs,"

sq = sq & "  ( select /*+ index(s,IND_TES_CCHEQUE_N02 ) */  "
sq = sq & "   to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  as XFECHA "
sq = sq & "  , s.c_local_srx AS XLOCAL  "
sq = sq & "  ,sum(s.m_monto) as XMONTO"
sq = sq & " from tes_ccheque  s "
sq = sq & " where s.d_fecvencto  between  to_date('" & Format(StrFechaini, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
sq = sq & " and  to_date('" & Format(StrFechaFin, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
sq = sq & " and s.c_estado = 3  "  '  estado depositado
sq = sq & " and s.a_pais = '" & VG_COD_PAIS & "'"
sq = sq & " and s.c_idempresa =    " & IIf(Flg_Pais$ = "" Or Flg_Pais$ = "CHI" Or Flg_Pais$ = "CMCL", "971878", VG_COD_EMPRESA)
sq = sq & " and s.A_CODMONEDA = 'CLP'   "
If StrLocal <> "" Then
   sq = sq & "    and s.c_local_srx  = " & StrLocal
End If
sq = sq & "group by s.c_local_srx  )  prs, "





sq = sq & "  (select "
sq = sq & "     m.mov_fecha as XFECHA,"
sq = sq & "     m.mov_local AS XLOCAL"
sq = sq & "    ,sum(m.mov_monto) as XMONTO"
sq = sq & "  from vta_" & Flg_Pais$ & "movdet m"
sq = sq & "  where m.mov_fecha = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "') and"
sq = sq & "  m.mov_tipomov = 'CD'"
If StrLocal <> "" Then
   sq = sq & "    and m.mov_local  = " & StrLocal
End If
sq = sq & "  group by m.mov_fecha ,m.mov_local) mov,"

sq = sq & "  (select  /*+ index (t,IND_VTA_" & Flg_Pais$ & "DEPBANCO_ALT_01)*/  t.dep_dfechapago as XFECHA,"
sq = sq & "  t.vta_local AS XLOCAL,"
sq = sq & "  nvl((select l.vta_alias"
sq = sq & "       from vta_" & Flg_Pais$ & "locales l"
sq = sq & "       where l.vta_cod_local = t.vta_local),"
sq = sq & "       to_char(t.vta_local) || ' LOCAL DESCONOCIDO') as XNOMLOCAL"
sq = sq & "  from vta_" & Flg_Pais$ & "DEPBANCO t"
sq = sq & "  where t.dep_dfechapago = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')"
sq = sq & "    and t.dep_nmoneda=0 "
If StrLocal <> "" Then
   sq = sq & "    and t.vta_local  = " & StrLocal
End If
sq = sq & "  group by t.vta_local ,t.dep_dfechapago"
sq = sq & "  Union"

sq = sq & "  select /*+ index(p, IND_VTA_" & Flg_Pais$ & "PRD_ALT_10) */ distinct  to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  as XFECHA, " '/*+ index(p, IND_VTA_" & Flg_Pais$ & "PRD_ALT_07)*/
sq = sq & "         p.prv_local as XLOCAL,"
sq = sq & "         nvl((select l.vta_alias"
sq = sq & "         from vta_" & Flg_Pais$ & "locales l"
sq = sq & "         where l.vta_cod_local = p.prv_local),"
sq = sq & "         to_char(p.prv_local) || 'LOCAL DESCONOCIDO') as XNOMLOCAL"
sq = sq & "  From vta_" & Flg_Pais$ & "prd p"
sq = sq & "  where p.PRV_FECHACONTABLE  =  to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
'sq = sq & "  where p.prv_fechavta  between  to_date('" & Format(StrFechaini, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
'sq = sq & "  and to_date('" & Format(StrFechaFin, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
sq = sq & "  and p.prv_tiporec = 'F8' "
sq = sq & "  and p.prv_tiposobre in ('CHE', 'EFE') "
If StrLocal <> "" Then
   sq = sq & "    and  p.prv_local  = " & StrLocal
End If
sq = sq & "  group by  p.prv_fechavta  ,p.prv_local"

sq = sq & "  Union"

'sq = sq & "  select  /*+ index(s,IND_VTA_" & Flg_Pais$ & "PRS_ALT_03) */ s.prs_dfechavta as XFECHA, "
'sq = sq & "         s.prs_nlocal AS XLOCAL,"
'sq = sq & "         nvl((select l.vta_alias"
'sq = sq & "         from vta_" & Flg_Pais$ & "locales l"
'sq = sq & "         where l.vta_cod_local = s.prs_nlocal),"
'sq = sq & "         to_char(s.prs_nlocal) || ' LOCAL DESCONOCIDO') as XNOMLOCAL"
'sq = sq & "  from vta_" & Flg_Pais$ & "prs s"
'sq = sq & "  where s.prs_dfecctb = to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "') and"
'sq = sq & "  s.prv_tiporec = 'CAD'"
'If StrLocal <> "" Then
'   sq = sq & "    and  s.prs_nlocal  = " & StrLocal
'End If
'sq = sq & "  group by s.prs_nlocal,s.prs_dfechavta  "



sq = sq & "    select /*+ index(s,IND_TES_CCHEQUE_N02 ) */  "
sq = sq & "  to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  as XFECHA ,"
sq = sq & "  s.c_local_srx AS  XLOCAL, "
sq = sq & "  nvl((select l.vta_alias"
sq = sq & "  from vta_" & Flg_Pais$ & "locales l"
sq = sq & "  where l.vta_cod_local = s.c_local_srx),"
sq = sq & "  to_char(s.c_local_srx) || ' LOCAL DESCONOCIDO') as XNOMLOCAL"
sq = sq & " from tes_ccheque  s "
sq = sq & " where s.d_fecvencto  between  to_date('" & Format(StrFechaini, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
sq = sq & "    and  to_date('" & Format(StrFechaFin, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
sq = sq & " and s.c_estado = 3  "  '  estado depositado
sq = sq & " and s.a_pais = '" & VG_COD_PAIS & "'"
sq = sq & " and s.c_idempresa =    " & IIf(Flg_Pais$ = "" Or Flg_Pais$ = "CHI" Or Flg_Pais$ = "CMCL", "971878", VG_COD_EMPRESA)
sq = sq & " and s.A_CODMONEDA = 'CLP'   "
If StrLocal <> "" Then
   sq = sq & "    and  s.c_local_srx    = " & StrLocal
End If
sq = sq & "group by s.c_local_srx    "







sq = sq & "  Union"
sq = sq & "  select  m.mov_fecha as XFECHA, "
sq = sq & "     m.mov_local AS XLOCAL,"
sq = sq & "     nvl((select l.vta_alias"
sq = sq & "     from vta_" & Flg_Pais$ & "locales l"
sq = sq & "     where l.vta_cod_local = m.mov_local),"
sq = sq & "     to_char(m.mov_local) || ' LOCAL DESCONOCIDO') as XNOMLOCAL"
sq = sq & "     from vta_" & Flg_Pais$ & "movdet m"
sq = sq & "     where m.mov_fecha = to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "') and"
sq = sq & "     m.mov_tipomov = 'CD'"
If StrLocal <> "" Then
   sq = sq & "   and   m.mov_local  = " & StrLocal
End If
sq = sq & "  group by m.mov_fecha ,m.mov_local"
sq = sq & "  ) piv"
sq = sq & " where prd.XLOCAL(+) = piv.XLOCAL"
sq = sq & "  and prs.XLOCAL(+) = piv.XLOCAL"
sq = sq & "  and bco.XLOCAL(+) = piv.XLOCAL"
sq = sq & "  and mov.XLOCAL(+) = piv.XLOCAL"
sq = sq & "  and prd.XFECHA(+) = piv.XFECHA  "
sq = sq & "  and prs.XFECHA(+) = piv.XFECHA "
sq = sq & "  and bco.XFECHA(+) = piv.XFECHA"
sq = sq & "  and mov.XFECHA(+) = piv.XFECHA "
sq = sq & " and (nvl(bco.XMONTO, 0) -  (nvl(prd.XMONTO, 0) + nvl(prs.XMONTO, 0) - nvl(mov.XMONTO, 0))) <> 0 "
sq = sq & " order by 1, 2 "
   
StrInforDetMovComp = sq
 
End Function
Public Function StrPivotebcoprs(ByVal strFecha As String, ByVal StrLocal As String, ByVal strTipo As String) As String
Dim StrFechaini As String
Dim StrFechaFin  As String





sq = " select t.vta_dfecha ,t.vta_nlocal"
sq = sq & "  from vta_" & Flg_Pais$ & "conciliacion t "
sq = sq & "  where t.vta_dfecha   <= to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')"
If StrLocal <> "" Then
   sq = sq & "    and t.vta_nlocal  = " & StrLocal
End If
sq = sq & "   and  t.vta_ctipomov = " & strTipo
sq = sq & " group by  t.vta_dfecha ,t.vta_nlocal  "









'Call FuncionFechas(StrFecha, StrFechaini, StrFechaFin)
'
'sq = "  select /*+ index (t,IND_VTA_" & Flg_Pais$ & "DEPBANCO_ALT_01)*/ "
'sq = sq & "  t.dep_dfechapago as XFECHA,  "
'sq = sq & "  t.vta_local AS XLOCAL  "
'sq = sq & "    from vta_" & Flg_Pais$ & "DEPBANCO t "
'sq = sq & "  where t.dep_dfechapago <= to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')"
'If StrLocal <> "" Then
'    sq = sq & "  and t.vta_local =  " & StrLocal
'End If
'sq = sq & "  group by t.vta_local, t.dep_dfechapago  "
'sq = sq & "   Union  "
'
'
'
'sq = sq & "    select /*+ index(s,IND_TES_CCHEQUE_N02 ) */  "
'sq = sq & "  to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  as XFECHA ,"
'sq = sq & "  s.c_local_srx AS  XLOCAL  "
'sq = sq & " from tes_ccheque  s "
'sq = sq & " where s.d_fecvencto  between  to_date('" & Format(StrFechaini, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
'sq = sq & " and  to_date('" & Format(StrFechaFin, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
'sq = sq & " and s.c_estado = 3 "  '  estado depositado
'sq = sq & " and s.a_pais = 'CL'  "
'sq = sq & " and s.c_idempresa = 971878  "
'sq = sq & " and s.A_CODMONEDA = 'CLP'   "
'If StrLocal <> "" Then
'   sq = sq & " and  s.c_local_srx    = " & StrLocal
'End If
'sq = sq & " group by s.c_local_srx    "
'
'sq = sq & "  order by 1 desc "
 
 
StrPivotebcoprs = sq
 
End Function
Public Function StrPivbcoprs(ByVal strFecha As String, ByVal StrFechaFin As String, ByVal StrLocal As String, ByVal strTipo As String) As String
Dim StrFechaini As String
'Dim StrFechaFin  As String




sq = " select t.vta_nlocal , t.vta_dfecha  "
sq = sq & "  from vta_" & Flg_Pais$ & "conciliacion t "
sq = sq & "  where t.vta_dfecha   between to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')"
sq = sq & "  and  to_date('" & Format(StrFechaFin, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')"
sq = sq & "  and  t.vta_ctipomov = " & strTipo
If StrLocal <> "" Then
   sq = sq & "    and t.vta_nlocal  = " & StrLocal
End If
 
sq = sq & " group by  t.vta_dfecha ,t.vta_nlocal  "



'sq = "  select /*+ index (t,IND_VTA_" & Flg_Pais$ & "DEPBANCO_ALT_01)*/ "
'sq = sq & "  t.dep_dfechapago as XFECHA,  "
'sq = sq & "  t.vta_local AS XLOCAL  "
'sq = sq & "    from vta_" & Flg_Pais$ & "DEPBANCO t "
'sq = sq & "  where t.dep_dfechapago between to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')"
'sq = sq & "  and  to_date('" & Format(StrFechaFin, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')"
'If StrLocal <> "" Then
'    sq = sq & "  and t.vta_local =  " & StrLocal
'End If
'sq = sq & "  group by t.vta_local, t.dep_dfechapago  "
'sq = sq & "   Union  "
'
'sq = sq & "    select /*+ index(s,IND_TES_CCHEQUE_N02 ) */  "
'sq = sq & "  to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  as XFECHA ,"
'sq = sq & "  s.c_local_srx AS  XLOCAL  "
'sq = sq & " from tes_ccheque  s "
'sq = sq & " where s.d_fecvencto  between  to_date('" & Format(StrFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
'sq = sq & " and  to_date('" & Format(StrFechaFin, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
'sq = sq & " and s.c_estado = 3 "  '  estado depositado
'sq = sq & " and s.a_pais = 'CL'  "
'sq = sq & " and s.c_idempresa = 971878  "
'sq = sq & " and s.A_CODMONEDA = 'CLP'   "
'If StrLocal <> "" Then
'   sq = sq & " and  s.c_local_srx    = " & StrLocal
'End If
'sq = sq & " group by s.c_local_srx    "













StrPivbcoprs = sq
 
End Function
Public Sub ProLeeLocales(ByRef Combo1 As Object, ByRef Combo2 As Object)
Dim cod, nombre As String
Dim conlocal As Boolean
 Set ConsultaLocales = CreateObject("ADODB.Recordset")
With ConsultaLocales
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
conlocal = False
   LeeLocales = "SI"
   sq = "select vta_cod_local " & _
        ",      vta_Alias " & _
        ",      vta_estado_local " & _
        ",      vta_grupo " & _
        "From   vta_" & Flg_Pais$ & "locales " & _
        "where  (vta_estado_local = 'V'  ) "
   If PERFILUSER < PERFIL_USER_TDO Then '7
      If PERFILUSER = PERFIL_USER_GRP Or PERFILUSER = PERFIL_JEFEUSER_GRP Then
            sq = sq & " and vta_grupo = " & LOCALUSER & " "
            
      Else
         sq = sq & " and vta_cod_local = " & LOCALUSER & " "
         conlocal = True
      End If
  
 
   End If
   sq = sq + "order by vta_cod_local "
   
   On Error GoTo oraerror
   
   Call ConsultaLocales.Open(sq)
   While Not ConsultaLocales.EOF
 
      cod = ConsultaLocales.Fields(0).Value
      nombre = ConsultaLocales.Fields(1).Value
      Combo1.AddItem Right("     " & cod, 5) & "-" & nombre
      Combo2.AddItem cod
      ConsultaLocales.MoveNext
   Wend
   If (LOCALUSER <> 0 And conlocal) Then
      Combo2.Text = LOCALUSER
      Combo2.ListIndex = Combo2.ListIndex
   End If
   Set ConsultaLocales.ActiveConnection = Nothing
   Exit Sub
oraerror:
   Set ConsultaLocales.ActiveConnection = Nothing
   SystemMsg = "No pudo Leer Datos del Local - Proceso Abortado"
   frmLogOraError.Show 1
   End
End Sub
Public Function FuncionglosaLocal(ByVal ParLocales As String) As String

 Set ConsultaLocales = CreateObject("ADODB.Recordset")
With ConsultaLocales
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
 
   FuncionglosaLocal = ""
   sq = "select vta_cod_local " & _
        ",      trim(vta_razonsocial) " & _
        ",      vta_estado_local " & _
        ",      vta_grupo " & _
        "From   vta_" & Flg_Pais$ & "locales " & _
        "where  vta_cod_local = " & ParLocales & " "
   
   
    
   sq = sq + "order by vta_cod_local "
   
   On Error GoTo oraerror
   
   Call ConsultaLocales.Open(sq)
   While Not ConsultaLocales.EOF
 
      FuncionglosaLocal = ConsultaLocales.Fields(1).Value
      ConsultaLocales.MoveNext
   Wend
    
   Set ConsultaLocales.ActiveConnection = Nothing
   Exit Function
oraerror:
   Set ConsultaLocales.ActiveConnection = Nothing
    FuncionglosaLocal = ""
 
End Function


Function SubConsultaexisteCarga(ByVal strFecha As String, ByVal strTipo As String) As Boolean
Dim Monto As Double
Dim SMonto As String
Dim sql As String
Set ConsultaOpcInsert = CreateObject("ADODB.Recordset")
With ConsultaOpcInsert
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With


 
   sq = " Select "
   sq = sq & " count(*) "
   sq = sq & " from  vta_" & Flg_Pais$ & "conciliacion  "
   sq = sq & " where   VTA_DFECHA =  to_date('" & Format(strFecha, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
   sq = sq & "  and  vta_ctipomov = " & strTipo

SubConsultaexisteCarga = True
On Error GoTo oraerror
Call ConsultaOpcInsert.Open(sq)
If Not ConsultaOpcInsert.EOF Then
    
    If ConsultaOpcInsert.Fields(0).Value > 0 Then
       SubConsultaexisteCarga = True
    Else
      SubConsultaexisteCarga = False
    End If
Else
   SubConsultaexisteCarga = False
End If
Set ConsultaOpcInsert.ActiveConnection = Nothing
Exit Function
oraerror:
  SubConsultaexisteCarga = False
  Set ConsultaOpcInsert.ActiveConnection = Nothing
  SystemMsg = "Problemas de comunicacion con servidor,proceso abortado "
  frmLogOraError.Show 1
End Function
Function SubSumatoriaDolares(ByVal strFecha As String, ByVal strTipo As String) As String
Dim Monto As Double
Dim SMonto As String
Dim sql As String
Set ConsultaOpcInsert = CreateObject("ADODB.Recordset")
With ConsultaOpcInsert
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With


 
     
   
   sq = sq & " select  "
    sq = sq & "  nvl( sum(r.MEX_MONTO),0)  as XMONTO  , nvl(sum(r.mex_cantidad), 0) as cantidad "
    sq = sq & " from vta_" & Flg_Pais$ & "recmex r "
    sq = sq & "  ,vta_" & Flg_Pais$ & "sobreprd s "
    sq = sq & "  ,vta_" & Flg_Pais$ & "prd p "
    sq = sq & "  Where r.mex_secuencia  = s.sob_secuencia"
    sq = sq & "  and r.mex_local        = s.sob_local"
    sq = sq & "  and r.mex_fecha        = s.sob_fecha_venta"
    sq = sq & "  and s.sob_tipo_sobre   = 2   "
    sq = sq & "  and r.id_mdareg        = 305  "
    sq = sq & "  and p.prv_tiporec = 'DOL' and p.prv_tiposobre in ('OTR')"
    sq = sq & "  and s.sob_codigobarra=p.sob_codigobarra  "
    sq = sq & "  and s.sob_fecha_venta = p.prv_fechavta"
    sq = sq & "  and s.sob_local       = p.prv_local"
    sq = sq & " and p.prv_fechacontable =  to_date('" & Format(strFecha, VgFormatoFechaWhere) & "', '" & VgFormatoFechaWhere & "')  "
 
   
    


   
On Error GoTo oraerror
Call ConsultaOpcInsert.Open(sq)
If Not ConsultaOpcInsert.EOF Then
    'Format(DetMovComp.Fields(2).Value, gFormat)
    montopesos = Format(ConsultaOpcInsert.Fields(0).Value, gFormat)
    cantidad = Format(ConsultaOpcInsert.Fields(1).Value, gFormat)
    SubSumatoriaDolares = "  Total en pesos $ : " & CStr(montopesos) & " ,cantidad en dolares : " & CStr(cantidad)
End If
Set ConsultaOpcInsert.ActiveConnection = Nothing
Exit Function



oraerror:
  
  Set ConsultaOpcInsert.ActiveConnection = Nothing
  SystemMsg = "Problemas de comunicacion con servidor,proceso abortado "
  frmLogOraError.Show 1
End Function
Function SubConsultaexisteCargaconci(ByVal strFecha As String) As Boolean
Dim Monto As Double
Dim SMonto As String
Dim sql As String
Set ConsultaOpcInsert = CreateObject("ADODB.Recordset")
With ConsultaOpcInsert
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

 
 
   sq = " Select "
   sq = sq & " count(*) "
   sq = sq & " from  vta_" & Flg_Pais$ & "conciliacion  "
   sq = sq & " where   VTA_DFECHA =  to_date('" & Format(strFecha, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
 '  sq = sq & "  and  vta_ctipomov = " & strTipo

SubConsultaexisteCargaconci = True
On Error GoTo oraerror
Call ConsultaOpcInsert.Open(sq)
If Not ConsultaOpcInsert.EOF Then
    
    If ConsultaOpcInsert.Fields(0).Value > 0 Then
       SubConsultaexisteCargaconci = True
    Else
      SubConsultaexisteCargaconci = False
    End If
Else
   SubConsultaexisteCargaconci = False
End If
Set ConsultaOpcInsert.ActiveConnection = Nothing
Exit Function




oraerror:
  SubConsultaexisteCargaconci = False
  Set ConsultaOpcInsert.ActiveConnection = Nothing
  SystemMsg = "Problemas de comunicacion con servidor,proceso abortado "
  frmLogOraError.Show 1
End Function
Function SubConsultaexisteCargaArchivo(ByVal strFecha As String, ByVal StrCiente As String) As Boolean
Dim Monto As Double
Dim SMonto As String
Dim sql As String
Set ConsultaOpcInsert = CreateObject("ADODB.Recordset")
With ConsultaOpcInsert
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With


 
   sq = " Select "
   sq = sq & "  count(*) ,sum(p.dep_mmontopagado)   "
   sq = sq & "  from  vta_" & Flg_Pais$ & "depbanco p  "
   sq = sq & "  where p.dep_dfechaenvio=  to_date('" & Format(strFecha, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
   sq = sq & "    and p.dep_crutcliente='" & StrCiente & "' "
   sq = sq & "    and p.dep_nmoneda=0 "
SubConsultaexisteCargaArchivo = True
On Error GoTo oraerror
Call ConsultaOpcInsert.Open(sq)
If Not ConsultaOpcInsert.EOF Then
    
    If ConsultaOpcInsert.Fields(0).Value > 0 Then
       
       MsgBox "Existe informacion para la cuenta " & StrCiente & " del dia " & strFecha & ",cantidad de registro " & CStr(ConsultaOpcInsert.Fields(0).Value) & ", Monto : " & CStr(ConsultaOpcInsert.Fields(1).Value), vbCritical, "Cuadratura y Conciliacion Banco Prosegur"
       SubConsultaexisteCargaArchivo = True
    Else
      SubConsultaexisteCargaArchivo = False
    End If
Else
   SubConsultaexisteCargaArchivo = False
End If
Set ConsultaOpcInsert.ActiveConnection = Nothing
Exit Function




oraerror:
  SubConsultaexisteCargaArchivo = False
  Set ConsultaOpcInsert.ActiveConnection = Nothing
  SystemMsg = "Problemas de comunicacion con servidor,proceso abortado "
  frmLogOraError.Show 1
End Function

Function SubConsultaexistesfclCargaArchivo(ByVal strFecha As String, ByVal StrCiente As String) As Boolean
Dim Monto As Double
Dim SMonto As String
Dim sql As String
Set ConsultaOpcInsert = CreateObject("ADODB.Recordset")
With ConsultaOpcInsert
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With


 
   sq = " Select "
   sq = sq & "  count(*) ,sum(p.dep_mmontopagado)   "
   sq = sq & "  from  vta_" & Flg_Pais$ & "depbanco p  "
   sq = sq & "  where p.dep_dfechaenvio=  to_date('" & strFecha & "','" & VgFormatoddmmyyyy & "')"
   sq = sq & "    and p.dep_nnumcontrato='" & StrCiente & "' "
'   sq = sq & "    and p.dep_nmoneda=0 "
SubConsultaexistesfclCargaArchivo = True
On Error GoTo oraerror
Call ConsultaOpcInsert.Open(sq)
If Not ConsultaOpcInsert.EOF Then
    
    If ConsultaOpcInsert.Fields(0).Value > 0 Then
       
       MsgBox "Existe informacion para la cuenta " & StrCiente & " del dia " & strFecha & ",cantidad de registro " & CStr(ConsultaOpcInsert.Fields(0).Value) & ", Monto : " & CStr(ConsultaOpcInsert.Fields(1).Value), vbCritical, "Cuadratura y Conciliacion Banco Prosegur"
       SubConsultaexistesfclCargaArchivo = True
    Else
      SubConsultaexistesfclCargaArchivo = False
    End If
Else
   SubConsultaexistesfclCargaArchivo = False
End If
Set ConsultaOpcInsert.ActiveConnection = Nothing
Exit Function




oraerror:
  SubConsultaexistesfclCargaArchivo = False
  Set ConsultaOpcInsert.ActiveConnection = Nothing
  SystemMsg = "Problemas de comunicacion con servidor,proceso abortado "
  frmLogOraError.Show 1
End Function


  Function Passwords(Password As String) As String
Dim ipassini, ipassfin  As String
Dim icode As Integer

ipassini = Password

Do While ipassini <> ""
    icode = Mid(ipassini, 1, 3)
    ipassini = Mid(ipassini, 4)
    ipassfin = Trim(ipassfin) & Chr(Val(icode) - 10)
Loop
Passwords = ipassfin

End Function
Public Function Fuctiondatoparam(ByVal prt_ccodtipo As String, ByVal prt_ccodigo As String) As String

Set datoparam = CreateObject("ADODB.Recordset")
With datoparam
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With


  
Fuctiondatoparam = ""
sq = "   select trim(p.vta_xglosa)"
sq = sq & "  from vta_" & Flg_Pais$ & "param p"
sq = sq & " Where p.vta_ccodtipo =  " & prt_ccodtipo
sq = sq & " and p.vta_ccodigo = '" & Trim(prt_ccodigo) & "'"
sq = sq & " order by p.vta_ccodigo"

   On Error GoTo oraerror
 
   Call datoparam.Open(sq)
   
   
   While Not datoparam.EOF
      Fuctiondatoparam = datoparam.Fields(0)
      Fuctiondatoparam = Change_Char(datoparam.Fields(0), ".", ",")
      datoparam.MoveNext
   Wend
   '  & Change_Char(Round(CDbl(monto), 2), ",", ".") & " "
   Set datoparam.ActiveConnection = Nothing
   Exit Function
oraerror:
   Fuctiondatoparam = "3999999"
   Set datoparam.ActiveConnection = Nothing
End Function
Function FuncionValidaGrupo(ByVal CodigoLocal As String) As Boolean
Dim SWvaloropcion As Boolean
On Error GoTo salir
Set BuscarPerfiles = CreateObject("ADODB.Recordset")
With BuscarPerfiles
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

 
 sq = "   SELECT  p.vta_vigente   "
 sq = sq & " FROM VTA_" & Flg_Pais$ & "GRUPOSPRD P "
 sq = sq & " Where p.vta_grupo   in   "
 sq = sq & "  (SELECT nvl(p.vta_grupo,0)   FROM VTA_" & Flg_Pais$ & "GRUPOSPRD p  WHERE p.vta_cod_local = " & CodigoLocal & "  and p.vta_grupo <> 0 )"
 sq = sq & "   group by p.vta_vigente    order by p.vta_vigente  asc "

Call BuscarPerfiles.Open(sq)

FuncionValidaGrupo = False

While Not BuscarPerfiles.EOF
     
    
   If BuscarPerfiles.Fields(0) < 0 Then
       FuncionValidaGrupo = True
   Else
       FuncionValidaGrupo = False
 
   End If
    
    BuscarPerfiles.MoveNext
Wend
 
   
  
Set BuscarPerfiles.ActiveConnection = Nothing
BuscarPerfiles.Close
 Exit Function
salir:
   FuncionValidaGrupo = False
   Set BuscarPerfiles.ActiveConnection = Nothing
   
End Function
    
Function FuncionGrupo(ByVal CodigoLocal As String) As Boolean
Dim SWvaloropcion As Boolean
On Error GoTo salir
Set BuscarPerfiles = CreateObject("ADODB.Recordset")
With BuscarPerfiles
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

 
 sq = "   SELECT  p.vta_grupo  "
 sq = sq & " FROM VTA_" & Flg_Pais$ & "GRUPOSPRD P "
 sq = sq & " Where p.vta_grupo   = " & CodigoLocal & "  and p.vta_grupo <> 0  "
 

Call BuscarPerfiles.Open(sq)

FuncionGrupo = False

While Not BuscarPerfiles.EOF
     
    
   If BuscarPerfiles.Fields(0) = CodigoLocal Then
       FuncionGrupo = True
   Else
       FuncionGrupo = False
 
   End If
    
    BuscarPerfiles.MoveNext
Wend
 
   
  
Set BuscarPerfiles.ActiveConnection = Nothing
BuscarPerfiles.Close
 Exit Function
salir:
   FuncionGrupo = False
   Set BuscarPerfiles.ActiveConnection = Nothing
   
End Function


Public Function ValidaCartaAvisoxx(ByVal txtFecha As String, ByVal txtLocal As String, ByVal txtTerminal As String, ByVal txtSecuencia As String, ByVal txtTipoTxs As String, ByRef txtMontoTxs As String, ByRef txtTipoPago As String) As Boolean
Dim Monto As Double
Set CosultaValidaCartaAvisoxx = CreateObject("ADODB.Recordset")
With CosultaValidaCartaAvisoxx
    .ActiveConnection = ConeccionBaseCmp(509)
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
ReDim lp_EstadoTRX(0)
 
   
   ValidaCartaAvisoxx = False
   sq = " "
   sq = sq & " select  /*+ index(v ,IND_CMP_VENTA_ALT_07) */  "
 '  sq = sq & "    v.cmp_ctipodoc"
 '  sq = sq & "   ,v.cmp_dfechavta"
 '  sq = sq & "   ,v.cmp_clocal"
 '  sq = sq & "   ,v.cmp_nterminal"
 '  sq = sq & "   ,v.cmp_nsecsrx"
 '  sq = sq & "   ,p.cmp_ccodpago"
 '  sq = sq & "   ,v.cmp_nvendedor"
 '  sq = sq & "   ,p.cmp_ncuenta"
   sq = sq & "    nvl(sum(p.cmp_mmontopago),0)  "
 '  sq = sq & "   ,p.cmp_ncuotas"
 '  sq = sq & "   ,p.cmp_cautoriza"
   sq = sq & "  from cmp_pagoventa p ,cmp_venta v  "
   sq = sq & "  Where v.cmp_ctechkey = p.cmp_ctechkey "
   sq = sq & "  and v.cmp_ctipodoc  in   (" & txtTipoTxs & ") "
   sq = sq & "  and v.cmp_dfechavta =  to_date('" & Format(txtFecha, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
   sq = sq & "  and v.cmp_clocal    =   " & txtLocal
   sq = sq & "  and v.cmp_nterminal =   " & txtTerminal
   sq = sq & "  and v.cmp_nsecsrx   =   " & txtSecuencia
    sq = sq & " and p.cmp_ccodpago  = " & txtTipoPago
   sq = sq & "  and p.a_pais    ='" & VG_COD_PAIS & "'"
   sq = sq & "  and v.a_pais    ='" & VG_COD_PAIS & "'"
   sq = sq & "  and p.c_idpc  = " & VG_COD_EMPRESA
   sq = sq & "  and v.c_idpc  = " & VG_COD_EMPRESA
'   if  Flg_Pais$ = "CHI" Or Flg_Pais$ = "CMCL" Then
'      If txtTipoTxs = "51" Or txtTipoTxs = "52" Then
'          sq = sq & "   and p.cmp_ncuenta like '600001%'"
'      End If
'   End If
   
'   sq = sq & "  order by v.cmp_dfechapro "
   

 
    On Error GoTo oraerror
   Call CosultaValidaCartaAvisoxx.Open(sq)
   totfil = CosultaValidaCartaAvisoxx.RecordCount
 
   For i = 1 To totfil
          ValidaCartaAvisoxx = True
'          Tipo = CosultaValidaCartaAvisoxx.Fields(0).Value
'          txtTipoTxs = Tipo
'          DTP_fecha_txs = CosultaValidaCartaAvisoxx.Fields(1).Value
'          Text_local = CosultaValidaCartaAvisoxx.Fields(2).Value
'          Text_terminal = CosultaValidaCartaAvisoxx.Fields(3).Value
'          Text_secuencia = Format(CDbl(CosultaValidaCartaAvisoxx.Fields(4).Value), "#")
'          Text_vendedor = CosultaValidaCartaAvisoxx.Fields(6).Value
'          Label1.Caption = FuncNombreVendHisto(Trim(Text_vendedor.Text))
'          Label1.Caption = Replace(Label1.Caption, "'", " ")
'          Text_CMR = CosultaValidaCartaAvisoxx.Fields(7).Value
           txtMontoTxs = Format(CDbl(CosultaValidaCartaAvisoxx.Fields(0).Value), gFormat)
'          Text_cuota = CosultaValidaCartaAvisoxx.Fields(9).Value
'          Text_cautoriza = CosultaValidaCartaAvisoxx.Fields(10).Value
       
          
      
      

      CosultaValidaCartaAvisoxx.MoveNext
   Next i
   Set CosultaValidaCartaAvisoxx.ActiveConnection = Nothing

   Exit Function
oraerror:
    ValidaCartaAvisoxx = False
    Set CosultaValidaCartaAvisoxx.ActiveConnection = Nothing
End Function
Public Function ExisteMovCartaAvisoxx(ByVal txtFecha As String, ByVal txtLocal As String, ByVal txtTerminal As String, ByVal txtSecuencia As String, ByVal txtTipoPago As String, ByVal txtRowid As String) As String
Dim Monto As Double
Dim T_fecha As String
Dim T_local As String
Dim T_terminal As String
Dim T_secuencia As String
Set EXITCartaAviso = CreateObject("ADODB.Recordset")
With EXITCartaAviso
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With
ReDim lp_EstadoTRX(0)
   ExisteMovCartaAvisoxx = ""
   
    
   sq = "select     to_char(m.mov_fecha,'dd-mm-yyyy') as FECHA "
   sq = sq & ",m.mov_local "
   sq = sq & ",m.mov_terminal "
   sq = sq & ",m.mov_secuencia "
   sq = sq & " from   vta_" & Flg_Pais$ & "movdet m "
   sq = sq & "   where m.mov_local =  " & txtLocal
   sq = sq & "   and  m.mov_fecha = to_date('" & Format(txtFecha, VgFormatoFecha) & "','" & VgFormatoFecha & "')"
   sq = sq & "   and  m.mov_terminal = " & txtTerminal
   sq = sq & "   and  m.mov_secuencia    =  " & txtSecuencia
   sq = sq & "   and  m.mov_tipomov = 'CR'  "
   sq = sq & "   and  m.mov_numnc   =  " & txtTipoPago & " "
   

On Error GoTo oraerror
   Call EXITCartaAviso.Open(sq)
   totfil = EXITCartaAviso.RecordCount
 
   For i = 1 To totfil
   
          T_fecha = EXITCartaAviso.Fields(0).Value
          T_local = EXITCartaAviso.Fields(1).Value
          T_terminal = EXITCartaAviso.Fields(2).Value
          T_secuencia = EXITCartaAviso.Fields(3).Value
          
          If ((Flg_Pais$ = "" Or Flg_Pais$ = "CHI") And txtTipoPago = 2) Then
            ExisteMovCartaAvisoxx = "Ya existe Certificado de regalo CMR, se creo en el  local : " & T_local & ", Terminal : " & T_terminal & ", Secuencia : " & T_secuencia & " del día " & T_fecha
          Else
            ExisteMovCartaAvisoxx = "Ya existe el Carta Aviso, se creo en el  local : " & T_local & ", Terminal : " & T_terminal & ", Secuencia : " & T_secuencia & " del día " & T_fecha
          End If
      EXITCartaAviso.MoveNext
   Next i
   Set EXITCartaAviso.ActiveConnection = Nothing

   Exit Function
oraerror:
  ExisteMovCartaAvisoxx = ""
   Set EXITCartaAviso.ActiveConnection = Nothing
End Function
  Function FuncparamItem(ByVal pa_ccodtipo As String, ByVal pa_ccodigo As String) As Boolean
Set ConsultaItems = CreateObject("ADODB.Recordset")
With ConsultaItems
    .ActiveConnection = Ado_Conn
    .CursorLocation = adUseClient
    .CursorType = adOpenForwardOnly
    .LockType = adLockReadOnly
End With

 
     sq = "select case  when count(*) > 0 then 'TRUE' else 'FALSE' end  from vta_" & Flg_Pais$ & "param p where p.vta_ccodtipo = " & pa_ccodtipo
     sq = sq & " and p.vta_ccodigo =  " & pa_ccodigo
 
     
     
     
     
          
'Select  l.vta_tiporec ,l.vta_localsrx  from  VTA_codprosegur l  where l.vta_codprs = 603100755
   On Error GoTo oraerror
   FuncparamItem = False
   Call ConsultaItems.Open(sq)
   
   While Not ConsultaItems.EOF
   
        FuncparamItem = ConsultaItems.Fields(0)
        ConsultaItems.MoveNext
   Wend
   Set ConsultaItems.ActiveConnection = Nothing
   Exit Function

oraerror:
    Set ConsultaItems.ActiveConnection = Nothing
    FuncparamItem = False
    SystemMsg = "Error, proceso de eliminar el deposito"
    frmLogOraError.Show 1
    Exit Function
End Function


Public Sub GeneraCualquierExcel(Grid As Object, strUbicacion As String)
Dim lngFila As Long
Dim lngColumna As Long

    Set apexcel = CreateObject("Excel.application")
    apexcel.Workbooks.Add
    Set newSheet = apexcel.Worksheets.Add
    
   
    newSheet.Name = "Prueba.xlsx"
    For lngColumna = 1 To Grid.Cols - 1
        apexcel.Cells(1, lngColumna).Value = Grid.TextMatrix(0, lngColumna)
    Next lngColumna

    
    For lngFila = 1 To Grid.Rows - 1
        For lngColumna = 1 To Grid.Cols - 1
            apexcel.Cells(lngFila + 1, lngColumna).Value = Grid.TextMatrix(lngFila, lngColumna)
        Next lngColumna
    Next lngFila
   
       
    apexcel.Visible = True
    apexcel.ActiveWindow.Zoom = 90
    Set apexcel = Nothing

End Sub

