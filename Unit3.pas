unit Unit3;

interface
uses Dialogs;
function ProgramFilesPath: string;
function CreateFolder(sFile:string):integer;
function GetLogFileName(sMask:AnsiString):AnsiString;
function CheckFiles:boolean;
function FormatDT(S:string):string;
procedure ClearLogDir(sDIR:AnsiString;nDay:integer);

implementation
uses Windows, ShlObj, SysUtils, SHFolder,Unit2;
function ProgramFilesPath: string;
begin
   SetLength(Result, MAX_PATH);
   SHGetSpecialFolderPath(0, PChar(Result), CSIDL_PROGRAM_FILES , True);
   SetLength(Result, StrLen(PChar(Result)));
end;

function CreateFolder(sFile:string):integer;
var S:AnsiString;
begin
S:=ExtractFilePath(sFile);
if ForceDirectories(S) then
  result:=1
  else
  begin
  result:=0;
  ShowMessage('Папка "'+S+'" не создана!');
  end;
end;

function RPad(S:AnsiString;C:Char;N:integer):AnsiString;
var i,j:integer;
begin
j:=Length(S);
result:=copy(S,1,j);
SetLength(result,N);
for i:=j+1 to N do result[i]:=C;
end;

function GetLogFileName(sMask:AnsiString):AnsiString;
var i:integer;
    D:Double;
    S,X:AnsiString;
begin
X:=UpperCase(sMask);
i:=pos('<TIME>',X);
if i>0 then
  begin
  D:=Date+Time;
  S:=FloatToStr(D);
  i:=pos(',',S);
  if i<1 then i:=pos('.',S);
  S:=copy(S,1,i-1)+RPad(copy(S,i+1,Length(S)-i),'0',10);
  result:=StringReplace(sMask,'<TIME>',S,[rfReplaceAll, rfIgnoreCase]);
  exit;
  end;
i:=pos('<DATE>',X);
if i>0 then
  begin
  D:=Date;
  S:=FloatToStr(D);
  i:=pos(',',S);
  if i<1 then i:=pos('.',S);
  S:=copy(S,1,i-1)+copy(S,i+1,Length(S)-i);
  result:=StringReplace(sMask,'<DATE>',S,[rfReplaceAll, rfIgnoreCase]);
  exit;
  end;
result:=sMask
end;

function CheckFiles:boolean;
begin
if not (FileExists(CFG.DLL_FileName) and FileExists(CFG.CFG_FileName) and (CFG.Ready=1)) then
   begin
   if FileExists(CFG.DLL_FileName) then ShowMessage('Не найдена библиотека "'+CFG.DLL_FileName+'".');
   if FileExists(CFG.DLL_FileName) then ShowMessage('Не найден конфигурационный файл "'+CFG.CFG_FileName+'".');
   if CFG.Ready=0 then ShowMessage('Инициализация COM объекта прошла с ошибкой.');
   CFG.Ready:=0;
   result:=True;
   end
   else
   result:=False;
end;

function FileTimeToDateTime(AFileTime: FILETIME): TDateTime;
var   li: ULARGE_INTEGER;
const OA_ZERO_TICKS = UInt64(94353120000000000);
      TICKS_PER_DAY = UInt64(864000000000);
begin
li.LowPart := AFileTime.dwLowDateTime;
li.HighPart := AFileTime.dwHighDateTime;
Result := (li.QuadPart - OA_ZERO_TICKS) / TICKS_PER_DAY;
end;

procedure ClearLogDir(sDIR:AnsiString;nDay:integer);
var SR : tSearchRec;
    D  : TDateTime;
begin
try
  SetCurrentDir(sDIR);
  if FindFirst('*', faAnyFile, SR) = 0 then
    repeat
      D:=FileTimeToDateTime(SR.FindData.ftCreationTime);
      if D <= (date-nDay) then
        begin
        deletefile(SR.name);
        end;
      until FindNext(SR) <> 0;
  finally
  FindClose(SR);
  end;
end;

function FormatDT(S:string):string;
var D,T,X:AnsiString;
    i,j,k:integer;
    L1,L2:integer;
const C1:char='.';
      C2:char=':';
begin
X:=trim(S);
if length(X)<>12 then
  begin
  if length(X)=0 then
    result:=''
    else
    result:='#ОШИБКА: Неправильный формат даты "'+X+'"#';
  exit
  end;

D:=copy(X,1,6);
T:=copy(X,7,Length(X)-7+1);
SetLength(D,8);
for i:=6 downto 5 do D[i+2]:=D[i];
for i:=4 downto 3 do D[i+1]:=D[i];
D[3]:=C1;D[6]:=C1;


L1:=Length(T);
if L1>2 then
  begin
  k:=trunc(L1/2)-1;  //Количество разделителей
  L2:=L1+k;

  SetLength(T,L2);
  i:=L1;

  repeat
    for j:=0 to 1 do
      T[i-j+k]:=T[i-j];
    T[i+k-2]:=C2;
    dec(i,2);
    dec(k);
    until k<=0;
  end;
if L1>0 then
  result:=D+' '+T
  else
  result:=D;
end;



end.
 