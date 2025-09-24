unit Unit2;
interface
uses Classes;
type T_EMVGATESSL = class
  private
    LibHandle:               THandle;
  public
    ErrorDescr:              AnsiString;
    ErrorFlag:               boolean;
    egInitInstance:          function(pszCfgFileName: PAnsiChar): integer; stdcall;
    egReleaseInstance:       function(nIdInst: integer): integer; stdcall;
    egAuthRequest:           function(nIdInst: integer; nProtId: integer; pRequest: PAnsiChar): PAnsiChar; stdcall;
    egAuthRequestAsync:      function(nIdInst: integer; nProtId: integer; pRequest: PAnsiChar): PAnsiChar; stdcall;
    egGetAuthReceipt:        function(nIdInst: integer): PAnsiChar; stdcall;
    egGetAuthResult:         function(nIdInst: integer):PAnsiChar; stdcall;
    egGetOpStatus:           function: integer; stdcall;
    egGetVersion:            function: integer; stdcall;
    egGetVersionDescription: function: PAnsiChar; stdcall;
    egGetLastError:          function(nIdInst: integer): integer; stdcall;
    egGetErrorDescription:   function(nErrCode: integer): PAnsiChar; stdcall;
    egDlgGetRecNumber:       function:PAnsiChar; stdcall;

    constructor  Create(sFileName: AnsiString);
    destructor   Destroy;override;
  end;
type T_DLLPRM = record
  Ready:integer;
  CFG_FileName:AnsiString;
  DLL_FileName:AnsiString;
  LOG_FileName:AnsiString;
  SesID:integer;
  ProtID:integer;
  RespList:TStringList;
  SAVE_LOG_DAY:integer;
  end;

var DLL:T_EMVGATESSL;
    CFG:T_DLLPRM;
implementation
uses Windows, SysUtils, Dialogs, Unit3;
constructor T_EMVGATESSL.Create(sFileName: AnsiString);
  var S: string;
  begin
  {"Чистим" адрес функции от "грязи"}
  @egInitInstance:=nil;
  @egReleaseInstance:=nil;
  @egAuthRequest:=nil;
  @egAuthRequestAsync:=nil;
  @egGetAuthReceipt:=nil;
  @egGetAuthResult:=nil;
  @egGetOpStatus:=nil;
  @egGetVersion:=nil;
  @egGetVersionDescription:=nil;
  @egGetLastError:=nil;
  @egGetErrorDescription:=nil;
  @egDlgGetRecNumber:=nil;
  {Пытаемся загрузить библиотеку}
  //LibHandle := LoadLibrary(StringToPWide(sFileName));
  //LibHandle := LoadLibrary(PWideChar(sFileName));
  S:=string(sFileName);
  LibHandle := LoadLibrary(PChar(S));
  {Если все OK}
  if LibHandle >= 32 then
    begin
    {...то пытаемся получить адрес функции в библиотеке}
    @egInitInstance          :=     GetProcAddress(LibHandle,'egInitInstance');
    @egReleaseInstance       :=     GetProcAddress(LibHandle,'egReleaseInstance');
    @egAuthRequest           :=     GetProcAddress(LibHandle,'egAuthRequest');
    @egAuthRequestAsync      :=     GetProcAddress(LibHandle,'egAuthRequestAsync');
    @egGetAuthReceipt        :=     GetProcAddress(LibHandle,'egGetAuthReceipt');
    @egGetAuthResult         :=     GetProcAddress(LibHandle,'egGetAuthResult');
    @egGetOpStatus           :=     GetProcAddress(LibHandle,'egGetOpStatus');
    @egGetVersion            :=     GetProcAddress(LibHandle,'egGetVersion');
    @egGetVersionDescription :=     GetProcAddress(LibHandle,'egGetVersionDescription');
    @egGetErrorDescription   :=     GetProcAddress(LibHandle,'egGetErrorDescription');
    @egDlgGetRecNumber       :=     GetProcAddress(LibHandle,'egDlgGetRecNumber');
    {Если и здесь все OK}
    ErrorFlag:=
      not(
         (@egInitInstance<>nil) and
         (@egReleaseInstance<>nil) and
         (@egAuthRequest<>nil) and
         (@egAuthRequestAsync<>nil) and
         (@egGetAuthReceipt<>nil) and
         (@egGetAuthResult<>nil) and
         (@egGetOpStatus<>nil) and
         (@egGetVersion<>nil) and
         (@egGetVersionDescription<>nil) and
         (@egGetLastError<>nil) and
         (@egGetErrorDescription<>nil) and
         (@egDlgGetRecNumber<>nil)
         );
    if ErrorFlag then
      ErrorDescr:=AnsiString('В библиотеке DLL нет необходимых методов!')
      else
      setLength(ErrorDescr,0);
    end
    else
    begin
    ErrorDescr:='Не найден или не является нужной библиотекой файл "'+sFileName+'".';
    ErrorFlag:=True;
    end;
  end;

