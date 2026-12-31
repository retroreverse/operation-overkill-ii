{ =========================================================================== }
{  OOCOMP.PAS                                                                 }
{  Z-Frame control room computer: radar, weather, and missiles                }
{ =========================================================================== }
unit OOCOMP;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
procedure ShowComputerIntro;
procedure ShowWeatherReport;
procedure CheckMissileHitBase(Num:byte; Idx:byte; Mode:byte);
procedure CreateBlastCrater(Num:byte; Idx:byte; Flag:boolean);
procedure CalcMissileAccuracy(var Num:byte; Idx:byte; Mode:byte);
procedure PromptLaunchCode(var SlotList:Tarray_1_5_of_byte; var Flag:boolean);
procedure ShowMissileTargets(SlotList:Tarray_1_5_of_byte);
procedure PromptUplinkCoords(var Num:byte; var Idx:byte);
procedure ViewMissionQuotes;
procedure AnimateMissileLaunch;
implementation
uses OOLIB,OOIO,OOCOMM;
{ ShowComputerIntro - Show computer intro }
procedure ShowComputerIntro;
var fill0:array[1..44] of byte;   { Preserve data segment spacing }
begin
 SendCRLF;
 SendLn(AnsiColor(11)+'An amber monitor flickers in the dark of the missile silo''s control');
 SendLn('room.');
 if not HasItemType(27) then begin
  SendCRLF;
  SendStr(AnsiColor(134)+'Û'+AnsiColor(6));
  Delay(3000);
  SendStr(AnsiLeft(1));
  TypeSlow('Sector read error in drive Z:');
  SendStr(AnsiColor(134)+'Û'+AnsiColor(6));
  Delay(3000);
  SendCRLF;
  TypeSlow('Please insert 3.5" disk into drive A:');
  SendStr(AnsiColor(134)+'Û'+AnsiColor(6));
  Delay(3000);
  SendCRLF;
  PausePrompt;
 end
 else begin
  SendCRLF;
  SendLn(AnsiColor(11)+'You carefully slide the worn disk into drive A and press enter on the');
  SendLn('built-in keyboard, awaiting a response.');
  SendCRLF;
  SendStr(AnsiColor(134)+'Û'+AnsiColor(6));
  Delay(2000);
  SendStr(AnsiLeft(1));
  TypeSlow('HX Operation: Overkill security files now open and compiled.');
  SendStr(AnsiColor(134)+'Û'+AnsiColor(6));
  Delay(2000);
  SendCRLF;
  SendCRLF;
  SendLn(AnsiColor(11)+'"Ahh!  The original strike plans and reports from the HX Force!" you');
  SendLn('cheer as the computer screen switches to a new menu.');
  PausePrompt;
 end;
end;
{ ShowWeatherReport - Show weather report }
procedure ShowWeatherReport;
var I:byte;
 J:integer;
 K:integer;
