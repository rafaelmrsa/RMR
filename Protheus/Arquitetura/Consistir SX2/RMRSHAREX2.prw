#INCLUDE "rwmake.ch"
#Include "Topconn.ch"
#INCLUDE "Protheus.ch"
#include "tbiconn.ch"
#include "Totvs.ch"

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณRMRSHAREX2   บ Autor ณRafael Moraes Rosa  บ Data ณ18/04/24  บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑ                                                                        บฑฑ
ฑฑ บDescricao ณ Realiza a manutencao do compartilhamento da SX2 antes da  บฑฑ
ฑฑ              atualizacao do dicionario de dados de atualizacoes.       บฑฑ
ฑฑ                                                                        บฑฑ
ฑฑ              Necessario rodar UPDBATCH para criar a tabela de          บฑฑ
ฑฑ              auditoria ZX2.                                            บฑฑ
ฑฑ                                                                        บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ Especifico RMR.                                            บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/
User Function RMRSHAREX2()

    Local aArea
    Local _cPassAdmin   := ""
    Local _cEmp         := "01"
    Local _cFil         := "01"
 
    PREPARE ENVIRONMENT EMPRESA _cEmp FILIAL _cFil FUNNAME "RMRSHAREX2"

    aArea := FWGetArea()

    _cPassAdmin := FWInputBox("Senha Administrador", space(20))
    fVldExec(_cEmp,_cFil,ALLTRIM(_cPassAdmin))

    FWRestArea(aArea)
    
    RESET ENVIRONMENT

Return

Static Function fVldExec(_cEmp,_cFil,_cPassAdmin)

    Default _cPassAdmin := ""

    RPCClearEnv()
    If !Empty(_cPassAdmin)
        IF RpcSetEnv(_cEmp, _cFil, "Administrador", _cPassAdmin)
            fExecPrg()
         Else
            FWAlertError("Senha invแlida!", "Aten็ใo") 
        EndIf
    Endif

Return()

Static  Function fExecPrg()

    Private cSql        := ""
    Private cListEmp    := ""
    Private cProc       := ""

    IF cEmpAnt  <> "01"
        FWAlertError("Execucao permitida apenas pela Matriz.", "Tํtulo FWAlertNoYes")
    ELSE

        CHKFILE("ZX2")

        cSql    := "select ZX2_EMP FROM ZX2"+cEmpAnt+"0 (nolock) " + Chr(13) + Chr(10)
        cSql    += "where D_E_L_E_T_ = '' " + Chr(13) + Chr(10)
        //cSql    += "AND ZX2_EMP = '" + _SYSCOMPANY->M0_CODIGO + "' " + Chr(13) + Chr(10)
        cSql    += "AND ZX2_TIPMOV = 'A' AND ZX2_RPROC <> 'S' "
        cSql    += "GROUP BY ZX2_EMP"

        TcQuery ChangeQuery(cSql) New Alias "ZX2_ALT"

        While !ZX2_ALT->(EOF())
            cListEmp    +=  Chr(13) + Chr(10)+ POSICIONE("SM0",1,ZX2_ALT->ZX2_EMP,"M0_NOME")
            ZX2_ALT->(dbSkip())
        Enddo
        ZX2_ALT->(DBCLOSEAREA())

        IF !Empty(cListEmp)
            IF FWAlertNoYes("Deseja restaurar o compartilhamento das tabelas (SX2)", "Restaura็ใo SX2")
                RptStatus({|| fProcess("R")}, "Restaurando compartilhamentos SX2 ...", "Por favor Aguarde...")
            ENDIF
        ELSE
            IF FWAlertNoYes("Deseja consistir o compartilhamento das tabelas (SX2)", "Altera็ใo SX2")
                RptStatus({|| fProcess("A")}, "Desfazendo compartilhamentos da SX2 ...", "Por favor Aguarde...")
            ENDIF
        ENDIF
    ENDIF

