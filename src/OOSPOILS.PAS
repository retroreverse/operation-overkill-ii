{ =========================================================================== }
{  OOSPOILS.PAS                                                               }
{  Monster spawning, mirror clone, and post-combat spoils                     }
{ =========================================================================== }
unit OOSPOILS;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
procedure CheckMonsterSpoils;
procedure SpawnRandomMonster;
procedure ClearMonsterRecord;
procedure ShowCombatOutcome(Flag:boolean; Num:byte);
implementation
uses OOINVEN,OOLIB,OODISP,OODATE,OOIO;
procedure SetupMonsterOpponent; forward;
procedure AwardKillRewards(Flag:boolean); forward;
procedure SpawnMirrorClone; forward;
{ SetupMonsterOpponent - Setup monster opponent }
procedure SetupMonsterOpponent;
var I:byte;
begin
 player2.f0:=r_r631.f0;
 player2.f21:='';
 if not r_r631.f59 then player2.f93:='Humanoid'
 else player2.f93:='Beast';
 player2.f66:=r_r631.f21;
 player2.f176:=0;
 for I:=1 to 3 do begin
  player2.f132[I]:=r_r631.f28[I];
  player2.f138[I]:=r_r631.f34[I];
 end;
 for I:=1 to 12 do begin
  player2.f149[I]:=r_r631.f45[I];
  if player2.f149[I]=6 then player2.f161[I]:=8;
 end;
 for I:=1 to 2 do player2.f144[I]:=r_r631.f40[I];
 player2.f148:=r_r631.f44;
 player2.f119:=r_r631.f22;
 player2.f118[1]:=r_r631.f22;
 player2.f121:=r_r631.f23;
 player2.f120[1]:=r_r631.f23;
 for I:=1 to 2 do player2.f122[I]:=r_r631.f24[I];
 player2.f85:=r_r631.f57;
 player2.f86:=r_r631.f57;
 player2.f131:=r_r631.f62;
 player2.f77:=0;
 player2.f81:=0;
 player2.f130:=r_r631.f61;
 player2.f87[1]:=r_r631.f60;
 player2.f89:=100;
 player2.f91:=RandInt(10);
 player2.f115:=player.f115;
 player2.f116:=player.f116;
 player2.f114:=player.f114;
 player2.f117:=player.f117;
 player2.f77:=player2.f85*RandLong(800);
 player2.f81:=player2.f130*5+(player2.f144[1]*20+(player2.f138[1]*10+((player2.f85+1)*200+(player2.f119+player2.f121+
  player2.f124)*5+player2.f132[1]*10)));
 if (player.f117=4) and (r_r631.f59=true) then player2.f81:=player2.f81 div 3;
 if player.f117<>1 then exit;
 I:=1;
 case player.f85 of
  5..6: if player.f114<2 then I:=4;
  7..8: if player.f114<3 then I:=5;
  9: if player.f114<4 then I:=6;
  10..13: if player.f114<5 then I:=7;
 end;
 if I>1 then begin
  player2.f81:=player2.f81 div I;
  player2.f77:=player2.f77 div I;
 end;
end;
{ AwardKillRewards - Award kill rewards }
procedure AwardKillRewards(Flag:boolean);
var I:integer;
begin
 if not Flag then begin
  SendCRLF;
  if not IsMonsterFight then I:=word(player2.f81)
  else begin
   I:=(player2.f85+1)*200;
   inc(I,(player2.f119+player2.f121+player2.f124)*5);
   if player2.f85>player.f85 then inc(I,(player2.f85-player.f85)*500);
   if not CombineSkills(player.f176,player2.f176) and (player2.f176>0) then inc(I,5000);
  end;
  if AnsiTermActive and IsLowLevelRecruit then
   case RandByte(2) of
    1: SendTermCmd('$S');
    2: SendTermCmd('$T');
   end;
  SendStr(AnsiColor(11));
  SendLn('(You are awarded '+AnsiColor(12)+IntToStr(I)+AnsiColor(11)+' experience points!)');
  inc(player.f81,I);
  TermLineFlags[8]:=1;
  if not IsMonsterFight then begin
   SendCRLF;
   SendStr(AnsiColor(11));
   SendLn('You snatch '+AnsiColor(12)+IntToStr(player2.f77)+AnsiColor(11)+
  ' water crystals from the dead carcass.');
   inc(player.f77,player2.f77);
   player2.f77:=0;
   if IsLowLevelRecruit then inc(player.f87[1]);
  end
  else begin
   inc(player.f87[1]);
   PausePrompt;
  end;
  inc(player.f91);
  inc(SessionKills);
 end
 else if IsMonsterFight=true then begin
  I:=(player2.f85+1)*100;
  inc(I,(player.f118[1]+player.f120[1]+player.f124)*5);
  inc(player2.f81,I);
  inc(player2.f87[1]);
  inc(player2.f91);
 end;
