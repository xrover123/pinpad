unit Unit1;

{$WARN SYMBOL_PLATFORM OFF}

interface

uses
  ComObj, ActiveX, pinpad_TLB, StdVcl;

type
  TCPPARUS_pinpad = class(TAutoObject, ICPPARUS_pinpad)
  protected
    function Get_AlarmAction: WideString; safecall;
    function Get_AlarmCode: Integer; safecall;
    function Get_ApproveRes: Integer; safecall;
    function Get_CashRegNum: WideString; safecall;
    function Get_CheckNumber: WideString; safecall;
    function Get_CheckSum: Integer; safecall;
    function Get_RespCode: WideString; safecall;
    function Get_RespNote: WideString; safecall;
    function Get_RRN: WideString; safecall;
    function Get_SlipNumber: WideString; safecall;
    function Get_TransDateTime: WideString; safecall;
    function Get_Version: WideString; safecall;
    function Get_Slip: WideString; safecall;
    function Get_OperType: Integer; safecall;
    procedure Set_OperType(Value: Integer); safecall;
    procedure Set_AlarmAction(const Value: WideString); safecall;
    procedure Set_AlarmCode(Value: Integer); safecall;
    procedure Set_ApproveRes(Value: Integer); safecall;
    procedure Set_CashRegNum(const Value: WideString); safecall;
    procedure Set_CheckNumber(const Value: WideString); safecall;
    procedure Set_CheckSum(Value: Integer); safecall;
    procedure Set_RespCode(const Value: WideString); safecall;
    procedure Set_RespNote(const Value: WideString); safecall;
    procedure Set_RRN(const Value: WideString); safecall;
    procedure Set_SlipNumber(const Value: WideString); safecall;
    procedure Set_TransDateTime(const Value: WideString); safecall;
    procedure Set_Version(const Value: WideString); safecall;
    procedure Set_Slip(const Value: WideString); safecall;

    function OpenShift: Integer; safecall;
    function CloseShift: Integer; safecall;
    function Pay: Integer; safecall;
    function Revoke: Integer; safecall;
    function RevokeLast: Integer; safecall;
    function Refund: Integer; safecall;
    function ShortRep: Integer; safecall;
    function FullRep: Integer; safecall;
    function Ready: Integer; safecall;

    procedure ClearLog; safecall;
  private
    sSlip:         AnsiString;
    sCashRegNum:   AnsiString;
    sCheckNumber:  AnsiString;
    sSlipNumber:   AnsiString;
    nCheckSum:     Integer;
    sRRN:          AnsiString;
    sRespCode:     AnsiString;
    sRespNote:     AnsiString;
    nApproveRes:   integer;
    sTransDateTime:AnsiString;
    sAlarmAction:  AnsiString;
    nAlarmCode:    integer;
    nOperType:     integer;
    function Req(sReq:AnsiString):integer;
    function GetQuery(nAction:byte):String;
  end;

implementation

uses ComServ, SysUtils, Dialogs, Unit2, Unit3;

const sVersion:String='2.0.1.4';
{
--------------------------------------------------------------------------------
--------------------ОСНОВНЫЕ МЕТОДЫ УПРАВЛЕНИЯ УСТРОЙСТВОМ----------------------
--------------------------------------------------------------------------------
}
function TCPPARUS_pinpad.OpenShift: Integer;
begin
nOperType:=-1;
result:=0;
sSlip:='Открытие смены'+chr(10)+'не поддерживается.';
end;

function TCPPARUS_pinpad.CloseShift: Integer;
var sReq: AnsiString;
begin
nOperType:=4;
sReq:=GetQuery(nOperType);
result:=Req(sReq);
if result<>0 then
  ShowMessage(sSlip);
if CFG.SAVE_LOG_DAY>0 then//Удаление старых логов
  ClearLogDir(ExtractFilePath(CFG.LOG_FileName), CFG.SAVE_LOG_DAY);
end;

function TCPPARUS_pinpad.Pay: Integer;
var sReq: AnsiString;
begin
nOperType:=1;
sReq:=GetQuery(nOperType);
result:=Req(sReq);
if result<>0 then
  ShowMessage(sSlip);
