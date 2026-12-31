{ =========================================================================== }
{  MTCOLOR.PAS                                                                }
{  Color code helpers and window framing for MAINTOO                          }
{ =========================================================================== }
unit MTCOLOR;
{$S-,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos,OOGLOBAL;
procedure SetFgCode(TextStr:Str2);
procedure SetBgCode(TextStr:Str2);
procedure DrawMaintBox(Num:integer; Idx:integer; Mode:integer; PosX:integer; TextStr:Str2; NameStr:Str2);
implementation
{ SetFgCode - Set fg code }
procedure SetFgCode(TextStr:Str2);
begin
 if TextStr='BL' then TextColor(0)
 else if TextStr='B' then TextColor(1)
 else if TextStr='G' then TextColor(2)
 else if TextStr='C' then TextColor(3)
 else if TextStr='R' then TextColor(4)
 else if TextStr='M' then TextColor(5)
 else if TextStr='BR' then TextColor(6)
 else if TextStr='GR' then TextColor(7)
 else if TextStr='DG' then TextColor(8)
 else if TextStr='LB' then TextColor(9)
 else if TextStr='LG' then TextColor(10)
 else if TextStr='LC' then TextColor(11)
 else if TextStr='LR' then TextColor(12)
 else if TextStr='LM' then TextColor(13)
 else if TextStr='Y' then TextColor(14)
 else if TextStr='W' then TextColor(15);
end;
{ SetBgCode - Set bg code }
procedure SetBgCode(TextStr:Str2);
begin
 if TextStr='BL' then TextBackground(0)
 else if TextStr='B' then TextBackground(1)
 else if TextStr='G' then TextBackground(2)
 else if TextStr='C' then TextBackground(3)
 else if TextStr='R' then TextBackground(4)
 else if TextStr='M' then TextBackground(5)
 else if TextStr='BR' then TextBackground(6)
 else if TextStr='GR' then TextBackground(7);
end;
{ DrawMaintBox - Draw maintenance box }
procedure DrawMaintBox(Num:integer; Idx:integer; Mode:integer; PosX:integer; TextStr:Str2; NameStr:Str2);
var I:integer;
begin
 Window(lo(Num),lo(Idx),lo(Mode),PosX-1);
 SetBgCode(NameStr);
 ClrScr;
 Window(lo(Num),lo(Idx),lo(Mode),lo(PosX));
 SetFgCode(TextStr);
 GotoXY(1,1);
 write('É');
 for I:=2 to Mode-Num do write('Í');
 write('»');
 for I:=2 to PosX-Idx-1 do begin
  GotoXY(1,lo(I));
  write('º');
  GotoXY(Mode-Num+1,lo(I));
  write('º');
 end;
 GotoXY(1,PosX-Idx);
 write('È');
 for I:=2 to Mode-Num do write('Í');
 write('¼');
end;
end.