end;
{ ShowCombatOutcome - Show combat outcome }
procedure ShowCombatOutcome(Flag:boolean; Num:byte);
var I:byte;
begin
 if not Flag then begin
  if Num=1 then begin
   if AnsiTermActive then SendTermCmd('$R');
   SendCRLF;
   SendLn(AnsiColor(2)+OpponentSubjName+'''s blast blows a hole right through you.  A few meters behind,');
   SendLn('you hear your organs splat to the ground.');
   if IsLowLevelRecruit then inc(player.f89);
   inc(player2.f89);
  end
  else begin
   if not player2.f66 then I:=RandByte(5)+9
   else I:=RandByte(5)+23;
   if AnsiTermActive then SendTermCmd('$R');
   ShowFile(0,TextFilePath+'DEATH.ASC',I,true,22);
  end;
  if player.f216=0 then WriteGameLog('N','KILLED by '+OpponentObjName+'!!');
  if IsMonsterFight=true then begin
   AwardKillRewards(true);
   LogBulletin(')','',player2.f0,player.f0);
  end;
  SyncSystemClock;
  player.f216:=CurJulianDay;
  PausePrompt;
 end
 else begin
  if (CurMonsterIdx=2) and (IsMonsterFight<>true) then exit;
  SyncSystemClock;
  player2.f216:=CurJulianDay;
  if Num=1 then begin
   SendCRLF;
   SendLn(AnsiColor(10)+OpponentSubjName+' explodes into bits as your blast nails him.  Tou che''!');
   if IsLowLevelRecruit then inc(player.f89);
   inc(player2.f89);
  end
  else begin
   if not player2.f66 then I:=RandByte(9)
   else I:=RandByte(9)+14;
   ShowFile(0,TextFilePath+'DEATH.ASC',I,true,22);
  end;
  if IsMonsterFight=true then begin
   LogBulletin('&','',player2.f0,player.f0);
   WriteGameLog('N','KILLED '+OpponentObjName+'!!!');
   r26[OpponentRecNum].f25:=true;
  end;
  AwardKillRewards(false);
 end;
end;
{ CheckMonsterSpoils - Check monster spoils }
procedure CheckMonsterSpoils;
var I:byte;
 J:byte;
 K:integer;
begin
 if not IsMonsterFight and ((player2.f93='Humanoid') and (player2.f130<=50)) then begin
  K:=1;
  for J:=1 to MaxCarrySlots(player2.f118[1])+4 do
   repeat
    I:=0;
    if armptr[K]^.f0='0' then begin
     case J of
      1: begin
       if player2.f132[1]>0 then begin
        armptr[K]^.f0:='W';
        armptr[K]^.f1:=player2.f132[1];
        armptr[K]^.f11:=player2.f134;
        armptr[K]^.f9:=player2.f136;
        I:=1;
       end
       else I:=2;
      end;
      2: begin
       if player2.f138[1]>0 then begin
        armptr[K]^.f0:='W';
        armptr[K]^.f1:=player2.f138[1];
        armptr[K]^.f11:=player2.f140;
        armptr[K]^.f9:=player2.f142;
        I:=1;
       end
       else I:=2;
      end;
      3: begin
       if player2.f144[1]>0 then begin
        armptr[K]^.f0:='A';
        armptr[K]^.f1:=player2.f144[1];
        armptr[K]^.f11:=0;
        armptr[K]^.f9:=player2.f146;
        I:=1;
       end
       else I:=2;
      end;
      4: begin
       if player2.f148>0 then begin
        armptr[K]^.f0:='S';
        armptr[K]^.f1:=player2.f148;
        armptr[K]^.f11:=0;
        armptr[K]^.f9:=0;
        I:=1;
       end
       else I:=2;
      end;
      5..16: begin
       if J-4<=MaxCarrySlots(player2.f119) then
        if player2.f149[J-4]>0 then begin
         armptr[K]^.f0:='E';
         armptr[K]^.f1:=player2.f149[J-4];
         armptr[K]^.f11:=0;
         if player2.f149[J-4]=6 then armptr[K]^.f9:=8
         else armptr[K]^.f9:=0;
         I:=1;
        end
        else I:=2;
      end;
     end;
     if I=1 then begin
      armptr[K]^.f5:=player.f115;
      armptr[K]^.f6:=player.f116;
      armptr[K]^.f7:=player.f114;
      armptr[K]^.f8:=player.f117;
     end;
    end;
    inc(K);
    if (K>300) and (I=0) then begin
     K:=1;
     ShowDeathBanner;
    end;
   until I>0;
  FindEmptyItemSlot;
  PausePrompt;
 end
 else begin
  if player2.f93='Humanoid' then begin
   SendCRLF;
   SendStr(AnsiColor(14));
   case RandByte(6) of
    1: SendLn('Your opponent''s equipment decays into dust from excess radiation.');
    2: SendLn('During the battle, '+PronounHis+' items were damaged beyond use and sale.');
    3: SendLn('The radiation glow from '+PronounHis+' equipment prevents you from retreiving it.');
    4: SendLn('Your opponent''s items are blasted into oblivion as you defeat '+PronounHim+'.');
    5: begin
     SendLn('With a final effort to have revenge, your opponent lights an explosive');
     SendLn('and sets it near '+PronounHis+' equipment.  Using what common sense you have,');
     SendLn('you stand afar and watch the valuable equipment disintegrate.');
    end;
    6: begin
     SendLn('"Worms," you mumble as the ground underneath the carcass collapses and the');
     SendLn('equipment is buried to irretrievable depths.');
    end;
   end;
  end;
  PausePrompt;
 end;
end;
{ SpawnRandomMonster - Spawn random monster }
procedure SpawnRandomMonster;
var I:integer;
 fill2:byte;                      { Preserve data segment spacing }
begin
 OpponentRecNum:=101;
 if player.f117=1 then begin
  if IsPlayerOnline('Project #8') and (player.f114<5) then inc(player.f114);
  case player.f114 of
   1: CurMonsterIdx:=RandInt(MonsterCntLvl1[1])+10;
   2: CurMonsterIdx:=RandInt(MonsterCntLvl2)+50;
   3: CurMonsterIdx:=RandInt(MonsterCntLvl3)+100;
   4: CurMonsterIdx:=RandInt(MonsterCntLvl4)+150;
   5: begin
    if RandByte(100)<=5 then CurMonsterIdx:=2
    else CurMonsterIdx:=RandInt(MonsterCntLvl5)+200;
   end;
  end;
  if IsPlayerOnline('Project #8') and (player.f114<5) then dec(player.f114);
 end
 else if player.f117=4 then CurMonsterIdx:=RandInt(MonsterCntShip)+250;
 if (player.f115=PrisonExitX) and ((player.f116=PrisonExitY) and ((player.f114=3) and (r_r33.f22>0))) then
  CurMonsterIdx:=4;
 if player.f117=3 then CurMonsterIdx:=101;
 if (map[player.f115][player.f116]^=#19) and (player.f117=4) then CurMonsterIdx:=300;
 if ((CurMonsterIdx=2) or ((CurMonsterIdx=3) or ((CurMonsterIdx=51) or ((CurMonsterIdx=101) or (
  CurMonsterIdx=201))))) and not r_r65.f0 then CurMonsterIdx:=0;
 if (player.f117<>3) and player.f64 then begin
  SendStr(AnsiGotoXY(1,TermCursorRow));
  inc(TermCursorRow,5);
 end;
 if (CurMonsterIdx>0) and (CurMonsterIdx<300) then begin
  if AnsiTermActive and IsLowLevelRecruit then SendTermCmd('$5');
  assign(f_r631,DataPath+monstersfn);
  reset(f_r631);
  seek(f_r631,CurMonsterIdx);
  read(f_r631,r_r631);
  close(f_r631);
  if CurMonsterIdx<>2 then begin
   if (player.f117<>3) and (player.f117<>6) then begin
    SendCRLF;
    for I:=1 to 4 do begin
     SendStr(AnsiColor(11));
     if length(r_r631.f63[I])>0 then SendLn(r_r631.f63[I]);
    end;
    if AnsiTermActive then Delay(500);
    TermLineFlags[5]:=0;
    PausePrompt;
   end;
   I:=r_r631.f22+r_r631.f23+r_r631.f26;
   if (player.f118[1]+player.f120[1]+player.f124>=I) and (player.f85>6) then
    if player.f117=4 then begin
     inc(r_r631.f22,RandByte(10));
     inc(r_r631.f23,RandByte(10));
     inc(r_r631.f26,RandInt(10));
    end
    else begin
     inc(r_r631.f22,RandByte(6));
     inc(r_r631.f23,RandByte(6));
     inc(r_r631.f26,RandInt(6));
    end;
  end;
  r_r631.f24[1]:=r_r631.f26;
  if r_r631.f61=0 then r_r631.f61:=RandByte(80)
  else if RandByte(2)=1 then inc(r_r631.f61,RandByte(10))
  else if r_r631.f61>10 then dec(r_r631.f61,RandByte(10));
  if r_r631.f61>100 then r_r631.f61:=100;
  if (CurMonsterIdx=51) or ((CurMonsterIdx=101) or (CurMonsterIdx=201)) then
   case RandByte(5) of
    1: r_r631.f49:=14;
    2: r_r631.f49:=15;
    3: r_r631.f49:=16;
    4: r_r631.f49:=29;
    5: begin
    end;
   end;
  SetupMonsterOpponent;
 end
 else begin
  if CurMonsterIdx<>300 then exit;
  SendCRLF;
  SendLn(AnsiColor(13)+'As you step into this portion of the hallway, you notice the floorway');
  SendLn('to be made of translucent reflective plate.  Being too far to jump over, you');
  SendLn('cautiously step onto the plate, expecting the unexpected.  A quick beam of');
  SendLn('light flashes under the reflective plate, causing you to step back to clear');
  SendLn('your vision.  Within seconds, a humanoid of the same size and shape of your-');
  SendLn('self materializes on the mirrored plate.');
  SendCRLF;
  SendLn(AnsiColor(14)+'"!noitisop tnerruc gnidnefeD  .detelpmoc enolC-modnaR XH"');
  SpawnMirrorClone;
  if AnsiTermActive then SendTermCmd('$4');
  PausePrompt;
 end;
end;
{ ClearMonsterRecord - Clear monster record }
procedure ClearMonsterRecord;
var I:byte;
begin
 r_r631.f0:='';
 r_r631.f21:=false;
 r_r631.f22:=0;
 r_r631.f23:=0;
 for I:=1 to 2 do r_r631.f24[I]:=0;
 for I:=1 to 3 do begin
  r_r631.f28[I]:=0;
  r_r631.f34[I]:=0;
 end;
 for I:=1 to 2 do r_r631.f40[I]:=0;
 for I:=1 to 12 do r_r631.f45[I]:=0;
 r_r631.f44:=0;
 r_r631.f57:=0;
 r_r631.f59:=false;
 r_r631.f60:=0;
 r_r631.f61:=0;
 r_r631.f62:=0;
 for I:=1 to 4 do begin
  r_r631.f63[I]:='';
  r_r631.f347[I]:='';
 end;
 player2.f0:='';
 player2.f77:=0;
 player2.f176:=0;
 player2.f130:=0;
 player2.f93:='';
 player2.f66:=false;
 for I:=1 to 3 do begin
  player2.f132[I]:=0;
  player2.f138[I]:=0;
 end;
 for I:=1 to 12 do player2.f149[I]:=0;
 for I:=1 to 2 do player2.f144[I]:=0;
 player2.f148:=0;
 for I:=1 to 3 do player2.f87[I]:=0;
 for I:=1 to 2 do begin
  player2.f122[I]:=0;
  player2.f118[I]:=0;
  player2.f120[I]:=0;
 end;
 player2.f115:=0;
 player2.f116:=0;
 player2.f114:=0;
 player2.f117:=0;
 player2.f131:=0;
 player2.f218:='';
 player2.f299:=false;
 player2.f300:=false;
 CurMonsterIdx:=0;
end;
{ SpawnMirrorClone - Spawn mirror clone }
procedure SpawnMirrorClone;
var I:byte;
begin
 player2.f0:='';
 for I:=length(player.f0) downto 1 do player2.f0:=player2.f0+player.f0[I];
 player2.f21:='';
 player2.f93:='Humanoid';
 player2.f66:=player.f66;
 player2.f176:=0;
 for I:=1 to 3 do begin
  player2.f132[I]:=player.f132[I];
  player2.f138[I]:=player.f138[I];
 end;
 for I:=1 to 12 do begin
  player2.f149[I]:=player.f149[I];
  player2.f161[I]:=player.f161[I];
 end;
 for I:=1 to 2 do player2.f144[I]:=player.f144[I];
 player2.f148:=player.f148;
 player2.f118[1]:=player.f119;
 player2.f119:=player.f119;
 player2.f120[1]:=player.f121;
 player2.f121:=player.f121;
 player2.f124:=player.f124;
 player2.f122[1]:=player2.f124;
 player2.f85:=player.f85;
 player2.f86:=player.f86;
 player2.f131:=player.f131;
 player2.f77:=0;
 player2.f130:=player.f130;
 player2.f81:=player.f130*5+(player.f144[1]*20+(player.f138[1]*10+(player.f85*200+(player.f118[1]+player.f120[1]+
  player.f124)*5+player.f132[1]*10)));
 player2.f87[1]:=player.f87[1];
 player2.f89:=player.f89;
 player2.f91:=player.f91;
 player2.f115:=player.f115;
 player2.f116:=player.f116;
 player2.f114:=player.f114;
 player2.f117:=player.f117;
 player2.f77:=player.f85*RandLong(800);
end;
end.