end;

function TCPPARUS_pinpad.Revoke: Integer;
var sReq: AnsiString;
begin
nOperType:=2;
sReq:=GetQuery(nOperType);
result:=Req(sReq);
if result<>0 then
  ShowMessage(sSlip);
end;

function TCPPARUS_pinpad.RevokeLast: Integer;
var sReq: AnsiString;
begin
nOperType:=27;
sReq:=GetQuery(nOperType);
result:=Req(sReq);
if result<>0 then
  ShowMessage(sSlip);
end;

function TCPPARUS_pinpad.Refund: Integer;
var sReq: AnsiString;
begin
nOperType:=3;
sReq:=GetQuery(nOperType);
result:=Req(sReq);
if result<>0 then
  ShowMessage(sSlip);
end;

function TCPPARUS_pinpad.ShortRep: Integer;
var sReq: AnsiString;
begin
nOperType:=33;
sReq:=GetQuery(nOperType);
result:=Req(sReq);
if result<>0 then
  ShowMessage(sSlip);
end;

function TCPPARUS_pinpad.FullRep: Integer;
var sReq: AnsiString;
begin
nOperType:=34;
sReq:=GetQuery(nOperType);
result:=Req(sReq);
if result<>0 then
  ShowMessage(sSlip);
end;

{
--------------------------------------------------------------------------------
----------------ВОСПОМОГАТЕЛЬНЫЕ ПРОЦЕДУРЫ ОБРАБОТКИ ДАННЫХ---------------------
--------------------------------------------------------------------------------
}
procedure CheckResp(S:AnsiString;var nCode: integer;var sCode: AnsiString;var sNote: AnsiString);
var i,j:integer;
begin
i:=AnsiPos(' ',S);
if i=0 then
  begin
  nCode:=-1;
  sNote:='';
  sCode:=''
  end
  else
  begin
  sCode:=Copy(S,1,i-1);
  try
    nCode:=StrToInt(String(sCode));
    except on E:Exception do
      begin
      nCode:=-2;
      sNote:='';
      end;
    end;
  i:=AnsiPos('"',AnsiString(@S[i+1]))+i;
  if i<>0 then
    begin
    j:=AnsiPos('"',AnsiString(@S[i+1]))+i;
    if j<>i then
      begin
      i:=i+1;
      sNote:=Copy(S,i,j-i)
      end
      else
      sNote:='';
    end;
  end;
end;
function CheckCode(nCode:integer):integer;
begin
case nCode of
  0,3,20,959:result:=0;
  //Обратиться в ГПБ.
  103,967,968,991,995,996,998,999:result:=2;
  //Позвонить в банк
  105,107:result:=3;
  //Отказать/Изъять.
  200,940:result:=4;
  //Повторить.
  221,992:result:=5;
  //Отказать или повторить.
  222,233,234,237,238,244,973,974,983:result:=6;
  //Отказать и  выполнить Сверку итогов
  241:result:=7;
  //Повторить обновление ПО или параметров
  243:result:=8;
  //Повторить операцию. Проверить наличие связи с ПЦ
  410:result:=9;
  //Начало выполнения авторизационного запроса в асинхронном режиме
  530:result:=10;
  //Повторить. Попробовать провести операцию с ПИН кодом.
  902,903:result:=11;
  else
  //Отказать.
  result:=1;
  end;
end;
function GetAlarmAction(nAlarmCode:integer):AnsiString;
begin
case nAlarmCode of
  0:result:='OK';
  1:result:='Отказать';
  2:result:='Обратиться в ГПБ';
  3:result:='Позвонить в банк';
  4:result:='Отказать/Изъять';
  5:result:='Повторить';
  6:result:='Отказать или повторить';
  7:result:='Отказать и  выполнить Сверку итогов';
  8:result:='Повторить обновление ПО или параметров';
  9:result:='Повторить операцию. Проверить наличие связи с ПЦ';
  10:result:='Начало выполнения авторизационного запроса в асинхронном режиме';
  11:result:='Попробовать провести операцию с ПИН кодом.';
  end;