begin
 ClearScreen;
 SendStr(AnsiColor(6));
 TypeSlow('Accessing environmental report:');
 SendStr(AnsiColor(134)+'Û'+AnsiColor(6));
 Delay(3000);
 SendCRLF;
 SendCRLF;
 SendCRLF;
 SendCRLF;
 TypeSlow('Weather Type   [: ');
 SendStr(AnsiColor(14));
 GetDayIndex(I);
 case I of
  0: TypeSlow('Clear, no storms');
  1: TypeSlow('High Winds');
  2: TypeSlow('Dust Storm');
  3: TypeSlow('Radiation Storm');
  4: TypeSlow('Acid Rain');
  5: TypeSlow('Electrical Storm');
  6: TypeSlow('Hail Storm');
 end;
 SendCRLF;
 SendStr(AnsiColor(6));
 TypeSlow('Cyclone #1     [: ');
 SendStr(AnsiColor(14));
 TypeSlow('('+IntToStr(r_r33.p1.x)+','+IntToStr(r_r33.p1.y)+','+IntToStr(r_r33.p1.z)+')');
 SendCRLF;
 SendStr(AnsiColor(6));
 TypeSlow('Cyclone #2     [: ');
 SendStr(AnsiColor(14));
 TypeSlow('('+IntToStr(r_r33.p2.x)+','+IntToStr(r_r33.p2.y)+','+IntToStr(r_r33.p2.z)+')');
 SendCRLF;
 SendCRLF;
 SendStr(AnsiColor(6));
 TypeSlow('# of Landmines [: ');
 SendStr(AnsiColor(14));
 J:=0;
 for K:=1 to TotalWeapons do if wpns[K].f0=2 then inc(J);
 TypeSlow(IntToStr(J));
 SendCRLF;
 SendStr(AnsiColor(6));
 TypeSlow('# of Thumpers  [: ');
 SendStr(AnsiColor(14));
 J:=0;
 for K:=1 to TotalWeapons do if wpns[K].f0=1 then inc(J);
 TypeSlow(IntToStr(J));
 SendCRLF;
 SendStr(AnsiColor(6));
 TypeSlow('# of Items     [: ');
 SendStr(AnsiColor(14));
 J:=0;
 for K:=1 to 300 do if armptr[K]^.f0<>'0' then inc(J);
 TypeSlow(IntToStr(J));
 SendCRLF;
 SendStr(AnsiColor(6));
 TypeSlow('# of Bases     [: ');
 SendStr(AnsiColor(14));
 J:=0;
 for K:=1 to 40 do if length(bases[K].f0)>0 then inc(J);
 TypeSlow(IntToStr(J));
 SendCRLF;
 SendCRLF;
 SendStr(AnsiColor(6));
 TypeSlow('# of Land Campers [: ');
 SendStr(AnsiColor(14));
 J:=0;
 for K:=1 to 100 do if (length(r26[K].f0)>0) and ((r26[K].f24=1) and (CurPlayerRec<>K)) then inc(J);
 TypeSlow(IntToStr(J));
 SendCRLF;
 SendStr(AnsiColor(6));
 TypeSlow('# of AFB Campers  [: ');
 SendStr(AnsiColor(14));
 J:=0;
 for K:=1 to 100 do if (length(r26[K].f0)>0) and ((r26[K].f24=4) and (CurPlayerRec<>K)) then inc(J);
 TypeSlow(IntToStr(J));
 SendCRLF;
 SendStr(AnsiColor(6));
 TypeSlow('# of Silo Campers [: ');
 SendStr(AnsiColor(14));
 J:=0;
 for K:=1 to 100 do if (length(r26[K].f0)>0) and ((r26[K].f24=5) and (CurPlayerRec<>K)) then inc(J);
 TypeSlow(IntToStr(J));
 SendCRLF;
 SendStr(AnsiColor(6));
 TypeSlow('# in Complex      [: ');
 SendStr(AnsiColor(14));
 J:=0;
 for K:=1 to 100 do if (length(r26[K].f0)>0) and ((r26[K].f24=0) and (CurPlayerRec<>K)) then inc(J);
 TypeSlow(IntToStr(J));
 SendCRLF;
 SendStr(AnsiColor(6));
 TypeSlow('# of Prisoners    [: ');
 SendStr(AnsiColor(14));
 assign(f_r24,DataPath+prisonfn);
 reset(f_r24);
 J:=0;
 for K:=1 to 9 do begin
  seek(f_r24,K);
  read(f_r24,r_r24);
  if length(r_r24.f0)>0 then inc(J);
 end;
 TypeSlow(IntToStr(J));
 SendCRLF;
 close(f_r24);
 SendCRLF;
 SendStr(AnsiColor(6));
 PausePrompt;
end;
{ CheckMissileHitBase - Check missile hit base }
procedure CheckMissileHitBase(Num:byte; Idx:byte; Mode:byte);
var I:integer;
 J:integer;