Destructor T_EMVGATESSL.Destroy;
begin
try
  FreeLibrary(LibHandle);
  except
  on E: Exception do
     begin
     ShowMessage('Ошибка при отключении DLL:'+chr(10)+'LibHandle='+IntToStr(LibHandle)+chr(10)+E.Message);
     end
  end;
try
  Inherited;
  except
  on E: Exception do
     begin
     ShowMessage('Ошибка при отключении DLL:'+chr(10)+E.Message);
     end
  end;
end;

procedure InitDLL;
var P,S:String;
    SS:TStringList;
begin
CFG.Ready:=0;
try
  P:=ExtractFilePath(ParamStr(0))+'pinpad.ini';
  S:='';
  if FileExists(P) then
    begin
    SS:=TStringList.Create;
    SS.LoadFromFile(P);
    CFG.DLL_FileName:=trim(SS.Values['DLL_FileName']);
    if Length(CFG.DLL_FileName)=0 then
      CFG.DLL_FileName:=P+'emvgatessl.dll'
      else
      if pos('%PROGRAMFILES%',UPPERCASE(CFG.DLL_FileName))<>0 then
        begin
        S:=ProgramFilesPath;
        CFG.DLL_FileName:=StringReplace(CFG.DLL_FileName,'%PROGRAMFILES%',S,[rfIgnoreCase]);
        end;
    CFG.CFG_FileName:=trim(SS.Values['CFG_FileName']);
    if Length(CFG.CFG_FileName)=0 then
      CFG.CFG_FileName:=P+'emvgate.cfg'
      else
      if pos('%PROGRAMFILES%',UPPERCASE(CFG.CFG_FileName))<>0 then
        begin
        if Length(S)=0 then S:=ProgramFilesPath;
        CFG.CFG_FileName:=StringReplace(CFG.CFG_FileName,'%PROGRAMFILES%',S,[rfIgnoreCase]);
        end;
    CFG.LOG_FileName:=trim(SS.Values['LOG_FileName']);
    if Length(CFG.LOG_FileName)=0 then
      CFG.LOG_FileName:=P+'LOG\<CODE>.log'
      else
      if pos('%PROGRAMFILES%',UPPERCASE(CFG.LOG_FileName))<>0 then
        begin
        if Length(S)=0 then S:=ProgramFilesPath;
        CFG.LOG_FileName:=StringReplace(CFG.LOG_FileName,'%PROGRAMFILES%',S,[rfIgnoreCase]);
        end;

    P:=SS.Values['PROTOCOL'];
    if Length(P)=0 then
      CFG.ProtID:=15
      else
      try
        CFG.ProtID:=StrToInt(P);
        except
          begin
          ShowMessage('Номер протокола ("'+S+'") задан не в цифровом формате.'+chr(10)+' Номер протокола по умолчанию - 15.');
          CFG.ProtID:=15;
          end;
        end;
    P:=SS.Values['SAVE_LOG_DAY'];
    if Length(P)=0 then
      CFG.SAVE_LOG_DAY:=0
      else
      try
        CFG.SAVE_LOG_DAY:=StrToInt(P);
        except
          begin
          ShowMessage('Номер протокола ("'+S+'") задан не в цифровом формате.'+chr(10)+' Номер протокола по умолчанию - 15.');
          CFG.SAVE_LOG_DAY:=0;
          end;
        end;
    end
    else
    begin
    CFG.DLL_FileName:=P+'emvgatessl.dll';
    CFG.CFG_FileName:=P+'emvgate.cfg';
    CFG.LOG_FileName:=P+'LOG\<CODE>.log';
    CFG.ProtID:=15;
    CFG.SAVE_LOG_DAY:=0;
    end;

//DLL:=T_EMVGATESSL.Create(CFG.DLL_FileName);
//ShowMessage('Протокол загружен. Конфиругационный файл: "'+P+'".');

  CFG.RespList:=TStringList.Create;

  try
    CFG.Ready:=CreateFolder(ExtractFilePath(CFG.LOG_FileName));
    CFG.Ready:=1
    except
    ShowMessage('Не могу создать папку "'+CFG.LOG_FileName+'".');
    CFG.Ready:=0
    end;
  except on E: Exception do
    begin
    CFG.Ready:=0;
    ShowMessage(E.Message);
    end;
  end;

end;
begin
InitDLL;
end.

