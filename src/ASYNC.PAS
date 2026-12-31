{ =========================================================================== }
{  ASYNC.PAS                                                                  }
{  Interrupt-driven serial communications driver (COM1-COM4)                  }
{ =========================================================================== }
unit ASYNC;
{$S-,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos,OOGLOBAL;
const
 MaxPorts:byte=4;                     { Maximum supported COM ports (1..4) }
 PortBase:array[1..4] of integer=(1016,760,1000,744);  { Standard UART base I/O ports }
 PortIrq:Tarray_1_4_of_byte=(4,3,4,3);  { Hardware IRQ lines for COM1..COM4 }
var
 InBuf:array[1..4] of pointer;        { Receive ring buffer pointers }
 OutBuf:array[1..4] of pointer;       { Transmit ring buffer pointers }
 InHead:array[1..4] of word;          { Receive ring buffer head indices }
 OutHead:array[1..4] of word;         { Transmit ring buffer head indices }
 InTail:array[1..4] of word;          { Receive ring buffer tail indices }
 OutTail:array[1..4] of word;         { Transmit ring buffer tail indices }
 InSize:array[1..4] of integer;       { Receive buffer capacities }
 OutSize:array[1..4] of integer;      { Transmit buffer capacities }
 RtsOnAt:array[1..4] of integer;  { Receive queue threshold for asserting RTS }
 RtsOffAt:array[1..4] of integer; { Receive queue threshold for dropping RTS }
 StartChar:Tarray_1_4_of_byte;    { Character that resumes serial output }
 StopChar:Tarray_1_4_of_byte;     { Character that suspends serial output }
 AsyFlags:Tarray_1_4_of_byte;     { Asy flags }
 HandShake:Tarray_1_4_of_byte;    { Hand shake }
 AsyncReserved:Tarray_1_4_of_byte; { Async reserved }
 PortOpen:Tarray_1_4_of_byte;         { Non-zero when port is currently open }
 fill1882:array[1..2] of byte;    { Preserve data segment spacing }
 ModemStatPort:integer;               { UART Modem Status Register I/O port }
 SavedIER:byte;                       { Saved UART Interrupt Enable Register }
 SavedMCR:byte;                       { Saved UART Modem Control Register }
 OutCount:array[1..4] of integer; { Out count }
 OldVector:array[1..4] of pointer;    { Saved BIOS/DOS IRQ interrupt vectors }
 InitPortIdx:byte;                { Index into the initial port list }
function AsyncCarrier(Num:byte):boolean;
procedure AsyncPurgeBuf(Num:byte; Key:char);
function AsyncBufCount(Num:byte; Key:char):integer;
procedure AsyncWaitFlush(Num:byte);
procedure AsyncSetParams(Num:byte; Amt:longint; Idx:byte; Key:char; Mode:byte);
function AsyncOpenPort(Num:byte; Idx:integer; Mode:integer):boolean;
procedure AsyncClosePort(Num:byte);
procedure AsyncCloseAll;
function AsyncGetChar(port:byte):char;
procedure AsyncPutChar(port:byte; ch:char);
implementation
{$L ASYNC.OBJ}
procedure AsyncISR; far; external;
{ AsyncCarrier - Return true if UART reports carrier detect (DCD) }
function AsyncCarrier(Num:byte):boolean;
begin
 if (Num<1) or (Num>MaxPorts) then AsyncCarrier:=false
 else AsyncCarrier:=port[PortBase[Num]+6] and 128>0;
end;
{ AsyncPurgeBuf - Purge input, output, or both ASYNC ring buffers }
procedure AsyncPurgeBuf(Num:byte; Key:char);
var I:integer;
 J:integer;
begin
 if (Num<1) or ((Num>MaxPorts) or (PortOpen[Num]=0)) then exit;
 Key:=upcase(Key);
 I:=PortBase[Num];
 asm cli end;
 if (Key='I') or (Key='B') then begin
  InHead[Num]:=0;
  InTail[Num]:=0;
  AsyFlags[Num]:=AsyFlags[Num] and 236 or 1;
  J:=port[I+1+1]+(port[I]+port[I+5]+port[I+6]);
 end;
 if (Key='O') or (Key='B') then begin
  OutHead[Num]:=0;
  OutTail[Num]:=0;
  AsyFlags[Num]:=AsyFlags[Num] and 211 or 4;
  J:=port[I+5]+port[I+6]+port[I+1+1];
 end;
 asm sti end;
end;
{ AsyncBufCount - Return free space or pending byte count in ring buffer }
function AsyncBufCount(Num:byte; Key:char):integer;
begin
 AsyncBufCount:=0;
 if (Num<1) or ((Num>MaxPorts) or (PortOpen[Num]=0)) then exit;
 Key:=upcase(Key);
 if Key='I' then
  if InHead[Num]>=InTail[Num] then AsyncBufCount:=InSize[Num]-integer(InHead[Num]-InTail[Num])
  else AsyncBufCount:=InTail[Num]-InHead[Num];
 if Key='O' then
  if OutHead[Num]>=OutTail[Num] then AsyncBufCount:=OutHead[Num]-OutTail[Num]
  else AsyncBufCount:=OutSize[Num]-integer(OutTail[Num]-OutHead[Num]);
end;
{ AsyncWaitFlush - Wait until ASYNC transmit buffer is empty }
procedure AsyncWaitFlush(Num:byte);
var Done:boolean;                 { Loop termination flag }
begin
 if (Num<1) or ((Num>MaxPorts) or (PortOpen[Num]=0)) then begin end
 else
  repeat
   Done:=AsyFlags[Num] and 4=4;
   Done:=Done and (port[PortBase[Num]+1] and 2=0);
  until Done;
end;
{ AsyncSetParams - Program UART baud rate, data bits, parity, and stop bits }
procedure AsyncSetParams(Num:byte; Amt:longint; Idx:byte; Key:char; Mode:byte);
var Factor:real;                  { Factor }
 I:integer;
 J:integer;
 K:byte;
 Code:byte;                       { Numeric result or status code }
 Tmp:byte;
 Slot:byte;                       { Slot }
 PosX:byte;                       { Position x }
begin
 if (Num<1) or ((Num>4) or (PortOpen[Num]=0)) then exit;
 asm cli end;
 J:=PortBase[Num];
 Factor:=Amt;
 if Factor<50.0 then Factor:=50.0;
 if Factor>115200.0 then Factor:=115200.0;
 I:=round(2304.0/(Factor/50.0));
 K:=hi(I);
 Code:=lo(I);
 case upcase(Key) of
  'N': PosX:=0;
  'E': PosX:=24;
  'O': PosX:=8;
  'M': PosX:=40;
  'S': PosX:=56;
  else
   PosX:=0;
 end;
 case Mode of
  1: Slot:=0;
  2: Slot:=4;
  else
   Slot:=0;
 end;
 if (Idx>=5) and (Idx<=8) then Tmp:=Idx-5
 else Tmp:=3;
 I:=port[J]+port[J+5];
 port[J+3]:=Tmp+Slot+PosX;
 port[J+3]:=port[J+3] or 128;
 port[J]:=Code;
 port[J+1]:=K;
 port[J+3]:=port[J+3] and 127;
 Factor:=port[J+1+1]+(port[J]+port[J+5]+port[J+6]);
 port[J+4]:=11;
 AsyncPurgeBuf(Num,'B');
 asm sti end;
end;
{ AsyncOpenPort - Install serial IRQ handler and allocate ring buffers }
function AsyncOpenPort(Num:byte; Idx:integer; Mode:integer):boolean;
var BufPtr:pointer;               { Pointer to the buffer record }
 I:integer;
 J:byte;
 K:byte;
begin
 AsyncOpenPort:=false;
 if (Num<1) or ((Num>4) or (PortOpen[Num]<>0)) then exit;
 ModemStatPort:=PortBase[Num]+6;
 asm cli end;
 I:=PortBase[Num];
 SavedIER:=port[I+1];
 SavedMCR:=port[I+4];
 port[I+1]:=13;
 K:=port[I+1+1]+(port[I]+port[I+5]+port[I+6]);
 J:=PortIrq[Num];
 GetIntVec(J+8,BufPtr);
 if OldVector[J]<>BufPtr then begin
  OldVector[J]:=BufPtr;
  SetIntVec(J+8,@AsyncISR);
  port[33]:=port[33] and (1 shl J xor 255);
  K:=port[33];
 end;
 InSize[Num]:=Idx;
 OutSize[Num]:=Mode;
 getmem(InBuf[Num],Idx);
 getmem(OutBuf[Num],Mode);
 RtsOnAt[Num]:=Idx-1-1;
 RtsOffAt[Num]:=Idx-1;
 StartChar[Num]:=17;
 StopChar[Num]:=19;
 PortOpen[Num]:=1;
 AsyncOpenPort:=true;
 asm sti end;
end;
{ AsyncClosePort - Restore IRQ vector and free ring buffers for a COM port }
procedure AsyncClosePort(Num:byte);
var Found:boolean;                { Indicates a matching entry }
 I:integer;
 J:integer;
 K:word;
begin
 if (Num<1) or ((Num>4) or (PortOpen[Num]=0)) then exit;
 asm cli end;
 I:=PortBase[Num];
 port[I+1]:=SavedIER;
 PortOpen[Num]:=0;
 J:=PortIrq[Num];
 Found:=true;
 for K:=1 to MaxPorts do if (PortOpen[K]<>0) and (PortIrq[K]=J) then Found:=false;
 if Found then begin
  port[33]:=port[33] or 1 shr J;
  K:=port[33];
  SetIntVec(J+8,OldVector[J]);
 end;
 K:=port[I+1+1]+(port[I]+port[I+5]+port[I+6]);
 freemem(InBuf[Num],InSize[Num]);
 freemem(OutBuf[Num],OutSize[Num]);
 asm sti end;
end;
{ AsyncCloseAll - Close all currently open ASYNC serial ports }
procedure AsyncCloseAll;
var I:byte;
begin
 for I:=1 to MaxPorts do if PortOpen[I]<>0 then AsyncClosePort(I);
end;
function AsyncGetChar(port:byte):char; external;
procedure AsyncPutChar(port:byte; ch:char); external;
begin
 for InitPortIdx:=1 to 4 do begin
  PortOpen[InitPortIdx]:=0;
  InBuf[InitPortIdx]:=nil;
  OutBuf[InitPortIdx]:=nil;
  OldVector[InitPortIdx]:=nil;
  InHead[InitPortIdx]:=0;
  OutHead[InitPortIdx]:=0;
  InTail[InitPortIdx]:=0;
  OutTail[InitPortIdx]:=0;
  InSize[InitPortIdx]:=0;
  OutSize[InitPortIdx]:=0;
  RtsOnAt[InitPortIdx]:=0;
  RtsOffAt[InitPortIdx]:=0;
  StartChar[InitPortIdx]:=17;
  StopChar[InitPortIdx]:=19;
  AsyFlags[InitPortIdx]:=5;
  HandShake[InitPortIdx]:=0;
  AsyncReserved[InitPortIdx]:=0;
  OutCount[InitPortIdx]:=0;
 end;
end.