begin
 for I:=1 to TotalBases do
  if (bases[I].f21=Num) and ((bases[I].f22=Idx) and (bases[I].f23=player.f114)) then
   if Mode=1 then begin
    WriteGameLog('N',bases[I].f0+' destroyed by a launched missile!');
    LogBulletin('G',bases[I].f0,bases[I].f32,'');
    bases[I].f21:=0;
    bases[I].f22:=0;
    bases[I].f23:=0;
    bases[I].f24:=0;
    bases[I].f26:=0;
    bases[I].f27:=0;
    bases[I].f29:='';
    bases[I].f53:=false;
    bases[I].f54:=0;
    bases[I].f0:='';
    bases[I].f32:='';
    DeleteFileIfExists(DataPath+'BASE'+IntToStr(I)+'LG.OO');
    DeleteFileIfExists(DataPath+'BASE'+IntToStr(I)+'.OO');
    for J:=1 to TotalPlayers do if (r26[J].f21=Num) and ((r26[J].f22=Idx) and ((r26[J].f23=player.f114) and ((r26[J].f24=
  2) and (r26[J].f0<>player.f0)))) then r26[J].f24:=1;
   end
   else begin
    WriteGameLog('N',bases[I].f0+' damaged by a launched missile!');
    LogBulletin('H',bases[I].f0,bases[I].f32,'');
    bases[I].f24:=0;
    bases[I].f26:=0;
   end;
 for J:=1 to TotalPlayers do
  if (r26[J].f21=Num) and ((r26[J].f22=Idx) and ((r26[J].f23=player.f114) and ((r26[J].f24=1) and ((
  r26[J].f0<>player.f0) and FindPlayerByName(true,r26[J].f0))))) then begin
   seek(f_player,OpponentRecNum);
   read(f_player,player2);
   player2.f122[1]:=-10;
   player2.f117:=1;
   player2.f216:=CurJulianDay;
   seek(f_player,OpponentRecNum);
   write(f_player,player2);
   if not r26[J].f25 then begin
    LogBulletin('F','',player2.f0,'');
    WriteGameLog('N',player2.f0+' killed in a missile explosion!');
   end;
   r26[J].f25:=true;
  end;
 for J:=1 to TotalItems do
  if (armptr[J]^.f7=player.f114) and ((armptr[J]^.f5=Num) and ((armptr[J]^.f6=Idx) and (armptr[J]^.f8=1))) then begin
   armptr[J]^.f0:='0';
   armptr[J]^.f1:=0;
   armptr[J]^.f5:=0;
   armptr[J]^.f6:=0;
   armptr[J]^.f7:=0;
   armptr[J]^.f9:=0;
   armptr[J]^.f11:=0;
  end;
 FindEmptyItemSlot;
 for J:=1 to TotalWeapons do
  if ((wpns[J].f0=1) or (wpns[J].f0=2)) and ((wpns[J].f1=Num) and ((wpns[J].f2=Idx) and (wpns[J].f3=player.f114))) 
  then begin
   wpns[J].f1:=0;
   wpns[J].f2:=0;
   wpns[J].f3:=0;
   wpns[J].dmg[1]:=0;
   wpns[J].dmg[2]:=0;
   wpns[J].dmg[3]:=0;
  end;