end;


{
--------------------------------------------------------------------------------
----------ВОСПОМОГАТЕЛЬНЫЕ МЕТОДЫ СОЗДАНИЯ И ОБРАБОТКИ ЗАПРОСОВ-----------------
--------------------------------------------------------------------------------
}
function TCPPARUS_pinpad.Req(sReq:AnsiString):integer;
//Отправка запроса и получение результата в sSlip
var sBufResult,sErr,sLOG,S:AnsiString;
    nRet,nRespCode:integer;
    F:TextFile;
begin
try
  sLOG:=GetLogFileName(CFG.LOG_FileName);
  AssignFile(F,sLOG{ExtractFilePath(ParamStr(0))+'check.log'});
  if FileExists(sLOG) then
    Append(F)
    else
    rewrite(F);
  except
  on E: Exception do
    begin
    ShowMessage('Ошибка открытия лог-файла "'+sLOG+'".');
    CFG.Ready:=0;
    result:=4;
    exit
    end;
  end;
try
  DLL:=T_EMVGATESSL.Create(CFG.DLL_FileName);
  except
  on E: Exception do
    begin
    ShowMessage('Ошибка загрузки библиотеки "'+CFG.DLL_FileName+'".');
    result:=5;
    exit
    end;
  end;
try
  WriteLn(F,'Открыта билиотека "'+CFG.DLL_FileName+'".');
  finally
  end;
try
  CFG.RespList.Clear;
  sSlip:='';
  CFG.SesID:=DLL.egInitInstance(PAnsiChar(CFG.CFG_FileName));
  if CFG.SesID<>0 then
    begin
    writeLN(F,'Запрос: '+sReq);
    sBufResult := AnsiString(DLL.egAuthRequest(CFG.SesID,CFG.ProtID,PAnsiChar(sReq)));
    writeLN(F,'Ответ: '+sBufResult);
    if length(sBufResult)=0 then
      begin
      //Возвращен пустой буфер - это ошибка
      nRet := DLL.egGetLastError (CFG.SesID);
      if nRet<>0 then
        sSlip := DLL.egGetErrorDescription(nRet)
        else
        sSlip := 'Ошибка инициализации запроса!';
      writeLN(F,'Ошибка: '+sSlip);
      result:=1
      end
      else
      begin
      //Получен ответ
      CheckResp(sBufResult,nRespCode,sRespCode,sRespNote);//Получаем код ответа
      writeLN(F,'Получен код ответа: Код='+IntToStr(nRespCode)+'; '+sRespNote);
      nAlarmCode:=CheckCode(nRespCode);      //Анализируем ответ
      if nAlarmCode=0 then
        begin
        sSlip:=DLL.egGetAuthResult(CFG.SesID);
        writeLN(F,'Получен результат операции: '+sSlip);
        CFG.RespList.CommaText:=AnsiString(sSlip);
        sRRN:=AnsiString(CFG.RespList.Strings[17]);
        writeLN(F,'Получен RRN: '+sRRN);


        sSlipNumber:=AnsiString(CFG.RespList.Strings[11]);
        writeLN(F,'Получен номер чека транзакции: '+sSlipNumber);
        sTransDateTime:=AnsiString(trim(CFG.RespList.Strings[21])+trim(CFG.RespList.Strings[22]));
        S:=FormatDT(sTransDateTime);
        if length(S)>0 then writeLN(F,'Получено дата/время транзакции: '+S);
        S:=LowerCase(AnsiString(CFG.RespList.Strings[25]));
        if  (S='y') or (S='1') then
          nApproveRes:=1
          else
          nApproveRes:=0;
        writeLN(F,'Получен признак одобрения тразакции: '+CFG.RespList.Strings[27]);


        sSlip:=DLL.egGetAuthReceipt(CFG.SesID);
        writeLN(F,'Получен слип-файл: '+chr(10)+sSlip);
        result:=0
        end
        else
        begin
        sSlip:=sRespNote;
        writeLN(F,'Получено сообщение о запрете операции: '+chr(10)+sSlip);
        result:=3
        end;
      end;
    end
    else
    begin
    nRet := DLL.egGetLastError (CFG.SesID);
    writeLN(F,'Получен код ошибки: '+IntToStr(nRet));
    if nRet<>0 then
      sSlip := DLL.egGetErrorDescription(nRet)
      else
      sSlip := 'Ошибка инициализации сеанса!';
    writeLN(F,'Получено сообщение по коду ошибки: '+IntToStr(nRet));
    result:=2;
    end;
  finally
    begin
    try
      DLL.Destroy
      except
      on E: Exception do
        begin
        sERR:=E.Message;
        ShowMessage('Библиотека не закрыта: '+sERR);
        try
          writeLN(F,'Библиотека не закрыта: '+sERR);
          finally
          end;
        end;
      end;
    try
      CloseFile(F);
      except
      on E: Exception do ShowMessage('Лог-файл не закрыт: '+E.Message);
      end
    end
  end
