unit pinpad_TLB;

// ************************************************************************ //
// WARNING                                                                    
// -------                                                                    
// The types declared in this file were generated from data read from a       
// Type Library. If this type library is explicitly or indirectly (via        
// another type library referring to this type library) re-imported, or the   
// 'Refresh' command of the Type Library Editor activated while editing the   
// Type Library, the contents of this file will be regenerated and all        
// manual modifications will be lost.                                         
// ************************************************************************ //

// PASTLWTR : 1.2
// File generated on 01.11.2024 18:13:30 from Type Library described below.

// ************************************************************************  //
// Type Lib: C:\Project\Delphi\GazPromBank\pinpadNEW\3\pinpad.tlb (1)
// LIBID: {647AC8A3-EC24-4D34-B7A9-21703899ECC0}
// LCID: 0
// Helpfile: 
// HelpString: pinpad Library
// DepndLst: 
//   (1) v2.0 stdole, (C:\Windows\SysWOW64\stdole2.tlb)
// ************************************************************************ //
{$TYPEDADDRESS OFF} // Unit must be compiled without type-checked pointers. 
{$WARN SYMBOL_PLATFORM OFF}
{$WRITEABLECONST ON}
{$VARPROPSETTER ON}
interface

uses Windows, ActiveX, Classes, Graphics, StdVCL, Variants;
  

// *********************************************************************//
// GUIDS declared in the TypeLibrary. Following prefixes are used:        
//   Type Libraries     : LIBID_xxxx                                      
//   CoClasses          : CLASS_xxxx                                      
//   DISPInterfaces     : DIID_xxxx                                       
//   Non-DISP interfaces: IID_xxxx                                        
// *********************************************************************//
const
  // TypeLibrary Major and minor versions
  pinpadMajorVersion = 1;
  pinpadMinorVersion = 0;

  LIBID_pinpad: TGUID = '{647AC8A3-EC24-4D34-B7A9-21703899ECC0}';

  IID_ICPPARUS_pinpad: TGUID = '{6251EB37-1A91-449F-A6D2-619CF9194609}';
  CLASS_CPPARUS_pinpad: TGUID = '{80BEC875-ED7D-49E4-9EA9-E051C7623F0A}';
type

// *********************************************************************//
// Forward declaration of types defined in TypeLibrary                    
// *********************************************************************//
  ICPPARUS_pinpad = interface;
  ICPPARUS_pinpadDisp = dispinterface;

// *********************************************************************//
// Declaration of CoClasses defined in Type Library                       
// (NOTE: Here we map each CoClass to its Default Interface)              
// *********************************************************************//
  CPPARUS_pinpad = ICPPARUS_pinpad;