end;
{ CreateBlastCrater - Create blast crater }
procedure CreateBlastCrater(Num:byte; Idx:byte; Flag:boolean);
var fill0:array[1..2] of byte;    { Preserve data segment spacing }
begin
 if not Flag then begin
  if (Num>2) and (Idx>3) then map[Num-1][Idx-1-1]^:=#2;
  if Idx>3 then map[Num][Idx-1-1]^:=#2;
  if (Num<24) and (Idx>3) then map[Num+1][Idx-1-1]^:=#2;
  if (Num>3) and (Idx>2) then map[Num-1-1][Idx-1]^:=#2;
  if (Num>2) and (Idx>2) then map[Num-1][Idx-1]^:=#11;
  if Idx>2 then map[Num][Idx-1]^:=#11;
  if (Num<24) and (Idx>2) then map[Num+1][Idx-1]^:=#11;
  if (Num<23) and (Idx>2) then map[Num+1+1][Idx-1]^:=#2;
  if Num>3 then map[Num-1-1][Idx]^:=#2;
  if Num>2 then map[Num-1][Idx]^:=#11;
  map[Num][Idx]^:=#7;
  if Num<24 then map[Num+1][Idx]^:=#11;
  if Num<23 then map[Num+1+1][Idx]^:=#2;
  if (Num>3) and (Idx<29) then map[Num-1-1][Idx+1]^:=#2;
  if (Num>2) and (Idx<29) then map[Num-1][Idx+1]^:=#11;
  if Idx<29 then map[Num][Idx+1]^:=#11;
  if (Num<24) and (Idx<29) then map[Num+1][Idx+1]^:=#11;
  if (Num<23) and (Idx<29) then map[Num+1+1][Idx+1]^:=#2;
  if (Num>2) and (Idx<28) then map[Num-1][Idx+1+1]^:=#2;
  if Idx<28 then map[Num][Idx+1+1]^:=#2;
  if (Num<24) and (Idx<28) then map[Num+1][Idx+1+1]^:=#2;
  LoadMapData(WorldMapFile,player.f114);
  CheckMissileHitBase(Num-1,Idx-1-1,0);
  CheckMissileHitBase(Num,Idx-1-1,0);
  CheckMissileHitBase(Num+1,Idx-1-1,0);
  CheckMissileHitBase(Num-1-1,Idx-1,0);
  CheckMissileHitBase(Num-1,Idx-1,0);
  CheckMissileHitBase(Num,Idx-1,0);
  CheckMissileHitBase(Num+1,Idx-1,0);
  CheckMissileHitBase(Num+1+1,Idx-1,0);
  CheckMissileHitBase(Num-1-1,Idx,0);
  CheckMissileHitBase(Num-1,Idx,0);
  CheckMissileHitBase(Num,Idx,1);
  CheckMissileHitBase(Num+1,Idx,0);
  CheckMissileHitBase(Num+1+1,Idx,0);
  CheckMissileHitBase(Num-1-1,Idx+1,0);
  CheckMissileHitBase(Num-1,Idx+1,0);
  CheckMissileHitBase(Num,Idx+1,0);
  CheckMissileHitBase(Num+1,Idx+1,0);
  CheckMissileHitBase(Num+1+1,Idx+1,0);
  CheckMissileHitBase(Num-1,Idx+1+1,0);
  CheckMissileHitBase(Num,Idx+1+1,0);
  CheckMissileHitBase(Num+1,Idx+1+1,0);
 end
 else begin
  map[Num][Idx]^:=#7;
  LoadMapData(WorldMapFile,player.f114);
 end;
end;
{ CalcMissileAccuracy - Calc missile accuracy }
procedure CalcMissileAccuracy(var Num:byte; Idx:byte; Mode:byte);
var I:byte;
 J:byte;