Return

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณfProcess   บ Autor ณRafael Moraes Rosa   บ Data ณ18/04/24   บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑ                                                                        บฑฑ
ฑฑ บDescricao ณ Execucao da aplicacao.                                    บฑฑ
ฑฑ                                                                        บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ Especifico RMR.                                            บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/
Static Function fProcess(cProc)
    Local cArqAlt   := ""
    Local nCont     := 0
    Local nTotReg   := 0
    Local nAtual    := 0
    Local lBKP      := .F.

        IF !Empty(cProc)

            cListEmp := ""

            cSql := "SELECT M0_CODIGO,M0_NOME FROM SYS_COMPANY (NOLOCK) GROUP BY M0_CODIGO,M0_NOME "

            TcQuery ChangeQuery(cSql) New Alias "_SYSCOMPANY"

            While !_SYSCOMPANY->(EOF())

                //Alteracao dos registros (compartilhamento original, conforme a empresa)
                IF cProc = "A"

                    //Realiza o backup da SX2 por empresa, antes da execucao das alteracoes
                    lBKP    := BKPSX2(_SYSCOMPANY->M0_CODIGO,cProc)
                    IF lBKP

                        cSql    := "select R_E_C_N_O_,X2_CHAVE,X2_ARQUIVO FROM SX2"+_SYSCOMPANY->M0_CODIGO+"0 (nolock) " + Chr(13) + Chr(10)
                        cSql    += "where D_E_L_E_T_ = '' AND right(TRIM(X2_ARQUIVO),3) <> '"+_SYSCOMPANY->M0_CODIGO+"0' AND right(TRIM(X2_ARQUIVO),1) = '0' "

                        TcQuery ChangeQuery(cSql) New Alias "_X2"

                        //Contagem de registros para formacao do progressbar
                        Count To nTotReg
                        SetRegua(nTotReg)
                        _X2->(DbGoTop())

                        //Relacao dos registros divergentes Empresa X Compartilhamento
                        While !_X2->(EOF())

                            //Incremento na r้gua
                            nAtual++
                            IncRegua()

                            cChave      := ALLTRIM(_X2->X2_CHAVE)
                            cArqAtu     := ALLTRIM(_X2->X2_ARQUIVO)
                            cArqAlt     := SUBSTR(_X2->X2_ARQUIVO,1,3)+_SYSCOMPANY->M0_CODIGO+"0"

                            //Ajuste SX2 para a empresa correta
                            cSql := " UPDATE SX2"+_SYSCOMPANY->M0_CODIGO+"0 SET X2_ARQUIVO = '"+cArqAlt+"'
                            cSql += " WHERE D_E_L_E_T_= '' "
                            cSql += " AND R_E_C_N_O_ = " + cValToChar(_X2->R_E_C_N_O_)

                            nErro := TcSqlExec(cSql)

                            IF nErro != 0
                                MsgStop("Erro na alteracao da SX2. ERRO: "+TcSqlError(), "Aten็ใo")
                                DisarmTransaction()
                            ELSE
                                DbSelectArea("ZX2")
                                ZX2->(RecLock("ZX2",.T.))

                                    //Auditoria e historico de registros para consulta e reprocessamento/restauracao do compartilhamento
                                    ZX2->ZX2_EMP        := _SYSCOMPANY->M0_CODIGO
                                    ZX2->ZX2_RECX2      := _X2->R_E_C_N_O_
                                    ZX2->ZX2_CHAVE      := _X2->X2_CHAVE
                                    ZX2->ZX2_TB01       := cArqAtu      //compartilhamento atual
                                    ZX2->ZX2_TB02       := cArqAlt      //redefinicao do compartilhamento
                                    ZX2->ZX2_DTPROC     := msDate()
                                    ZX2->ZX2_HRPROC     := TIME()
                                    ZX2->ZX2_CODUSR     := RetCodUsr()
                                    ZX2->ZX2_TIPMOV     := "A"
                                    ZX2->ZX2_RPROC      := "N"

                                ZX2->(MSUnLock())
                                ZX2->(dbSkip())

                                nCont    += 1
                            ENDIF

                        _X2->(dbSkip())    
                        Enddo
                        _X2->(DBCLOSEAREA())

                        IF nCont > 0

                            cListEmp    +=  Chr(13) + Chr(10) + ALLTRIM(_SYSCOMPANY->M0_NOME) + ": " + cValToChar(nCont) + " registro(s) alterado(s)."
                            /*FWAlertSuccess("Alteracao da empresa " + ALLTRIM(_SYSCOMPANY->M0_NOME) + " finalizada." + Chr(13) + Chr(10)+;
                            cValToChar(nCont) + " registro(s) alterado(s).", "Concluido")*/
                            nCont    := 0
                        /*ELSE
                            FWAlertWarning("Nenhum registro processado na empresa " + ALLTRIM(_SYSCOMPANY->M0_NOME), "Concluido")*/
                        ENDIF
                    
                    ELSE
                        Return
                    ENDIF

                //Restauracao dos registros ajustados (compartilhamento anteriormente configurado)
                ELSE

                    //Realiza o backup da SX2 por empresa, antes da execucao das alteracoes
                    lBKP    := BKPSX2(_SYSCOMPANY->M0_CODIGO,cProc)
                    IF lBKP

                        cSql    := "select R_E_C_N_O_,ZX2_EMP,ZX2_RECX2,ZX2_CHAVE,ZX2_TB02,ZX2_TB01 FROM ZX2"+cEmpAnt+"0 (nolock) " + Chr(13) + Chr(10)
                        cSql    += "where D_E_L_E_T_ = '' AND ZX2_EMP = '"+_SYSCOMPANY->M0_CODIGO+"' AND ZX2_TIPMOV = 'A' AND ZX2_RPROC <> 'S' "

                        TcQuery ChangeQuery(cSql) New Alias "ZX2_REST"

                        //Contagem de registros para formacao do progressbar
                        Count To nTotReg
                        SetRegua(nTotReg)
                        ZX2_REST->(DbGoTop())

                        //Relacao dos registros consistidos Empresa X Compartilhamento
                        While !ZX2_REST->(EOF())

                            //Incremento na r้gua
                            nAtual++
                            IncRegua()

                            //Ajuste SX2 para a empresa originalmente configurada/compartilhada
                            cSql := " UPDATE SX2"+_SYSCOMPANY->M0_CODIGO+"0 SET X2_ARQUIVO = '"+ZX2_REST->ZX2_TB01+"'
                            cSql += " WHERE D_E_L_E_T_= '' "
                            cSql += " AND R_E_C_N_O_ = " + cValToChar(ZX2_REST->ZX2_RECX2)

                            nErro := TcSqlExec(cSql)

                            IF nErro != 0
                                MsgStop("Erro na restauracao da SX2. ERRO: "+TcSqlError(), "Aten็ใo")
                                DisarmTransaction()
                            ELSE

                                DbSelectArea("ZX2")
                                    ZX2->(RecLock("ZX2",.T.))

                                        //Auditoria e historico de registros para consulta e reprocessamento/restauracao do compartilhamento
                                        ZX2->ZX2_EMP        := ZX2_REST->ZX2_EMP
                                        ZX2->ZX2_RECX2      := ZX2_REST->ZX2_RECX2
                                        ZX2->ZX2_CHAVE      := ZX2_REST->ZX2_CHAVE
                                        ZX2->ZX2_TB01       := ZX2_REST->ZX2_TB02       //compartilhamento atual
                                        ZX2->ZX2_TB02       := ZX2_REST->ZX2_TB01      //redefinicao do compartilhamento
                                        ZX2->ZX2_DTPROC     := msDate()
                                        ZX2->ZX2_HRPROC     := TIME()
                                        ZX2->ZX2_CODUSR     := RetCodUsr()
                                        ZX2->ZX2_TIPMOV     := "R"
                                        ZX2->ZX2_RPROC      := "N"
                                    ZX2->(MSUnLock())

                                    ZX2->(DbGoTo(ZX2_REST->R_E_C_N_O_))
                                    ZX2->(RecLock('ZX2', .F.))
                                        ZX2->ZX2_RPROC := "S"
                                    SX2->(MSUnLock())
                                    ZX2->(dbSkip())

                                    nCont    += 1
                            ENDIF

                            ZX2_REST->(dbSkip())
                        Enddo
                        ZX2_REST->(DBCLOSEAREA())

                        IF nCont 

                            cListEmp    +=  Chr(13) + Chr(10) +  ALLTRIM(_SYSCOMPANY->M0_NOME) + ": " + cValToChar(nCont) + " registro(s) restaurado(s)."
                            /*FWAlertSuccess("Restauracao da empresa " + ALLTRIM(_SYSCOMPANY->M0_NOME) + " finalizada." + Chr(13) + Chr(10)+;
                            cValToChar(nCont) + " registro(s) restaurado(s).", "Concluido")*/
                            nCont    := 0
                        /*ELSE
                            FWAlertWarning("Nenhum registro processado na empresa " + ALLTRIM(_SYSCOMPANY->M0_NOME), "Concluido")*/
                        ENDIF
                    
                    ELSE
                        Return
                    ENDIF

                ENDIF
                        
            _SYSCOMPANY->(dbSkip())    
            Enddo
            _SYSCOMPANY->( DBCLOSEAREA() )

            IF cProc = "A" .AND. !Empty(cListEmp)
                 FWAlertSuccess("Compartilhamentos consistidos da(s) respectiva(s) empresa(s)." + Chr(13) + Chr(10) + cListEmp, "Concluido")
            ELSEIF cProc = "R" .AND. !Empty(cListEmp)
                FWAlertSuccess("Rollback dos compartilhamentos da(s) respectiva(s) empresa(s)." + Chr(13) + Chr(10) + cListEmp, "Concluido")
            ELSE
                FWAlertWarning("Nenhum registro processado", "Concluido")
            ENDIF

        ENDIF
        