// *********************************************************************//
// Interface: ICPPARUS_pinpad
// Flags:     (4416) Dual OleAutomation Dispatchable
// GUID:      {6251EB37-1A91-449F-A6D2-619CF9194609}
// *********************************************************************//
  ICPPARUS_pinpad = interface(IDispatch)
    ['{6251EB37-1A91-449F-A6D2-619CF9194609}']
    function Get_Version: WideString; safecall;
    procedure Set_Version(const Value: WideString); safecall;
    function Get_CashRegNum: WideString; safecall;
    procedure Set_CashRegNum(const Value: WideString); safecall;
    function Get_CheckNumber: WideString; safecall;
    procedure Set_CheckNumber(const Value: WideString); safecall;
    function Get_SlipNumber: WideString; safecall;
    procedure Set_SlipNumber(const Value: WideString); safecall;
    function Get_CheckSum: Integer; safecall;
    procedure Set_CheckSum(Value: Integer); safecall;
    function Get_RRN: WideString; safecall;
    procedure Set_RRN(const Value: WideString); safecall;
    function Get_RespCode: WideString; safecall;
    procedure Set_RespCode(const Value: WideString); safecall;
    function Get_RespNote: WideString; safecall;
    procedure Set_RespNote(const Value: WideString); safecall;
    function Get_ApproveRes: Integer; safecall;
    procedure Set_ApproveRes(Value: Integer); safecall;
    function Get_TransDateTime: WideString; safecall;
    procedure Set_TransDateTime(const Value: WideString); safecall;
    function Get_AlarmCode: Integer; safecall;
    procedure Set_AlarmCode(Value: Integer); safecall;
    function Get_AlarmAction: WideString; safecall;
    procedure Set_AlarmAction(const Value: WideString); safecall;
    function OpenShift: Integer; safecall;
    function CloseShift: Integer; safecall;
    function Pay: Integer; safecall;
    function Revoke: Integer; safecall;
    function RevokeLast: Integer; safecall;
    function Refund: Integer; safecall;
    function ShortRep: Integer; safecall;
    function FullRep: Integer; safecall;
    function Ready: Integer; safecall;
    function Get_Slip: WideString; safecall;
    procedure Set_Slip(const Value: WideString); safecall;
    procedure ClearLog; safecall;
    function Get_OperType: Integer; safecall;
    procedure Set_OperType(Value: Integer); safecall;
    property Version: WideString read Get_Version write Set_Version;
    property CashRegNum: WideString read Get_CashRegNum write Set_CashRegNum;
    property CheckNumber: WideString read Get_CheckNumber write Set_CheckNumber;
    property SlipNumber: WideString read Get_SlipNumber write Set_SlipNumber;
    property CheckSum: Integer read Get_CheckSum write Set_CheckSum;
    property RRN: WideString read Get_RRN write Set_RRN;
    property RespCode: WideString read Get_RespCode write Set_RespCode;
    property RespNote: WideString read Get_RespNote write Set_RespNote;
    property ApproveRes: Integer read Get_ApproveRes write Set_ApproveRes;
    property TransDateTime: WideString read Get_TransDateTime write Set_TransDateTime;
    property AlarmCode: Integer read Get_AlarmCode write Set_AlarmCode;
    property AlarmAction: WideString read Get_AlarmAction write Set_AlarmAction;
    property Slip: WideString read Get_Slip write Set_Slip;
    property OperType: Integer read Get_OperType write Set_OperType;
  end;

// *********************************************************************//
// DispIntf:  ICPPARUS_pinpadDisp
// Flags:     (4416) Dual OleAutomation Dispatchable
// GUID:      {6251EB37-1A91-449F-A6D2-619CF9194609}
// *********************************************************************//
  ICPPARUS_pinpadDisp = dispinterface
    ['{6251EB37-1A91-449F-A6D2-619CF9194609}']
    property Version: WideString dispid 201;
    property CashRegNum: WideString dispid 202;
    property CheckNumber: WideString dispid 203;
    property SlipNumber: WideString dispid 204;
    property CheckSum: Integer dispid 205;
    property RRN: WideString dispid 206;
    property RespCode: WideString dispid 207;
    property RespNote: WideString dispid 208;
    property ApproveRes: Integer dispid 209;
    property TransDateTime: WideString dispid 210;
    property AlarmCode: Integer dispid 211;
    property AlarmAction: WideString dispid 212;
    function OpenShift: Integer; dispid 213;
    function CloseShift: Integer; dispid 214;
    function Pay: Integer; dispid 215;
    function Revoke: Integer; dispid 216;
    function RevokeLast: Integer; dispid 217;
    function Refund: Integer; dispid 218;
    function ShortRep: Integer; dispid 219;
    function FullRep: Integer; dispid 220;
    function Ready: Integer; dispid 221;
    property Slip: WideString dispid 222;
    procedure ClearLog; dispid 223;
    property OperType: Integer dispid 224;
  end;

// *********************************************************************//
// The Class CoCPPARUS_pinpad provides a Create and CreateRemote method to          
// create instances of the default interface ICPPARUS_pinpad exposed by              
// the CoClass CPPARUS_pinpad. The functions are intended to be used by             
// clients wishing to automate the CoClass objects exposed by the         
// server of this typelibrary.                                            
// *********************************************************************//
  CoCPPARUS_pinpad = class
    class function Create: ICPPARUS_pinpad;
    class function CreateRemote(const MachineName: string): ICPPARUS_pinpad;
  end;

implementation

uses ComObj;

class function CoCPPARUS_pinpad.Create: ICPPARUS_pinpad;
begin
  Result := CreateComObject(CLASS_CPPARUS_pinpad) as ICPPARUS_pinpad;
end;

class function CoCPPARUS_pinpad.CreateRemote(const MachineName: string): ICPPARUS_pinpad;
begin
  Result := CreateRemoteComObject(MachineName, CLASS_CPPARUS_pinpad) as ICPPARUS_pinpad;
end;

end.
