{ =========================================================================== }
{  OOFIGHT.PAS                                                                }
{  Hand-to-hand melee combat engine and encounter resolution                  }
{ =========================================================================== }
unit OOFIGHT;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
var
 PlayerWield:array[1..3] of integer; { Player wield }
 EnemyWield:array[1..3] of integer; { Enemy wield }
 MeleeDamage:integer;             { Melee damage }
procedure HandleCombatChoice(Ok:boolean);
procedure RunMeleeCombat;
procedure OfferSurrender(Flag:boolean; var Num:byte);
implementation
uses OOINVEN,OOPERSON,OOMOVE,OOLIB,OODISP,OODATE,OOIO,OOCOMM;
procedure CheckCombatTime; forward;
procedure SelectCombatArena(Num:byte); forward;
procedure GrantCombatSpoils(Flag:boolean); forward;
procedure ShowCombatHeader; forward;
procedure TryEnemyFlee(var Flag:boolean); forward;
procedure CheckPoisonStrike; forward;
procedure SwitchPlayerWeapon; forward;
procedure SwitchEnemyWeapon; forward;
procedure ResolveMeleeHit(Ok:boolean; Valid:boolean); forward;
function HasWeaponPower(Flag:boolean):boolean; forward;
procedure ApplyCombatDamage(Flag:boolean; Num:byte); forward;
procedure PlayerMeleeTurn; forward;
procedure EnemyMeleeTurn; forward;
procedure DrawPlayerWeapon; forward;
procedure DrawEnemyWeapon; forward;
procedure RunCombatRound; forward;
{ CheckCombatTime - Check combat time }
procedure CheckCombatTime;
var tm:TClock;                    { Tm }
 fillA:array[1..12] of byte;      { Preserve data segment spacing }
 I:integer;
begin
 GetTime(tm.h,tm.m,tm.s,tm.s100);
 I:=GetJulianDay;
 if CurJulianDay=I then begin
  repeat
   GetTime(today.hour,today.min,today.sec,today.sec100);
  until (tm.s+1+1<today.sec) or ((tm.s+1+1>=59) and (today.sec>=57));
  if (tm.s+1+1>=59) and (today.sec>=58) then
   if HostCpuType=4 then Delay(3000)
   else Delay(1000);
 end
 else Delay(2000);
end;
{ SelectCombatArena - Select combat arena }
procedure SelectCombatArena(Num:byte);
var I:byte;
 J:byte;
 K:byte;
begin
 I:=0;
 J:=0;
 case Num of
  2: begin
   I:=200;
   J:=202;
  end;
  3: begin
   I:=203;
   J:=203;
  end;
  5: begin
   I:=204;
   J:=205;
  end;
  6: begin
   I:=206;
   J:=206;
  end;
  8: begin
   I:=207;
   J:=208;
  end;
  9: begin
   I:=209;
   J:=210;
  end;
  11: begin
   I:=211;
   J:=211;
  end;
  12: begin
   I:=212;
   J:=212;
  end;
 end;
 if I<=0 then exit;
 SendCRLF;
 SendStr(AnsiColor(12));
 Delay(800);
 assign(f_str,quotesfn);
 reset(f_str);
 for K:=I to J do begin
  seek(f_str,K);
  read(f_str,r_str);
  SendLn(r_str);
 end;
 close(f_str);
 Delay(800);
end;
{ GrantCombatSpoils - Grant combat spoils }
procedure GrantCombatSpoils(Flag:boolean);
var Amt:longint;                  { Amount under consideration }
begin
 if not IsMonsterFight then begin
  if not Flag then begin
   SendCRLF;
   SendLn(AnsiColor(11)+'(You are awarded '+AnsiColor(12)+IntToStr(player2.f81)+AnsiColor(11)+
  ' experience points!)');
   SendCRLF;
   SendLn('You snatch '+AnsiColor(12)+IntToStr(player2.f77)+AnsiColor(11)+
  ' water crystals from the dead carcass.');
   inc(player.f77,player2.f77);
   player2.f77:=0;
   inc(player.f81,player2.f81);
   if CurMonsterIdx=2 then inc(player.f81,100000);
   TermLineFlags[8]:=1;
  end
  else begin
   Amt:=round(player2.f81*0.4);
   inc(player.f81,Amt);
   SendCRLF;
   SendLn(AnsiColor(11)+'(You are awarded '+AnsiColor(12)+IntToStr(Amt)+AnsiColor(11)+' experience points!)');
   TermLineFlags[8]:=1;
   PausePrompt;
  end;
 end
 else begin
  Amt:=(player2.f85+1)*200;
  inc(Amt,(player2.f119+player2.f121+player2.f124)*5);
  if player2.f85>player.f85 then inc(Amt,(player2.f85-player.f85)*500);
  if Flag=true then begin
   Amt:=round(Amt*0.4);
   LogBulletin('-','',player2.f0,player.f0);
  end
  else begin
   WriteGameLog('N','KILLED '+player2.f0+'!!');
   LogBulletin(',','',player2.f0,player.f0);
   SyncSystemClock;
   player2.f216:=CurJulianDay;
  end;
  SendCRLF;
  SendLn(AnsiColor(11)+'(You are awarded '+AnsiColor(12)+IntToStr(Amt)+AnsiColor(11)+' experience points!)');
  inc(player.f81,Amt);
  TermLineFlags[8]:=1;
  PausePrompt;
 end;
end;
{ ShowCombatHeader - Show combat header }
procedure ShowCombatHeader;
begin
 if not player.f65 then CheckCombatTime;
 Delay(player.f67 div 2);
 SendCRLF;
 SendLn(AnsiColor(11)+'Fighting:             Hit Points:');
 SendLn(AnsiColor(9)+'~~~~~~~~              ~~~~~~~~~~');
 SendStr(AnsiColor(15)+PadStr(player.f0,false,24));
 SendStr(PadStr(IntToStr(player.f122[1]),false,3));
 SendLn('('+IntToStr(player.f124)+')');
 SendStr(PadStr(player2.f0,false,24));
 SendStr(PadStr(IntToStr(player2.f122[1]),false,3));
 SendLn('('+IntToStr(player2.f124)+')');
end;
{ TryEnemyFlee - Try enemy flee }
procedure TryEnemyFlee(var Flag:boolean);
var Found:boolean;                { Indicates a matching entry }
 I:integer;
 J:byte;
 K:byte;
 Idx:integer;                     { Selected entry number }
 Amt:longint;                     { Amount under consideration }
