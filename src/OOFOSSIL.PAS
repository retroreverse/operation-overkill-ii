{ =========================================================================== }
{  OOFOSSIL.PAS                                                               }
{  FOSSIL serial driver interface (INT 14h)                                   }
{ =========================================================================== }
unit OOFOSSIL;
{$S-,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos,OOGLOBAL;
var
 FossilPort:integer;                  { 0-based COM port passed to INT 14h }
 fill18A4:Tarray_1_20_of_byte;    { Preserve data segment spacing }
procedure FossilSendChar(Ch:char);
function FossilReadChar(var Ch:char):byte;
function FossilCarrier:boolean;
function FossilCharAvail:boolean;
function FossilInit:boolean;
procedure FossilDeInit;
procedure FossilFlush;
procedure FossilSetBaud(Num:integer);
implementation
{ FossilSendChar - Transmit one character via FOSSIL INT 14h }
procedure FossilSendChar(Ch:char);
var Regs:registers;               { Regs }
begin
 Regs.al:=ord(Ch);
 Regs.dx:=FossilPort;
 Regs.ah:=1;
 Intr(20,Regs);
end;
{ FossilReadChar - Read one character from FOSSIL receive buffer if available }
function FossilReadChar(var Ch:char):byte;
var Regs:registers;               { Regs }
begin
 Ch:=#0;
 Regs.ah:=3;
 Regs.dx:=FossilPort;
 Intr(20,Regs);
 if Regs.ah and 1=1 then begin
  Regs.ah:=2;
  Regs.dx:=FossilPort;
  Intr(20,Regs);
  Ch:=chr(Regs.al);
  FossilReadChar:=1;
 end
 else FossilReadChar:=0;
end;
{ FossilCarrier - Return true if FOSSIL reports carrier detect (DCD) }
function FossilCarrier:boolean;
var Regs:registers;               { Regs }
begin
 Regs.ah:=3;
 Regs.dx:=FossilPort;
 Intr(20,Regs);
 if Regs.al and 128<>0 then FossilCarrier:=true
 else FossilCarrier:=false;
end;
{ FossilCharAvail - Return true if FOSSIL receive buffer has data waiting }
function FossilCharAvail:boolean;
var Regs:registers;               { Regs }
begin
 Regs.ah:=3;
 Regs.dx:=FossilPort;
 Intr(20,Regs);
 if Regs.ah and 1=1 then FossilCharAvail:=true
 else FossilCharAvail:=false;
end;
{ FossilInit - Initialize FOSSIL driver on FossilPort }
function FossilInit:boolean;
var Regs:registers;               { Regs }
begin
 Regs.ah:=4;
 Regs.bx:=0;
 Regs.dx:=FossilPort;
 Intr(20,Regs);
 if Regs.ax=6484 then FossilInit:=true
 else FossilInit:=false;
end;
{ FossilDeInit - Shut down FOSSIL driver on FossilPort }
procedure FossilDeInit;
var Regs:registers;               { Regs }
begin
 Regs.ah:=5;
 Regs.dx:=FossilPort;
 Intr(20,Regs);
end;
{ FossilFlush - Wait for FOSSIL transmit buffer to drain }
procedure FossilFlush;
var Regs:registers;               { Regs }
begin
 Regs.ah:=8;
 Regs.dx:=FossilPort;
 Intr(20,Regs);
end;
{ FossilSetBaud - Configure FOSSIL port baud rate (8N1) }
procedure FossilSetBaud(Num:integer);
var Regs:registers;               { Regs }
begin
 Regs.ah:=0;
 Regs.al:=3;
 Regs.dx:=FossilPort;
 case Num of
  300: Regs.al:=Regs.al or 64;
  1200: Regs.al:=Regs.al or 128;
  2400: Regs.al:=Regs.al or 160;
  4800: Regs.al:=Regs.al or 192;
  9600: Regs.al:=Regs.al or 224;
  19200: Regs.al:=Regs.al or 0;
 end;
 Intr(20,Regs);
end;
end.
