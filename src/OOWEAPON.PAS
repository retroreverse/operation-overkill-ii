{ =========================================================================== }
{  OOWEAPON.PAS                                                               }
{  Long-range and special weapon combat routines                              }
{ =========================================================================== }
unit OOWEAPON;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
var
 PlayerRangedWpn:array[1..3] of integer; { Player ranged weapon }
 EnemyRangedWpn:array[1..3] of integer; { Enemy ranged weapon }
 RangedDamage:integer;            { Ranged damage }
procedure RunRangedCombat(Num:byte);
function EnemyHasRangedWpn:boolean;
implementation
uses OOLIB,OOIO;
function CheckRangedJam(Flag:boolean):boolean; forward;
procedure AddRangedDamage(Flag:boolean; Num:byte); forward;
procedure FireSpecialWeapon(Flag:boolean; Num:byte); forward;
procedure PlayerRangedAttack; forward;
procedure EnemyRangedAttack; forward;
{ EnemyHasRangedWpn - Enemy has ranged weapon }
function EnemyHasRangedWpn:boolean;
var Found:boolean;                { Indicates a matching entry }
begin
 Found:=false;
 if (player2.f132[1]>=8) and ((player2.f132[1]<=15) and (player2.f136>0)) then Found:=true
 else if (player2.f138[1]>=8) and ((player2.f138[1]<=15) and (player2.f142>0)) then Found:=true;
 EnemyHasRangedWpn:=Found;
end;
{ CheckRangedJam - Check ranged jam }
function CheckRangedJam(Flag:boolean):boolean;
begin
 CheckRangedJam:=false;
 if not Flag then begin
  if PlayerRangedWpn[2]=3 then CheckRangedJam:=true
  else if PlayerRangedWpn[3]>0 then CheckRangedJam:=true;
 end
 else if EnemyRangedWpn[2]=3 then CheckRangedJam:=true
 else if EnemyRangedWpn[3]>0 then CheckRangedJam:=true;
end;
{ AddRangedDamage - Add ranged damage }
procedure AddRangedDamage(Flag:boolean; Num:byte);
begin
 inc(RangedDamage,Num-7+RandInt(Num-4));
 if Num=14 then inc(RangedDamage,4);
 if not Flag then dec(player2.f122[1],RangedDamage)
 else dec(player.f122[1],RangedDamage);
end;
{ FireSpecialWeapon - Fire special weapon }
procedure FireSpecialWeapon(Flag:boolean; Num:byte);
var I:integer;
 J:integer;
 K:integer;