end;

function TCPPARUS_pinpad.GetQuery(nAction:byte):String;
begin
case nAction of
  1,70:       result:=sCashRegNum+' '
                     +IntToStr(nAction)+' '
                     +IntToStr(nCheckSum)+' '
                     +sCheckNumber;//Оплата,Оплата по QR
  2,3:        result:=sCashRegNum+' '
                     +IntToStr(nAction)+' '
                     +IntToStr(nCheckSum)+' '
                     +sCheckNumber+' '
                     +sRRN;//Отмена,Возврат
  4,5,6,33,34:result:=sCashRegNum+' '//4-Сверка,5-Запрос рабочего ключа
                     +IntToStr(nAction)    //6-Запрос журнала операций
                     +' 0 0';              //33,34 краткий и полный отчеты
  27:         result:=sCashRegNum
                     +' 27';//Техническая отмена
  32:         result:=sCashRegNum
                     +' 32 0 '+sCheckNumber;//Запрос копии чека
  71:         result:=sCashRegNum
                     +' 71 '
                     +IntToStr(nCheckSum)+' '
                     +sCheckNumber+' '
                     +sRRN//Возврат по QR
  end;
end;


{
--------------------------------------------------------------------------------
------------------ВОСПОМОГАТЕЛЬНЫЕ МЕТОДЫ РЕАЛИЗАЦИИ СВОЙСТВ--------------------
--------------------------------------------------------------------------------
}
{-------------------------------Методы GET-------------------------------------}
function TCPPARUS_pinpad.Ready: Integer;
begin
result:=CFG.Ready;
end;

function TCPPARUS_pinpad.Get_Version: WideString;
var T:T_EMVGATESSL;
    P:string;
    S:string;
begin
//result:='XXX';
//ShowMessage('CFG.DLL_FileName='+CFG.DLL_FileName);
try
  DLL:=T_EMVGATESSL.Create(CFG.DLL_FileName);
  except
  on E: Exception do
    begin
    sSlip:=E.Message;
    Result := 'Ошибка при подключении драйвера устройства.'+chr(10)+E.Message;
    end
  end;
try
  S:=DLL.egGetVersionDescription;
  Result := 'Версия драйвера эквайрингового устройства: D7.'+sVersion+chr(10)+'Версия банковского ПО: '+S;// + GetVersionDescription();
  except
  on E: Exception do
    begin
    sSlip:=E.Message;
    Result := 'Версия драйвера эквайрингового устройства: 1.0.0.3'+chr(10)+'Версия банковского ПО: НЕ ОПРЕДЕЛЕНА.'+chr(10)+E.Message;
    end
  end;
try
  DLL.Destroy;
  except
  on E: Exception do
    begin
    sSlip:=E.Message;
    Result := 'Ошибка при отключении драйвера устройства.'+chr(10)+E.Message;
    end
  end;
end;

function TCPPARUS_pinpad.Get_CashRegNum: WideString;
begin
result:=sCashRegNum;
end;

function TCPPARUS_pinpad.Get_CheckNumber: WideString;
begin
result:=sCheckNumber
end;

