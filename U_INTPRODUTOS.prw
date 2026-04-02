#INCLUDE 'TOTVS.CH'
#INCLUDE 'RESTFUL.CH'

User Function ComplexCRUD()
    Local oIntegra := IntProdutos():New()
    
    If oIntegra:FetchFromAPI()
        oIntegra:ProcessData()
    Else
        MsgStop("Falha na integracao: " + oIntegra:cLastError)
    EndIf
Return

CLASS IntProdutos
    DATA cUrl
    DATA cLastError
    DATA aItems

    METHOD New() CONSTRUCTOR
    METHOD FetchFromAPI()
    METHOD ProcessData()
ENDCLASS

METHOD New() CLASS IntProdutos
    ::cUrl := "https://api.exemplo.com/v1/produtos"
    ::aItems := {}
    ::cLastError := ""
RETURN Self

METHOD FetchFromAPI() CLASS IntProdutos
    Local oRest := FWRest():New(::cUrl)
    Local lRet  := .F.

    If oRest:Get()
       
        FWJsonDeserialize(oRest:GetResult(), @::aItems)
        lRet := .T.
    Else
        ::cLastError := oRest:GetLastError()
    EndIf
RETURN lRet


METHOD ProcessData() CLASS IntProdutos
    Local nX      := 0
    Local aLinha  := {}
    Private lMsErroAuto := .F.

    For nX := 1 To Len(::aItems)
        aLinha := {;
            {"B1_COD"    , ::aItems[nX]['id']      , Nil},;
            {"B1_DESC"   , ::aItems[nX]['nome']    , Nil},;
            {"B1_TIPO"   , "PA"                    , Nil},;
            {"B1_UM"     , "UN"                    , Nil},;
            {"B1_LOCPAD" , "01"                    , Nil};
        }

        
        Begin Transaction
            MSExecAuto({|x,y| Mata010(x,y)}, aLinha, 3) 
            
            If lMsErroAuto
                ::cLastError := "Erro no registro ID: " + ::aItems[nX]['id']
                DisarmTransaction()
                Break
            EndIf
        End Transaction
    Next nX

    If !lMsErroAuto
        MsgInfo("Processamento concluido com sucesso!")
    EndIf
RETURN