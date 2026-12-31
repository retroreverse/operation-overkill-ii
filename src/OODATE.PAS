{ =========================================================================== }
{  OODATE.PAS                                                                 }
{  System clock, date formatting, and Julian day routines                     }
{ =========================================================================== }
unit OODATE;
{$S-,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos,OOGLOBAL;
const
 monthdays:array[1..12] of integer=(31,28,31,30,31,30,31,31,30,31,30,31); { Monthdays }
 { (sic) original spelling 'Feburary' }
 monthnames:array[1..12] of Str20=('January','Feburary','March','April','May','June','July','August','September',
  'October','November','December');
 daynames:array[0..6] of Str20=('Sunday','Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'); { Daynames }
 JulianMonthDays:array[1..12] of integer=(31,28,31,30,31,30,31,31,30,31,30,31); { Julian month days }
procedure GetDateTimeStr;
function GetJulianDay:integer;
procedure SyncSystemClock;
implementation
function CalcDayOfWeek(Num:integer; Idx:word; Mode:integer):integer; forward;
{ CalcDayOfWeek - Compute day of week (0=Sun..6=Sat) via DOS date services }
function CalcDayOfWeek(Num:integer; Idx:word; Mode:integer):integer;
var Regs:registers;               { Regs }
 SaveRegs:registers;              { Save regs }
 I:integer;
 Found:boolean;                   { Indicates a matching entry }
begin
 Found:=false;
 if (Idx=2) and ((Num mod 4=0) and (Mode=29)) then Found:=true;
 if not Found and (Mode>monthdays[Idx]) then CalcDayOfWeek:=-1
 else begin
  SaveRegs.ah:=43;
  Regs.ah:=42;
  MsDos(Regs);
  SaveRegs.cx:=Num;
  SaveRegs.dh:=lo(Idx);
  SaveRegs.dl:=lo(Mode);
  MsDos(SaveRegs);
  SaveRegs.ah:=42;
  MsDos(SaveRegs);
  I:=SaveRegs.al;
  if Found then
   if I=0 then I:=6
   else I:=I-1;
  CalcDayOfWeek:=I;
  Regs.ah:=43;
  MsDos(Regs);
 end;
end;
{ GetDateTimeStr - Refresh system date/time strings and packed DOS timestamp }
procedure GetDateTimeStr;
var Line:Str80;                   { Current line of text }
 Buf:Str80;
 fillA4:Tarray_1_4_of_byte;       { Preserve data segment spacing }
 I:word;
begin
 GetTime(today.hour,today.min,today.sec,today.sec100);
 I:=today.hour;
 str(I:2,Line);
 str(today.min,Buf);
 if length(Buf)<2 then Buf:='0'+Buf;
 today.date:=Line+':'+Buf;
 PackedDosTime:=today.hour shl 11 or today.min shl 5 or today.sec shr 1;
 GetDate(year,month,day,dow);
 dow:=CalcDayOfWeek(year,month,day);
 str(month,today.time);
 str(day,Line);
 today.time:=today.time+'/'+Line;
 today.longdate:=daynames[dow]+', ';
 today.longdate:=today.longdate+monthnames[month]+' '+Line+', ';
 str(year,Line);
 today.longdate:=today.longdate+Line;
 today.time:=today.time+'/'+copy(Line,3,2);
end;
{ GetJulianDay - Return days elapsed since January 1, 1993 }
function GetJulianDay:integer;
var I:integer;
 J:byte;
 K:byte;
 Regs:registers;                  { Regs }
 Idx:integer;                     { Selected entry number }
 fill1C:array[1..6] of byte;      { Preserve data segment spacing }
 Num:integer;
begin
 Regs.ax:=10752;
 MsDos(Regs);
 I:=Regs.dx mod 256;
 K:=Regs.dx shr 8;
 Idx:=Regs.cx;
 Num:=(Idx-1993)*365+I;
 if Num<0 then halt(22);
 if K>1 then for J:=1 to K-1 do Num:=JulianMonthDays[J]+Num;
 GetJulianDay:=Num;
end;
{ SyncSystemClock - Update current time fields and Julian day counter }
procedure SyncSystemClock;
begin
 GetTime(today.hour,today.min,today.sec,today.sec100);
 CurJulianDay:=GetJulianDay;
end;
end.
