{ =========================================================================== }
{  OOEVENT.PAS                                                                }
{  Wasteland random events, weather, Oracle, Trader, and hazards              }
{ =========================================================================== }
unit OOEVENT;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
procedure MoveRoamingEntity(Flag:boolean; var PosRec:TPos);
procedure CheckPsychoEncounter(var Ch:char);
procedure BorrowOrStealItem(var Ch:char);
procedure CheckThumperArea;
procedure MeetWastelandOracle;
procedure DescribeCurrentTile(var Num:byte; Flag:boolean);
procedure CheckStormWeather;
procedure CheckShipEncounter;
procedure ShowNearbyCamps;
procedure ApplyRadiationDmg;
procedure UpdateHungerState;
procedure RunRandomEvent;
procedure MeetWastelandTrader;
procedure ShowNearbyNotice;
implementation
uses OOINVEN,OOMOVE,OOLIB,OODISP,OODATE,OOIO,OOCOMM;
function BorrowOrStealCrystals(Num:byte; Amt:longint):boolean; forward;
procedure MonsterAmbushDamage(Num:byte); forward;
procedure TriggerLandmineHit(Num:byte); forward;
procedure TriggerThumperEvent; forward;
procedure ShowTerrainHazard(Num:byte); forward;
procedure ContractDisease(Num:byte); forward;
{ BorrowOrStealCrystals - Borrow or steal crystals }
function BorrowOrStealCrystals(Num:byte; Amt:longint):boolean;
var fill1:byte;                   { Preserve data segment spacing }
 I:byte;
 Factor:real;                     { Factor }
 Found:boolean;                   { Indicates a matching entry }
 Ok:boolean;                      { Result of the current operation }
begin
 Ok:=false;
 Found:=false;
 if Num=17 then begin
  if player2.f122[1]>0 then begin
   if CombineSkills(player.f176,player2.f176) then begin
    SendCRLF;
    SendLn(AnsiColor(10)+player2.f0+' loans you '+IntToStr(Amt)+' crystals to help the squadron.');
    Ok:=true;
   end
   else begin
    Factor:=player.f120[1]/(Amt/5.0)*100.0;
    if Factor>95.0 then Factor:=95.0;
    Found:=true;
    I:=RandByte(90);
    SendCRLF;
    SendStr(AnsiColor(11)+'Stealing!');
    Delay(700);
    SendStr('  Careful!');
    Delay(1200);
    SendStr('  Almost!');
    Delay(1700);
    SendStr('  Just a little more! ... ');
    Delay(2200);
    if I<=Factor then begin
     SendLn(AnsiColor(15)+'GOT IT!');
     Ok:=true;
    end
    else begin
     SendLn(AnsiColor(12)+'OPPS!!');
     Delay(500);
     Ok:=false;
    end;
   end;
  end
  else begin
   Found:=true;
   SendCRLF;
   SendLn(AnsiColor(13)+'You easily snatch the crystals from the carcass.');
   Ok:=true;
  end;
 end
 else begin
  Found:=true;
  if player2.f122[1]>0 then begin
   if CombineSkills(player.f176,player2.f176) then begin
    SendCRLF;
    SendLn(AnsiColor(10)+'Being a squadron member, '+player2.f0+' allows you to borrow the item.');
    Ok:=true;
   end
   else begin
    if (Num=1) or (Num=2) then I:=RandByte(player2.f121+70)
    else I:=RandByte(player2.f121+60);
    SendCRLF;
    SendStr(AnsiColor(11)+'Stealing!');
    Delay(700);
    SendStr('  Careful!');
    Delay(1200);
    SendStr('  Almost!');
    Delay(1700);
    SendStr('  Closer! ... ');
    Delay(2200);
    if I<=player.f120[1] then begin
     SendLn(AnsiColor(15)+'GOT IT!');
     Delay(500);
     Ok:=true;
    end
    else begin
     SendLn(AnsiColor(12)+'OOPS!!');
     Delay(500);
     Ok:=false;
    end;
   end;
  end
  else begin
   SendCRLF;
   SendLn(AnsiColor(6)+'You easily slip the item from the dead body''s pack.');
   Ok:=true;
  end;
 end;
 if not Ok and Found then begin
  SendCRLF;
  SendStr(AnsiColor(12));
  SendLn(player2.f0+' just happens to roll over onto your hand as you try to nab');
  SendLn('the item out from '+PronounHis+' pack!  '+PronounHisCap+' eyes widen as '+PronounHe+
   ' turns and looks you dead');
  SendLn('in the eye!');
  SendCRLF;
  SendLn(AnsiColor(15)+'"Prepare to die, thief!"');
  if AnsiTermActive then SendTermCmd('$5');
  LogBulletin('%','',player2.f0,player.f0);
  Ok:=false;
 end;
 BorrowOrStealCrystals:=Ok;
end;
{ BorrowOrStealItem - Borrow or steal item }
procedure BorrowOrStealItem(var Ch:char);
var I:byte;
 Amt:longint;                     { Amount under consideration }
 J:byte;
 Done:boolean;                    { Loop termination flag }
 Factor:real;                     { Factor }
 Key:char;                        { Key }
 SlotList:Tarray_1_20_of_byte;    { Slot list }
 Line:Str80;                      { Current line of text }
begin
 J:=0;
 for I:=1 to 20 do SlotList[I]:=0;
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   TermLineFlags[5]:=0;
   if SlotList[1]=0 then begin
    ClearScreen;
    ShowPlayerWeapons(player2);
    SendCRLF;
    if CombineSkills(player.f176,player2.f176) then SendStr(AnsiColor(9)+'Borrow which item?  é ')
    else SendStr(AnsiColor(9)+'Steal which item?  é ');
    Line:=ReadLineCRLF;
    if length(Line)>0 then ParseNumList(Line,SlotList);
   end;
   J:=SlotList[1];
   case J of
    1: begin
     if player2.f132[1]>0 then
      if player.f132[1]=0 then begin
       if BorrowOrStealCrystals(J,0) then begin
        if CombineSkills(player.f176,player2.f176) then LogBulletin('.',handnames[player2.f132[1]],player2.f0,
         player.f0)
        else begin
         LogBulletin('$',handnames[player2.f132[1]],player2.f0,'');
         if player2.f122[1]>0 then inc(player.f81,RandLong(200)+100);
        end;
        for I:=1 to 3 do player.f132[I]:=player2.f132[I];
        for I:=1 to 3 do player2.f132[I]:=0;
       end
       else Ch:='#';
      end
      else if player.f138[1]=0 then begin
       if BorrowOrStealCrystals(J,0) then begin
        if CombineSkills(player.f176,player2.f176) then LogBulletin('.',handnames[player2.f132[1]],player2.f0,
         player.f0)
        else begin
         LogBulletin('$',handnames[player2.f132[1]],player2.f0,'');
         if player2.f122[1]>0 then inc(player.f81,RandLong(200)+100);
        end;
        for I:=1 to 3 do player.f138[I]:=player2.f132[I];
        for I:=1 to 3 do player2.f132[I]:=0;
       end
       else Ch:='#';
      end
      else begin
       SendCRLF;
       SendLn(AnsiColor(12)+'You don''t have any room for more weapons');
      end;
    end;
    2: begin
     if player2.f138[1]>0 then
      if player.f132[1]=0 then begin
       if BorrowOrStealCrystals(J,0) then begin
        if CombineSkills(player.f176,player2.f176) then LogBulletin('.',handnames[player2.f138[1]],player2.f0,
         player.f0)
        else begin
         LogBulletin('$',handnames[player2.f138[1]],player2.f0,'');
         if player2.f122[1]>0 then inc(player.f81,RandLong(200)+100);
        end;
        for I:=1 to 3 do player.f132[I]:=player2.f138[I];
        for I:=1 to 3 do player2.f138[I]:=0;
       end
       else Ch:='#';
      end
      else if player.f138[1]=0 then begin
       if BorrowOrStealCrystals(J,0) then begin
        if CombineSkills(player.f176,player2.f176) then LogBulletin('.',handnames[player2.f138[1]],player2.f0,
         player.f0)
        else begin
         LogBulletin('$',handnames[player2.f138[1]],player2.f0,'');
         if player2.f122[1]>0 then inc(player.f81,RandLong(200)+100);
        end;
        for I:=1 to 3 do player.f138[I]:=player2.f138[I];
        for I:=1 to 3 do player2.f138[I]:=0;
       end
       else Ch:='#';
      end
      else begin
       SendCRLF;
       SendLn(AnsiColor(12)+'You don''t have any room for more weapons.');
      end;
    end;
    3: begin
     if (player2.f122[1]<1) or ((player2.f122[1]>0) and CombineSkills(player.f176,player2.f176)) then begin
      if player2.f144[1]>0 then
       if player.f144[1]=0 then begin
        if BorrowOrStealCrystals(J,0) then begin
         if CombineSkills(player.f176,player2.f176) then LogBulletin('.',armournames[player2.f144[1]],player2.f0,
          player.f0)
         else LogBulletin('$',armournames[player2.f144[1]],player2.f0,'');
         for I:=1 to 2 do player.f144[I]:=player2.f144[I];
         for I:=1 to 2 do player2.f144[I]:=0;
        end
        else Ch:='#';
       end
       else begin
        SendCRLF;
        SendLn(AnsiColor(12)+'You are already wearing protective armor.');
       end;
     end
     else begin
      SendCRLF;
      SendLn(AnsiColor(15)+'Stealing armor from a person who is alive and suited would be nearly');
      SendLn('impossible.');
     end;
    end;
    4: begin
     if player2.f122[1]<1 then begin
      if player2.f148>0 then
       if player.f148=0 then begin
        if BorrowOrStealCrystals(J,0) then begin
         if CombineSkills(player.f176,player2.f176) then LogBulletin('.',suitnames[player2.f148],player2.f0,player.f0)
         else LogBulletin('$',suitnames[player2.f148],player2.f0,'');
         player.f148:=player2.f148;
         player2.f148:=0;
        end
        else Ch:='#';
       end
       else begin
        SendCRLF;
        SendLn(AnsiColor(12)+'You are already wearing an outfit.');
       end;
     end
     else begin
      SendCRLF;
      SendLn(AnsiColor(15)+'Stealing an outfit from a person who is alive and suited would be nearly');
      SendLn('impossible.');
     end;
    end;
    5..16: begin
     Done:=false;
     if player2.f149[J-4]>0 then begin
      I:=1;
      repeat
       if player.f149[I]=0 then begin
        Done:=true;
        if BorrowOrStealCrystals(J,0) then begin
         if CombineSkills(player.f176,player2.f176) then LogBulletin('.',itemnames[player2.f149[J-4]],player2.f0,
          player.f0)
         else begin
          LogBulletin('$',itemnames[player2.f149[J-4]],player2.f0,'');
          if player2.f122[1]>0 then inc(player.f81,RandLong(200)+100);
         end;
         player.f149[I]:=player2.f149[J-4];
         if player2.f149[J-4]=6 then begin
          player.f161[I]:=player2.f161[J-4];
          player2.f161[J-4]:=0;
         end;
         player2.f149[J-4]:=0;
        end
        else Ch:='#';
       end;
       inc(I);
      until Done or ((I=MaxCarrySlots(player.f118[1])+1) or (not CommCarrier or GameOverFlag));
      if not Done and (I=MaxCarrySlots(player.f118[1])+1) then begin
       SendCRLF;
       SendLn(AnsiColor(12)+'You don''t have anymore room for equipment.');
      end;
     end;
    end;
    17: begin
     if player2.f77>0 then begin
      SendCRLF;
      SendLn(AnsiColor(14)+player2.f0+' has a total of '+IntToStr(player2.f77)+' water crystals.');
      SendCRLF;
      if CombineSkills(player.f176,player2.f176) then Amt:=ReadNumber(AnsiColor(9)+'How many crystals to borrow?  é ')
      else Amt:=ReadNumber(AnsiColor(9)+'How many crystals to steal?  é ');
      if (Amt>0) and (Amt<=player2.f77) then begin
       if player2.f122[1]>0 then
        if not CombineSkills(player.f176,player2.f176) then begin
         Factor:=player.f120[1]/(Amt/5.0)*100.0;
         if Factor>95.0 then Factor:=95.0;
         SendCRLF;
         SendStr(AnsiColor(14));
         SendLn('You have a '+IntToStr(trunc(Factor))+'% chance of stealing '+IntToStr(Amt)+' crystals.');
         SendCRLF;
         SendStr(AnsiColor(9)+'Attempt to steal them?  é ');
         AskYesNo(Key,'N');
        end
        else Key:='Y';
       if (player2.f122[1]<1) or (Key='Y') then
        if BorrowOrStealCrystals(J,Amt) then begin
         if CombineSkills(player.f176,player2.f176) then LogBulletin('.',IntToStr(Amt)+' crystals',player2.f0,
          player.f0)
         else begin
          LogBulletin('$',IntToStr(Amt)+' crystals',player2.f0,'');
          if player2.f122[1]>0 then inc(player.f81,RandLong(200)+100);
         end;
         SendCRLF;
         inc(player.f77,Amt);
         dec(player2.f77,Amt);
         SendLn(AnsiColor(2)+'You now have a total of '+IntToStr(player.f77)+' crystals.');
        end
        else Ch:='#';
      end;
     end;
    end;
   end;
   for I:=1 to 19 do SlotList[I]:=SlotList[I+1];
   SlotList[20]:=0;
   if (SlotList[1]=0) and (J>0) then PausePrompt;
  end;
 until (J=0) or ((Ch='*') or ((Ch='#') or (not CommCarrier or GameOverFlag)));
 TermLineFlags[8]:=1;