begin
 if player2.f122[1]>=player.f122[1] then exit;
 if player2.f124 div 4<player2.f122[1] then exit;
 if player.f122[1]<=10 then exit;
 Idx:=0;
 Amt:=player2.f87[1];
 if player2.f89>0 then Idx:=Amt*100 div player2.f89;
 if RandInt(100)<=Idx then exit;
 Flag:=true;
 Idx:=0;
 Delay(player.f67);
 SendCRLF;
 SendLn(AnsiColor(7)+OpponentSubjName+' frantically attempts to escape from almost certain death.');
 Delay(player.f67);
 SendCRLF;
 if player2.f119>49 then I:=RandInt(player2.f119+5)
 else I:=RandInt(55);
 if player2.f119>I then begin
  if IsLowLevelRecruit then inc(player.f87[1]);
  if AnsiTermActive then SendTermCmd('$Z');
  SendStr(AnsiColor(15)+'<POW!>  ');
  Delay(player.f67 div 2);
  SendLn(AnsiColor(10)+OpponentSubjName+' rips away and desperately sprints for '+PronounHis+' life!');
  Delay(player.f67);
  for I:=1 to 3 do PlayerWield[I]:=0;
  if ((player.f132[1]>=8) and (player.f132[1]<=15)) or ((player.f138[1]>=8) and (player.f138[1]<=15)) then begin
   J:=0;
   K:=0;
   if (player.f132[1]>=8) and (player.f132[1]<=15) then J:=lo(player.f132[1]);
   if (player.f138[1]>=8) and (player.f138[1]<=15) then K:=lo(player.f138[1]);
   if J>K then begin
    PlayerWield[1]:=player.f132[1];
    PlayerWield[2]:=1;
    PlayerWield[3]:=player.f136;
    if player.f136>0 then dec(player.f136);
   end
   else begin
    PlayerWield[1]:=player.f138[1];
    PlayerWield[2]:=2;
    PlayerWield[3]:=player.f142;
    if player.f142>0 then dec(player.f142);
   end;
   OpponentFled:=true;
   SendCRLF;
   SendStr(AnsiColor(14));
   SendLn('Instantly, you tear the '+handnames[PlayerWield[1]]+' off your back and sight it on');
   SendLn(OpponentObjName+'!');
   Delay(player.f67*2);
   player.f128:=player.f128+1;
   Found:=false;
   if player.f65 then begin
    if RunActionCombat(true) then Found:=true;
   end
   else begin
    if player.f120[1]>50 then Idx:=RandByte(player.f120[1]+10)
    else Idx:=RandByte(60);
    if player.f120[1]>Idx then Found:=true;
   end;
   if PlayerWield[3]>0 then begin
    if Found then begin
     inc(player.f126[1]);
     SendCRLF;
     SendLn(AnsiColor(11)+'With precise accuracy, your shot drills '+PronounHim+' in the back!');
     Delay(player.f67);
     dec(player2.f122[1],RandInt(PlayerWield[1]));
     if player2.f122[1]<=0 then begin
      SendCRLF;
      SendStr(AnsiColor(15));
      SendLn(OpponentSubjName+' stumbles to the ground, quivers for a moment, and dies.');
      GrantCombatSpoils(false);
      inc(SessionKills);
      inc(player.f91);
     end
     else begin
      SendCRLF;
      SendLn(AnsiColor(7)+OpponentSubjName+' stumbles for a few yards but manages to escape.');
      GrantCombatSpoils(true);
     end;
    end
    else begin
     SendLn(AnsiColor(3));
     SendLn('Your shot zips over '+OpponentObjName+'''s head, and '+PronounHe+' is able to escape!');
     GrantCombatSpoils(true);
    end;
   end
   else begin
    SendCRLF;
    SendStr(AnsiColor(14)+'<Click!>');
    Delay(player.f67);
    SendLn(AnsiColor(15)+'  "Hmph!  Out of ammunition power!"');
    GrantCombatSpoils(true);
   end;
  end
  else begin
   SendCRLF;
   SendStr(AnsiColor(3));
   SendLn('Unfortunately, you are not armed with a long-range weapon.  '+OpponentSubjName);
   SendLn('escapes with ease.');
   OpponentFled:=true;
   GrantCombatSpoils(true);
  end;
 end
 else begin
  if AnsiTermActive then SendTermCmd('$V');
  SendStr(AnsiColor(12)+'<WAP!>  ');
  Delay(player.f67 div 2);
  SendLn(AnsiColor(2)+'You deny '+PronounHis+' escape and pound '+PronounHim+' to the ground.');
  dec(player2.f122[1],RandInt(4));
  Delay(player.f67);
  OpponentFled:=false;
  ShowCombatHeader;
 end;
end;
{ CheckPoisonStrike - Check poison strike }
procedure CheckPoisonStrike;
begin
 if (CurMonsterIdx=51) or ((CurMonsterIdx=101) or ((CurMonsterIdx=201) or (CurMonsterIdx=2))) then begin
  if (RandByte(100)<=20) and (player.f131<>10) then begin
   player.f131:=10;
   SendCRLF;
   SendLn(AnsiColor(12)+'Poison from your opponent''s weapon seeps into your wounds!');
   Delay(player.f67);
  end;
 end
 else begin
  if player2.f131<=0 then exit;
  if player.f185[player2.f131]<>0 then exit;
  if player.f131=player2.f131 then exit;
  if player.f85<=3 then exit;
  if RandWord(1000)>300 then exit;
  if RandByte(85)<player.f118[1] then exit;
  player.f131:=player2.f131;
  SendCRLF;
  if player2.f131=10 then SendLn(AnsiColor(2)+'You have been infected with poison from '+OpponentObjName+'!')
  else SendLn(AnsiColor(2)+'You have contracted '+diseasenames[player.f131]+' from '+OpponentObjName+'!');
  Delay(player.f67);
 end;
end;
{ SwitchPlayerWeapon - Switch player weapon }
procedure SwitchPlayerWeapon;
var I:byte;
 Done:boolean;                    { Loop termination flag }
begin
 Done:=false;
 repeat
  SendCRLF;
  SendStr(AnsiColor(15)+PadStr('1) '+handnames[player.f132[1]],false,40));
  SendLn('Ammo : '+ammonames[player.f134]+' / '+(IntToStr(player.f136)+' Rds'));
  SendStr(PadStr('2) '+handnames[player.f138[1]],false,40));
  SendLn('Ammo : '+ammonames[player.f140]+' / '+(IntToStr(player.f142)+' Rds'));
  SendLn('3) Fists');
  SendCRLF;
  I:=ReadNumber(AnsiColor(9)+'Use which weapon?  י ');
  if (I>0) and (I<4) then
   case I of
    1: begin
     if ((player.f132[1]>=1) and (player.f132[1]<=7)) or ((player.f132[1]>=16) and (player.f132[1]<=26)) then begin
      PlayerWield[1]:=player.f132[1];
      PlayerWield[2]:=1;
      PlayerWield[3]:=player.f136;
      SendCRLF;
      SendLn(AnsiColor(11)+'You have switched to your '+handnames[PlayerWield[1]]+'.');
      Done:=true;
      PausePrompt;
     end
     else ShowAlert('That weapon is not available for you in hand-to-hand combat.');
    end;
    2: begin
     if ((player.f138[1]>=1) and (player.f138[1]<=7)) or ((player.f138[1]>=16) and (player.f138[1]<=26)) then begin
      PlayerWield[1]:=player.f138[1];
      PlayerWield[2]:=2;
      PlayerWield[3]:=player.f142;
      SendCRLF;
      SendLn(AnsiColor(11)+'You have switched to your '+handnames[PlayerWield[1]]+'.');
      Done:=true;
      PausePrompt;
     end
     else ShowAlert('That weapon is not available for you in hand-to-hand combat.');
    end;
    3: begin
     PlayerWield[1]:=0;
     PlayerWield[2]:=3;
     PlayerWield[3]:=0;
     SendCRLF;
     SendLn(AnsiColor(11)+'You have switched to your fists.');
     Done:=true;
     PausePrompt;
    end;
   end;
 until Done or (not CommCarrier or GameOverFlag);
end;
{ SwitchEnemyWeapon - Switch enemy weapon }
procedure SwitchEnemyWeapon;
var Found:boolean;                { Indicates a matching entry }
begin
 if EnemyWield[2]=1 then begin
  if ((player2.f138[1]>=1) and (player2.f138[1]<=7)) or ((player2.f138[1]>=16) and (player2.f138[1]<=26)) then begin
   if player2.f138[1]>=4 then begin
    if player2.f142>0 then begin
     EnemyWield[1]:=player2.f138[1];
     EnemyWield[2]:=2;
     EnemyWield[3]:=player2.f142;
     Found:=true;
    end
    else Found:=false;
   end
   else begin
    EnemyWield[1]:=player2.f138[1];
    EnemyWield[2]:=2;
    EnemyWield[3]:=player2.f142;
    Found:=true;
   end;
  end
  else Found:=false;
 end
 else if ((player2.f132[1]>=1) and (player2.f132[1]<=7)) or ((player2.f132[1]>=16) and (player2.f132[1]<=26)) then
  begin
  if player2.f132[1]>=4 then begin
   if player2.f136>0 then begin
    EnemyWield[1]:=player2.f132[1];
    EnemyWield[2]:=1;
    EnemyWield[3]:=player2.f136;
    Found:=true;
   end
   else Found:=false;
  end
  else begin
   EnemyWield[1]:=player2.f132[1];
   EnemyWield[2]:=1;
   EnemyWield[3]:=player2.f136;
   Found:=true;
  end;
 end
 else Found:=false;
 if not Found then begin
  EnemyWield[1]:=0;
  EnemyWield[2]:=3;
  EnemyWield[3]:=0;
 end;
 SendCRLF;
 SendStr(AnsiColor(11));
 if EnemyWield[1]>0 then SendLn(OpponentSubjName+' has switched to '+PronounHis+' '+handnames[EnemyWield[1]]+'.')
 else if IsMonsterFight=true then SendLn(OpponentSubjName+' has switched to '+PronounHis+' fists.')
 else SendLn(OpponentSubjName+' has switched to '+PronounHis+' claws.');
 Delay(player.f67);
end;
{ ResolveMeleeHit - Resolve melee hit }
procedure ResolveMeleeHit(Ok:boolean; Valid:boolean);
var I2:byte;
 NameStr:Str20;                   { Name text }
 S2:Str20;
 I3:integer;
 I4:byte;
 Done2:boolean;                   { Done2 }
 fill30:Tarray_1_4_of_byte;       { Preserve data segment spacing }
 { Build the combat description for a hit. }
 procedure FormatHitDesc(Col:byte; Row:byte);
 begin
  case Col of
   64: SendStr(OpponentObjName);
   35: SendStr(OpponentSubjName);
   36: SendStr(NameStr);
   37: SendStr(S2);
   40: begin
    if Row=1 then SendStr(PronounHeCap)
    else SendStr(PronounHe);
   end;
   41: begin
    if Row=1 then SendStr(PronounHisCap)
    else SendStr(PronounHis);
   end;
   42: SendStr(PronounHim);
   94: begin
    if player.f117=1 then SendStr('ground')
    else
     case RandByte(3) of
      1: SendStr('floor');
      2: SendStr('wall');
      3: SendStr('doorway');
     end;
   end;
  end;
 end;
begin
 NameStr:=handnames[PlayerWield[1]];
 S2:=handnames[EnemyWield[1]];
 if not Valid then begin
  if not Ok then begin
   if (PlayerWield[2]<3) and (EnemyWield[2]<3) then I4:=1;
   if (PlayerWield[2]<3) and (EnemyWield[2]=3) then I4:=2;
   if (PlayerWield[2]=3) and (EnemyWield[2]<3) then I4:=3;
   if (PlayerWield[2]=3) and (EnemyWield[2]=3) then I4:=4;
  end
  else begin
   if EnemyWield[2]<3 then I4:=5;
   if EnemyWield[2]=3 then I4:=6;
  end;
 end
 else if not Ok then begin
  if (PlayerWield[2]<3) and (EnemyWield[2]<3) then I4:=7;
  if (PlayerWield[2]<3) and (EnemyWield[2]=3) then I4:=8;
  if (PlayerWield[2]=3) and (EnemyWield[2]<3) then I4:=9;
  if (PlayerWield[2]=3) and (EnemyWield[2]=3) then I4:=10;
 end
 else begin
  if EnemyWield[2]<3 then I4:=11;
  if EnemyWield[2]=3 then I4:=12;
 end;
 I2:=0;
 I3:=0;
 Done2:=false;
 repeat
  case I4 of
   1: I3:=random(76)+1;
   2: I3:=random(69)+8;
   3: I3:=random(18)+77;
   4: I3:=random(15)+82;
   5: I3:=random(31)+97;
   6: I3:=random(18)+128;
   7: I3:=random(20)+146;
   8: I3:=random(16)+150;
   9: I3:=random(8)+166;
   10: I3:=random(8)+168;
   11: I3:=random(23)+176;
   12: I3:=random(19)+188;
  end;
  seek(f_desc,I3);
  read(f_desc,r_desc);
  if (r_desc.f0=I4) or (r_desc.f1=I4) then begin
   Done2:=true;
   SendCRLF;
   for I2:=1 to r_desc.f2 do
    if r_desc.f3[I2] in [35..37,40..42,64,94] then FormatHitDesc(r_desc.f3[I2],I2)
    else SendStr(chr(r_desc.f3[I2]));
   SendCRLF;
   if r_desc.f83>0 then begin
    for I2:=1 to r_desc.f83 do
     if r_desc.f84[I2] in [35..37,40..42,64,94] then FormatHitDesc(r_desc.f84[I2],I2)
     else SendStr(chr(r_desc.f84[I2]));
    SendCRLF;
   end;
  end;
 until Done2;
end;
{ HasWeaponPower - Has weapon power }
function HasWeaponPower(Flag:boolean):boolean;
begin
 HasWeaponPower:=true;
 if not Flag then begin
  if (PlayerWield[1]>=4) and ((PlayerWield[1]<=7) and (PlayerWield[3]<1)) then HasWeaponPower:=false;
 end
 else if (EnemyWield[1]>=4) and ((EnemyWield[1]<=7) and (EnemyWield[3]<1)) then HasWeaponPower:=false;
end;
{ ApplyCombatDamage - Apply combat damage }
procedure ApplyCombatDamage(Flag:boolean; Num:byte);
var I:integer;
 J:integer;
 K:integer;
 Idx:integer;                     { Selected entry number }
 Code:integer;                    { Numeric result or status code }
 Tmp:integer;
 Slot:integer;                    { Result from round }
begin
 K:=0;
 Idx:=0;
 Code:=0;
 Tmp:=0;
 Slot:=0;
 if Num>=16 then
  case Num of
   16..17: Num:=1;
   18..19: Num:=2;
   20..21: Num:=3;
   22..23: Num:=4;
   24..25: Num:=5;
   26: Num:=6;
  end;
 if not Flag then begin
  I:=player.f118[1];
  J:=player.f120[1];
  if player.f148=2 then begin
   inc(I,round(I*0.1));
   dec(J,round(J*0.1));
  end;
  Tmp:=round((I-24)*0.25);
  if Tmp<=0 then Tmp:=1;
  Slot:=round((J-24)*0.1);
  if Slot<=0 then Slot:=1;
  Idx:=Tmp+Slot;
  Idx:=(Num-1)*2+1+Idx;
  Idx:=RandInt(Idx);
  if (player2.f144[1]>0) and (player2.f146>0) then
   case player2.f144[1] of
    1: Code:=round(Idx*0.45);
    2: Code:=round(Idx*0.5);
    3: Code:=round(Idx*0.55);
    4: Code:=round(Idx*0.6);
    5: Code:=round(Idx*0.7);
    6: Code:=round(Idx*0.45);
    7: Code:=round(Idx*0.5);
    8: Code:=round(Idx*0.55);
    9: Code:=round(Idx*0.57);
    10: Code:=round(Idx*0.6);
    11: Code:=round(Idx*0.65);
    12: Code:=round(Idx*0.75);
   end;
  K:=Idx-Code;
  K:=K+1;
  if (player2.f122[1]-K<=10) and ((player2.f148=2) and (RandByte(100)<=70)) then K:=K div 2;
  dec(player2.f122[1],K);
  if player2.f144[1]>0 then begin
   dec(player2.f146);
   if player2.f146<1 then begin
    SendCRLF;
    SendStr(AnsiColor(12));
    SendLn(OpponentSubjName+'''s '+armournames[player2.f144[1]]+' is so mangled that it has become useless!');
    Delay(player.f67);
    player2.f144[1]:=0;
    player2.f146:=0;
   end;
  end;
 end
 else begin
  I:=player2.f119;
  J:=player2.f121;
  if player2.f148=2 then begin
   inc(I,round(I*0.1));
   dec(J,round(J*0.1));
  end;
  Tmp:=round((I-24)*0.25);
  if Tmp<=0 then Tmp:=1;
  Slot:=round((J-24)*0.1);
  if Slot<=0 then Slot:=1;
  Idx:=Tmp+Slot;
  Idx:=(Num-1)*2+1+Idx;
  Idx:=RandInt(Idx);
  if (player.f144[1]>0) and (player.f146>0) then
   case player.f144[1] of
    1: Code:=round(Idx*0.45);
    2: Code:=round(Idx*0.5);
    3: Code:=round(Idx*0.55);
    4: Code:=round(Idx*0.6);
    5: Code:=round(Idx*0.7);
    6: Code:=round(Idx*0.45);
    7: Code:=round(Idx*0.5);
    8: Code:=round(Idx*0.55);
    9: Code:=round(Idx*0.57);
    10: Code:=round(Idx*0.6);
    11: Code:=round(Idx*0.65);
    12: Code:=round(Idx*0.75);
   end;
  K:=Idx-Code;
  K:=K+1;
  if (player.f122[1]-K<=10) and ((player.f148=2) and (RandByte(100)<=70)) then K:=K div 2;
  dec(player.f122[1],K);
  if player.f144[1]>0 then begin
   dec(player.f146);
   if player.f146<1 then begin
    SendCRLF;
    SendStr(AnsiColor(12));
    SendLn('Your '+armournames[player.f144[1]]+' is so mangled that it has become useless!');
    player.f144[1]:=0;
    player.f146:=0;
    Delay(player.f67 div 2);
   end;
  end;
 end;
end;
{ PlayerMeleeTurn - Player melee turn }
procedure PlayerMeleeTurn;
var I:integer;
 Line:Str20;                      { Current line of text }
 Buf:Str20;
 Found:boolean;                   { Indicates a matching entry }
begin
 Delay(player.f67);
 if HasWeaponPower(false) then begin
  if (PlayerWield[2]<3) and ((PlayerWield[1]>=4) and (PlayerWield[1]<=7)) then begin
   dec(PlayerWield[3]);
   if PlayerWield[2]=1 then dec(player.f136)
   else dec(player.f142);
  end;
  Line:=handnames[PlayerWield[1]];
  Buf:=handnames[EnemyWield[1]];
  Found:=false;
  inc(player.f128);
  if player.f65 then begin
   if RunActionCombat(false) then Found:=true;
  end
  else begin
   if player.f120[1]>44 then I:=RandByte(player.f120[1]+10)
   else I:=RandByte(54);
   if player.f120[1]>I then Found:=true;
  end;
  if Found then begin
   inc(player.f126[1]);
   SendStr(AnsiColor(11));
   ResolveMeleeHit(false,false);
   ApplyCombatDamage(false,lo(PlayerWield[1]));
  end
  else begin
   SendStr(AnsiColor(3));
   ResolveMeleeHit(false,true);
  end;
  ApplyDiseaseTick(0);
 end
 else begin
  SendCRLF;
  SendStr(AnsiColor(12));
  if PlayerWield[1]<8 then SendLn('Your '+handnames[PlayerWield[1]]+' has exhausted its power!')
  else SendLn('Your '+handnames[PlayerWield[1]]+' has exhausted its ammunition!');
  SwitchPlayerWeapon;
 end;
 if RandByte(100)>25 then exit;
 if length(player.f218)<=0 then exit;
 Delay(player.f67);
 SendCRLF;
 SendStr(AnsiColor(13)+'"');
 if (pos('%name%',player.f218)>0) or (pos('%NAME%',player.f218)>0) then begin
  I:=0;
  repeat
   inc(I);
   if player.f218[I]<>'%' then SendStr(player.f218[I])
   else begin
    SendStr(player2.f0);
    inc(I,5);
   end;
  until length(player.f218)<=I;
  SendLn('"');
 end
 else SendLn(player.f218+'"');
 Delay(player.f67);
end;
{ EnemyMeleeTurn - Enemy melee turn }
procedure EnemyMeleeTurn;
var I:byte;
 Line:Str20;                      { Current line of text }
 Buf:Str20;
 Amt:longint;                     { Amount under consideration }
 TmpStr:Str80;
begin
 Delay(player.f67);
 if HasWeaponPower(true) then begin
  if (EnemyWield[2]<3) and ((EnemyWield[1]>=4) and (EnemyWield[1]<=7)) then begin
   dec(EnemyWield[3]);
   if EnemyWield[2]=1 then dec(player2.f136)
   else dec(player2.f142);
  end;
  Line:=handnames[PlayerWield[1]];
  Buf:=handnames[EnemyWield[1]];
  if IsMonsterFight=true then begin
   if (player2.f126[1]>0) and (player2.f128>0) then begin
    Amt:=player2.f126[1];
    Amt:=Amt*100 div player2.f128;
    Amt:=Amt div 4;
   end
   else Amt:=0;
   I:=RandByte(65-Amt);
  end
  else if CurMonsterIdx=300 then begin
   Amt:=player.f126[1];
   Amt:=Amt*100 div player.f128;
   I:=RandByte(100);
   if I<=Amt then I:=1;
  end
  else if player2.f121>44 then I:=RandByte(player2.f121+10)
  else I:=RandByte(54);
  if I<player2.f121 then begin
   SendStr(AnsiColor(11));
   ResolveMeleeHit(true,false);
   ApplyCombatDamage(true,lo(EnemyWield[1]));
   CheckPoisonStrike;
  end
  else begin
   SendStr(AnsiColor(3));
   ResolveMeleeHit(true,true);
  end;
 end
 else begin
  SendCRLF;
  SendLn(AnsiColor(12)+PronounHisCap+' '+handnames[EnemyWield[1]]+' has run out of power!');
  Delay(player.f67);
  SwitchEnemyWeapon;
 end;
 if RandByte(100)>25 then exit;
 TmpStr:='';
 if not IsMonsterFight and (CurMonsterIdx<>2) then begin
  if HasItemType(8) then begin
   if RandByte(2)=1 then TmpStr:=r_r631.f347[1]
   else TmpStr:=r_r631.f347[3];
   for I:=1 to 5 do
    if (r_r43.f11[I]=CurMonsterIdx) and IsLowLevelRecruit then
     case RandByte(2) of
      1: TmpStr:='!';
      2: TmpStr:='&';
      3: TmpStr:='#';
     end;
  end
  else if RandByte(2)=1 then TmpStr:=r_r631.f347[2]
  else TmpStr:=r_r631.f347[4];
 end
 else if length(player2.f218)>0 then TmpStr:=player2.f218;
 if length(TmpStr)<=0 then exit;
 Delay(player.f67);
 SendCRLF;
 SendStr(AnsiColor(14));
 case TmpStr[1] of
  '!': begin
   case RandByte(3) of
    1: SendLn('"I''ll drag you back to ('+IntToStr(PrisonExitX)+','+IntToStr(PrisonExitY)+',3) and leave you!"');
    2: SendLn('"I''m sure the habitants of ('+IntToStr(PrisonExitX)+','+IntToStr(PrisonExitY)+
  ',3) will enjoy your company!"');
    3: SendLn('"Rumors of HX Soldiers seen at ('+IntToStr(PrisonExitX)+','+IntToStr(PrisonExitY)+',3)!"');
   end;
  end;
  '&': begin
   case RandByte(3) of
    1: SendLn('"I''ll have to feed you to my friend at ('+IntToStr(r_r33.p3.x)+','+IntToStr(r_r33.p3.y)+','+
  IntToStr(r_r33.p3.z)+')!"');
    2: SendLn('"You''ll be sure to die of fright at ('+IntToStr(r_r33.p3.x)+','+IntToStr(r_r33.p3.y)+','+
  IntToStr(r_r33.p3.z)+'), scum!"');
    3: SendLn('"Death awaits you at ('+IntToStr(r_r33.p3.x)+','+IntToStr(r_r33.p3.y)+','+IntToStr(r_r33.p3.z)+
  ')!"');
   end;
  end;
  '#': SendLn('"Spaceship?  What spaceship?"');
  else
   SendStr('"');
   if pos('%name%',TmpStr)>0 then begin
    I:=0;
    repeat
     inc(I);
     if TmpStr[I]<>'%' then SendStr(TmpStr[I])
     else begin
      SendStr(player.f0);
      inc(I,5);
     end;
    until I>=length(TmpStr);
    SendLn('"');
   end
   else SendLn(TmpStr+'"');
 end;
 Delay(player.f67);
end;
{ DrawPlayerWeapon - Draw player weapon }
procedure DrawPlayerWeapon;
var I:byte;
 J:byte;
begin
 if PlayerWield[1]<>0 then exit;
 if PlayerWield[2]<>0 then exit;
 if PlayerWield[3]<>0 then exit;
 I:=0;
 J:=0;
 if (player.f132[1]<=7) or (player.f132[1]>=16) then I:=lo(player.f132[1]);
 if (player.f138[1]<=7) or (player.f138[1]>=16) then J:=lo(player.f138[1]);
 if I>J then begin
  PlayerWield[1]:=player.f132[1];
  PlayerWield[2]:=1;
  PlayerWield[3]:=player.f136;
 end
 else begin
  PlayerWield[1]:=player.f138[1];
  PlayerWield[2]:=2;
  PlayerWield[3]:=player.f142;
 end;
 if (I=0) and (J=0) then begin
  PlayerWield[1]:=0;
  PlayerWield[2]:=3;
  PlayerWield[3]:=0;
 end;
 SendCRLF;
 SendStr(AnsiColor(13));
 if PlayerWield[1]>0 then SendLn('You rip out your '+handnames[PlayerWield[1]]+' and hurl into combat.')
 else SendLn('Armed without a weapon, your fists tighten as you step into battle.');
 Delay(player.f67 div 2);
end;
{ DrawEnemyWeapon - Draw enemy weapon }
procedure DrawEnemyWeapon;
var I:byte;
 J:byte;
begin
 if EnemyWield[1]<>0 then exit;
 if EnemyWield[2]<>0 then exit;
 if EnemyWield[3]<>0 then exit;
 I:=0;
 J:=0;
 if (player2.f132[1]<=7) or (player2.f132[1]>=16) then I:=lo(player2.f132[1]);
 if (player2.f138[1]<=7) or (player2.f138[1]>=16) then J:=lo(player2.f138[1]);
 if I>J then begin
  EnemyWield[1]:=player2.f132[1];
  EnemyWield[2]:=1;
  EnemyWield[3]:=player2.f136;
 end
 else begin
  EnemyWield[1]:=player2.f138[1];
  EnemyWield[2]:=2;
  EnemyWield[3]:=player2.f142;
 end;
 if (I=0) and (J=0) then begin
  EnemyWield[1]:=0;
  EnemyWield[2]:=3;
  EnemyWield[3]:=0;
 end;
 SendCRLF;
 SendStr(AnsiColor(13));
 if EnemyWield[1]>0 then SendLn(OpponentSubjName+' draws '+PronounHis+' '+handnames[EnemyWield[1]]+
  ' and prepares to fight.')
 else SendLn(OpponentSubjName+' pounces into combat lacking any weapons.');
 Delay(player.f67 div 2);
end;
{ RunCombatRound - Run combat round }
procedure RunCombatRound;
var Found:boolean;                { Indicates a matching entry }
begin
 Found:=false;
 DrawPlayerWeapon;
 DrawEnemyWeapon;
 MeleeDamage:=0;
 if not PlayerRangedDry then TryEnemyFlee(Found);
 if OpponentFled then exit;
 if player2.f122[1]<=0 then exit;
 if RandByte(2)=1 then begin
  if EnemyRangedDry=true then begin
   SendCRLF;
   SendLn(AnsiColor(12)+'You wildly curse as you frantically try to free yourself from the flaming net!');
   Delay(player.f67);
   EnemyRangedDry:=false;
  end
  else PlayerMeleeTurn;
  if (player2.f122[1]>0) and not Found then
   if PlayerRangedDry=true then begin
    SendCRLF;
    SendLn(AnsiColor(12)+'Like a caught shark, '+OpponentObjName+' reels into a frenzy trying to free');
    SendLn(PronounHim+'self from the net!');
    Delay(player.f67);
    PlayerRangedDry:=false;
   end
   else EnemyMeleeTurn;
 end
 else begin
  if not Found then
   if PlayerRangedDry=true then begin
    SendCRLF;
    SendLn(AnsiColor(12)+'Like a caught shark, '+OpponentObjName+' reels into a frenzy trying to free');
    SendLn(PronounHim+'self from the net!');
    Delay(player.f67);
    PlayerRangedDry:=false;
   end
   else EnemyMeleeTurn;
  if player.f122[1]>0 then
   if EnemyRangedDry=true then begin
    SendCRLF;
    SendLn(AnsiColor(12)+'You wildly curse as you frantically try to free yourself from the net!');
    Delay(player.f67);
    EnemyRangedDry:=false;
   end
   else PlayerMeleeTurn;
 end;
 ShowCombatHeader;
end;
{ OfferSurrender - Offer surrender }
procedure OfferSurrender(Flag:boolean; var Num:byte);
var Ch:char;                      { Input character or menu response }
 Amt:longint;                     { Amount under consideration }
 Key:char;                        { Key }
 I:byte;
 Found:boolean;                   { Indicates a matching entry }
begin
 ShowCrystals;
 SendCRLF;
 SendStr(AnsiColor(12)+'Surrender to '+OpponentObjName+'?  י ');
 AskYesNo(Ch,'N');
 if Ch='Y' then begin
  Num:=1;
  SendCRLF;
  SendLn(AnsiColor(10)+'You throw down your weapons and raise your hands in the air to surrender.');
  SendCRLF;
  if (CurMonsterIdx=2) or ((CurMonsterIdx=4) or ((CurMonsterIdx=51) or ((CurMonsterIdx=101) or ((CurMonsterIdx=201)
   or (player.f117=6))))) then begin
   SendStr(AnsiColor(6));
   if CurMonsterIdx=2 then begin
    SendLn('Overkill''s eyes glow a dark red as he puts you into a trance.  He lowers');
    SendLn('his hands and his power forces you to your knees.  With a quick swing,');
    SendLn('Overkill smashes his Xendrix over the back of your head and you fall');
    SendLn('unconscious.');
   end
   else begin
    if CurMonsterIdx=4 then begin
     SendLn('The Rad-Hound quickly leaps towards your throat as you raise your hands');
     SendLn('to surrender.  You can''t help but fall to your back as he leaps upon');
     SendLn('you!  Hearing the noise of battle, a nearby Hydrite Guard rushes over to');
     SendLn('where you have fallen...');
     SendCRLF;
    end;
    if HasItemType(8) then SendLn('"It would be better to DIE than to surrender to a Hydrite!" the guard')
    else SendLn('"Tis shifa a husflur DEITHSLR en groffling unsta Hydrite!" the guard');
    SendLn('snorts.  With a quick swing, he smashes his weapon over the back of');
    SendLn('your head and you fall unconscious.');
   end;
   assign(f_r24,DataPath+prisonfn);
   reset(f_r24);
   Ch:='N';
   I:=0;
   repeat
    I:=I+1;
    seek(f_r24,I);
    read(f_r24,r_r24);
    if length(r_r24.f0)=0 then begin
     r_r24.f0:=player.f0;
     r_r24.f22:=player.f85 shr 1+CurJulianDay;
     seek(f_r24,I);
     write(f_r24,r_r24);
     player.f114:=7;
     player.f117:=3;
     SaveMapData('PRISONS.MAP',r_r43.f1);
     CalcHitChance(I+1+1,player.f115,player.f116);
     I:=9;
     Ch:='Y';
     WriteGameLog('N','Surrendered to '+player2.f0+' and put in the Hydrite Prison!');
    end;
   until I=9;
   close(f_r24);
   CombatEnded:=true;
   PausePrompt;
   if Ch='N' then begin
    SendCRLF;
    SendLn(AnsiColor(14)+'The prison cells are full, so '+PronounHe+' strips you of your weapons and armor and');
    SendLn('leaves you for the vultures.');
    Delay(2000);
    player.f114:=3;
    player.f117:=1;
    player.f115:=PrisonExitX;
    player.f116:=PrisonExitY;
    player.f77:=0;
    for I:=1 to 3 do begin
     player.f132[I]:=0;
     player.f138[I]:=0;
    end;
    for I:=1 to 2 do player.f144[I]:=0;
   end;
   GameOverFlag:=true;
  end
  else begin
   if (IsMonsterFight=true) or (player2.f93='Humanoid') then begin
    if not Flag then SendLn(AnsiColor(11)+'"I demand all of your water crystals, pathetic coward!!"')
    else begin
     SendLn(AnsiColor(11)+'"You ain''t gonna get off so easy, wimp.  Tell ya what, if you give me a');
     SendLn('little more than... say, HALF your water crystals, then maybe you''ll be');
     SendLn('lucky enough to walk away alive..."');
    end;
   end
   else begin
    SendLn(AnsiColor(11)+OpponentSubjName+' snarls and begins clawing your backpack.  '+PronounHeCap+' manages to');
    SendLn('rip open your water crystal supply.  Maybe it would be a good idea if you');
    SendStr('were to give '+PronounHim+' ');
    if not Flag then SendStr(AnsiColor(15)+'ALL '+AnsiColor(11))
    else SendStr(AnsiColor(15)+'half '+AnsiColor(11));
    SendLn('of your crystals in return for your life.');
   end;
   repeat
    repeat
     ShowCrystals;
     SendCRLF;
     Amt:=ReadNumber(AnsiColor(11)+'How many do you want to give to '+PronounHim+'?  י ');
     if Amt>player.f77 then begin
      SendCRLF;
      SendLn(AnsiColor(12)+'I think you miscounted your crystals.  Try again.');
      Delay(player.f67);
     end;
    until (Amt<=player.f77) or (not CommCarrier or GameOverFlag);
    SendCRLF;
    SendStr(AnsiColor(10)+'Are you sure you want to surrender '+AnsiColor(15));
    SendStr(IntToStr(Amt)+AnsiColor(10)+' crystals?  י ');
    AskYesNo(Key,'N');
   until (Key='Y') or (not CommCarrier or GameOverFlag);
   Found:=false;
   if not Flag then Found:=(Amt>0) and (Amt=player.f77)
   else Found:=(Amt>0) and (player.f77 div 2<=Amt);
   if Found then begin
    dec(player.f77,Amt);
    inc(player2.f77,Amt);
    CombatEnded:=true;
    if (IsMonsterFight=true) or (player2.f93='Humanoid') then begin
     SendCRLF;
     SendLn(AnsiColor(11)+'"Deal..." says '+OpponentObjName+' as '+PronounHe+' transfers the water crystals from');
     SendLn('your pack.');
     if Amt<=500 then begin
      Delay(player.f67);
      SendCRLF;
      SendLn(AnsiColor(3)+'"Next time... there will be no pity."  Your jaw crushes as '+PronounHe+' waps you');
      SendLn('across the face.  You dazily watch '+OpponentObjName+' run off into the');
      SendLn('darkness.');
      dec(player.f122[1],RandInt(5));
      if player.f122[1]<1 then player.f122[1]:=1;
     end
     else begin
      SendCRLF;
      SendLn(AnsiColor(3)+OpponentSubjName+' cackles evilishly as '+PronounHe+' runs off into the darkness.');
     end;
     if IsMonsterFight=true then LogBulletin('(','',player2.f0,player.f0);
    end
    else begin
     SendCRLF;
     SendLn(AnsiColor(11)+OpponentSubjName+' snorts in delight as you transfer your water crystals over');
     SendLn('to '+PronounHis+' small supply.  '+PronounHeCap+' claws at '+PronounHis+
      ' pile of crystals eagerly counting');
     SendLn(PronounHis+' newly gained treasure.  You slip out of view of '+OpponentObjName+'.');
    end;
    if not IsMonsterFight then begin
     if not Flag then Amt:=player2.f81
     else Amt:=round(player2.f81*0.4);
    end
    else begin
     Amt:=(player2.f85+1)*200;
     inc(Amt,(player2.f119+player2.f121+player2.f124)*5);
     if player2.f85>player.f85 then inc(Amt,(player2.f85-player.f85)*500);
     if Flag=true then Amt:=round(Amt*0.4);
    end;
    inc(player2.f81,Amt);
    dec(player.f81,Amt);
    if player.f81<=1 then player.f81:=1;
    SendCRLF;
    SendLn(AnsiColor(11)+'(You are deducted '+AnsiColor(12)+IntToStr(Amt)+AnsiColor(11)+' experience points!)');
    PausePrompt;
   end
   else if (IsMonsterFight=true) or (player2.f93='Humanoid') then begin
    SendCRLF;
    SendLn(AnsiColor(12)+'"NO DEAL!" shouts '+OpponentObjName+' as '+PronounHe+' lunges '+PronounHis+
     ' fists up into your');
    SendLn('throat.  Blood spews from your mouth like a fountain as you drop to the');
    SendLn('ground.');
    if IsMonsterFight=true then LogBulletin('*','',player2.f0,player.f0);
    SyncSystemClock;
    player.f216:=CurJulianDay;
    player.f122[1]:=-1;
    PausePrompt;
   end
   else begin
    SendCRLF;
    SendLn(AnsiColor(12)+OpponentSubjName+' is terribly upset at your measly offering of crystals.  With');
    SendLn('one swipe of '+PronounHis+' claw, your head rolls off of your shoulders and bounces');
    SendLn('on the ground.  Your eyes twitch in reflex and the rest of your body walks');
    SendLn('aimlessly around until it flops to the ground.');
    SyncSystemClock;
    player.f216:=CurJulianDay;
    player.f122[1]:=-1;
    PausePrompt;
   end;
  end;
 end
 else Num:=0;
end;
{ HandleCombatChoice - Handle combat choice }
procedure HandleCombatChoice(Ok:boolean);
var Choice:char;                  { Choice }
 Valid:boolean;                   { Valid }
 I2:byte;
 NameStr:Str10;                   { Name text }
 Done2:boolean;                   { Done2 }
 I3:byte;
 I4:byte;
 I5:integer;
 { Resolve the player's attempt to escape combat. }
 function TryPlayerFlee(Col:byte; Row:byte):boolean;
 begin
  if (map[Col][Row]^<>#1) and ((map[Col][Row]^<>'c') and (map[Col][Row]^<>#16)) then TryPlayerFlee:=true
  else TryPlayerFlee:=false;
 end;
begin
 SendCRLF;
 SendStr(AnsiColor(12)+'Run from '+OpponentObjName+'?  י ');
 AskYesNo(Choice,'N');
 if Choice<>'Y' then exit;
 Valid:=false;
 if not Ok then begin
  SendCRLF;
  SendLn(AnsiColor(5)+'Seeing as how you have a good chance of avoiding battle from this sighting,');
  SendLn('you rear up and take off running.');
  Valid:=true;
 end
 else begin
  SendCRLF;
  SendLn(AnsiColor(5)+'You attempt to break from combat and free yourself from '+OpponentObjName+'.');
  SendCRLF;
  Delay(player.f67);
  if player.f118[1]>49 then I2:=RandByte(player.f118[1]+5)
  else I2:=RandByte(55);
  if I2<player.f118[1] then begin
   if AnsiTermActive then SendTermCmd('$V');
   SendStr(AnsiColor(15)+'<WAP!>  ');
   Delay(player.f67 div 2);
   SendLn(AnsiColor(10)+'You knock '+OpponentObjName+' back and buy some free time to escape.');
   Delay(player.f67);
   Valid:=true;
  end
  else begin
   if AnsiTermActive then SendTermCmd('$Z');
   SendStr(AnsiColor(12)+'<POW!>  ');
   Delay(player.f67 div 2);
   SendLn(AnsiColor(2)+PronounHeCap+' slams you to the ground and prevents you from running.');
   dec(player.f122[1],RandInt(4));
   Delay(player.f67);
   Valid:=false;
   ShowCombatHeader;
  end;
 end;
 if not Valid then exit;
 Valid:=false;
 repeat
  SendCRLF;
  SendStr(AnsiColor(3)+'                          ');
  NameStr:='';
  if TryPlayerFlee(player.f115-1,player.f116-1) then NameStr:=NameStr+'NW  '
  else NameStr:=NameStr+'תת  ';
  if TryPlayerFlee(player.f115,player.f116-1) then NameStr:=NameStr+'N  '
  else NameStr:=NameStr+'ת  ';
  if TryPlayerFlee(player.f115+1,player.f116-1) then NameStr:=NameStr+'NE'
  else NameStr:=NameStr+'תת';
  SendLn(NameStr);
  SendStr(AnsiColor(9)+'Run in which direction? '+AnsiColor(3)+'   ');
  NameStr:='';
  if TryPlayerFlee(player.f115-1,player.f116) then NameStr:=NameStr+'W ִ*ִ '
  else NameStr:=NameStr+'ת ִ*ִ ';
  if TryPlayerFlee(player.f115+1,player.f116) then NameStr:=NameStr+'E'
  else NameStr:=NameStr+'ת';
  SendLn(NameStr);
  SendStr(AnsiColor(3)+'                          ');
  NameStr:='';
  if TryPlayerFlee(player.f115-1,player.f116+1) then NameStr:=NameStr+'SW  '
  else NameStr:=NameStr+'תת  ';
  if TryPlayerFlee(player.f115,player.f116+1) then NameStr:=NameStr+'S  '
  else NameStr:=NameStr+'ת  ';
  if TryPlayerFlee(player.f115+1,player.f116+1) then NameStr:=NameStr+'SE'
  else NameStr:=NameStr+'תת';
  SendLn(NameStr);
  SendCRLF;
  SendStr(AnsiColor(9)+'י ');
  repeat
   Choice:=upcase(GetKey);
  until (Choice in ['*','1'..'9','E','N','S','W']) or (not CommCarrier or GameOverFlag);
  if not (Choice in ['*','5']) then PrintDirName(Choice);
  case Choice of
   '7': begin
    if TryPlayerFlee(player.f115-1,player.f116-1) then Valid:=true;
    NameStr:='northwest';
   end;
   'N','8': begin
    if TryPlayerFlee(player.f115,player.f116-1) then Valid:=true;
    NameStr:='north';
   end;
   '9': begin
    if TryPlayerFlee(player.f115+1,player.f116-1) then Valid:=true;
    NameStr:='northeast';
   end;
   'E','6': begin
    if TryPlayerFlee(player.f115+1,player.f116) then Valid:=true;
    NameStr:='east';
   end;
   '3': begin
    if TryPlayerFlee(player.f115+1,player.f116+1) then Valid:=true;
    NameStr:='southeast';
   end;
   'S','2': begin
    if TryPlayerFlee(player.f115,player.f116+1) then Valid:=true;
    NameStr:='south';
   end;
   '1': begin
    if TryPlayerFlee(player.f115-1,player.f116+1) then Valid:=true;
    NameStr:='southwest';
   end;
   'W','4': begin
    if TryPlayerFlee(player.f115-1,player.f116) then Valid:=true;
    NameStr:='west';
   end;
   '*','5': begin
    Valid:=true;
    NameStr:='RETURN';
   end;
  end;
  if not Valid then begin
   SendCRLF;
   SendLn(AnsiColor(15)+'That direction doesn''t offer an escape route!');
  end;
 until Valid or (not CommCarrier or GameOverFlag);
 if NameStr<>'RETURN' then begin
  CombatEnded:=true;
  SendCRLF;
  SendLn(AnsiColor(14)+'You dash off to the '+NameStr+' with your pack juggling heavily behind.');
  Delay(player.f67);
  inc(player2.f87[1]);
  if (IsMonsterFight=true) or (player2.f93='Humanoid') then begin
   Done2:=false;
   if (player2.f132[1]>=8) and (player2.f132[1]<=15) then Done2:=true
   else if (player2.f138[1]>=8) and (player2.f138[1]<=15) then Done2:=true;
   if not Done2 then begin
    SendCRLF;
    if player.f117=1 then begin
     SendLn(AnsiColor(15)+OpponentSubjName+' attempts to chase you but finally realizes there is better');
     SendLn('meat out here in the wastelands.  You luckily escape without harm.');
    end
    else begin
     SendLn(AnsiColor(15)+OpponentSubjName+' attempts to chase you through the maze of hallways but then');
     SendLn('realizes that you can''t go too far inside of the building.');
    end;
    PausePrompt;
   end
   else begin
    I3:=0;
    I4:=0;
    if (player2.f132[1]>=8) and (player2.f132[1]<=15) then I3:=lo(player2.f132[1]);
    if (player2.f138[1]>=8) and (player2.f138[1]<=15) then I4:=lo(player2.f138[1]);
    if I3>I4 then begin
     EnemyWield[1]:=player2.f132[1];
     EnemyWield[2]:=1;
     EnemyWield[3]:=player2.f136;
    end
    else begin
     EnemyWield[1]:=player2.f138[1];
     EnemyWield[2]:=2;
     EnemyWield[3]:=player2.f142;
    end;
    SendCRLF;
    SendLn(AnsiColor(15)+'As you glance back, '+OpponentObjName+' sights '+PronounHis+' '+handnames[EnemyWield[1]]+
     ' at you!');
    Delay(player.f67);
    SendCRLF;
    if EnemyWield[3]>0 then begin
     if AnsiTermActive then SendTermCmd('$E');
     SendStr(AnsiColor(13)+'BAM!');
     Delay(player.f67 div 2);
     SendStr(AnsiColor(3)+' "Oh...');
     Delay(250);
     SendStr('Sh');
     Delay(150);
     for I3:=1 to 20 do begin
      SendStr('i');
      Delay(35);
     end;
     Delay(player.f67);
     I2:=RandByte(63);
     if player2.f121<=I2 then
      case RandByte(2) of
       1: begin
        if AnsiTermActive then SendTermCmd('$U');
        SendLn(AnsiColor(12)+'... AHHHHHH!"');
        Delay(player.f67);
        SendCRLF;
        SendStr(AnsiColor(15));
        if player.f117=1 then begin
         SendLn('Something strikes you in the back, and you collapse to the ground.');
         SendLn('Luckily for you, '+OpponentObjName+' leaves you for the vultures.');
        end
        else begin
         SendLn('Something strikes you in the back, and you tumble in pain to the floor.');
         SendLn('Luckily for you, '+OpponentObjName+' leaves you for a later meal.');
        end;
        dec(player.f122[1],RandInt(EnemyWield[1]-4));
        Delay(1000);
        if (player.f122[1]<1) and (player.f216=0) then begin
         SyncSystemClock;
         player.f216:=CurJulianDay;
         SendCRLF;
         SendLn(AnsiColor(2)+'-- Except maybe this time you weren''t so lucky.  You lay on the ground and');
         SendLn('watch your raggedy clothes turn red with blood.  Not even medical kits can');
         SendLn('help you now as you fade to black.');
         WriteGameLog('N','KILLED by '+OpponentObjName+'!!');
         if IsMonsterFight=true then begin
          LogBulletin(')','',player2.f0,player.f0);
          I5:=(player2.f85+1)*100;
          inc(I5,(player.f118[1]+player.f120[1]+player.f124)*5);
          inc(player2.f81,I5);
          inc(player2.f77,player.f77);
          inc(player2.f91);
         end;
        end;
        PausePrompt;
       end;
       2: begin
        if AnsiTermActive then SendTermCmd('$Y');
        SendLn(AnsiColor(11)+'... <SNIP!>"');
        Delay(player.f67);
        SendCRLF;
        if player.f77>65535 then I5:=RandWord(32517)
        else if player.f77>0 then I5:=RandLong(player.f77 div 2)
        else I5:=0;
        dec(player.f77,I5);
        if player.f77<0 then player.f77:=0;
        SendStr(AnsiColor(15));
        SendLn(OpponentSubjName+'''s shot grazes your pack and leaks out '+IntToStr(I5)+' crystals');
        SendLn('before you have time to fix the hole.  At least you make it to a safe area.');
        PausePrompt;
       end;
      end
     else begin
      if AnsiTermActive then SendTermCmd('$W');
      SendLn(AnsiColor(10)+'... <ZZIP!>"');
      Delay(player.f67);
      SendCRLF;
      if player.f117=1 then begin
       SendLn(AnsiColor(15)+PronounHisCap+' shot whizzes by your head and skims the ground some 100 yards away.');
       SendLn(OpponentSubjName+' fades out of view as you make it to a safe area.');
      end
      else begin
       SendLn(AnsiColor(15)+PronounHisCap+' shot streaks by your head as you roll to the hard floor.  You dash');
       SendLn('into the dark hallways, leaving '+OpponentObjName+' a few echoes away.');
      end;
      PausePrompt;
     end;
    end
    else begin
     SendStr(AnsiColor(12)+'<CLICK!>  ');
     Delay(player.f67 div 2);
     SendLn(AnsiColor(3)+PronounHisCap+' long-range weapon is powerless, and you easily run to safety.');
     PausePrompt;
    end;
   end;
  end
  else begin
   SendCRLF;
   SendLn(AnsiColor(15)+OpponentSubjName+' charges after you but stops after a few meters.  '+PronounHeCap+' grunts');
   SendLn('in disgust as you successfully escape.');
   PausePrompt;
  end;
  if player.f122[1]>0 then begin
   case Choice of
    '7': begin
     dec(player.f116);
     dec(player.f115);
    end;
    '8','N': dec(player.f116);
    '9': begin
     inc(player.f115);
     dec(player.f116);
    end;
    '6','E': inc(player.f115);
    '3': begin
     inc(player.f115);
     inc(player.f116);
    end;
    '2','S': inc(player.f116);
    '1': begin
     dec(player.f115);
     inc(player.f116);
    end;
    '4','W': dec(player.f115);
   end;
   if IsMonsterFight=true then LogBulletin('''','',player2.f0,player.f0);
  end;
 end
 else begin
  SendLn(AnsiColor(3)+'Return to Combat');
  CombatEnded:=false;
 end;
end;
{ RunMeleeCombat - Run melee combat }
procedure RunMeleeCombat;
var I:byte;
 J:byte;
 Ch:char;                         { Input character or menu response }
 Key:char;                        { Key }
 Found:boolean;                   { Indicates a matching entry }
begin
 assign(f_desc,'DESC.DAT');
 reset(f_desc);
 SendCRLF;
 SendLn(AnsiColor(15)+'You both clash in for hand-to-hand combat.');
 ShowCombatHeader;
 Delay(player.f67 div 2);
 Found:=false;
 for J:=1 to 3 do begin
  PlayerWield[J]:=0;
  EnemyWield[J]:=0;
 end;
 if (player.f148=1) or (player.f148=3) then inc(player.f130,player2.f130 div 35)
 else inc(player.f130,player2.f130 div 25);
 if IsLowLevelRecruit then inc(player.f89);
 if IsMonsterFight=true then inc(player2.f89);
 I:=0;
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   TermLineFlags[5]:=0;
   if not Found then begin
    if not player.f63 then begin
     CheckLowHealthWarn(7,false);
     SendCRLF;
     SendLnAbort(AnsiColor(15)+player.f0+' vs. '+player2.f0+AnsiColor(4));
     for J:=1 to length(player.f0+player2.f0)+5 do SendStr('~');
     SendCRLF;
     SendLnAbort(AnsiColor(10)+'-[A] Attack            -[T] To the Death');
     SendLnAbort('-[S] Surrender!        -[R] Run from Combat');
     SendLnAbort('-[C] Check Status      -[V] View Opponent');
     SendLnAbort('-[E] Exchange Weapons  -[M] Toggle Combat Mode');
     SendLnAbort('');
     SendLnAbort('-[D] Change Text Delay -[X] Expert Menus');
     SendCRLF;
     SendStr(AnsiColor(15)+'-<Hand-To-Hand>  י ');
    end
    else begin
     SendCRLF;
     SendStr(AnsiColor(10)+'A)ttack T)ill Death E)xchange R)un S)urrender C)heck V)iew M)odes י ');
    end;
    repeat
     Ch:=upcase(GetKey);
    until (Ch in [#13,'?','A','C'..'E','M','R'..'T','V','X']) or (not CommCarrier or GameOverFlag);
    SendLn(Ch);
    case Ch of
     'A': begin
      inc(I);
      RunCombatRound;
     end;
     'T': begin
      SendCRLF;
      SendStr(AnsiColor(15)+'Fight '+OpponentObjName+' to the DEATH?  י ');
      AskYesNo(Key,'N');
      if Key='Y' then begin
       SendCRLF;
       SendLn(AnsiColor(12)+'TO THE DEATH!'+AnsiColor(3));
       Delay(player.f67 div 2);
       Found:=true;
       inc(I);
       RunCombatRound;
      end;
     end;
     'E': SwitchPlayerWeapon;
     'R': begin
      if player.f117=3 then begin
       SendCRLF;
       SendLn(AnsiColor(12)+'The walls seem to close in on you, and there is no where to run.  Your best');
       SendLn('bet would be to surrender to survive!');
      end
      else if player.f117=6 then begin
       SendCRLF;
       SendLn(AnsiColor(12)+'It''s not likely that you''d be able to escape from your opponent inside');
       SendLn('the transport ship.');
      end
      else if not EnemyRangedDry then HandleCombatChoice(true)
      else if not PlayerRangedDry then begin
       SendCRLF;
       SendLn(AnsiColor(12)+'Still trying to cut your way through the net, '+OpponentObjName+' moves in');
       SendLn('for the kill!');
       Delay(player.f67);
       DrawEnemyWeapon;
       MeleeDamage:=0;
       inc(I);
       EnemyMeleeTurn;
       EnemyRangedDry:=false;
      end;
     end;
     'D': SetCombatDelay;
     'X': begin
      SendCRLF;
      player.f63:=not player.f63;
      if player.f63 then SendLn(AnsiColor(12)+'Expert level now ON!')
      else SendLn(AnsiColor(15)+'Expert level now OFF!');
      PausePrompt;
     end;
     'S': OfferSurrender(true,J);
     'C': begin
      ShowPlayerStats(player,1,true);
      if not player.f63 then ClearScreen;
     end;
     'V': begin
      ShowPlayerStats(player2,4,true);
      if not player.f63 then ClearScreen;
     end;
     'M': ToggleCombatMode;
     #13,'?': ClearScreen;
    end;
   end
   else begin
    inc(I);
    RunCombatRound;
   end;
  end;
  if (player.f122[1]>0) and ((player2.f122[1]>0) and ((player.f117=6) and (CurMonsterIdx=2))) then SelectCombatArena(
   I);
 until (player.f122[1]<1) or ((player2.f122[1]<1) or (CombatEnded or (OpponentFled or (not CommCarrier or
  GameOverFlag))));
 close(f_desc);
 EnemyRangedDry:=false;
 PlayerRangedDry:=false;
 J:=0;
 repeat
  inc(J);
  if player.projs[J].on and ((player.projs[J].n>0) and (projnames[r_r43.f21[J][1]]='Deadeye')) then begin
   player.projs[J].n:=0;
   player.f118[1]:=player.f119;
  end;
 until J=11;
end;
end.
