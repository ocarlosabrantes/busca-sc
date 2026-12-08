#include "PROTHEUS.CH"
#include "topconn.ch"
 
/*/{Protheus.doc} BuscaSC
Funcao direta para extrair Part Number e Quantidade de uma SC e gerar o arquivo CSV.
@author carlos.abrantes
@type User Function
/*/
User Function BuscaSC()
    Local cCaminho  := "C:\temp\" // Pasta dentro da ProtheusData
    Local cNumSC    := ""
    Local cArquivo  := ""
    Local nHandle   := 0
    Local cLinha    := ""
    Local cAliasTmp := GetNextAlias()

    // Pergunta o nÚmero da SC ao usuário
    If !ParamBox({{1, "Número da SC:", Space(TamSX3("C1_NUM")[1]), "@!", , , , , , .T.}}, "Informe a SC")
        Return
    EndIf

    cNumSC  := PadR(AllTrim(MV_PAR01), TamSX3("C1_NUM")[1])
    cArquivo := "SC_" + AllTrim(cNumSC) + ".csv"
 
    // Busca os dados via banco de dados
    BeginSQL Alias cAliasTmp
        SELECT
            SB1.B1_FABRIC,
            SC1.C1_QUANT
        FROM
            %Table:SC1% SC1
        INNER JOIN
            %Table:SB1% SB1 ON SB1.B1_COD = SC1.C1_PRODUTO AND SB1.%NotDel%
        WHERE
            SC1.C1_FILIAL = %xFilial:SC1%
            AND SC1.C1_NUM = %Exp:cNumSC%
            AND SC1.%NotDel%
    EndSQL
 
    // Cria o arquivo de forma direta
    nHandle := fCreate(cCaminho + cArquivo)
 
    If nHandle >= 0
        // Grava os registros no CSV sem cabeçalho
        While !(cAliasTmp)->(Eof())
           
            cLinha := AllTrim((cAliasTmp)->B1_FABRIC) + "," + AllTrim(Str((cAliasTmp)->C1_QUANT)) + Chr(13) + Chr(10)
            fWrite(nHandle, cLinha)
 
            (cAliasTmp)->(DbSkip())
        EndDo
       
        fClose(nHandle)

        FWALERTSUCCESS('Relatório gerado com sucesso, Nº SC: '+cNumSC)

    EndIf
 
    // Fecha a tabela temporária da memória
    (cAliasTmp)->(dbCloseArea())
 
Return
 