end;
{ MonsterAmbushDamage - Monster ambush damage }
procedure MonsterAmbushDamage(Num:byte);
var I:byte;
 fill1:byte;                      { Preserve data segment spacing }
 Done:boolean;                    { Loop termination flag }
begin
 Done:=false;
 if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
 inc(TermCursorRow,6);
 SendCRLF;
 SendLn(AnsiColor(6)+'Before you have a chance to move, a tremendous cyclone consumes you in');
 SendLn('its eye.  Caught in the cyclone''s frenzy, it rips at your body and tears');
 SendLn('at your pack.  Something strikes you in the head and you lose consciousness.');
 if Num=1 then begin
  SaveMapData(WorldMapFile,r_r33.p2.z);
  repeat
   if IsPassableTile(r_r33.p2.x,r_r33.p2.y) then begin
    player.f115:=r_r33.p2.x;
    player.f116:=r_r33.p2.y;
    player.f114:=r_r33.p2.z;
    Done:=true;
   end
   else begin
    r_r33.p2.x:=RandByte(23)+1;
    r_r33.p2.y:=RandByte(28)+1;
   end;
  until Done;
 end
 else begin
  SaveMapData(WorldMapFile,r_r33.p1.z);
  repeat
   if IsPassableTile(r_r33.p1.x,r_r33.p1.y) then begin
    player.f115:=r_r33.p1.x;
    player.f116:=r_r33.p1.y;
    player.f114:=r_r33.p1.z;
    Done:=true;
   end
   else begin
    r_r33.p1.x:=RandByte(23)+1;
    r_r33.p1.y:=RandByte(28)+1;
   end;
  until Done;
 end;
 r26[CurPlayerRec].f21:=player.f115;
 r26[CurPlayerRec].f22:=player.f116;
 r26[CurPlayerRec].f23:=player.f114;
 r26[CurPlayerRec].f24:=1;
 if player.f122[1]>0 then begin
  player.f122[1]:=player.f122[1]-(RandInt(20)+5);
  if player.f122[1]<1 then player.f122[1]:=1;
 end;
 if player.f85>4 then
  case RandByte(5) of
   1: begin
    if player.f132[1]>0 then begin
     SendCRLF;
     SendLn(AnsiColor(142)+'Your '+handnames[player.f132[1]]+' is ripped from your hand!');
     for I:=1 to 3 do player.f132[I]:=0;
     inc(TermCursorRow,2);
    end;
   end;
   2: begin
    if player.f138[1]>0 then begin
     SendCRLF;
     SendLn(AnsiColor(142)+'Your '+handnames[player.f138[1]]+' is ripped from your hand!');
     for I:=1 to 3 do player.f138[I]:=0;
     inc(TermCursorRow,2);
    end;
   end;
   3: begin
    I:=RandByte(MaxCarrySlots(player.f118[1]));
    if player.f149[I]>0 then begin
     SendCRLF;
     SendLn(AnsiColor(142)+'Your '+itemnames[player.f149[I]]+' is torn from your pack!');
     if player.f149[I]=6 then player.f161[I]:=0;
     player.f149[I]:=0;
     inc(TermCursorRow,2);
    end;
   end;
  end;
 PausePrompt;
 if player.f64 then begin
  NeedRedrawMap:=true;
  DrawLocalMap;
  DescribeCurrentTile(I,NeedRedrawMap);
  TermCursorRow:=15;
 end;