function TCPPARUS_pinpad.Get_SlipNumber: WideString;
begin
result:=sSlipNumber
end;

function TCPPARUS_pinpad.Get_CheckSum: Integer;
begin
result:=nCheckSum
end;

function TCPPARUS_pinpad.Get_RRN: WideString;
begin
result:=sRRN
end;

function TCPPARUS_pinpad.Get_RespCode: WideString;
begin
result:=sRespCode
end;

function TCPPARUS_pinpad.Get_RespNote: WideString;
begin
result:=sRespNote
end;

function TCPPARUS_pinpad.Get_ApproveRes: Integer;
begin
result:=nApproveRes
end;

function TCPPARUS_pinpad.Get_TransDateTime: WideString;
begin
result:=sTransDateTime
end;

function TCPPARUS_pinpad.Get_AlarmCode: Integer;
begin
result:=nAlarmCode
end;

function TCPPARUS_pinpad.Get_AlarmAction: WideString;
begin
result:=sAlarmAction
end;

function TCPPARUS_pinpad.Get_Slip: WideString;
begin
result:=sSlip
end;

function TCPPARUS_pinpad.Get_OperType: Integer;
begin
result:=nOperType
end;


{-------------------------------Методы SET-------------------------------------}
procedure TCPPARUS_pinpad.Set_Version(const Value: WideString);
begin
if length(Value)=0 then
  ShowMessage(Get_Version)
  else
  ShowMessage('Изменить версию продукта невозможно!')
end;


procedure TCPPARUS_pinpad.Set_CashRegNum(const Value: WideString);
begin
sCashRegNum:=Value
end;

procedure TCPPARUS_pinpad.Set_CheckNumber(const Value: WideString);
begin
sCheckNumber:=Value
end;
procedure TCPPARUS_pinpad.Set_SlipNumber(const Value: WideString);
begin
sSlipNumber:=Value
end;

procedure TCPPARUS_pinpad.Set_CheckSum(Value: Integer);
begin
nCheckSum:=Value;
end;

procedure TCPPARUS_pinpad.Set_RRN(const Value: WideString);
begin
sRRN:=Value;
end;

procedure TCPPARUS_pinpad.Set_RespCode(const Value: WideString);
begin
ShowMessage('Невозможно присвоить значение полю "RespCode"!');
end;
procedure TCPPARUS_pinpad.Set_RespNote(const Value: WideString);
begin
ShowMessage('Невозможно присвоить значение полю "RespNote"!');
end;

procedure TCPPARUS_pinpad.Set_ApproveRes(Value: Integer);
begin
ShowMessage('Невозможно присвоить значение полю "ApproveRes"!');
end;

procedure TCPPARUS_pinpad.Set_TransDateTime(const Value: WideString);
begin
ShowMessage('Невозможно присвоить значение полю "TransDateTime"!');
end;

procedure TCPPARUS_pinpad.Set_AlarmCode(Value: Integer);
begin
ShowMessage('Невозможно присвоить значение полю "AlarmCode"!');
end;
procedure TCPPARUS_pinpad.Set_AlarmAction(const Value: WideString);
begin
ShowMessage('Невозможно присвоить значение полю "AlarmAction"!')
end;

procedure TCPPARUS_pinpad.Set_Slip(const Value: WideString);
begin
ShowMessage('Невозможно присвоить текст Slip-файлу.')
end;

procedure TCPPARUS_pinpad.Set_OperType(Value: Integer);
begin
ShowMessage('Тип операции не редактируется. Тип операции присваивается по итогу запуска соответствующего метода.')
end;

procedure TCPPARUS_pinpad.ClearLog;
begin
if CFG.SAVE_LOG_DAY>0 then ClearLogDir(ExtractFilePath(CFG.LOG_FileName), CFG.SAVE_LOG_DAY);
end;


initialization
  TAutoObjectFactory.Create(ComServer, TCPPARUS_pinpad, Class_CPPARUS_pinpad,
    ciMultiInstance, tmApartment);
end.
