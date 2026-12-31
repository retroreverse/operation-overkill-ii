{ =========================================================================== }
{  MTPVP.PAS                                                                  }
{  Automated Gate Guard & Hydrite raid combat for MAINTOO                     }
{ =========================================================================== }
unit MTPVP;
{$S-,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos,OOGLOBAL;
type
 Tarray_1_3_of_byte=array[1..3] of byte;
 TRec_0_1BEE_56=record f0:char; { +0x00 unknown }
   f1:Str80; { +0x01 unknown }
   end;
const
 itemprice:array[0..45] of longint=(0,5,120,175,280,500,450,800,900,1100,1800,3000,8625,29515,5000,5000,5000,7250,10,
  125,150,75,50,5000,17500,75,1025,195,4500,22500,8750,1900,36600,150,75,85,250,350,95,825,500,175,2525,70,265,1200);
 suitprice:array[0..27] of longint=(0,200,2000,4000,8000,14500,25000,40000,3000,6000,8500,13000,19500,27000,45000,65000,
  300,350,1000,2500,4000,6000,10000,12500,15000,21000,38000,0);
 PvpWeaponCost:array[1..14] of longint=(700,4250,9500,18000,32500,55750,0,7500,12000,19250,30500,41000,64750,0);
  { Pvp weapon cost }
var
 GuardDisplayName:Str30;          { Guard display name }
 GuardTargetName:Str30;           { Guard target name }
 fill103B:byte;                   { Preserve data segment spacing }
 fill103C:array[1..256] of byte;  { Preserve data segment spacing }
 wield1:Tarray_1_3_of_byte;       { Wield1 }
 wield2:Tarray_1_3_of_byte;       { Wield2 }
 PvpDamageTotal:integer;          { Pvp damage total }
procedure LoadMonsterFighter;
procedure PickRandomMonster;
procedure ResetMonsterRec;
procedure ResolvePvpMelee;
procedure ClearWieldSlots;
procedure RunAutoBattle;
procedure GuardVisitSupply;
function CheckGuardAlive:boolean;
procedure RunHydriteRaid;
implementation
uses OOINVEN,OOLIB;
procedure AwardPvpExp(Flag:boolean); forward;
function CheckWeaponJammed(Flag:boolean):boolean; forward;
procedure AddMeleeBonus(Flag:boolean; Num:byte); forward;
procedure CalcPvpDamage(Flag:boolean; Num:byte); forward;
procedure GuardAttackRound; forward;
procedure EnemyAttackRound; forward;
procedure TryEnemyRetreat(var Flag:boolean); forward;
procedure TryGuardRetreat(var Flag:boolean); forward;
procedure CheckSpecialHit; forward;
procedure ApplyArmorWear(PlrRec:TPlayer; var SlotList:Tarray_1_3_of_byte); forward;
function HasAmmoLeft(Flag:boolean):boolean; forward;
procedure SelectPvpWeapon(Flag:boolean; Num:byte); forward;
procedure GuardWieldRound; forward;
procedure EnemyWieldRound; forward;
procedure CheckGuardUnarmed; forward;
procedure CheckEnemyUnarmed; forward;
procedure ChooseBestWeapons; forward;
procedure GuardUseMedpack; forward;
{ LoadMonsterFighter - Load monster fighter }
procedure LoadMonsterFighter;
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
 for I:=1 to 12 do player2.f149[I]:=r_r631.f45[I];
 for I:=1 to 2 do player2.f144[I]:=r_r631.f40[I];
 player2.f148:=r_r631.f44;
 player2.f119:=r_r631.f22;
 player2.f118[1]:=player2.f119;
 player2.f121:=r_r631.f23;
 player2.f120[1]:=player2.f121;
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
 player2.f77:=player2.f85*RandLong(800);
 player2.f81:=player2.f130*5+(player2.f144[1]*20+(player2.f138[1]*10+((player2.f85+1)*200+(player2.f119+player2.f121+
  player2.f124)*5+player2.f132[1]*10)));
 I:=1;
 case player.f85 of
  5..6: if player.f114<2 then I:=3;
  7..8: if player.f114<3 then I:=4;
  9: if player.f114<4 then I:=5;
  10..13: if player.f114<5 then I:=6;
 end;
 if I>1 then begin
  player2.f81:=player2.f81 div I;
  player2.f77:=player2.f77 div I;
 end;
end;
{ AwardPvpExp - Award PvP experience }
procedure AwardPvpExp(Flag:boolean);
var I:integer;
begin
 if not Flag then begin
  if not IsMonsterFight then I:=word(player2.f81)
  else begin
   I:=(player2.f85+1)*200;
   inc(I,(player2.f119+player2.f121+player2.f124)*5);
   if player2.f85>player.f85 then inc(I,(player2.f85-player.f85)*500);
  end;
  inc(player.f81,I);
  if not IsMonsterFight then begin
   inc(player.f77,player2.f77);
   player2.f77:=0;
  end;
  inc(player.f87[1]);
  inc(player.f91);
 end
 else if IsMonsterFight=true then begin
  I:=(player2.f85+1)*100;
  inc(I,(player.f118[1]+player.f120[1]+player.f124)*5);
  inc(player2.f81,I);
  inc(player2.f87[1]);
  inc(player2.f91);
 end;
end;
{ PickRandomMonster - Pick random monster }
procedure PickRandomMonster;
var fill0:byte;                   { Preserve data segment spacing }
begin
 OpponentRecNum:=101;
 assign(f_r631,DataPath+monstersfn);
 reset(f_r631);
 seek(f_r631,CurMonsterIdx);
 read(f_r631,r_r631);
 close(f_r631);
 if RandByte(2)=1 then inc(r_r631.f22,RandByte(4))
 else dec(r_r631.f22,RandByte(4));
 if RandByte(2)=1 then inc(r_r631.f23,RandByte(4))
 else dec(r_r631.f23,RandByte(4));
 if RandByte(2)=1 then inc(r_r631.f26,RandInt(4))
 else dec(r_r631.f26,RandInt(4));
 r_r631.f24[1]:=r_r631.f26;
 if r_r631.f61=0 then r_r631.f61:=RandByte(80)
 else if RandByte(2)=1 then r_r631.f61:=r_r631.f61+RandByte(10)
 else if r_r631.f61>10 then r_r631.f61:=r_r631.f61-RandByte(10);
 if r_r631.f61>100 then r_r631.f61:=100;
 LoadMonsterFighter;
end;
{ ResetMonsterRec - Reset monster record }
procedure ResetMonsterRec;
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
 for I:=1 to 12 do begin
  player2.f149[I]:=0;
  player2.f161[I]:=0;
 end;
 for I:=1 to 2 do player2.f144[I]:=0;
 player2.f148:=0;
 for I:=1 to 3 do player2.f87[I]:=0;
 for I:=1 to 2 do begin
  player2.f118[I]:=0;
  player2.f120[I]:=0;
  player2.f122[I]:=0;
 end;
 player2.f115:=0;
 player2.f116:=0;
 player2.f114:=0;
 player2.f117:=0;
 player2.f131:=0;
 player2.f218:='';
 player2.f299:=false;
end;
{ CheckWeaponJammed - Check weapon jammed }
function CheckWeaponJammed(Flag:boolean):boolean;
begin
 CheckWeaponJammed:=false;
 if not Flag then begin
  if wield1[2]=3 then CheckWeaponJammed:=true
  else if wield1[3]>0 then CheckWeaponJammed:=true;
 end
 else if wield2[2]=3 then CheckWeaponJammed:=true
 else if wield2[3]>0 then CheckWeaponJammed:=true;
end;
{ AddMeleeBonus - Add melee bonus }
procedure AddMeleeBonus(Flag:boolean; Num:byte);
begin
 inc(PvpDamageTotal,Num-7+RandInt(Num-4));
 if Num=14 then inc(PvpDamageTotal,4);
 if not Flag then dec(player2.f122[1],PvpDamageTotal)
 else dec(player.f122[1],PvpDamageTotal);
end;
{ CalcPvpDamage - Calc PvP damage }
procedure CalcPvpDamage(Flag:boolean; Num:byte);
var I:integer;
 J:integer;
 K:integer;
 Line:Str10;                      { Current line of text }
begin
 if not Flag then begin
  if wield1[2]=1 then K:=player.f134
  else K:=player.f140;
  I:=player.f120[1];
 end
 else begin
  if wield2[2]=1 then K:=player2.f134
  else K:=player2.f140;
  I:=player2.f121;
 end;
 J:=60-I;
 if I>60 then J:=6;
 if J>0 then
  if RandByte(100)<=50 then inc(J,RandInt(5))
  else dec(J,RandInt(5));
 case J of
  1..10: inc(PvpDamageTotal,5);
  11..15: inc(PvpDamageTotal,4);
  16..20: inc(PvpDamageTotal,3);
  21..25: inc(PvpDamageTotal,2);
  else
   inc(PvpDamageTotal);
 end;
 if K=5 then
  if not Flag then PlayerRangedDry:=true
  else EnemyRangedDry:=true;
 Line:=PadStr('['+IntToStr(player.f122[1])+']',false,5);
 Line:=Line+PadStr('['+IntToStr(player2.f122[1])+']',false,5);
 if not Flag then WriteGameLog('9',Line+GuardDisplayName+' blasts '+OpponentObjName+' with his '+handnames[Num]+'!')
 else WriteGameLog('9',Line+OpponentSubjName+' hits with a shot from his '+handnames[Num]+'!');
end;
{ GuardAttackRound - Guard attack round }
procedure GuardAttackRound;
var I:byte;
 Found:boolean;                   { Indicates a matching entry }
 Line:Str10;                      { Current line of text }
begin
 PvpDamageTotal:=0;
 Found:=false;
 if not CheckWeaponJammed(false) then begin
  Line:=PadStr('['+IntToStr(player.f122[1])+']',false,5);
  Line:=Line+PadStr('['+IntToStr(player2.f122[1])+']',false,5);
  WriteGameLog('9',Line+GuardDisplayName+'''s range weapon is out of power!');
 end
 else if not EnemyRangedDry then begin
  inc(player.f128);
  if player.f120[1]>50 then I:=RandByte(player.f120[1]+10)
  else I:=RandByte(60);
  if I<player.f120[1] then begin
   player.f126[1]:=player.f126[1]+1;
   CalcPvpDamage(false,wield1[1]);
   AddMeleeBonus(false,wield1[1]);
  end
  else Found:=true;
  Line:=PadStr('['+IntToStr(player.f122[1])+']',false,5);
  Line:=Line+PadStr('['+IntToStr(player2.f122[1])+']',false,5);
  if Found then WriteGameLog('9',Line+GuardDisplayName+'''s aim of his '+handnames[wield1[1]]+' misses.');
  dec(wield1[3]);
  if wield1[2]=1 then dec(player.f136)
  else dec(player.f142);
 end
 else begin
  Line:=PadStr('['+IntToStr(player.f122[1])+']',false,5);
  Line:=Line+PadStr('['+IntToStr(player2.f122[1])+']',false,5);
  WriteGameLog('9',Line+GuardDisplayName+' is tangled up from the Trignet''s web!');
  EnemyRangedDry:=false;
 end;
end;
{ EnemyAttackRound - Enemy attack round }
procedure EnemyAttackRound;
var I:byte;
 Line:Str10;                      { Current line of text }
begin
 PvpDamageTotal:=0;
 if not CheckWeaponJammed(true) then begin
  Line:=PadStr('['+IntToStr(player.f122[1])+']',false,5);
  Line:=Line+PadStr('['+IntToStr(player2.f122[1])+']',false,5);
  WriteGameLog('9',Line+OpponentSubjName+'''s range weapon is out of power!');
 end
 else if not PlayerRangedDry then begin
  if player2.f121>50 then I:=RandByte(player2.f121+10)
  else I:=RandByte(60);
  if I<player2.f121 then begin
   CalcPvpDamage(true,wield2[1]);
   AddMeleeBonus(true,wield2[1]);
  end
  else begin
   Line:=PadStr('['+IntToStr(player.f122[1])+']',false,5);
   Line:=Line+PadStr('['+IntToStr(player2.f122[1])+']',false,5);
   WriteGameLog('9',Line+OpponentSubjName+' misses with his '+handnames[wield2[1]]+'.');
  end;
  dec(wield2[3]);
  if wield2[2]=1 then dec(player2.f136)
  else dec(player2.f142);
 end
 else begin
  Line:=PadStr('['+IntToStr(player.f122[1])+']',false,5);
  Line:=Line+PadStr('['+IntToStr(player2.f122[1])+']',false,5);
  WriteGameLog('9',Line+OpponentSubjName+' is tangled up from the Trignet''s web!');
  PlayerRangedDry:=false;
 end;
end;
{ ResolvePvpMelee - Resolve PvP melee }
procedure ResolvePvpMelee;
var I:byte;
 J:byte;
 Line:Str10;                      { Current line of text }
begin
 Line:=PadStr('['+IntToStr(player.f122[1])+']',false,5);
 Line:=Line+PadStr('['+IntToStr(player2.f122[1])+']',false,5);
 WriteGameLog('9',Line+GuardDisplayName+' / '+player2.f0);
 for I:=1 to 3 do begin
  wield2[I]:=0;
  wield1[I]:=0;
 end;
 PvpDamageTotal:=0;
 if (player.f132[1]>7) or (player.f138[1]>7) then begin
  I:=0;
  J:=0;
  if player.f132[1]>7 then I:=lo(player.f132[1]);
  if player.f138[1]>7 then J:=lo(player.f138[1]);
  if I>J then begin
   wield1[1]:=lo(player.f132[1]);
   wield1[2]:=1;
   wield1[3]:=lo(player.f136);
  end
  else begin
   wield1[1]:=lo(player.f138[1]);
   wield1[2]:=2;
   wield1[3]:=lo(player.f142);
  end;
 end;
 if (player2.f132[1]>7) or (player2.f138[1]>7) then begin
  I:=0;
  J:=0;
  if player2.f132[1]>7 then I:=lo(player2.f132[1]);
  if player2.f138[1]>7 then J:=lo(player2.f138[1]);
  if I>J then begin
   wield2[1]:=lo(player2.f132[1]);
   wield2[2]:=1;
   wield2[3]:=lo(player2.f136);
  end
  else begin
   wield2[1]:=lo(player2.f138[1]);
   wield2[2]:=2;
   wield2[3]:=lo(player2.f142);
  end;
 end
 else wield2[2]:=3;
 EnemyRangedDry:=false;
 PlayerRangedDry:=false;
 if player.f120[1]>=player2.f121 then begin
  if (wield1[1]>=8) and (wield1[1]<=15) then GuardAttackRound;
  if (player2.f122[1]>0) and ((wield2[1]>=8) and (wield2[1]<=15)) then EnemyAttackRound;
 end
 else begin
  if (wield2[1]>=8) and (wield2[1]<=15) then EnemyAttackRound;
  if (player.f122[1]>0) and ((wield1[1]>=8) and (wield1[1]<=15)) then GuardAttackRound;
 end;
end;
{ TryEnemyRetreat - Try enemy retreat }
procedure TryEnemyRetreat(var Flag:boolean);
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
 if player2.f0='GATE GUARD' then Idx:=101;
 if RandInt(100)<Idx then exit;
 Flag:=true;
 Idx:=0;
 if player2.f119>49 then I:=RandInt(player2.f119+5)
 else I:=RandInt(55);
 if player2.f119>I then begin
  if player.f0<>'GATE GUARD' then inc(player.f87[1]);
  for I:=1 to 3 do wield1[I]:=0;
  if (player.f132[1]>7) or (player.f138[1]>7) then begin
   J:=0;
   K:=0;
   if player.f132[1]>7 then J:=lo(player.f132[1]);
   if player.f138[1]>7 then K:=lo(player.f138[1]);
   if J>K then begin
    wield1[1]:=lo(player.f132[1]);
    wield1[2]:=1;
    wield1[3]:=lo(player.f136);
    if player.f136>0 then dec(player.f136);
   end
   else begin
    wield1[1]:=lo(player.f138[1]);
    wield1[2]:=2;
    wield1[3]:=lo(player.f142);
    if player.f142>0 then dec(player.f142);
   end;
   OpponentFled:=true;
   player.f128:=player.f128+1;
   Found:=false;
   if player.f120[1]>50 then Idx:=RandByte(player.f120[1]+10)
   else Idx:=RandByte(60);
   if player.f120[1]>Idx then Found:=true;
   if wield1[3]>0 then begin
    if Found then begin
     inc(player.f126[1]);
     dec(player2.f122[1],RandInt(wield1[1]));
     if player2.f122[1]<=0 then begin
      WriteGameLog('9',OpponentSubjName+' is shot and killed trying to escape!');
      if not IsMonsterFight then begin
       inc(player.f81,player2.f81);
       inc(player.f77,player2.f77);
       inc(player.f91);
       player2.f77:=0;
      end
      else begin
       I:=(player2.f85+1)*200;
       inc(I,(player2.f119+player2.f121+player2.f124)*5);
       inc(player.f81,I);
      end;
     end
     else begin
      WriteGameLog('9',OpponentSubjName+' is wounded when escaping but manages to survive!');
      if not IsMonsterFight then I:=round(player2.f81*0.7)
      else begin
       I:=(player2.f85+1)*200;
       inc(I,(player2.f119+player2.f121+player2.f124)*5);
       I:=round(I*0.7);
      end;
      inc(player.f81,I);
     end;
    end
    else begin
     WriteGameLog('9',OpponentSubjName+' escapes without harm!');
     if not IsMonsterFight then I:=round(player2.f81*0.7)
     else begin
      I:=(player2.f85+1)*200;
      inc(I,(player2.f119+player2.f121+player2.f124)*5);
      I:=round(I*0.7);
     end;
     inc(player.f81,I);
    end;
   end
   else begin
    WriteGameLog('9',OpponentSubjName+' escapes without harm!');
    if not IsMonsterFight then I:=round(player2.f81*0.7)
    else begin
     I:=(player2.f85+1)*200;
     inc(I,(player2.f118[1]+player2.f121+player2.f124)*5);
     I:=round(I*0.7);
    end;
    inc(player.f81,I);
   end;
  end
  else begin
   WriteGameLog('9',OpponentSubjName+' escapes without harm!');
   OpponentFled:=true;
   if not IsMonsterFight then I:=round(player2.f81*0.7)
   else begin
    I:=(player2.f85+1)*200;
    inc(I,(player2.f118[1]+player2.f121+player2.f124)*5);
    I:=round(I*0.7);
   end;
   inc(player.f81,I);
  end;
 end
 else begin
  dec(player2.f122[1],RandInt(4));
  OpponentFled:=false;
 end;
end;
{ TryGuardRetreat - Try guard retreat }
procedure TryGuardRetreat(var Flag:boolean);
var Found:boolean;                { Indicates a matching entry }
 I:integer;
 J:byte;
 K:byte;
 Idx:integer;                     { Selected entry number }
 Amt:longint;                     { Amount under consideration }
begin
 if player.f122[1]>=player2.f122[1] then exit;
 if player.f124 div 4<player.f122[1] then exit;
 if player2.f122[1]<=10 then exit;
 Idx:=0;
 Amt:=player.f87[1];
 if player.f89>0 then Idx:=Amt*100 div player.f89;
 if player.f0='GATE GUARD' then Idx:=101;
 if RandByte(100)<Idx then exit;
 Flag:=true;
 Idx:=0;
 if player.f118[1]>49 then I:=RandInt(player.f118[1]+5)
 else I:=RandInt(55);
 if player.f118[1]>I then begin
  for I:=1 to 3 do wield1[I]:=0;
  if (player2.f132[1]>7) or (player2.f138[1]>7) then begin
   J:=0;
   K:=0;
   if player2.f132[1]>7 then J:=lo(player2.f132[1]);
   if player2.f138[1]>7 then K:=lo(player2.f138[1]);
   if J>K then begin
    wield1[1]:=lo(player2.f132[1]);
    wield1[2]:=1;
    wield1[3]:=lo(player2.f136);
    if player2.f136>0 then dec(player2.f136);
   end
   else begin
    wield1[1]:=lo(player2.f138[1]);
    wield1[2]:=2;
    wield1[3]:=lo(player2.f142);
    if player2.f142>0 then dec(player2.f142);
   end;
   OpponentFled:=true;
   Found:=false;
   if player2.f121>50 then Idx:=RandByte(player2.f121+10)
   else Idx:=RandByte(60);
   if player2.f121>Idx then Found:=true;
   if wield1[3]>0 then begin
    if Found then begin
     dec(player.f122[1],RandInt(wield1[1]));
     if player.f122[1]<=0 then WriteGameLog('9',GuardDisplayName+' is shot and killed trying to escape!')
     else WriteGameLog('9',GuardDisplayName+' was wounded but managed still escaped!');
    end
    else WriteGameLog('9',GuardDisplayName+' escaped without harm!');
   end
   else WriteGameLog('9',GuardDisplayName+' escaped without harm!');
  end
  else WriteGameLog('9',player.f0+' escaped without harm!');
  CombatEnded:=true;
 end
 else begin
  dec(player.f122[1],RandInt(4));
  CombatEnded:=false;
 end;
end;
{ CheckSpecialHit - Check special hit }
procedure CheckSpecialHit;
begin
 if (CurMonsterIdx=51) or ((CurMonsterIdx=101) or ((CurMonsterIdx=201) or (CurMonsterIdx=2))) then begin
  if (RandByte(100)<=20) and (player.f131<>10) then player.f131:=10;
 end
 else if (player2.f131>0) and ((player.f185[player2.f131]=0) and ((player.f131<>player2.f131) and ((RandWord(1000)<=
  300) and (RandByte(85)>=player.f118[1])))) then player.f131:=player2.f131;
end;
{ ApplyArmorWear - Apply armor wear }
procedure ApplyArmorWear(PlrRec:TPlayer; var SlotList:Tarray_1_3_of_byte);
var Found:boolean;                { Indicates a matching entry }
begin
 if SlotList[2]=1 then begin
  if (PlrRec.f138[1]<8) and (PlrRec.f138[1]>0) then begin
   if PlrRec.f138[1]>=4 then begin
    if PlrRec.f142>0 then begin
     SlotList[1]:=lo(PlrRec.f138[1]);
     SlotList[2]:=2;
     SlotList[3]:=lo(PlrRec.f142);
     Found:=true;
    end
    else Found:=false;
   end
   else begin
    SlotList[1]:=lo(PlrRec.f138[1]);
    SlotList[2]:=2;
    SlotList[3]:=lo(PlrRec.f142);
    Found:=true;
   end;
  end
  else Found:=false;
 end
 else if (PlrRec.f132[1]<8) and (PlrRec.f132[1]>0) then begin
  if PlrRec.f132[1]>=4 then begin
   if PlrRec.f136>0 then begin
    SlotList[1]:=lo(PlrRec.f132[1]);
    SlotList[2]:=1;
    SlotList[3]:=lo(PlrRec.f136);
    Found:=true;
   end
   else Found:=false;
  end
  else begin
   SlotList[1]:=lo(PlrRec.f132[1]);
   SlotList[2]:=1;
   SlotList[3]:=lo(PlrRec.f136);
   Found:=true;
  end;
 end
 else Found:=false;
 if not Found then begin
  SlotList[1]:=0;
  SlotList[2]:=3;
  SlotList[3]:=0;
 end;
end;
{ HasAmmoLeft - Has ammo left }
function HasAmmoLeft(Flag:boolean):boolean;
begin
 HasAmmoLeft:=true;
 if not Flag then begin
  if (wield1[1]>3) and (wield1[3]<1) then HasAmmoLeft:=false;
 end
 else if (wield2[1]>3) and (wield2[3]<1) then HasAmmoLeft:=false;
end;
{ SelectPvpWeapon - Select PvP weapon }
procedure SelectPvpWeapon(Flag:boolean; Num:byte);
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
   end;
  K:=Idx-Code;
  K:=K+1;
  if (player2.f122[1]-K<=10) and ((player2.f148=2) and (RandByte(100)<=70)) then K:=K div 2;
  dec(player2.f122[1],K);
  if player2.f144[1]>0 then begin
   dec(player2.f146);
   if player2.f146<1 then begin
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
   end;
  K:=Idx-Code;
  K:=K+1;
  if (player.f122[1]-K<=10) and ((player.f148=2) and (RandByte(100)<=70)) then K:=K div 2;
  dec(player.f122[1],K);
  if player.f144[1]>0 then begin
   dec(player.f146);
   if player.f146<1 then begin
    player.f144[1]:=0;
    player.f146:=0;
   end;
  end;
 end;
end;
{ GuardWieldRound - Guard wield round }
procedure GuardWieldRound;
var I:integer;
 Line:Str20;                      { Current line of text }
 Buf:Str20;
 Found:boolean;                   { Indicates a matching entry }
 TmpStr:Str80;
begin
 Line:=handnames[wield1[1]];
 Buf:=handnames[wield2[1]];
 if HasAmmoLeft(false) then begin
  if (wield1[2]<3) and (wield1[1]>3) then begin
   dec(wield1[3]);
   if wield1[2]=1 then dec(player.f136)
   else dec(player.f142);
  end;
  Found:=false;
  inc(player.f128);
  if player.f120[1]>44 then I:=RandByte(player.f120[1]+10)
  else I:=RandByte(54);
  if player.f120[1]>I then Found:=true;
  if Found then begin
   inc(player.f126[1]);
   SelectPvpWeapon(false,wield1[1]);
   TmpStr:=PadStr('['+IntToStr(player.f122[1])+']',false,5);
   TmpStr:=TmpStr+PadStr('['+IntToStr(player2.f122[1])+']',false,5);
   if Line='ú' then Line:='fists';
   case RandByte(5) of
    1: TmpStr:=TmpStr+GuardDisplayName+' strikes with his '+Line+'!';
    2: TmpStr:=TmpStr+GuardDisplayName+' connects with his '+Line+'!';
    3: TmpStr:=TmpStr+GuardDisplayName+' cuts into '+OpponentObjName+'!';
    4: TmpStr:=TmpStr+GuardDisplayName+' wails into '+OpponentObjName+'!';
    5: TmpStr:=TmpStr+GuardDisplayName+' hammers '+OpponentObjName+'!';
   end;
   WriteGameLog('9',TmpStr);
  end;
  CheckSpecialHit;
  ApplyDiseaseTick(3);
 end
 else begin
  WriteGameLog('9',GuardDisplayName+'''s '+Line+' is out of power!');
  ApplyArmorWear(player,wield1);
  Line:=handnames[wield1[1]];
  if Line='ú' then Line:='fists';
  WriteGameLog('9',GuardDisplayName+' has switched to his '+Line+'.');
 end;
end;
{ EnemyWieldRound - Enemy wield round }
procedure EnemyWieldRound;
var I:byte;
 Line:Str20;                      { Current line of text }
 Buf:Str20;
 Amt:longint;                     { Amount under consideration }
 TmpStr:Str80;
begin
 Line:=handnames[wield1[1]];
 Buf:=handnames[wield2[1]];
 if HasAmmoLeft(true) then begin
  if (wield2[2]<3) and (wield2[1]>3) then begin
   dec(wield2[3]);
   if wield2[2]=1 then dec(player2.f136)
   else dec(player2.f142);
  end;
  if IsMonsterFight=true then begin
   if (player2.f126[1]>0) and (player2.f128>0) then begin
    Amt:=player2.f126[1];
    Amt:=Amt*100 div player2.f128;
    Amt:=Amt div 4;
   end
   else Amt:=0;
   I:=RandByte(65-Amt);
  end
  else if player2.f121>44 then I:=RandByte(player2.f121+10)
  else I:=RandByte(54);
  if I<player2.f121 then begin
   SelectPvpWeapon(true,wield2[1]);
   CheckSpecialHit;
   TmpStr:=PadStr('['+IntToStr(player.f122[1])+']',false,5);
   TmpStr:=TmpStr+PadStr('['+IntToStr(player2.f122[1])+']',false,5);
   if Buf='ú' then
    if not IsMonsterFight then Buf:='claws'
    else Buf:='fists';
   case RandByte(5) of
    1: TmpStr:=TmpStr+OpponentSubjName+' strikes with his '+Buf+'!';
    2: TmpStr:=TmpStr+OpponentSubjName+' wounds '+GuardTargetName+'!';
    3: TmpStr:=TmpStr+OpponentSubjName+' stabs into '+GuardTargetName+'!';
    4: TmpStr:=TmpStr+OpponentSubjName+' pummels into '+GuardTargetName+'!';
    5: TmpStr:=TmpStr+OpponentSubjName+' lashes against '+GuardTargetName+'!';
   end;
   WriteGameLog('9',TmpStr);
  end;
 end
 else begin
  WriteGameLog('9',OpponentSubjName+'''s '+Buf+' is out of power!');
  ApplyArmorWear(player2,wield2);
  Buf:=handnames[wield2[1]];
  if Buf='ú' then
   if IsMonsterFight=true then Buf:='fists'
   else Buf:='claws';
  WriteGameLog('9',OpponentSubjName+' has switched to his '+Buf+'.');
 end;
end;
{ CheckGuardUnarmed - Check guard unarmed }
procedure CheckGuardUnarmed;
var I:byte;
 J:byte;
begin
 if (wield1[1]=0) and ((wield1[2]=0) and (wield1[3]=0)) then begin
  I:=0;
  J:=0;
  if player.f132[1]<8 then I:=lo(player.f132[1]);
  if player.f138[1]<8 then J:=lo(player.f138[1]);
  if I>J then begin
   wield1[1]:=lo(player.f132[1]);
   wield1[2]:=1;
   wield1[3]:=lo(player.f136);
  end
  else begin
   wield1[1]:=lo(player.f138[1]);
   wield1[2]:=2;
   wield1[3]:=lo(player.f142);
  end;
  if (I=0) and (J=0) then begin
   wield1[1]:=0;
   wield1[2]:=3;
   wield1[3]:=0;
  end;
 end;
end;
{ CheckEnemyUnarmed - Check enemy unarmed }
procedure CheckEnemyUnarmed;
var I:byte;
 J:byte;
begin
 if (wield2[1]=0) and ((wield2[2]=0) and (wield2[3]=0)) then begin
  I:=0;
  J:=0;
  if player2.f132[1]<8 then I:=lo(player2.f132[1]);
  if player2.f138[1]<8 then J:=lo(player2.f138[1]);
  if I>J then begin
   wield2[1]:=lo(player2.f132[1]);
   wield2[2]:=1;
   wield2[3]:=lo(player2.f136);
  end
  else begin
   wield2[1]:=lo(player2.f138[1]);
   wield2[2]:=2;
   wield2[3]:=lo(player2.f142);
  end;
  if (I=0) and (J=0) then begin
   wield2[1]:=0;
   wield2[2]:=3;
   wield2[3]:=0;
  end;
 end;
end;
{ ChooseBestWeapons - Choose best weapons }
procedure ChooseBestWeapons;
var Found:boolean;                { Indicates a matching entry }
 Ok:boolean;                      { Result of the current operation }
begin
 Found:=false;
 Ok:=false;
 CheckGuardUnarmed;
 CheckEnemyUnarmed;
 PvpDamageTotal:=0;
 TryEnemyRetreat(Found);
 TryGuardRetreat(Ok);
 if not OpponentFled and (player2.f122[1]>0) then
  if RandByte(2)=1 then begin
   if (player.f122[1]>0) and not Ok then GuardWieldRound;
   if (player2.f122[1]>0) and not Found then EnemyWieldRound;
  end
  else begin
   if (player2.f122[1]>0) and not Found then EnemyWieldRound;
   if (player.f122[1]>0) and not Ok then GuardWieldRound;
  end;
end;
{ ClearWieldSlots - Clear wield slots }
procedure ClearWieldSlots;
var I:byte;
 fill1:byte;                      { Preserve data segment spacing }
 fill2:array[1..2] of byte;       { Preserve data segment spacing }
begin
 for I:=1 to 3 do wield1[I]:=0;
 for I:=1 to 3 do wield2[I]:=0;
 if (player.f148=1) or (player.f148=3) then inc(player.f130,player2.f130 div 35)
 else inc(player.f130,player2.f130 div 25);
 inc(player.f89);
 inc(player2.f89);
 repeat
  ChooseBestWeapons;
 until (player.f122[1]<1) or ((player2.f122[1]<1) or (CombatEnded or (OpponentFled or GameOverFlag)));
end;
{ RunAutoBattle - Run auto battle }
procedure RunAutoBattle;
var fill0:byte;                   { Preserve data segment spacing }
begin
 CombatEnded:=false;
 OpponentFled:=false;
 IsMonsterFight:=false;
 ResetMonsterRec;
 PickRandomMonster;
 LoadMonsterFighter;
 OpponentObjName:='the '+player2.f0;
 OpponentSubjName:='The '+player2.f0;
 GuardDisplayName:='The '+player.f0;
 GuardTargetName:='the '+player.f0;
 if player.f0<>'GATE GUARD' then inc(player.f89);
 if player2.f0<>'GATE GUARD' then inc(player2.f89);
 SetGenderPronouns(player2.f66);
 ResolvePvpMelee;
 if player2.f122[1]<1 then begin
  WriteGameLog('5',GuardDisplayName+' KILLED '+OpponentObjName+'!!');
  AwardPvpExp(false);
 end
 else if player.f122[1]<1 then begin
  WriteGameLog('5',GuardDisplayName+' was KILLED by '+OpponentObjName+'!!!!');
  AwardPvpExp(true);
 end
 else begin
  if GameOverFlag then exit;
  ClearWieldSlots;
  if OpponentFled then exit;
  if CombatEnded then exit;
  if player.f122[1]<1 then begin
   WriteGameLog('5',GuardDisplayName+' was KILLED by '+OpponentObjName+'!!!!');
   AwardPvpExp(true);
  end
  else if player2.f122[1]<1 then begin
   WriteGameLog('5',GuardDisplayName+' KILLED '+OpponentObjName+'!!');
   AwardPvpExp(false);
  end;
 end;
end;
{ GuardUseMedpack - Guard use medpack }
procedure GuardUseMedpack;
var fill0:byte;                   { Preserve data segment spacing }
 I:byte;
 J:byte;
 K:byte;
 Found:boolean;                   { Indicates a matching entry }
begin
 Found:=false;
 if player.f131>0 then begin
  WriteGameLog('N',player.f0+' obtained a vaccination for '+diseasenames[player.f131]);
  player.f131:=0;
 end;
 repeat
  J:=0;
  for K:=1 to MaxCarrySlots(player.f118[1]) do inc(J,player.f161[K]);
  K:=0;
  I:=0;
  repeat
   inc(K);
   if player.f161[K]>0 then I:=K;
  until (K=12) or (I>0);
  if (I>0) and (player.f122[1]<player.f124) then begin
   if not Found then begin
    WriteGameLog('N','Used Medpack applications');
    Found:=true;
   end;
   dec(player.f161[I]);
   if player.f161[I]=0 then player.f149[I]:=0;
   inc(player.f122[1],RandInt(14));
   if player.f122[1]>player.f124 then player.f122[1]:=player.f124;
   if player.f130>=3 then dec(player.f130,RandByte(3));
  end;
 until (J=0) or (player.f122[1]=player.f124);
end;
{ GuardVisitSupply - Guard visit supply }
procedure GuardVisitSupply;
var fill0:byte;                   { Preserve data segment spacing }
 I:byte;
 J:byte;
 fill3:byte;                      { Preserve data segment spacing }
 fill4:array[1..4] of byte;       { Preserve data segment spacing }
 Amt:longint;                     { Amount under consideration }
 Total:longint;                   { Running total }
 Cost:longint;                    { Cost }
 Num:longint;
begin
 WriteGameLog('N','The Gate Guard visits the Supply Room with '+IntToStr(player.f77)+' crystals');
 for I:=1 to MaxCarrySlots(player.f118[1]) do
  if (player.f149[I]<>6) and ((player.f149[I]<>24) and (player.f149[I]>0)) then begin
   WriteGameLog('5','Sold equipment '+itemnames[player.f149[I]]);
   player.f77:=itemprice[player.f149[I]]+player.f77;
   player.f149[I]:=0;
  end;
 J:=0;
 for I:=1 to MaxCarrySlots(player.f118[1]) do if player.f149[I]=6 then inc(J);
 if (not HasItemType(6) and (player.f77>=1000)) or ((player.f77>=1000) and (J<2)) then begin
  I:=0;
  repeat
   inc(I);
   if player.f149[I]=0 then begin
    WriteGameLog('5','Medpack purchased');
    player.f149[I]:=6;
    player.f161[I]:=8;
    I:=MaxCarrySlots(player.f118[1]);
    dec(player.f77,1000);
   end;
  until MaxCarrySlots(player.f118[1])=I;
 end;
 J:=0;
 if player.f77>=4500 then J:=1;
 if player.f77>=14500 then J:=2;
 if player.f77>=29000 then J:=3;
 if player.f77>=42500 then J:=4;
 if J>player.f144[1] then begin
  player.f144[1]:=J;
  WriteGameLog('5',armournames[player.f144[1]]+' purchased');
  case J of
   1: begin
    player.f146:=50;
    player.f77:=player.f77-4500;
   end;
   2: begin
    player.f146:=85;
    player.f77:=player.f77-14500;
   end;
   3: begin
    player.f146:=110;
    player.f77:=player.f77-29000;
   end;
   4: begin
    player.f146:=150;
    player.f77:=player.f77-42500;
   end;
  end;
 end;
 if (player.f138[1]<=7) and (player.f138[1]>0) then begin
  if (player.f132[1]<=7) and (player.f132[1]>0) then begin
   WriteGameLog('5','Sold his extra '+handnames[player.f132[1]]);
   player.f77:=player.f77+suitprice[player.f132[1]];
   player.f132[1]:=0;
   player.f134:=0;
   player.f136:=0;
  end
  else if player.f132[1]>=8 then begin
   Amt:=player.f132[1];
   Cost:=player.f134;
   Total:=player.f136;
   player.f132[1]:=player.f138[1];
   player.f134:=player.f140;
   player.f136:=player.f142;
   player.f138[1]:=word(Amt);
   player.f140:=word(Cost);
   player.f142:=word(Total);
  end;
 end
 else if player.f132[1]>=8 then begin
  WriteGameLog('5','Sold his extra '+handnames[player.f132[1]]);
  player.f77:=player.f77+suitprice[player.f132[1]];
  player.f132[1]:=0;
  player.f134:=0;
  player.f136:=0;
 end;
 if (player.f138[1]=14) and (player.f142=0) then begin
  WriteGameLog('5','Sold his '+handnames[player.f138[1]]+' due to unrechargable power');
  player.f77:=player.f77+suitprice[player.f138[1]];
  player.f138[1]:=0;
  player.f140:=0;
  player.f142:=0;
 end;
 J:=0;
 Num:=player.f77+suitprice[player.f138[1]];
 for I:=8 to 13 do if PvpWeaponCost[I]<=Num then J:=I;
 if J>player.f138[1] then begin
  WriteGameLog('5','Upgraded to '+handnames[J]);
  player.f77:=player.f77+suitprice[player.f138[1]];
  player.f138[1]:=0;
  player.f140:=0;
  player.f142:=0;
  player.f77:=player.f77-PvpWeaponCost[J];
  player.f138[1]:=J;
  case player.f138[1] of
   8,9: player.f140:=1;
   10,11: player.f140:=2;
   12,13: player.f140:=3;
  end;
  player.f142:=50;
 end;
 if (player.f132[1]=7) and (player.f142=0) then begin
  WriteGameLog('5','Sold his '+handnames[player.f132[1]]+' due to unrechargable power');
  player.f77:=player.f77+suitprice[player.f132[1]];
  player.f132[1]:=0;
  player.f134:=0;
  player.f136:=0;
 end;
 J:=0;
 Num:=player.f77+suitprice[player.f132[1]];
 for I:=1 to 6 do if PvpWeaponCost[I]<=Num then J:=I;
 if J>player.f132[1] then begin
  WriteGameLog('5','Upgraded to '+handnames[J]);
  player.f77:=player.f77+suitprice[player.f138[1]];
  player.f132[1]:=0;
  player.f134:=0;
  player.f136:=0;
  player.f77:=player.f77-PvpWeaponCost[J];
  player.f132[1]:=J;
  case player.f132[1] of
   4,5: player.f134:=2;
   6: player.f134:=3;
  end;
  player.f136:=50;
 end;
 if ((player.f132[1]>3) and (player.f136<14)) or ((player.f138[1]>3) and (player.f142<14)) then
  for I:=1 to 2 do begin
   if I=1 then Cost:=player.f132[1]
   else Cost:=player.f138[1];
   Amt:=0;
   case word(Cost) of
    8,9: Amt:=10;
    4,5,10,11: Amt:=30;
    6,12,13: Amt:=60;
   end;
   Total:=0;
   if Amt*75<player.f77 then Total:=75;
   if Amt=0 then Total:=0;
   if ((I=1) and (player.f136>=200)) or ((I=2) and (player.f142>=200)) then Total:=0;
   if Total>0 then
    case word(Amt) of
     10: WriteGameLog('5','Bought '+IntToStr(Total)+' ZZET rounds for his '+handnames[word(Cost)]);
     30: WriteGameLog('5','Bought '+IntToStr(Total)+' Power Pack charges for his '+handnames[word(Cost)]);
     60: WriteGameLog('5','Bought '+IntToStr(Total)+' Cirze charges for his '+handnames[word(Cost)]);
    end;
   player.f77:=player.f77-Amt*Total;
   if I=1 then player.f136:=player.f136+Total
   else player.f142:=player.f142+Total;
  end;
 seek(f_player,0);
 write(f_player,player);
end;
{ CheckGuardAlive - Check guard alive }
function CheckGuardAlive:boolean;
var Found:boolean;                { Indicates a matching entry }
 I:byte;
begin
 Found:=false;
 if player.f122[1]>0 then begin
  GuardUseMedpack;
  I:=CountActiveBases;
  if I<MinBasesForRaid then I:=0
  else if I<=4 then I:=1
  else I:=I-3;
  if (TotalPlayers>=5) and (I>0) then Found:=true;
 end
 else Found:=true;
 assign(f_r65,DataPath+overkillfn);
 reset(f_r65);
 read(f_r65,r_r65);
 if not r_r65.f0 then Found:=false;
 close(f_r65);
 CheckGuardAlive:=Found;
end;
{ RunHydriteRaid - Run Hydrite raid }
procedure RunHydriteRaid;
var I:byte;
 J:byte;
begin
 case CountActiveBases of
  0..4: I:=1;
  5: I:=2;
  6..8: I:=3;
  9: I:=4;
  10: I:=5;
  11..13: I:=6;
 end;
 if I>1 then WriteGameLog('N','The Complex is under attack by '+IntToStr(I)+' Hydrites!')
 else WriteGameLog('N','The Complex is under attack by a lone Hydrite!');
 if I=1 then WriteGameLog('5','The Gate Guard bravely attempts to fend off the attacker.')
 else WriteGameLog('5','The Gate Guard bravely attempts to fend off the attackers.');
 WriteGameLog('5','ÄÄÄÄÄ');
 while (I>0) and (player.f122[1]>0) do begin
  dec(I);
  J:=RandByte(100);
  case J of
   1..5: CurMonsterIdx:=201;
   6..90: CurMonsterIdx:=51;
   91..100: CurMonsterIdx:=101;
  end;
  RunAutoBattle;
 end;
 if player.f122[1]<1 then WriteGameLog('N','The Gate Guard has been defeated!!')
 else begin
  WriteGameLog('N','The Gate Guard is VICTORIOUS!');
  GuardUseMedpack;
 end;
 WriteGameLog('5','ÄÄÄÄÄ');
 seek(f_player,0);
 write(f_player,player);
end;
end.