end;
{ MoveRoamingEntity - Move roaming entity }
procedure MoveRoamingEntity(Flag:boolean; var PosRec:TPos);
var fill0:array[1..2] of byte;    { Preserve data segment spacing }
begin
 if Flag then begin
  RandomStepPos(PosRec.x,PosRec.y,false);
  if (map[PosRec.x][PosRec.y]^=#8) and ((player.f114=4) or (player.f114=1)) then PosRec.z:=PosRec.z+1;
  if (map[PosRec.x][PosRec.y]^=#14) and ((player.f114=5) or (player.f114=2)) then PosRec.z:=PosRec.z-1;
 end
 else RandomStepPos(PosRec.x,PosRec.y,false);
end;
{ CheckPsychoEncounter - Check psycho encounter }
procedure CheckPsychoEncounter(var Ch:char);
begin
 if RandByte(100)<25 then begin
  repeat
   Ch:=chr(RandByte(9)+48);
  until Ch<>'5';
  SendLn(DirShortName(Ch)+AnsiColor(2));
  SendCRLF;
  Delay(750);
  if IsPlayerOnline('Project #5') then SendStr('Psycho ')
  else SendStr('Delyria ');
  SendLn('causes you to momentarily lose sense of direction.');
  Delay(1500);
  inc(TermCursorRow,2);
 end
 else SendLn(DirShortName(Ch));
end;
{ TriggerLandmineHit - Trigger landmine hit }
procedure TriggerLandmineHit(Num:byte);
var I:byte;
begin
 Delay(1000);
 if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
 SyncSystemClock;
 if MinutesElapsed(CurJulianDay,today.hour,today.min,wpns[Num].dmg[1],wpns[Num].dmg[2],wpns[Num].dmg[3])>=2 then begin
  inc(TermCursorRow,6);
  SendCRLF;
  SendLn(AnsiColor(12)+'From under your front foot, you hear an unusual click!  A bright flash of');
  SendLn('an explosion blinds you and sends you hurling through the air.  Metal pieces');
  SendLn('from the pressure plate of a landmine burst into you like a hundred ZZETS!!');
  if (player.f122[1]>=25) or (player.f85<=5) then begin
   SendLn('You jerk uncontrollably from the pain as you attempt to reach for your');
   SendLn('backpack for medpacks...');
   dec(player.f122[1],RandInt(40)+30);
   if player.f122[1]<1 then player.f122[1]:=1;
  end
  else begin
   SendLn(AnsiColor(7)+'You jerk uncontrollably from the pain as you attempt to reach for your');
   SendLn('backpack... However, your body goes into shock, and your heart stops.');
   SendLn('Your eyelids never do close...');
   SyncSystemClock;
   player.f216:=CurJulianDay;
   player.f122[1]:=-1;
   WriteGameLog('N','DIED from a landmine!');
  end;
  if player.f144[1]>0 then begin
   dec(player.f146,RandInt(40)+30);
   if player.f146<1 then player.f146:=1;
  end;
  wpns[Num].f0:=0;
  wpns[Num].f1:=0;
  wpns[Num].f2:=0;
  wpns[Num].f3:=0;
  wpns[Num].dmg[1]:=0;
  wpns[Num].dmg[2]:=0;
  wpns[Num].dmg[3]:=0;
  for I:=Num to 29 do wpns[I]:=wpns[I+1];
  TempByte1:=0;
  TempByte2:=0;
  TempByte3:=0;
  TempByte4:=0;
  TempInt1:=0;
  TempInt2:=0;
  TempInt3:=0;
  dec(TotalWeapons);
  PausePrompt;
 end
 else begin
  inc(TermCursorRow,3);
  SendCRLF;
  SendLn(AnsiColor(7)+'From under your front foot, you hear an unusual click!  However, nothing');
  SendLn('happens and you continue on.');
  Delay(500);
 end;
end;
{ TriggerThumperEvent - Trigger Thumper event }
procedure TriggerThumperEvent;
var I:byte;
 Done:boolean;                    { Loop termination flag }
 Ch:char;                         { Input character or menu response }
begin
 Done:=false;
 if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
 SendCRLF;
 Delay(1000);
 SendLn(AnsiColor(14)+'Thump... Thump.');
 Delay(1000);
 SendLn('Thump... Thump.');
 Delay(1000);
 if AnsiTermActive then SendTermCmd('$7');
 SendCRLF;
 SendLn(AnsiColor(12)+'AAAAAAAAAAAAAAAAAAIIIIIIIIIIIIIIIIIIEEEEEEEEEEEEEEEEEEEEEEEE!!!!!!!!!!');
 SendCRLF;
 Delay(650);
 SendLn(AnsiColor(6)+'Something grabs your leg...  You look down and it looks like a monstrous claw');
 SendLn('with squirming maggots crawling all over it!');
 SendCRLF;
 SendLn(AnsiColor(2)+'Another claw oooozing with maggots emerges from the ground and reaches up');
 SendLn('and grabs your face!  You SCREAM in terror as you feel the burning, toxic');
 SendLn('waste sliding down your body.  It burns through your skin and stuns your');
 SendLn('nerves!!');
 WriteGameLog('N','Slimed by NUKEM!!');
 if player.f122[1]>0 then begin
  player.f122[1]:=player.f122[1] div 2-RandInt(10);
  if player.f122[1]<1 then player.f122[1]:=1;
 end;
 if (player.f148=1) or (player.f148=3) then inc(player.f130,25)
 else inc(player.f130,35);
 if player.f130>100 then player.f130:=100;
 repeat
  CheckCompassDir;
  SendCRLF;
  SendStr(AnsiColor(9)+'Run in which direction?  é ');
  repeat
   Ch:=upcase(GetKey);
  until (Ch in ['1'..'4','6'..'9','E','N','S','W']) or (not CommCarrier or GameOverFlag);
  PrintDirName(Ch);
  case Ch of
   '7': begin
    if (map[player.f115-1][player.f116-1]^<>#1) and (map[player.f115-1][player.f116-1]^<>'c') then begin
     Done:=true;
     dec(player.f116);
     dec(player.f115);
    end;
   end;
   'N','8': begin
    if (map[player.f115][player.f116-1]^<>#1) and (map[player.f115][player.f116-1]^<>'c') then begin
     Done:=true;
     dec(player.f116);
    end;
   end;
   '9': begin
    if (map[player.f115+1][player.f116-1]^<>#1) and (map[player.f115+1][player.f116-1]^<>'c') then begin
     Done:=true;
     inc(player.f115);
     dec(player.f116);
    end;
   end;
   'E','6': begin
    if (map[player.f115+1][player.f116]^<>#1) and (map[player.f115+1][player.f116]^<>'c') then begin
     Done:=true;
     inc(player.f115);
    end;
   end;
   '3': begin
    if (map[player.f115+1][player.f116+1]^<>#1) and (map[player.f115+1][player.f116+1]^<>'c') then begin
     Done:=true;
     inc(player.f115);
     inc(player.f116);
    end;
   end;
   'S','2': begin
    if (map[player.f115][player.f116+1]^<>#1) and (map[player.f115][player.f116+1]^<>'c') then begin
     Done:=true;
     inc(player.f116);
    end;
   end;
   '1': begin
    if (map[player.f115-1][player.f116+1]^<>#1) and (map[player.f115-1][player.f116+1]^<>'c') then begin
     Done:=true;
     dec(player.f115);
     inc(player.f116);
    end;
   end;
   'W','4': begin
    if (map[player.f115-1][player.f116]^<>#1) and (map[player.f115-1][player.f116]^<>'c') then begin
     Done:=true;
     dec(player.f115);
    end;
   end;
  end;
  if not Done then begin
   SendCRLF;
   SendLn(AnsiColor(15)+'That direction doesn''t offer an escape route!');
  end;
 until Done or (not CommCarrier or GameOverFlag);
 NeedRedrawMap:=true;
 TermCursorRow:=15;
 if player.f64 then begin
  DrawLocalMap;
  DescribeCurrentTile(I,true);
 end;
end;
{ CheckThumperArea - Check Thumper area }
procedure CheckThumperArea;
var I:byte;
begin
 I:=0;
 while I<=TotalWeapons do
  if (wpns[I].f3=player.f114) and ((wpns[I].f1=player.f115) and ((wpns[I].f2=player.f116) and (player.f117=1)))
   then 
  begin
   case wpns[I].f0 of
    1: begin
     if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
     inc(TermCursorRow,2);
     SendCRLF;
     SendLn(AnsiColor(14)+'Thump... Thump.');
     Delay(400);
    end;
    2: TriggerLandmineHit(I);
    3: begin
    end;
    4: TriggerThumperEvent;
   end;
   I:=TotalWeapons+1;
  end
  else inc(I);
end;
{ MeetWastelandOracle - Meet wasteland oracle }
procedure MeetWastelandOracle;
var I:byte;
 J:integer;
begin
 if RandByte(100)<=5 then RandomStepPos(r_r33.p3.x,r_r33.p3.y,true);
 if player.f115<>r_r33.p3.x then exit;
 if player.f116<>r_r33.p3.y then exit;
 if player.f114<>r_r33.p3.z then exit;
 if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
 SendCRLF;
 Delay(1000);
 SendLn(AnsiColor(11)+'A hazy mist rises from the cold ground and slowly surrounds you.');
 Delay(1000);
 SendCRLF;
 SendLn('Slowly it forms into the shape of an old man''s face.  You have no time');
 SendLn('to think as it speaks:');
 SendCRLF;
 inc(r_r33.f12);
 Delay(2000);
 J:=player.f119+player.f121+player.f124;
 if r_r33.f12>=HydriteThreatMax then begin
  SendLn(AnsiColor(12)+'"The Humans'' petty search for me saddens me dearly.  I have repeatedly');
  SendLn(' tried to assist you in your quests, but to no avail.   Since you do not');
  SendLn(' remember my words, then perhaps you shall remember my actions.  Let this');
  SendLn(' be a lesson in humility to share with others of your kind."');
  PausePrompt;
  SendCRLF;
  SendLn(AnsiColor(11)+'And with that, two bolts of lightning stream from his eyes...');
  Delay(1000);
  SendCRLF;
  SendStr(AnsiColor(12)+'<');
  for J:=1 to 10 do begin
   SendStr(AnsiColor(16)+'Z');
   Delay(250);
  end;
  for J:=1 to 10 do begin
   SendStr(AnsiColor(16)+'z');
   Delay(250);
  end;
  SendLn('aap!!!>');
  SendCRLF;
  SendLn(AnsiColor(11)+'The force of the blast goes deep into your soul, knocking you backwards');
  SendLn('some 20 feet.  You shake the dizziness from your head and rise back to');
  SendLn('your feet.');
  SendCRLF;
  SendLn('The Oracle has vanished.');
  WriteGameLog('N','Cursed by the Oracle on level '+IntToStr(player.f114)+'!!!');
  PausePrompt;
  if player.f118[1]>3 then begin
   J:=RandInt(3);
   dec(player.f118[1],lo(J));
   dec(player.f119,lo(J));
   if player.f118[1]>player.f119 then player.f118[1]:=player.f119;
   UpdatePlayerLevel(true);
  end;
  if player.f120[1]>3 then begin
   J:=RandInt(3);
   dec(player.f120[1],lo(J));
   dec(player.f121,lo(J));
   if player.f120[1]>player.f121 then player.f120[1]:=player.f121;
  end;
  player.f124:=player.f124-RandInt(3);
  dec(player.f77,RandLong(32767));
  if player.f77<0 then player.f77:=0;
  if player.f122[1]>player.f124 then player.f122[1]:=player.f124;
  if player.f138[1]>1 then player.f142:=0
  else if MaxRangedWpnId<player.f132[1] then player.f136:=0;
 end
 else if r_r33.f12>=trunc(HydriteThreatMax*0.7) then begin
  assign(f_str,quotesfn);
  reset(f_str);
  J:=RandByte(8)+89;
  seek(f_str,J);
  read(f_str,r_str);
  SendLn(AnsiColor(12)+'"'+r_str+'"');
  close(f_str);
  SendCRLF;
  SendLn(AnsiColor(11)+'"Bother me no more, for you seek my gifts and not the wisdom that I bring."');
  WriteGameLog('N','Warned by the Oracle on level '+IntToStr(player.f114)+'!!');
  PausePrompt;
 end
 else begin
  J:=player.f119+player.f121+player.f124;
  if J>=200 then begin
   SendLn(AnsiColor(12)+'"I can no longer help you on your journey, young warrior."');
   WriteGameLog('N','Found the Oracle on level '+IntToStr(player.f114)+'.');
   PausePrompt;
  end
  else begin
   if AnsiTermActive then SendTermCmd('$S');
   assign(f_str,quotesfn);
   reset(f_str);
   J:=RandByte(34)+49;
   seek(f_str,J);
   read(f_str,r_str);
   SendLn(AnsiColor(12)+'"'+r_str+'"');
   close(f_str);
   Delay(1500);
   SendCRLF;
   SendLn(AnsiColor(11)+'Stunned by his presence, a power surges through your veins.  The mist seeps');
   SendLn('down into the black ground.  You try to decipher his abstract message.');
   inc(player.f119,RandInt(3));
   player.f118[1]:=player.f119;
   inc(player.f121,RandInt(3));
   player.f120[1]:=player.f121;
   player.f124:=RandInt(3)+player.f124;
   player.f122[1]:=player.f124;
   player.f130:=0;
   player.f131:=0;
   player.f77:=RandLong(32000)+player.f77;
   inc(player.f77,15000);
   if player.f77>1000000 then player.f77:=1000000;
   player.f173:=0;
   player.f81:=RandLong(10000)+player.f81;
   SendCRLF;
   SendLn(AnsiColor(15)+'You have witnessed the Oracle...');
   TermLineFlags[8]:=1;
   WriteGameLog('N','Blessed by the Oracle on level '+IntToStr(player.f114)+'!');
   PausePrompt;
  end;
 end;
 r_r33.p3.x:=RandByte(25);
 r_r33.p3.y:=RandByte(30);
 r_r33.p3.z:=RandByte(5);
 NeedRedrawMap:=true;
 if player.f64 then begin
  DrawLocalMap;
  NeedRedrawMap:=false;
  DescribeCurrentTile(I,true);
 end;
end;
{ CheckStormWeather - Check storm weather }
procedure CheckStormWeather;
var I:byte;
 Done:boolean;                    { Loop termination flag }
begin
 GetDayIndex(I);
 if player.f115<StormMinX then exit;
 if player.f115>StormMinX+4 then exit;
 if player.f116<StormMinY then exit;
 if player.f116>StormMinY+4 then exit;
 if player.f114<=1 then exit;
 if player.f117=4 then exit;
 if I<=0 then exit;
 if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
 SendCRLF;
 inc(TermCursorRow,2);
 case I of
  1: begin
   SendLn(AnsiColor(12)+'You are in the midst of very strong winds!');
   Done:=false;
   if RandByte(100)<=10 then begin
    SendCRLF;
    if RandByte(2)=1 then begin
     if RandByte(2)=1 then begin
      if player.f132[1]>0 then begin
       inc(TermCursorRow,2);
       Done:=true;
       SendLn(AnsiColor(14)+'(A massive gust of wind strips your '+handnames[player.f132[1]]+' from your hand!)');
       player.f132[1]:=0;
       player.f134:=0;
       player.f136:=0;
      end;
     end
     else if player.f138[1]>0 then begin
      inc(TermCursorRow,2);
      SendLn(AnsiColor(14)+'(A massive gust of wind strips your '+handnames[player.f138[1]]+' from your grasp!)');
      player.f138[1]:=0;
      player.f140:=0;
      player.f142:=0;
      Done:=true;
     end;
    end
    else begin
     I:=0;
     Done:=false;
     repeat
      I:=I+1;
      if player.f149[I]>0 then Done:=true;
     until (MaxCarrySlots(player.f118[1])=I) or Done;
     if Done then begin
      inc(TermCursorRow,2);
      SendLn(AnsiColor(14)+'(A massive gust of wind rips your '+itemnames[player.f149[I]]+' from your pack!)');
      if player.f149[I]=6 then player.f161[I]:=0;
      player.f149[I]:=0;
     end;
    end;
    if not Done then dec(TermCursorRow);
   end;
  end;
  2: begin
   SendLn(AnsiColor(12)+'You have entered the eye of a dust storm!');
   if (player.f148=1) or ((player.f148=3) or HasItemType(9)) then inc(player.f130,random(2))
   else inc(player.f130,RandByte(2));
  end;
  3: begin
   SendLn(AnsiColor(12)+'A white gas of radiation swirls about you in this storm.');
   if (player.f148=1) or ((player.f148=3) or HasItemType(9)) then inc(player.f130,random(3))
   else inc(player.f130,RandByte(6));
  end;
  4: begin
   SendLn(AnsiColor(12)+'You find yourself engulfed in an acid-rain storm!');
   dec(player.f122[1]);
   UpdateTermHP;
   if (player.f148=1) or ((player.f148=3) or HasItemType(9)) then inc(player.f130,random(3))
   else inc(player.f130,RandByte(4));
   if (player.f122[1]<1) and (player.f216=0) then begin
    inc(TermCursorRow,5);
    SendCRLF;
    SendLn('Your tongue detaches from your gaping mouth as the acid from the rain');
    SendLn('eats into your brain.');
    WriteGameLog('N','DIED in an acid-rain storm!');
    SyncSystemClock;
    player.f216:=CurJulianDay;
    PausePrompt;
   end;
  end;
  5: begin
   SendLn(AnsiColor(12)+'Clouds overhead rumble with thunder and streak of lightning!');
   if (RandByte(100)<=10) and (((player.f132[1]>3) and (player.f136>0)) or ((player.f138[1]>3) and (player.f142>0))) 
  then begin
    inc(TermCursorRow,2);
    SendLn('And instantly, without warning, a bolt of lightning strikes');
    if (player.f132[1]>3) and (player.f136>0) then begin
     SendLn('your '+handnames[player.f132[1]]+', completely draining it of its power.');
     player.f136:=0;
    end
    else begin
     SendLn('your '+handnames[player.f138[1]]+', completely draining it of its power.');
     player.f142:=0;
    end;
   end;
  end;
  6: begin
   SendLn(AnsiColor(12)+'Ice chunks pound on you as you trek through a hail storm!');
   dec(player.f122[1],2);
   UpdateTermHP;
   if (player.f122[1]<1) and (player.f216=0) then begin
    inc(TermCursorRow,6);
    SendCRLF;
    SendCRLF;
    SendLn('Your hand grasps into the air as you are buried alive in this viscious');
    SendLn('hail storm.  Your last breath steals your soul as the skin on your face');
    SendLn('turns an icy blue.');
    WriteGameLog('N','DIED in a hail storm!');
    SyncSystemClock;
    player.f216:=CurJulianDay;
    PausePrompt;
   end;
  end;
 end;
 if player.f130>100 then player.f130:=100;
end;
{ ShowTerrainHazard - Show terrain hazard }
procedure ShowTerrainHazard(Num:byte);
begin
 if player.f64 then begin
  SendStr(AnsiGotoXY(3,10)+'                                                                          ');
  SendStr(AnsiGotoXY(3,11)+'                                                                          ');
  SendStr(AnsiGotoXY(3,10)+AnsiColor(11));
 end
 else SendLn(AnsiColor(11));
 case map[player.f115][player.f116]^ of
  #7: begin
   if (Num=7) or (Num=99) then SendLnAbort('Explosion hole!')
   else begin
    if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
    inc(TermCursorRow,3);
    if player.f148<>3 then begin
     inc(TermCursorRow);
     SendCRLF;
     if AnsiTermActive then SendTermCmd('$U');
     SendLn(AnsiColor(6)+'WHOOOAA-OOF!  You stumble down into a small explosion hole, about 10 feet');
     SendLn('deep.  Although not as severe as the pits in the wastelands, you do suffer');
     SendLn('a few scratches and bruises.');
     dec(player.f122[1],RandInt(5));
     if player.f122[1]<1 then player.f122[1]:=1;
     UpdateTermHP;
    end
    else begin
     SendCRLF;
     SendLn(AnsiColor(6)+'Safe from falling down a hole, your Anti-G Suit hovers you over the');
     SendLn('explosion pit in the floor.');
    end;
   end;
  end;
  #16: begin
   if player.f63 or (Num=16) then SendLnAbort('Laser-lock doorway.')
   else begin
    SendLnAbort('A thick, steel-protected doorway with an odd symbol painted on it perks');
    if player.f64 then SendStr(AnsiGotoXY(3,11));
    SendLnAbort('your curiousity.');
   end;
  end;
  #17: begin
   if player.f63 or (Num=17) then SendLnAbort('Hidden door!')
   else begin
    SendLnAbort('A small niche in the usual bland wall suggests a secret entrance or a');
    if player.f64 then SendStr(AnsiGotoXY(3,11));
    SendLnAbort('hidden door.');
   end;
  end;
  #19: begin
   if player.f63 or (Num=19) then SendLnAbort('Guard post.')
   else begin
    SendLnAbort('A small platform raised above the floor, with metal-detecting capabilities,');
    if player.f64 then SendStr(AnsiGotoXY(3,11));
    SendLnAbort('was once a guard station that monitored employees as well as visitors.');
   end;
  end;
  #20: begin
   if player.f63 or (Num=20) then SendLnAbort('Cell doorway.')
   else begin
    SendLnAbort('Bolted securely to the concrete floor, electrified bars protect an area');
    if player.f64 then SendStr(AnsiGotoXY(3,11));
    SendLnAbort('into this cell doorway.');
   end;
  end;
  #21: begin
   if player.f63 or (Num=21) then SendLnAbort('Gaseous area.')
   else begin
    SendLnAbort('Quickly suffacating the oxygen supply, an unknown gaseous form drifts');
    if player.f64 then SendStr(AnsiGotoXY(3,11));
    SendLnAbort('aimlessly throughout the room.');
   end;
   if not HasItemType(9) then begin
    if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
    inc(TermCursorRow,2);
    SendCRLF;
    SendLn(AnsiColor(2)+'A deadly gas whisks into your lungs and begins to choke you!');
    if AnsiTermActive then SendTermCmd('$A');
    dec(player.f122[1],RandInt(10)+5);
    if (player.f122[1]<1) and (player.f216=0) then begin
     WriteGameLog('N','DIED from instantaneous combustion!');
     SyncSystemClock;
     player.f216:=CurJulianDay;
     SendCRLF;
     SendLn(AnsiColor(12)+'The fatal gas flows into your bloodstream and builds up an extreme');
     SendLn('amount of pressure in your system.  Instantaneous combustion...');
     PausePrompt;
    end;
   end
   else begin
    if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
    inc(TermCursorRow,2);
    SendCRLF;
    SendLn(AnsiColor(14)+'Your gasmask safely filters the fatal gas from the oxygen in this area.');
    Delay(250);
   end;
  end;
  #22: begin
   if player.f63 or (Num=22) then SendLnAbort('Rubble.')
   else SendLnAbort('Trash and rubble are scattered about on the hard floor.');
  end;
  #23: begin
   if player.f63 or (Num=23) then SendLnAbort('Fence.')
   else begin
    SendLnAbort('A barbwire fence, crudely constructed, attempts to block off an area');
    if player.f64 then SendStr(AnsiGotoXY(3,11));
    SendLnAbort('behind it.  However, the rickety fence can only keep small animals away.');
   end;
  end;
  #24: begin
   if player.f63 or (Num=24) then SendLnAbort('Empty floorspace.')
   else SendLnAbort('A concrete floor feels solid beneath your feet.');
  end;
  #25: begin
   if player.f63 or (Num=25) then SendLnAbort('Entrance/Exit doorway.')
   else begin
    SendLnAbort('A small display to the right of the doorway reads "ENTRANCE/EXIT", all');
    if player.f64 then SendStr(AnsiGotoXY(3,11));
    SendLnAbort('assuming on your direction to or from the building.');
   end;
  end;
  '''': begin
   if player.f63 or (Num=39) then SendLnAbort('Trap plate.')
   else begin
    SendLnAbort('A small trap-plate door looks as though it were to lead down into a');
    if player.f64 then SendStr(AnsiGotoXY(3,11));
    SendLnAbort('shallow underground room.  A foreign wave sensor hums with activity.');
   end;
  end;
 end;
end;
{ CheckShipEncounter - Check ship encounter }
procedure CheckShipEncounter;
begin
 if (player.f115=r_r33.p1.x) and ((player.f116=r_r33.p1.y) and ((player.f114=r_r33.p1.z) and (player.f117=1))) then 
  MonsterAmbushDamage(1)
 else if (player.f115=r_r33.p2.x) and ((player.f116=r_r33.p2.y) and ((player.f114=r_r33.p2.z) and (player.f117=1))) 
  then MonsterAmbushDamage(2);
end;
{ DescribeCurrentTile - Describe current tile }
procedure DescribeCurrentTile(var Num:byte; Flag:boolean);
var I:byte;
 Found:boolean;                   { Indicates a matching entry }
begin
 if player.f64 then begin
  if Flag then
   if not AnsiTermActive then begin
    SendStr(AnsiGotoXY(1,9));
    SendLn(AnsiColor(1)+'ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿');
    SendLn('³                                                                           ³');
    SendLn('³                                                                           ³');
    SendLn(AnsiColor(1)+'ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ');
   end
   else SendTermCmd('#T');
  SendStr(AnsiGotoXY(3,10)+'                                                                          ');
  SendStr(AnsiGotoXY(3,11)+'                                                                          ');
  SendStr(AnsiGotoXY(3,10)+AnsiColor(11));
 end
 else SendLn(AnsiColor(11));
 if Num=99 then begin
  Found:=player.f63;
  if player.f63 then player.f63:=false;
 end;
 if player.f117=4 then ShowTerrainHazard(Num)
 else if AnsiTermActive and (map[player.f115][player.f116]^<>#7) then SendTermCmd('#D'+IntToStr(ord(
  map[player.f115][player.f116]^)))
 else
  case map[player.f115][player.f116]^ of
   #2: begin
    if player.f63 or (Num=2) then SendLn('Barren wasteland.')
    else begin
     SendLnAbort('Crumbling walls of ancient cities scatter the plains, and smoke lazily');
     if player.f64 then SendStr(AnsiGotoXY(3,11));
     SendLnAbort('rises from the destructed relics of the past.');
    end;
   end;
   #3: begin
    if player.f63 or (Num=3) then SendLn('Desert.')
    else begin
     SendLnAbort('Coldness creeps upon you like death in this vast range of empty desert.');
     if player.f64 then SendStr(AnsiGotoXY(3,11));
     SendLnAbort('Harsh winds rip sand against your body like tiny shards of glass.');
    end;
   end;
   #4: begin
    if player.f63 or (Num=4) then SendLn('Swamps.')
    else begin
     SendLnAbort('The black muck from the swamp slithers between your toes as you make your');
     if player.f64 then SendStr(AnsiGotoXY(3,11));
     SendLnAbort('way through the bubbling slime.');
    end;
   end;
   #5: begin
    if player.f63 or (Num=5) then SendLn('Mountains.')
    else begin
     SendLnAbort('High upon the scorched mountains, small blackening caves can be seen.');
     if player.f64 then SendStr(AnsiGotoXY(3,11));
     SendLnAbort('Possibly lurking within, horrible creatures wait for your trespassing.');
    end;
   end;
   #6: begin
    if player.f63 or (Num=6) then SendLn('Flatlands.')
    else SendLnAbort('A mist glides along the flat terrain and summons you forward.');
   end;
   #7: begin
    if AnsiTermActive then SendTermCmd('#P');
    if player.f64 then SendStr(AnsiGotoXY(3,10));
    SendLn(AnsiColor(11)+'20 foot pit!');
    if (Num<>7) and (Num<>99) then begin
     if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
     inc(TermCursorRow,4);
     if player.f148<>3 then begin
      if AnsiTermActive then SendTermCmd('$U');
      SendCRLF;
      SendLn(AnsiColor(6)+'AARGH!  The ground crumbles inward and sucks you down into a 20 foot pit!');
      if player.f122[1]>0 then begin
       dec(player.f122[1],RandInt(15));
       if player.f122[1]<1 then player.f122[1]:=1;
      end;
      if (RandByte(100)<=20) and (player.f114<5) then begin
       SaveMapData(WorldMapFile,player.f114+1);
       if map[player.f115][player.f116]^<>#1 then begin
        SendLn('On the bottom, you land in an oozy pool of mud.  You then realize you are');
        SendLn('stuck in quicksand as it slips you into its muddy blackness.  As you struggle');
        SendLn('to hold your breath, the black slime drops you into the next level!');
        PausePrompt;
        inc(player.f114);
        NeedRedrawMap:=true;
        TermCursorRow:=15;
        if player.f64 then begin
         DrawLocalMap;
         DescribeCurrentTile(I,true);
        end;
       end
       else begin
        SaveMapData(WorldMapFile,player.f114);
        SendLn('You land on the bottom and slowly pick yourself up.  You carefully ascend');
        SendLn('back to the surface.');
       end;
      end
      else begin
       SendLn('You land on the bottom and slowly pick yourself up.  You carefully ascend');
       SendLn('back to the surface.');
      end;
      UpdateTermHP;
     end
     else begin
      dec(TermCursorRow);
      SendCRLF;
      SendLn(AnsiColor(6)+'Hovering at a stable level with your Anti-G Suit outfit, you safely pass');
      SendLn('over the blackness of a 20 foot pit.');
      Delay(700);
     end;
    end;
   end;
   #8: begin
    if player.f63 or (Num=8) then SendLn('Hole down.')
    else SendLnAbort('A small hole in the ground leads down into a realm of darkness.');
   end;
   #9: begin
    SendLnAbort('From the pre-war years, an Airforce Base lies half buried from nuclear');
    if player.f64 then SendStr(AnsiGotoXY(3,11));
    SendLnAbort('ash and metallic scraps.');
   end;
   #10: SendLnAbort('A disabled missile silo remains intact from heavy bombing in this area.');
   #11: begin
    if player.f63 or (Num=11) then SendLn('Radiation Dump.')
    else begin
     SendLnAbort('In an effortless HeXonium attempt to clean the wastelands, radiation dumps');
     if player.f64 then SendStr(AnsiGotoXY(3,11));
     SendLnAbort('lay wretched with oozing radioactive substances forming.');
    end;
   end;
   #12: begin
    if player.f63 or (Num=12) then SendLn('Unmarked Road.')
    else SendLnAbort('This unmarked road is littered with dead shrubs and rotting vegatation.');
   end;
   #13: SendLnAbort('Darkness swirls around the infamous and towering Hydrite Prison.');
   #14: begin
    if player.f63 or (Num=14) then SendLn('Hole up.')
    else SendLnAbort('As you look up, you notice a small hole that leads upwards.');
   end;
   #15: begin
    if player.f63 or (Num=15) then SendLn('Stream.')
    else SendLnAbort('You cautiously wade through the black murky water of this shallow stream.');
   end;
  end;
 if Num=99 then player.f63:=Found;
 Num:=ord(map[player.f115][player.f116]^);
end;
{ ShowNearbyCamps - Show nearby camps }
procedure ShowNearbyCamps;
var I:byte;
 Found:boolean;                   { Indicates a matching entry }
begin
 Found:=true;
 TermLineFlags[5]:=0;
 for I:=1 to TotalPlayers do
  if (r26[I].f0<>player.f0) and ((r26[I].f21=player.f115) and ((r26[I].f22=player.f116) and ((r26[I].f23=
  player.f114) and ((r26[I].f24<>2) and (r26[I].f24=player.f117))))) then begin
   if Found then begin
    SendCRLF;
    SendLn(AnsiColor(15)+'Nearby Camps:');
    SendLn(AnsiColor(1)+'~~~~~~~~~~~~');
    inc(TermCursorRow,3);
    Found:=false;
   end;
   SendStrAbort(AnsiColor(11)+IntToStr(I)+') '+r26[I].f0);
   if not r26[I].f25 then SendLnAbort(AnsiColor(3)+'  ['+AnsiColor(143)+'Alive'+AnsiColor(3)+']')
   else SendLnAbort(AnsiColor(3)+'  [Deceased]');
   inc(TermCursorRow);
  end;
end;
{ ShowNearbyNotice - Show nearby notice }
procedure ShowNearbyNotice;
var I:integer;
 Done:boolean;                    { Loop termination flag }
 Found:boolean;                   { Indicates a matching entry }
begin
 Done:=false;
 Found:=false;
 I:=0;
 repeat
  inc(I);
  if (r26[I].f0<>player.f0) and ((r26[I].f21=player.f115) and ((r26[I].f22=player.f116) and ((r26[I].f23=
  player.f114) and ((r26[I].f24<>2) and (r26[I].f24=player.f117))))) then Done:=true;
 until Done or (TotalPlayers=I);
 if TotalItems>0 then begin
  I:=0;
  repeat
   inc(I);
   if (armptr[I]^.f7=player.f114) and ((armptr[I]^.f5=player.f115) and ((armptr[I]^.f6=player.f116) and (
  armptr[I]^.f8=player.f117))) then Found:=true;
  until Found or (I=TotalItems);
 end;
 if Done or Found then begin
  SendCRLF;
  if Done and Found then SendLn(AnsiColor(2)+'Camps/Items nearby.')
  else if Done then SendLn(AnsiColor(2)+'Camps nearby.')
  else SendLn(AnsiColor(2)+'Items nearby.');
 end;
end;
{ ApplyRadiationDmg - Apply radiation damage }
procedure ApplyRadiationDmg;
var I:integer;
 J:byte;
begin
 I:=RandInt(100)-player.f118[1] shr 1;
 J:=0;
 case I of
  55..70: J:=random(2);
  71..80: J:=random(3);
  81..999: J:=random(4);
  else
   J:=0;
 end;
 if ((player.f148=1) or (player.f148=3)) and (J>0) then J:=J shr 1;
 if (player.f148=2) and (J>0) then J:=J-J shr 1;
 if J<0 then J:=0;
 if map[player.f115][player.f116]^=#11 then J:=1;
 inc(player.f130,J);
 if player.f130>100 then player.f130:=100;
 if (player.f130>80) and (RandByte(100)<=30) then begin
  if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
  inc(TermCursorRow,2);
  SendCRLF;
  SendLn(AnsiColor(12)+'The radiation from within you starts to eat its way out!');
  J:=RandByte(3);
  dec(player.f122[1],J);
  if player.f124>3 then dec(player.f124,J);
  if (player.f122[1]<1) and (player.f216=0) then begin
   WriteGameLog('N','DIED from excessive radiation!!');
   SyncSystemClock;
   player.f216:=CurJulianDay;
  end;
 end;
 CheckLowHealthWarn(5,true);
end;
{ UpdateHungerState - Update hunger state }
procedure UpdateHungerState;
begin
 if player.f131=4 then inc(player.f173,3)
 else if player.f117=4 then begin
  if RandByte(100)>=80 then inc(player.f173);
 end
 else inc(player.f173);
 if not player.f64 then begin
  if player.f173=HungerThreshold then SendLn(chr(LineFeedChar)+AnsiColor(15)+'You are a little hungry.');
  if HungerThreshold+45=player.f173 then SendLn(chr(LineFeedChar)+AnsiColor(15)+'You are hungry.');
  if HungerThreshold+90=player.f173 then SendLn(chr(LineFeedChar)+AnsiColor(15)+'You are extremely hungry!');
 end;
 if HungerThreshold+169<player.f173 then begin
  player.f173:=HungerThreshold+170;
  if not player.f64 then begin
   SendCRLF;
   SendLn(AnsiColor(12)+'You are DYING of hunger!');
  end;
  dec(player.f122[1]);
  if (player.f122[1]<1) and (player.f216=0) then begin
   if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
   SendCRLF;
   Delay(1000);
   SendLn('Due to lack of nutrients, your body begins to have convulsions and your');
   SendLn('stomach bloats.');
   Delay(1000);
   SendCRLF;
   SendLn('As the vultures circle overhead, your only choice is to feed upon yourself.');
   SendLn('The cakey flesh caught between your teeth makes you realize there is nothing');
   SendLn('more to live for...');
   WriteGameLog('N','DIED of hunger!');
   SyncSystemClock;
   player.f216:=CurJulianDay;
   PausePrompt;
  end;
 end;
 if ((player.f173=HungerThreshold) or ((HungerThreshold+80=player.f173) or ((HungerThreshold+125=player.f173) or (
  HungerThreshold+169<player.f173)))) and (
  player.f117=4) then inc(player.f173);
 CheckLowHealthWarn(4,true);
end;
{ ContractDisease - Contract disease }
procedure ContractDisease(Num:byte);
begin
 if player.f185[Num]=0 then begin
  if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
  inc(TermCursorRow,2);
  SendCRLF;
  if Num<>10 then begin
   SendLn(AnsiColor(2)+'You have contracted '+diseasenames[Num]+'!');
   player.f131:=Num;
  end;
 end;
end;
{ RunRandomEvent - Run random event }
procedure RunRandomEvent;
var fill0:array[1..2] of byte;    { Preserve data segment spacing }
begin
 CheckLowHealthWarn(6,true);
 if player.f85<=3 then exit;
 if RandInt(1000)>50 then exit;
 if player.f118[1]>RandInt(80) then exit;
 case map[player.f115][player.f116]^ of
  #2: if player.f131<>4 then ContractDisease(4);
  #3: begin
   if player.f131<>4 then ContractDisease(4);
   if (player.f131<>4) and (player.f131<>8) then ContractDisease(8);
  end;
  #4: begin
   if player.f131<>1 then begin
    ContractDisease(1);
    if (player.f131<>1) and (player.f131<>2) then begin
     ContractDisease(2);
     if (player.f131<>2) and (player.f131<>9) then ContractDisease(9);
    end;
   end;
  end;
  #5: begin
   if player.f131<>1 then begin
    ContractDisease(1);
    if (player.f131<>1) and (player.f131<>7) then ContractDisease(7);
   end;
  end;
  #6: begin
   if player.f131<>4 then begin
    ContractDisease(4);
    if (player.f131<>4) and (player.f131<>1) then ContractDisease(1);
   end;
  end;
  #7: begin
   if player.f131<>5 then begin
    ContractDisease(5);
    if (player.f131<>5) and (player.f131<>7) then begin
     ContractDisease(7);
     if (player.f131<>7) and (player.f131<>8) then ContractDisease(8);
    end;
   end;
  end;
  #11: begin
   if player.f131<>5 then begin
    ContractDisease(5);
    if (player.f131<>5) and (player.f131<>4) then ContractDisease(4);
   end;
  end;
  #15: begin
   if player.f131<>3 then begin
    ContractDisease(3);
    if (player.f131<>3) and (player.f131<>2) then begin
     ContractDisease(2);
     if (player.f131<>2) and (player.f131<>1) then ContractDisease(1);
    end;
   end;
  end;
  #21: if player.f131<>10 then ContractDisease(10);
 end;
end;
{ MeetWastelandTrader - Meet wasteland trader }
procedure MeetWastelandTrader;
var I:byte;
 J:byte;
 K:byte;
 Done:boolean;                    { Loop termination flag }
 Idx:byte;                        { Selected entry number }
 fill5:byte;                      { Preserve data segment spacing }
 Slot:byte;                       { Slot }
 Ch:char;                         { Input character or menu response }
 Key:char;                        { Key }
 Found:boolean;                   { Indicates a matching entry }
 Ok:boolean;                      { Result of the current operation }
 Line:Str20;                      { Current line of text }
 fill20:byte;                     { Preserve data segment spacing }
 Finished:boolean;                { Finished }
 Valid:boolean;                   { Valid }
 Flag:boolean;                    { indicator }
 Done2:boolean;                   { Done2 }
 SlotList:array[1..1] of byte;    { Slot list }
begin
 if RandByte(100)<=5 then RandomStepPos(r_r33.p4.x,r_r33.p4.y,false);
 if player.f115<>r_r33.p4.x then exit;
 if player.f116<>r_r33.p4.y then exit;
 if player.f114<>r_r33.p4.z then exit;
 if player.f117<>1 then exit;
 Delay(1000);
 if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
 inc(TermCursorRow,6);
 SendCRLF;
 SendStr(AnsiColor(14));
 case RandByte(3) of
  1: SendLn('A melancholy whisper catches your perked ears:');
  2: SendLn('A hushed silence ceases all sounds:');
  3: SendLn('A shrieking cry echoes from all directions:');
 end;
 SendCRLF;
 SendStr(AnsiColor(15));
 case RandByte(3) of
  1: SendLn('"Fowl, Human...I have some tasty meat for you...this a''way."');
  2: SendLn('"If your fortune is to be told, let it be known..."');
  3: SendLn('"FOOL!  YOU WISH TO DISRUPT MY SUMMONINGS?!"');
 end;
 SendCRLF;
 SendStr(AnsiColor(14)+'Do you wish to listen to this strange voice?  é ');
 AskYesNo(Ch,'N');
 if Ch='Y' then begin
  ClearScreen;
  if AnsiTermActive then SendTermCmd('$F');
  SendLn(AnsiColor(3)+'You are seemingly swept off your feet as you are mysteriously led to a');
  SendStr('nearby tent.  A haunting chant of '+AnsiColor(130)+'"AURORA" ');
  SendLn(AnsiColor(3)+'whispers from the cloth shelter.');
  SendLn('As you carefully open the flapdoor, you wince at the sight of a grotesquely');
  SendLn('deformed woman whose age is beyond guess.  Her purple flowing robes and');
  SendLn('scaly long fingers suggest that of a Hydrite, but her ears are clearly');
  SendLn('Humanoid.  A chill slowly curls down your back as her glowing green eyes');
  SendLn('stare at you.');
  SendCRLF;
  SendLn(AnsiColor(10)+'"Ask me any question, mortal, and I shall try to answer you as accurately as');
  SendLn('I can...however, this MIND is not as young as my BODY," the witch slithers');
  SendLn('as her tongue caresses her scarred lips.');
  PausePrompt;
  ClearScreen;
  I:=RandByte(5);
  SendLn(AnsiColor(3)+'Do you wish to ask her about...');
  SendCRLF;
  case I of
   1: begin
    SendLn(AnsiColor(11)+'-[1]  '+AnsiColor(3)+'...the hideout of a recruit?');
    SendLn(AnsiColor(11)+'-[2]  '+AnsiColor(3)+'...the location of a base?');
    SendLn(AnsiColor(11)+'-[3]  '+AnsiColor(3)+'...the whereabouts of the Oracle?');
   end;
   2: begin
    SendLn(AnsiColor(11)+'-[1]  '+AnsiColor(3)+'...creatures knowledgable of the Oracle?');
    SendLn(AnsiColor(11)+'-[2]  '+AnsiColor(3)+'...Overkill himself?');
    SendLn(AnsiColor(11)+'-[3]  '+AnsiColor(3)+'...the Hydrite Prison?');
   end;
   3: begin
    SendLn(AnsiColor(11)+'-[1]  '+AnsiColor(3)+'...the dwellings of Nukem?');
    SendLn(AnsiColor(11)+'-[2]  '+AnsiColor(3)+'...future attacks on the Gate Guard?');
    SendLn(AnsiColor(11)+'-[3]  '+AnsiColor(3)+'...various Influx colors?');
   end;
   4: begin
    SendLn(AnsiColor(11)+'-[1]  '+AnsiColor(3)+'...launch code for the missile silos?');
    SendLn(AnsiColor(11)+'-[2]  '+AnsiColor(3)+'...which colored keys match cells?');
    SendLn(AnsiColor(11)+'-[3]  '+AnsiColor(3)+'...the location of the code keys?');
   end;
   5: begin
    SendLn(AnsiColor(11)+'-[1]  '+AnsiColor(3)+'...the Hydrite homing/transmitter device?');
    SendLn(AnsiColor(11)+'-[2]  '+AnsiColor(3)+'...the mission log inside the missile silo?');
    SendLn(AnsiColor(11)+'-[3]  '+AnsiColor(3)+'...the mysteries of the airforce bases?');
   end;
  end;
  SendCRLF;
  J:=ReadNumber(AnsiColor(9)+'-<Aurora>  é ');
  if (J>=1) and (J<=3) then begin
   SendCRLF;
   SendLn(AnsiColor(5)+'A mauve crystal, the largest you''ve ever seen, hovers over the rickety');
   SendLn('table in front of the witch.  Her green eyes shade to a red-rat color');
   SendLn('and her gaze fixes upon you:');
   SendCRLF;
   K:=RandByte(5);
   SendStr(AnsiColor(6));
   case K of
    1: SendLn('"I can answer your question for a mere 75,000 crystals, meat."');
    2: SendLn('"To answer such a secret query, I want part of your energy...2 hit points."');
    3: SendLn('"I am weak these days, Human.  Offer me 2 strength points..."');
    4: SendLn('"Ahhh...high fortune comes high price.  I require all your items."');
    5: SendLn('"Majik is not cheap, Human.  I can foretell the answer for your life."');
   end;
   SendCRLF;
   SendStr(AnsiColor(9)+'Do you wish to accept her price?  é ');
   AskYesNo(Key,'N');
   if Key='Y' then begin
    SendCRLF;
    SendLn(AnsiColor(3)+'Aurora tweaks her red eyes as her body begins to convulse.  Foam appears');
    SendLn('from her black mouth and her tongue writhes to escape.  The whites of her');
    SendLn('eyes are swallowed by the protruding veins that connect to the brain.  She');
    SendLn('speaks in a haunting voice...');
    Ok:=true;
    case K of
     1: if player.f77<75000 then Ok:=false;
     2: if player.f122[1]<3 then Ok:=false;
     3: if player.f118[1]<20 then Ok:=false;
     4: if (player.f132[1]=0) or (player.f138[1]=0) then Ok:=false;
     5: begin
     end;
    end;
    if Ok then begin
     case I of
      1: begin
       case J of
        1: begin
         SelectPlayer(8,Line);
         if length(Line)>0 then begin
          if FindPlayerByName(true,Line) then begin
           seek(f_player,OpponentRecNum);
           read(f_player,player2);
           SendCRLF;
           if player2.f114>=10 then begin
            SendLn(AnsiColor(14)+'"'+player2.f0+' is roaming the halls of an airforce base, but their');
            SendLn('exact location is cloudy to me."');
           end
           else SendLn(AnsiColor(14)+'"'+player2.f0+' is at the coordinates of ('+IntToStr(player2.f115)+','+
  IntToStr(player2.f116)+','+IntToStr(player2.f114)+')!"');
           PausePrompt;
          end
          else ShowAlert('"Name or no name...I still get the price that you accepted!!" Aurora cackles.');
         end
         else ShowAlert('"Name or no name...I still get the price that you accepted!!" Aurora cackles.');
        end;
        2: begin
         SendCRLF;
         SendStr(AnsiColor(11)+'What is the exact name of the base?  é ');
         Line:=UpStr(ReadLineCRLF);
         Found:=false;
         if length(Line)>0 then begin
          for Slot:=1 to 40 do
           if bases[Slot].f0=Line then begin
            SendCRLF;
            SendLn(AnsiColor(14)+'"'+bases[Slot].f0+' is perched upon ('+IntToStr(bases[Slot].f21)+','+IntToStr(
  bases[Slot].f22)+','+IntToStr(bases[Slot].f23)+')!"');
            Found:=true;
            PausePrompt;
           end;
          if not Found then ShowAlert('"My power is only useful once, and I do not know of that base!"');
         end
         else ShowAlert('"Name or no name...I still get the price that you accepted!!" Aurora cackles.');
        end;
        3: begin
         SendCRLF;
         SendLn(AnsiColor(14)+'"The Oracle ghost is drifting near ('+IntToStr(r_r33.p3.x)+','+IntToStr(
  r_r33.p3.y)+','+IntToStr(r_r33.p3.z)+')!"');
         PausePrompt;
        end;
       end;
      end;
      2: begin
       case J of
        1: begin
         Slot:=lo(r_r43.f11[RandByte(5)]);
         assign(f_r631,DataPath+monstersfn);
         reset(f_r631);
         seek(f_r631,Slot);
         read(f_r631,r_r631);
         close(f_r631);
         SendCRLF;
         SendLn(AnsiColor(14)+'"It''s words of wisdom may be false, but I''ve heard the '+r_r631.f0);
         SendLn('conjure up a few rumors now and again."');
         PausePrompt;
        end;
        2: begin
         SendCRLF;
         SendLn(AnsiColor(14)+'"Overkill can be found on map level 5 as a regular monster encounter.  A');
         SendLn('recruit must be of convincing power, perhaps level 10, to draw Overkill');
         SendLn('from his odd spacecraft.  Also, he must be enticed by an item that is');
         SendStr('visible in your pack... ');
         if itemnames[r_r43.f0][1] in ['A','E','I','O','U'] then SendStr('an ')
         else SendStr('a ');
         SendLn(itemnames[r_r43.f0]+'!"');
         PausePrompt;
        end;
        3: begin
         SendCRLF;
         SendLn(AnsiColor(14)+'"The Hydrite Prison is always built on map level 3 by those nice Hydrites.');
         SendLn('It is rumored to have a total of 9 prison cells, but the last cell is');
         SendLn('being vacated by something other than Human.  As for its location, the');
         SendLn('prison is ruling at ('+IntToStr(PrisonExitX)+','+IntToStr(PrisonExitY)+',3)."');
         PausePrompt;
        end;
       end;
      end;
      3: begin
       case J of
        1: begin
         SendCRLF;
         Ch:='N';
         SendStr(AnsiColor(14)+'"My acidy friend is engulfing a thumper near ');
         if CurWeatherType=4 then begin
          SendLn('('+IntToStr(ThumperTargetX)+','+IntToStr(ThumperTargetY)+','+IntToStr(ThumperTargetZ)+')!"');
          Ch:='F';
         end;
         if Ch='N' then SendLn('the Complex!"');
         PausePrompt;
        end;
        2: begin
         SendCRLF;
         SendStr(AnsiColor(14));
         if CountActiveBases>=MinBasesForRaid then SendLn(
          '"The Complex will indeed be attacked tonite.  Stay elsewhere..."')
         else begin
          SendLn('"The Hydrites currently see no worth in attacking the Complex... of');
          SendLn('course, that may all change as the evening progresses."');
         end;
         PausePrompt;
        end;
        3: begin
         SendCRLF;
         for Slot:=1 to 11 do begin
          SendStr(AnsiColor(4));
          if Slot<10 then SendLn(PadStr(IntToStr(Slot)+')  - '+colornames[r_r43.f21[Slot][2]]+' Influx',false,30))
          else SendLn(PadStr(IntToStr(Slot)+') - '+colornames[r_r43.f21[Slot][2]]+' Influx',false,30));
         end;
         SendCRLF;
         Slot:=ReadNumber(AnsiColor(9)+'Inquire about which liquid?  é ');
         if (Slot>0) and (Slot<12) then begin
          SendCRLF;
          SendStr(AnsiColor(14));
          case r_r43.f21[Slot][1] of
           1: begin
            SendLn('"Project #1!" she exclaims.  "A strong toxin that will rush to your brain');
            SendLn(' and cause you to pass out.  One of my favorites when I have guests over,');
            SendLn(' near dinner time," she evilishly cackles.');
           end;
           2: begin
            SendLn('"Project #2!" she howls.  "A nerve poison that reduces your dexterity and');
            SendLn(' strength by 5 points -- not to be confused with Project #3!"');
           end;
           3: begin
            SendLn('"Project #3!" she cackles.  "A nerve enhancement drug that increases your');
            SendLn(' agility and strength by 2 points -- not to be confused with Project #2!"');
           end;
           4: begin
            SendLn('"Project #4!" she proclaims.  "This influx will add 10% to your current');
            SendLn(' hit points, and a maximum of 3 doses can be taken before your system');
            SendLn(' shuts down in rejection to the influx.  In combat, you wil tend to go');
            SendLn(' beserk on your opponent, so your long range weapon will serve you no');
            SendLn(' purpose."');
           end;
           5: begin
            SendLn('"Project #5!" she whimpers.  "Ever heard of Delyria, my little dumpling?');
            SendLn(' Well, it has nearly the same effects when moving in the ''lands."');
           end;
           6: begin
            SendLn('"Project #6!" she screams.  "This influx adds 5 points to your strength,');
            SendLn(' however, it also decreases your dexterity by 5 points."');
           end;
           7: SendLn('"Project #7!" she giggles.  "Don''t believe everything you see, vain one!"');
           8: begin
            SendLn('"Project #8!" she declares.  "A devilishly insane influx -- your strength');
            SendLn(' increases by 5 points, while your dexterity diminishes 5 points, but the');
            SendLn(' fun part is that all monsters you encounter will appear to be monsters');
            SendLn(' from a deeper map level!"');
           end;
           9: begin
            SendLn('"Project #9!" she sighs.  "This influx will heal you of all natural wounds,');
            SendLn(' like wounds on your hit points, radiation, but not from other influx');
            SendLn(' doses.  Be aware that if you consume this liquid after consuming Slammer,');
            SendLn(' you are sure to face a gruesome overdose."');
           end;
           10: begin
            SendLn('"Project #10!" she says excitedly.  "During combat, your opponents will');
            SendLn(' appear to be moving in slow motion, making it dreadfully easy for you');
            SendLn(' to attack them!  This influx only lasts for one encounter, however, and');
            SendLn(' your strength is decreased by 5 points."');
           end;
           11: begin
            SendLn('"Project #11!" she shouts.  "This influx shoots throughout your body, as');
            SendLn(' hideous as it may be, cleansing your system of every toxin including');
            SendLn(' influx."');
           end;
          end;
          PausePrompt;
         end
         else begin
          SendCRLF;
          SendLn(AnsiColor(15)+'"Although you choose not to select a valid liquid color to inquire about,');
          SendLn(' I still will collect on my payment, fool!"');
          PausePrompt;
         end;
        end;
       end;
      end;
      4: begin
       case J of
        1: begin
         SendCRLF;
         SendLn(AnsiColor(14)+'"Missile silos can be powerful tools, although they could claim your life');
         SendStr(' since they are extremely archaic.  Be cautious when using ');
         Line:='     ';
         for Slot:=1 to 5 do SlotList[Slot]:=1;
         Slot:=0;
         repeat
          inc(Slot);
          repeat
           Idx:=RandByte(5);
           Done:=false;
           if SlotList[Idx]=1 then begin
            Line[Slot]:=chr(r_r33.f28[Idx]+64);
            SlotList[Idx]:=0;
            Done:=true;
           end;
          until Done;
         until (SlotList[1]=0) and (not Done2 and (not Flag and (not Valid and not Finished)));
         SendStr(AnsiColor(10)+Line+AnsiColor(14));
         SendLn(' as a launch');
         SendLn(' code."');
         PausePrompt;
        end;
        2: begin
         SendCRLF;
         SendLn(AnsiColor(14)+'"Wait here, Human."');
         Delay(2000);
         SendCRLF;
         SendLn(AnsiColor(3)+'Aurora fetches a crumpled list in Hydrite tongue and waves it over the');
         SendLn('mauve crystal.  The power from the crystal translates the Hydrite language');
         SendLn('on the paper.  It reads: ');
         SendCRLF;
         for Slot:=1 to 8 do SendLn(AnsiColor(12)+'Cell '+chr(Slot+64)+' ¯ '+AnsiColor(15)+itemnames[r_r43.f2[Slot]]);
         PausePrompt;
        end;
        3: begin
         SendCRLF;
         SendLn(AnsiColor(14)+'"The Hydrites leave these worthless code keys in the inventory cell of');
         SendLn(' their grim prison."');
         PausePrompt;
        end;
       end;
      end;
      5: begin
       case J of
        1: begin
         SendCRLF;
         SendLn(AnsiColor(14)+'"Ahh, you seek Overkill himself, eh Human?  I dread the fowl lizard; his');
         SendLn(' army of Hydrites have stormed my abode on occasion, requesting information');
         SendLn(' on the occupants of the Complex.  Now, the homing device is activated by');
         SendLn(' the Hydrites to relay the Hydranian transport ship down to map level five.');
         SendLn(' There, crystals and items are loaded onto the ship and then transported');
         SendLn(' back to Hydrania.  If you can collect the necessary items, such as the');
         case RandByte(4) of
          1: SendStr(' rusted wire,');
          2: SendStr(' clay package,');
          3: SendStr(' alarm clock,');
          4: SendStr(' broken keypad,');
         end;
         SendLn(' you can assemble a similar homing device and summon down');
         SendLn(' the transport ship, with Overkill commanding on the bridge.');
         PausePrompt;
        end;
        2: begin
         SendCRLF;
         SendLn(AnsiColor(14)+'"I''m surprised you have travelled this far to ask me such a question');
         SendLn(' without investigating the missile silos first!  So, my suggestion is for');
         SendLn(' you to find a floppy disk and access the mission log yourself!"');
         PausePrompt;
        end;
        3: begin
         SendCRLF;
         SendLn(AnsiColor(14)+'"No mysteries, Human, only rumors.  Tales of terror have been passed down');
         SendLn(' from those who have ventured into the airforce bases.  Although I don''t');
         SendLn(' believe of such tales, I have heard of a place where Nukem was first born,');
         SendLn(' where weapons of incredible power are merely a barter of crystals, and');
         SendLn(' where robotics have been mixed into the flesh for superhuman powers.');
         SendLn(' Deep in the level 5 airforce bases, these places are said to exist!"');
         PausePrompt;
        end;
       end;
      end;
     end;
     case K of
      1: begin
       SendLn(AnsiColor(6)+'Your pack feels suddenly lighter as a stack of crystals materializes');
       SendLn('on the table next to the mauve crystal.  Aurora nods her head in approval.');
       dec(player.f77,75000);
      end;
      2: begin
       dec(player.f122[1],2);
       dec(player.f124,2);
       SendLn(AnsiColor(6)+'The huge mauve crystal begins to glow a pulsating red.  You become fixed');
       SendLn('upon the crystal as Aurora glides from her seat and positions herself behind');
       SendLn('you.  A quick pain knives into your back as Aurora''s sharp fingernails');
       SendLn('steal your internal endurance.  Your hit points are partially drained as you');
       SendLn('collapse on the table.');
      end;
      3: begin
       SendLn(AnsiColor(6)+'The huge mauve crystal begins to glow a pulsating green.  You become fixed');
       SendLn('upon the crystal as Aurora glides from her seat and positions herself beside');
       SendLn('you.  A quick pain knives into your chest as Aurora''s sharp fingernails');
       SendLn('drain your internal strength and willpower.  Your strength is partially');
       SendLn('drained as you collapse on the table.');
       dec(player.f118[1],2);
       dec(player.f119,2);
       UpdatePlayerLevel(false);
      end;
      4: begin
       for Slot:=1 to 3 do begin
        player.f132[Slot]:=0;
        player.f138[Slot]:=0;
       end;
       player.f144[1]:=0;
       player.f146:=0;
       for Slot:=1 to MaxCarrySlots(player.f118[1]) do begin
        if player.f149[Slot]=6 then player.f161[Slot]:=0;
        player.f149[Slot]:=0;
       end;
       player.f148:=0;
       player.f77:=0;
       SendLn(AnsiColor(6)+'With the snap of her fingers, your backpack becomes light with air.  Your');
       SendLn('weapons and armor detach and mysteriously float onto the table.  She nods');
       SendLn('in approval of her new equipment.');
      end;
      5: begin
       player.f122[1]:=-1;
       SendLn(AnsiColor(6)+'Her wicked smile taunts you, as if it were asking you if the answer you');
       SendLn('wished was worth the price of your life.  As Aurora rises from her seat,');
       SendLn('you have second thoughts on the price you must pay and attempt to stand up.');
       SendLn('Like locked in chains, your feet and hands are unable to move!  You are');
       SendLn('unable to budge as Aurora slowly glides toward you.  She cackles and strikes');
       SendLn('the table in delight as she confronts you.  Her tongue hisses as it touches');
       SendLn('your neck as she tastes your flesh.  In a quick instance, her fangs gouge');
       SendLn('into your skin...she is Death herself.');
       WriteGameLog('N','Offered life to Aurora!!');
       SyncSystemClock;
       player.f216:=CurJulianDay;
      end;
     end;
     if player.f122[1]>0 then begin
      SendCRLF;
      SendLn(AnsiColor(3)+'Aurora waves you off as a gust of wind leads you to the tent''s exit.');
      SendLn('In a storm of dust, the small shelter vanishes.');
     end;
    end
    else begin
     SendCRLF;
     SendLn(AnsiColor(14)+'"YOU CAN NOT AFFORD THE FATES OF ANSWER...YOU SHALL BE CURSED!!!!!!!!"');
     SendCRLF;
     SendLn(AnsiColor(6)+'And with that, an invisible force knocks you to the ground, causing you to');
     SendLn('take a good chunk of the earth in your mouth.  You quickly spit out the dirt');
     SendLn('and try to rise to your feet.  As you gain your footing, the large mauve rock');
     SendLn('strikes you in the head and sends you hurling backwards, unconscious...');
     case K of
      1: if player.f77>=50000 then dec(player.f77,50000);
      2: begin
       if player.f122[1]>1 then begin
        dec(player.f122[1]);
        dec(player.f124);
       end;
      end;
      3: begin
       if player.f119>2 then begin
        dec(player.f118[1]);
        dec(player.f119);
       end;
      end;
      4: begin
       player.f132[1]:=0;
       player.f134:=0;
       player.f136:=0;
       player.f144[1]:=0;
       player.f146:=0;
      end;
      5: begin
      end;
     end;
     if AnsiTermActive then SendTermCmd('$F');
     PausePrompt;
    end;
   end
   else begin
    SendCRLF;
    SendLn(AnsiColor(14)+'She sighs as her fingers twitch in casting desire... she waves you off');
    SendLn('as a gust of wind leads you to the tent''s exit.  In a storm of dust, the');
    SendLn('small shelter disappears.');
   end;
  end
  else begin
   SendCRLF;
   SendLn(AnsiColor(14)+'"When your curiousity is thirsty for adventure, visit me again, Human,"');
   SendLn('the witch cackles as you are forcefully led to the tent''s exit by an invisible');
   SendLn('wind.  The abode disappears into the darkness as you continue your journeys.');
  end;
  repeat
   r_r33.p4.x:=RandByte(25);
   r_r33.p4.y:=RandByte(30);
  until IsPassableTile(r_r33.p4.x,r_r33.p4.y);
  r_r33.p4.z:=RandByte(5);
  if AnsiTermActive then SendTermCmd('$F');
  PausePrompt;
 end;
 if player.f64 then begin
  NeedRedrawMap:=true;
  DrawLocalMap;
  DescribeCurrentTile(Slot,true);
  NeedRedrawMap:=false;
 end;
end;
end.
