{ =========================================================================== }
{  OOCOMM.PAS                                                                 }
{  Unified serial communications layer (FOSSIL and ASYNC)                     }
{ =========================================================================== }
unit OOCOMM;
{$S-,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos,OOGLOBAL;
var
 UseInternalAsync:boolean;            { True=ASYNC.PAS driver, False=FOSSIL }
 ComPortNum:word;                     { 1-based COM port number (1..4) }
 ComPortOpen:boolean;                 { True once active port opened cleanly }
 ComInBufSize:integer;                { Receive ring buffer size in bytes }
 ComOutBufSize:integer;               { Transmit ring buffer size in bytes }
procedure CommOpen(Num:word);
procedure CommSendChar(Ch:char);
procedure CommReadChar(var Ch:char);
function CommCarrier:boolean;
function CommCharAvail:boolean;
procedure CommUseFossil;
procedure CommClose;
procedure CommSetBaud(Num:word);
procedure CommUseAsync;
procedure CommFlush;
implementation
uses ASYNC,OOFOSSIL;
{ CommOpen - Open active COM port via FOSSIL or internal ASYNC driver }
procedure CommOpen(Num:word);
var fill0:array[1..2] of byte;    { Preserve data segment spacing }
begin
 ComPortNum:=Num;
 case UseInternalAsync of
  false: begin
   FossilDeInit;
   FossilPort:=Num-1;
   ComPortOpen:=FossilInit;
  end;
  true: begin
   AsyncCloseAll;
   ComPortOpen:=AsyncOpenPort(lo(Num),ComInBufSize,ComOutBufSize);
  end;
 end;
 if not ComPortOpen then begin
  writeln;
  writeln('Unable to open Comport ',Num);
  writeln;
 end;
end;
{ CommSendChar - Send one character to the remote modem }
procedure CommSendChar(Ch:char);
begin
 if not LocalMode then
  case UseInternalAsync of
   false: FossilSendChar(Ch);
   true: AsyncPutChar(lo(ComPortNum),Ch);
  end;
end;
{ CommReadChar - Read one character from the remote modem }
procedure CommReadChar(var Ch:char);
var I:byte;
begin
 if not LocalMode then
  case UseInternalAsync of
   false: I:=FossilReadChar(Ch);
   true: Ch:=AsyncGetChar(lo(ComPortNum));
  end;
end;
{ CommCarrier - Check carrier detect; halt if carrier is lost unexpectedly }
function CommCarrier:boolean;
var Found:boolean;                { Indicates a matching entry }
begin
 Found:=true;
 if not LocalMode then begin
  case UseInternalAsync of
   false: Found:=FossilCarrier;
   true: Found:=AsyncCarrier(lo(ComPortNum));
  end;
  if not Found and not IgnoreCarrier then halt(25);
 end;
 CommCarrier:=Found;
end;
{ CommCharAvail - Return true if remote modem has unread input }
function CommCharAvail:boolean;
begin
 CommCharAvail:=false;
 if not LocalMode then
  case UseInternalAsync of
   false: CommCharAvail:=FossilCharAvail;
   true: CommCharAvail:=AsyncBufCount(lo(ComPortNum),'I')<>InSize[ComPortNum];
  end;
end;
{ CommUseFossil - Select FOSSIL driver for serial I/O }
procedure CommUseFossil;
begin
 UseInternalAsync:=false;
end;
{ CommClose - Close active serial port driver }
procedure CommClose;
begin
 case UseInternalAsync of
  false: FossilDeInit;
  true: AsyncCloseAll;
 end;
end;
{ CommSetBaud - Set serial port baud rate }
procedure CommSetBaud(Num:word);
begin
 case UseInternalAsync of
  false: FossilSetBaud(Num);
  true: AsyncSetParams(lo(ComPortNum),Num,8,'N',1);
 end;
end;
{ CommUseAsync - Select internal interrupt-driven ASYNC driver }
procedure CommUseAsync;
begin
 UseInternalAsync:=true;
end;
{ CommFlush - Flush pending serial output buffer }
procedure CommFlush;
begin
 case UseInternalAsync of
  false: FossilFlush;
  true: AsyncWaitFlush(lo(ComPortNum));
 end;
end;
begin
 UseInternalAsync:=true;
 ComPortNum:=1;
 ComInBufSize:=2048;
 ComOutBufSize:=256;
end.
