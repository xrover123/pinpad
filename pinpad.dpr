library pinpad;

uses
  ComServ,
  pinpad_TLB in 'pinpad_TLB.pas',
  Unit1 in 'Unit1.pas' {CPPARUS_pinpad: CoClass},
  Unit2 in 'Unit2.pas',
  Unit3 in 'Unit3.pas';

exports
  DllGetClassObject,
  DllCanUnloadNow,
  DllRegisterServer,
  DllUnregisterServer;

{$R *.TLB}

{$R *.RES}

begin
end.