Return

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณBKPSX2   บ Autor ณRafael Moraes Rosa      บ Data ณ18/04/24  บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑ                                                                        บฑฑ
ฑฑ บDescricao ณ Realiza o backup da tabela SX2 antes da alteracao dos     บฑฑ
ฑฑ              compartilhamntos consistidos.                             บฑฑ
ฑฑ                                                                        บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ Especifico RMR.                                            บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/
Static Function BKPSX2(cEmpAtu,cProc)

    Local cSqlBKP       := ""
    Local lRet          := .F.
    Local cTabela       := "SX2"+cEmpAtu+"0BKP_RMRSHAREX2_"+cProc+"_"+FWTimeStamp(1)
    Local _nTcConn1     := advConnection()
    Local _cDB          := GetPvProfString(getEnvServer(),"DBDATABASE","ERROR",GetADV97())
    Local _cNomBco1     := _cDB + "/" + GetPvProfString(getEnvServer(),"DBALIAS","ERROR",GetADV97())
    Local _cSrvBco1     := GetPvProfString(getEnvServer(),"DBSERVER","ERROR",GetADV97())
    Local _cPortBco1    := Val(GetPvProfString(getEnvServer(),"DBPORT","ERROR",GetADV97()))

    _nTcConn1 := TcLink(_cNomBco1,_cSrvBco1,_cPortBco1)

    If _nTcConn1 < 0
        MsgStop("Nใo foi possํvel  conectar ao banco produ็ใo", "Aten็ใo")
    ELSE
        IF TcCanOpen(cTabela)
            TCDelFile(cTabela)
        Endif

            cSqlBKP := " SELECT * INTO " + cTabela + " FROM SX2"+cEmpAtu+"0"

            nErro := TcSqlExec(cSqlBKP)

            IF nErro != 0
                MsgStop("Erro na geracao da tabela de backup da tabela "+cTabela+" : "+TcSqlError(), "Aten็ใo")
                DisarmTransaction()
            ELSE
                lRet    := .T.
            ENDIF
        ENDIF
    
    TCUnlink(_nTcConn1)

Return(lRet)
