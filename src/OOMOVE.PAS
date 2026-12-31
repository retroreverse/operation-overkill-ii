{ =========================================================================== }
{  OOMOVE.PAS                                                                 }
{  Map terrain passability, compass exits, and movement rules                 }
{ =========================================================================== }
unit OOMOVE;
{$S-,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos,OOGLOBAL;
function IsPassableTile(Num:byte; Idx:byte):boolean;
function CanMoveDir(Ch:char; Num:integer; Idx:integer):boolean;
procedure StepInDir(Ch:char; var Num:byte; var Idx:byte);
procedure TryMoveDir(Ch:char; var Num:byte; var Idx:byte);
procedure RandomStepPos(var Num:byte; var Idx:byte; Flag:boolean);
function DirShortName(Ch:char):Str3;
procedure PrintDirName(Ch:char);
function IsSafeTerrain(Num:byte; Idx:byte):boolean;
procedure CheckCompassDir;
implementation
uses OOLIB,OODISP,OOIO;
{ IsPassableTile - Is passable tile }
function IsPassableTile(Num:byte; Idx:byte):boolean;
begin
 if map[Num][Idx]^<>#1 then IsPassableTile:=true
 else IsPassableTile:=false;
end;
{ CanMoveDir - Can move direction }
function CanMoveDir(Ch:char; Num:integer; Idx:integer):boolean;
var I:byte;
begin
 case Ch of
  '1': I:=1;
  'S','2': I:=2;
  '3': I:=3;
  'W','4': I:=4;
  '5': I:=5;
  'E','6': I:=6;
  '7': I:=7;
  'N','8': I:=8;
  '9': I:=9;
 end;
 CanMoveDir:=false;
 case I of
  1: if map[Num-1][Idx+1]^<>#1 then CanMoveDir:=true;
  2: if map[Num][Idx+1]^<>#1 then CanMoveDir:=true;
  3: if map[Num+1][Idx+1]^<>#1 then CanMoveDir:=true;
  4: if map[Num-1][Idx]^<>#1 then CanMoveDir:=true;
  5: CanMoveDir:=true;
  6: if map[Num+1][Idx]^<>#1 then CanMoveDir:=true;
  7: if map[Num-1][Idx-1]^<>#1 then CanMoveDir:=true;
  8: if map[Num][Idx-1]^<>#1 then CanMoveDir:=true;
  9: if map[Num+1][Idx-1]^<>#1 then CanMoveDir:=true;
 end;
end;
{ StepInDir - Step in direction }
procedure StepInDir(Ch:char; var Num:byte; var Idx:byte);
var I:byte;
begin
 case Ch of
  '1': I:=1;
  'S','2': I:=2;
  '3': I:=3;
  'W','4': I:=4;
  '5': I:=5;
  'E','6': I:=6;
  '7': I:=7;
  'N','8': I:=8;
  '9': I:=9;
 end;
 case I of
  1: begin
   dec(Num);
   inc(Idx);
  end;
  2: inc(Idx);
  3: begin
   inc(Num);
   inc(Idx);
  end;
  4: dec(Num);
  5: begin
  end;
  6: inc(Num);
  7: begin
   dec(Num);
   dec(Idx);
  end;
  8: dec(Idx);
  9: begin
   inc(Num);
   dec(Idx);
  end;
 end;
 if Num>=25 then Num:=24
 else if Num<=1 then Num:=2;
 if Idx>=30 then Idx:=29
 else if Idx<=1 then Idx:=2;
end;
{ TryMoveDir - Try move direction }
procedure TryMoveDir(Ch:char; var Num:byte; var Idx:byte);
var I:byte;
 J:byte;
begin
 if player.f117<>4 then begin
  if CanMoveDir(Ch,Num,Idx) then StepInDir(Ch,Num,Idx)
  else begin
   if player.f117<>3 then begin
    if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
    inc(TermCursorRow,2);
   end;
   SendCRLF;
   if player.f117=3 then SendLn(AnsiColor(12)+'A wall blocks that direction!')
   else SendLn(AnsiColor(12)+'Rocks block that direction!');
   if player.f64 then Delay(500);
  end;
 end
 else if CanMoveDir(Ch,Num,Idx) then begin
  I:=Num;
  J:=Idx;
  StepInDir(Ch,I,J);
  if map[I][J]^=#16 then begin
   if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
   inc(TermCursorRow,5);
   if HasItemType(30) then begin
    SendCRLF;
    SendLn(AnsiColor(14)+'An unseen laser light scans your person and the locked door is triggered');
    SendLn('open from the Lazer key in your inventory.');
    if AnsiTermActive then SendTermCmd('$J');
    PausePrompt;
    Num:=I;
    Idx:=J;
   end
   else begin
    dec(TermCursorRow);
    SendCRLF;
    SendLn(AnsiColor(15)+'As hard as you try, the steel locked door doesn''t budge.');
    PausePrompt;
   end;
   Delay(500);
  end
  else begin
   Num:=I;
   Idx:=J;
  end;
 end
 else begin
  if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
  inc(TermCursorRow,2);
  SendCRLF;
  SendLn(AnsiColor(12)+'A wall blocks that direction!');
  if player.f64 then Delay(500);
 end;
end;
{ RandomStepPos - Random step position }
procedure RandomStepPos(var Num:byte; var Idx:byte; Flag:boolean);
var Ch:char;                      { Input character or menu response }
begin
 randomize;
 Ch:='5';
 repeat
  Ch:=chr(random(9)+49);
 until Ch<>'5';
 if CanMoveDir(Ch,Num,Idx) or Flag then StepInDir(Ch,Num,Idx);
end;
{ DirShortName - Direction short name }
function DirShortName(Ch:char):Str3;
begin
 case Ch of
  '1': DirShortName:='SW ';
  '2': DirShortName:='S  ';
  '3': DirShortName:='SE ';
  '4': DirShortName:='W  ';
  '5': DirShortName:='L  ';
  '6': DirShortName:='E  ';
  '7': DirShortName:='NW ';
  '8': DirShortName:='N  ';
  '9': DirShortName:='NE ';
  else
   DirShortName:=Ch;
 end;
end;
{ PrintDirName - Print direction name }
procedure PrintDirName(Ch:char);
begin
 case Ch of
  '1': SendLn('Southwest');
  'S','2': SendLn('South');
  '3': SendLn('Southeast');
  'W','4': SendLn('West');
  'L','5': SendLn('Look');
  'E','6': SendLn('East');
  '7': SendLn('Northwest');
  'N','8': SendLn('North');
  '9': SendLn('Northeast');
  else
   SendLn(Ch);
 end;
end;
{ IsSafeTerrain - Is safe terrain }
function IsSafeTerrain(Num:byte; Idx:byte):boolean;
begin
 case map[Num][Idx]^ of
  #2,#3,#5,#6,#11,#12: IsSafeTerrain:=true;
  else
   IsSafeTerrain:=false;
 end;
end;
{ CheckCompassDir - Check compass direction }
procedure CheckCompassDir;
var Line:Str80;                   { Current line of text }
 { List the directions open from the current location. }
 function ShowAvailableExits(K:byte; Code:byte):boolean;
 begin
  if (map[K][Code]^<>#1) and ((map[K][Code]^<>'c') and (map[K][Code]^<>#16)) then ShowAvailableExits:=true
  else ShowAvailableExits:=false;
 end;
begin
 SendCRLF;
 Line:='       ';
 if ShowAvailableExits(player.f115-1,player.f116-1) then Line:=Line+'NW  '
 else Line:=Line+'תת  ';
 if ShowAvailableExits(player.f115,player.f116-1) then Line:=Line+'N  '
 else Line:=Line+'ת  ';
 if ShowAvailableExits(player.f115+1,player.f116-1) then Line:=Line+'NE'
 else Line:=Line+'תת';
 SendLn(AnsiColor(3)+Line);
 Line:='       ';
 if ShowAvailableExits(player.f115-1,player.f116) then Line:=Line+' W ִ*ִ '
 else Line:=Line+' ת ִ*ִ ';
 if ShowAvailableExits(player.f115+1,player.f116) then Line:=Line+'E'
 else Line:=Line+'ת';
 SendLn(Line);
 Line:='       ';
 if ShowAvailableExits(player.f115-1,player.f116+1) then Line:=Line+'SW  '
 else Line:=Line+'תת  ';
 if ShowAvailableExits(player.f115,player.f116+1) then Line:=Line+'S  '
 else Line:=Line+'ת  ';
 if ShowAvailableExits(player.f115+1,player.f116+1) then Line:=Line+'SE'
 else Line:=Line+'תת';
 SendLn(Line);
end;
end.