begin
 Num:=RandByte(100);
 if (abs(Idx-ComplexX)<=2) and ((abs(Mode-ComplexY)<=2) and (player.f114=1)) then Num:=1;
 if (abs(Idx-PrisonExitX)<=2) and ((abs(Mode-PrisonExitY)<=2) and (player.f114=3)) then Num:=1;
 if player.f114=5 then for I:=Mode-1-1 to Mode+1+1 do for J:=Idx-1-1 to Idx+1+1 do if (map[J][I]^=#9) or (map[J][I]^=
  #10) then Num:=1;
 if (abs(player.f115-Idx)<=2) and ((abs(player.f116-Mode)<=2) and (Num<>1)) then Num:=26;
end;
{ PromptLaunchCode - Prompt launch code }
procedure PromptLaunchCode(var SlotList:Tarray_1_5_of_byte; var Flag:boolean);
var I:byte;
 J:byte;
 K:byte;
 Line:string[6];                  { Current line of text }
 Buf:string[6];
begin
 SendStr(AnsiColor(6));
 TypeSlow('                              äääää');
 SendCRLF;
 TypeSlow('Enter warhead launch code:  é ');
 SendStr(AnsiColor(14));
 Buf:=UpStr(ReadLine);
 if length(Buf)<>5 then begin
  SendCRLF;
  ShowAlert('The launch code length must be 5 characters.');
 end
 else begin
  K:=0;
  for I:=1 to 5 do SlotList[I]:=0;
  Line:='     ';
  for I:=1 to 5 do Line[I]:=chr(r_r33.f28[I]+64);
  if Buf=Line then Flag:=true;
  for I:=1 to 5 do
   if Buf[I]=Line[I] then begin
    Line[I]:='0';
    Buf[I]:='0';
    inc(K);
    SlotList[K]:=2;
   end;
  for I:=1 to 5 do
   if Buf[I]<>'0' then
    for J:=1 to 5 do
     if (Line[J]<>'0') and (Buf[I]=Line[J]) then begin
      Buf[I]:='0';
      Line[J]:='0';
      inc(K);
      SlotList[K]:=1;
     end;
  for I:=1 to 5 do begin
   SendStr(AnsiColor(1));
   for J:=1 to 5 do begin
    SendStr(AnsiLeft(1));
    Delay(100);
   end;
   for J:=1 to 5 do begin
    SendStr(AnsiRight(1));
    Delay(100);
   end;
  end;
  SendStr(AnsiColor(1));
  for J:=1 to 5 do begin
   SendStr(AnsiLeft(1));
   Delay(100);
  end;
  for J:=1 to 5 do begin
   SendStr('ú');
   Delay(100);
  end;
  Delay(1000);
  if not Flag then begin
   inc(MissileTick);
   if MissileTick>=18 then begin
    SendCRLF;
    SendCRLF;
    SendLn(AnsiColor(14)+'An awful grinding sound comes from the floppy drive and a message appears');
    SendLn('on the monitor:'+AnsiColor(6));
    SendCRLF;
    Delay(2000);
    TypeSlow('Illegal attempts for launch code.  Demagnetizing...');
    SendStr(AnsiColor(134)+'Û'+AnsiColor(6));
    SendCRLF;
    SendCRLF;
    SendLn(AnsiColor(14)+'Without haste, you flip up the drive hatch and pull out the disk, but too');
    SendLn('late!  The computer''s security system has successfully rendered your disk');
    SendLn('useless.  Cursing at the screen, you pound your fist on the table.');
    MissileTick:=0;
    RemoveItemSlot(27);
    PausePrompt;
   end;
  end
  else MissileTick:=0;
 end;
end;
{ ShowMissileTargets - Show missile targets }
procedure ShowMissileTargets(SlotList:Tarray_1_5_of_byte);
var I:byte;
begin
 ClearScreen;
 SendLn(AnsiColor(15)+'Missile Operations');
 SendLn(AnsiColor(11)+'~~~~~~~~~~~~~~~~~~');
 for I:=1 to 5 do
  case SlotList[I] of
   0: SendLn(AnsiColor(10)+'[ ]  '+AnsiColor(2)+'ýûýûýû Sequence '+IntToStr(I));
   1: SendLn(AnsiColor(10)+'['+AnsiColor(12)+'í'+AnsiColor(10)+']  '+AnsiColor(2)+'ýûýûýû Sequence '+IntToStr(
  I));
   2: SendLn(AnsiColor(10)+'['+AnsiColor(140)+'ì'+AnsiColor(10)+']  '+AnsiColor(2)+'ýûýûýû Sequence '+
  IntToStr(I));
  end;
 SendCRLF;
 SendLn(AnsiColor(3)+'-[E]  Enter Launch Code');
 SendLn('-[L]  Launch Missile');
 SendLn('-[*]  Return to Main Menu');
 SendCRLF;
 SendStr(AnsiColor(9)+'-<Missile>  é ');
end;
{ PromptUplinkCoords - Prompt uplink coords }
procedure PromptUplinkCoords(var Num:byte; var Idx:byte);
begin
 Num:=0;
 Idx:=0;
 SendStr(AnsiColor(6));
 TypeSlow('Accessing satellite uplink unit:');
 SendStr(AnsiColor(134)+'Û'+AnsiColor(6));
 Delay(3000);
 SendCRLF;
 SendCRLF;
 TypeSlow('SUPLink X-Coordinate.  é ');
 Num:=ReadNumber(AnsiColor(15));
 if (Num>1) and (Num<25) then begin
  SendStr(AnsiColor(6));
  TypeSlow('SUPLink Y-Coordinate.  é ');
  Idx:=ReadNumber(AnsiColor(15));
  if (Idx>1) and (Idx<30) then begin
   SendCRLF;
   SendStr(AnsiColor(6));
   TypeSlow('Positioning satellite for contour radar perception:');
   SendStr(AnsiColor(134)+'Û'+AnsiColor(3));
   Delay(3000);
   SendCRLF;
  end
  else Idx:=0;
 end
 else Num:=0;
end;
{ ViewMissionQuotes - View mission quotes }
procedure ViewMissionQuotes;
var Ch:char;                      { Input character or menu response }
 I:byte;
 J:byte;
begin
 J:=150;
 assign(f_str,quotesfn);
 reset(f_str);
 ClearScreen;
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   SendCRLF;
   SendStr(AnsiColor(6));
   TypeSlow('Accessing mission log:');
   SendStr(AnsiColor(134)+'Û'+AnsiColor(3));
   Delay(3000);
   SendCRLF;
   for I:=J to J+9 do begin
    seek(f_str,I);
    read(f_str,r_str);
    TypeSlow(r_str);
    SendCRLF;
   end;
   if J<=190 then begin
    SendStr(AnsiColor(6));
    TypeSlow('Continue? (Y/n)  é ');
    AskYesNo(Ch,'Y');
    if Ch='Y' then J:=J+10;
   end;
  end;
 until (J=200) or ((Ch='N') or (GameOverFlag or not CommCarrier));
 close(f_str);
end;
{ AnimateMissileLaunch - Animate missile launch }
procedure AnimateMissileLaunch;
var I:byte;
begin
 I:=0;
 SendStr(AnsiColor(12)+AnsiGotoXY(9,I+16)+'UU');
 Delay(200);
 SendStr(AnsiColor(4)+AnsiGotoXY(9,I+15)+'%%');
 Delay(200);
 SendStr(AnsiGotoXY(9,I+17)+'%%');
 Delay(200);
 SendStr(AnsiGotoXY(6,I+16)+'%%');
 Delay(200);
 SendStr(AnsiGotoXY(12,I+16)+'%%');
 Delay(200);
 SendStr(AnsiGotoXY(6,I+15)+'%%');
 Delay(200);
 SendStr(AnsiGotoXY(12,I+17)+'%%');
 Delay(200);
 SendStr(AnsiGotoXY(12,I+15)+'%%');
 Delay(200);
 SendStr(AnsiGotoXY(6,I+17)+'%%');
 Delay(200);
 SendStr(AnsiColor(2)+AnsiGotoXY(3,I+16)+'ww');
 Delay(200);
 SendStr(AnsiGotoXY(15,I+16)+'ww');
 Delay(200);
 SendStr(AnsiGotoXY(9,I+14)+'ww');
 Delay(200);
 SendStr(AnsiGotoXY(9,I+18)+'ww');
 Delay(200);
 SendStr(AnsiGotoXY(6,I+14)+'ww');
 Delay(200);
 SendStr(AnsiGotoXY(12,I+14)+'ww');
 Delay(200);
 SendStr(AnsiGotoXY(6,I+18)+'ww');
 Delay(200);
 SendStr(AnsiGotoXY(12,I+18)+'ww');
 Delay(200);
 SendStr(AnsiGotoXY(3,I+15)+'ww');
 Delay(200);
 SendStr(AnsiGotoXY(3,I+17)+'ww');
 Delay(200);
 SendStr(AnsiGotoXY(15,I+15)+'ww');
 Delay(200);
 SendStr(AnsiGotoXY(15,I+17)+'ww');
 Delay(200);
 SendStr(AnsiGotoXY(1,I+21));
end;
end.