begin
 if not Flag then begin
  if PlayerRangedWpn[2]=1 then I:=player.f134
  else I:=player.f140;
  J:=player.f120[1];
 end
 else begin
  if EnemyRangedWpn[2]=1 then I:=player2.f134
  else I:=player2.f140;
  J:=player2.f121;
 end;
 K:=60-J;
 if J>60 then K:=6;
 if K>0 then
  if RandByte(100)<=50 then inc(K,RandInt(5))
  else dec(K,RandInt(5));
 case K of
  1..10: inc(RangedDamage,5);
  11..15: inc(RangedDamage,4);
  16..20: inc(RangedDamage,3);
  21..25: inc(RangedDamage,2);
  else
   inc(RangedDamage);
 end;
 SendCRLF;
 SendStr(AnsiColor(11));
 case I of
  1: begin
   if not Flag then
    case RandByte(4) of
     1: begin
      SendLn('The ZZETs speed out from your '+handnames[Num]+' and bolt into');
      SendLn(OpponentObjName+'!');
     end;
     2: SendLn('The ZZETs pummel into '+PronounHis+' body and rip out through the back of '+PronounHim+'!');
     3: SendLn('Your shot nails '+OpponentObjName+' as '+PronounHe+' tries to move out of the way!');
     4: SendLn('The ZZETs find their mark as they deeply dig into '+OpponentObjName+'!');
    end
   else
    case RandByte(3) of
     1: SendLn('The ZZETs blitz from '+PronounHis+' '+handnames[Num]+' and pelt into you!');
     2: SendLn(PronounHisCap+' ZZETs move like lightning as they puncture into your shoulder!');
     3: SendLn('As you dodge to the right, a second ZZET tears into your gut!');
    end;
  end;
  2: begin
   if not Flag then
    case RandByte(3) of
     1: SendLn('Your '+handnames[Num]+' fires and explodes an energy force against '+PronounHim+'!');
     2: begin
      SendLn('With the speed of an atomic explosion, the energy force blasts into');
      SendLn(OpponentObjName+', lifting '+PronounHim+' off the ground!');
     end;
     3: begin
      SendLn('The energy force from your '+handnames[Num]+' engulfs '+OpponentObjName);
      SendLn('in a web of crucifying heat!');
     end;
    end
   else
    case RandByte(3) of
     1: begin
      SendLn(OpponentSubjName+' fires '+PronounHis+' '+handnames[Num]+' steadily and nails you');
      SendLn('before you have a chance to blink!');
     end;
     2: begin
      SendLn('The energy force supplied by '+PronounHis+' Power Pack captures you and whips you');
      SendLn('back through the air!');
     end;
     3: begin
      SendLn(PronounHisCap+' energy force curves to the left but swings back and strikes you');
      SendLn('from behind!');
     end;
    end;
  end;
  3: begin
   if not Flag then
    case RandByte(3) of
     1: SendLn('The inferno blast from your '+handnames[Num]+' burns into '+PronounHim+'!');
     2: SendLn('With excellent siting, the inferno melts against '+OpponentObjName+'''s face!');
     3: SendLn(OpponentSubjName+' writhes in pain as '+PronounHe+' is flurried with the inferno blast!');
    end
   else
    case RandByte(3) of
     1: SendLn(PronounHeCap+' blasts '+PronounHis+' '+handnames[Num]+' and the inferno burns into you!');
     2: SendLn('You feel paralyzed as the inferno blasts into you straight on!');
     3: SendLn('Your body catches on fire as you try to avoid '+PronounHis+' inferno blast!');
    end;
  end;
  4: begin
   if not Flag then
    case RandByte(3) of
     1: begin
      SendLn('The '+handnames[Num]+' burns red and ignites a storm of ICE!  '+OpponentSubjName);
      SendLn('becomes imprisoned within daggers of ice!');
     end;
     2: begin
      SendLn('A storm of ice blasts from the '+handnames[Num]+' and fiercely rips into');
      SendLn(OpponentObjName+'!');
     end;
     3: begin
      SendLn('Blasts of ice daggers rip from your '+handnames[Num]+' and shatter into');
      SendLn(OpponentObjName+'!');
     end;
    end
   else
    case RandByte(3) of
     1: begin
      SendLn(PronounHisCap+' '+handnames[Num]+' explodes a huge mass ice at you.  It hits you like steel');
      SendLn('as it crushes you to the ground!');
     end;
     2: SendLn('You scream in horror as sheets of ice from '+PronounHis+' '+handnames[Num]+' catapult into you!');
     3: begin
      SendLn('The storm of freezing ice from '+PronounHis+' '+handnames[Num]+' fiercely punctures into you');
      SendLn('as you attempt to dodge out of the way!');
     end;
    end;
  end;
  5: begin
   if not Flag then begin
    SendLn('The kickback from the Trignet throws you to the ground as a steel net');
    SendLn('engulfed in flames captures '+OpponentObjName+'!!');
    PlayerRangedDry:=true;
   end
   else begin
    SendLn(OpponentSubjName+' launches a massive steel net showered with flames at you with');
    SendLn('a rare Trignet!!');
    EnemyRangedDry:=true;
   end;
  end;
 end;
 Delay(player.f67);
end;
{ PlayerRangedAttack - Player ranged attack }
procedure PlayerRangedAttack;
var I:byte;
 Found:boolean;                   { Indicates a matching entry }
begin
 RangedDamage:=0;
 Found:=false;
 if not CheckRangedJam(false) then begin
  SendCRLF;
  SendLn(AnsiColor(12)+'Your '+handnames[PlayerRangedWpn[1]]+' has run out of power!');
  Delay(player.f67);
 end
 else if not EnemyRangedDry then begin
  inc(player.f128);
  if player.f65 then begin
   if RunActionCombat(true) then begin
    player.f126[1]:=player.f126[1]+1;
    FireSpecialWeapon(false,lo(PlayerRangedWpn[1]));
    AddRangedDamage(false,lo(PlayerRangedWpn[1]));
    Found:=false;
   end
   else Found:=true;
  end
  else begin
   if player.f120[1]>50 then I:=RandByte(player.f120[1]+10)
   else I:=RandByte(60);
   if I<player.f120[1] then begin
    FireSpecialWeapon(false,lo(PlayerRangedWpn[1]));
    AddRangedDamage(false,lo(PlayerRangedWpn[1]));
   end
   else Found:=true;
  end;
  if Found then begin
   SendCRLF;
   SendStr(AnsiColor(3));
   if player.f117=1 then
    case RandByte(6) of
     1: SendLn('Your shot curves to the left and explodes into a pile of rubble.');
     2: SendLn('Smoke sizzles from your range weapon as it jams up inside.');
     3: SendLn('Your weapon misfires and ricochets off the ground in vain.');
     4: SendLn('Your shot zips over your target''s head and defuses in midflight.');
     5: SendLn('A dust storm rips into your eyes and you''re blinded temporarily.');
     6: SendLn(PronounHeCap+' tumbles to the ground as your shot flies by '+PronounHis+' face in a miss.');
    end
   else
    case RandByte(6) of
     1: SendLn('Your shot curves to the left and explodes into the wall.');
     2: SendLn('Smoke sizzles from your range weapon as it jams up inside.');
     3: SendLn('Your weapon misfires and ricochets off the concrete floor.');
     4: SendLn('Your shot zips over your target''s head and defuses in midflight.');
     5: SendLn('The darkness of the hallways cause you to lose sight of your target.');
     6: SendLn(PronounHeCap+' rolls to the floor as your shot flies by '+PronounHis+' face in a miss.');
    end;
   Delay(player.f67);
  end;
  dec(PlayerRangedWpn[3]);
  if PlayerRangedWpn[2]=1 then dec(player.f136)
  else dec(player.f142);
 end
 else begin
  SendCRLF;
  SendLn(AnsiColor(12)+'You wildly curse as you frantically try to free yourself from the net!');
  Delay(player.f67);
  EnemyRangedDry:=false;
 end;
end;
{ EnemyRangedAttack - Enemy ranged attack }
procedure EnemyRangedAttack;
var I:byte;
begin
 RangedDamage:=0;
 if not CheckRangedJam(true) then begin
  SendCRLF;
  SendLn(AnsiColor(12)+PronounHisCap+' '+handnames[EnemyRangedWpn[1]]+' has run out of ammunition!');
  Delay(player.f67);
 end
 else if not PlayerRangedDry then begin
  if player2.f121>50 then I:=RandByte(player2.f121+10)
  else I:=RandByte(60);
  if I<player2.f121 then begin
   FireSpecialWeapon(true,lo(EnemyRangedWpn[1]));
   AddRangedDamage(true,lo(EnemyRangedWpn[1]));
  end
  else begin
   SendCRLF;
   SendStr(AnsiColor(3));
   if player.f117=1 then
    case RandByte(5) of
     1: SendLn(PronounHisCap+' shot zips through the air over your head.');
     2: SendLn(PronounHisCap+' weapon jams and explodes into '+PronounHis+' face.');
     3: SendLn('Luckily for you, '+PronounHe+' laxes on the trigger and doesn''t fire.');
     4: SendLn(PronounHisCap+' shot wizzes by you as you dive to the ground for cover.');
     5: begin
      SendLn('You quickly dive for a nearby rock.  Luckily, '+PronounHis+' shot is on target as it');
      SendLn('explodes into the rock.');
     end;
    end
   else
    case RandByte(5) of
     1: SendLn(PronounHisCap+' shot zips through the air over your head.');
     2: SendLn(PronounHisCap+' weapon jams and explodes, causing '+PronounHis+' to drop it.');
     3: SendLn('Luckily for you, '+PronounHe+' laxes on the trigger and doesn''t fire.');
     4: SendLn(PronounHisCap+' shot wizzes by you as you dive behind a wall for cover.');
     5: SendLn('You quickly dive for a nearby hallway and '+PronounHis+' shot is off target.');
    end;
   Delay(player.f67);
  end;
  dec(EnemyRangedWpn[3]);
  if EnemyRangedWpn[2]=1 then dec(player2.f136)
  else dec(player2.f142);
 end
 else begin
  SendCRLF;
  SendLn(AnsiColor(12)+'Like a caught shark, '+OpponentObjName+' reels into a frenzy trying to free');
  SendLn(PronounHim+'self from the net!');
  Delay(player.f67);
  PlayerRangedDry:=false;
 end;
end;
{ RunRangedCombat - Run ranged combat }
procedure RunRangedCombat(Num:byte);
var I:byte;
 J:byte;
begin
 for I:=1 to 3 do begin
  EnemyRangedWpn[I]:=0;
  PlayerRangedWpn[I]:=0;
 end;
 RangedDamage:=0;
 if (((player.f132[1]>=8) and (player.f132[1]<=15)) or ((player.f138[1]>=8) and (player.f138[1]<=15))) and (Num=1) then 
  begin
  I:=0;
  J:=0;
  if (player.f132[1]>=8) and (player.f132[1]<=15) then I:=lo(player.f132[1]);
  if (player.f138[1]>=8) and (player.f138[1]<=15) then J:=lo(player.f138[1]);
  if I>J then begin
   PlayerRangedWpn[1]:=player.f132[1];
   PlayerRangedWpn[2]:=1;
   PlayerRangedWpn[3]:=player.f136;
  end
  else begin
   PlayerRangedWpn[1]:=player.f138[1];
   PlayerRangedWpn[2]:=2;
   PlayerRangedWpn[3]:=player.f142;
  end;
  SendCRLF;
  SendStr(AnsiColor(10));
  SendLn('You swing out your '+handnames[PlayerRangedWpn[1]]+' and sight it on '+OpponentObjName+'.');
 end
 else begin
  if (player.f132[1]<=7) and ((player.f138[1]<=7) and (Num=1)) then begin
   SendCRLF;
   SendLn(AnsiColor(12)+'You are not armed with a long-range weapon!');
   Delay(player.f67);
  end;
  if EnemyHasRangedWpn then begin
   SendCRLF;
   SendLn(AnsiColor(10)+'You quickly try to rush your opponent as '+PronounHe+' attempts long-range.');
  end;
 end;
 Delay(player.f67);
 if ((player2.f132[1]>=8) and (player2.f132[1]<=15)) or ((player2.f138[1]>=8) and (player2.f138[1]<=15)) then begin
  I:=0;
  J:=0;
  if (player2.f132[1]>=8) and (player2.f132[1]<=15) then I:=lo(player2.f132[1]);
  if (player2.f138[1]>=8) and (player2.f138[1]<=15) then J:=lo(player2.f138[1]);
  if I>J then begin
   EnemyRangedWpn[1]:=player2.f132[1];
   EnemyRangedWpn[2]:=1;
   EnemyRangedWpn[3]:=player2.f136;
  end
  else begin
   EnemyRangedWpn[1]:=player2.f138[1];
   EnemyRangedWpn[2]:=2;
   EnemyRangedWpn[3]:=player2.f142;
  end;
  SendCRLF;
  SendLn(OpponentSubjName+' yanks out '+PronounHis+' '+handnames[EnemyRangedWpn[1]]+' and fires at you.');
 end
 else begin
  SendCRLF;
  SendLn(AnsiColor(10)+'Armed without a range weapon, '+OpponentObjName+' boldly rages at you.');
  EnemyRangedWpn[2]:=3;
 end;
 Delay(player.f67);
 EnemyRangedDry:=false;
 PlayerRangedDry:=false;
 if (player.f120[1]>=player2.f121) and (CurMonsterIdx<>300) then begin
  if (PlayerRangedWpn[1]>=8) and (PlayerRangedWpn[1]<=15) then PlayerRangedAttack;
  if (player2.f122[1]>0) and ((EnemyRangedWpn[1]>=8) and (EnemyRangedWpn[1]<=15)) then EnemyRangedAttack;
 end
 else begin
  if (EnemyRangedWpn[1]>=8) and (EnemyRangedWpn[1]<=15) then EnemyRangedAttack;
  if (player.f122[1]>0) and ((PlayerRangedWpn[1]>=8) and (PlayerRangedWpn[1]<=15)) then PlayerRangedAttack;
 end;
end;
end.
