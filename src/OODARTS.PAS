{ =========================================================================== }
{  OODARTS.PAS                                                                }
{  Barlon Tavern games: Meat Darts, Roach Races, Arm Wrestling                }
{ =========================================================================== }
unit OODARTS;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
procedure BarlonTavernMenu;
implementation
uses OOLIB,OODISP,OOIO,OOCOMM;
procedure PlayMeatDarts; forward;
procedure PickpocketRecruit; forward;
procedure ArmWrestleRecruit; forward;
function CheckBarTurnsLeft:boolean; forward;
procedure PlayRoachRaces; forward;
procedure ShowBarlonIntro; forward;
procedure ShowBarlonRules; forward;
{ PlayMeatDarts - Play meat darts }
procedure PlayMeatDarts;
var g:Tarray_1_4_of_byte;
 names:array[1..4] of Str20;      { Names }
 points:Tarray_1_4_of_byte;       { Points }
 Tmp:integer;
 Slot:byte;                       { Slot }
 Col:byte;                        { Col }
 Ch:char;                         { Input character or menu response }
 Row:byte;                        { Row }
 { Draw the target for the darts game. }
 procedure DrawDartsBoard;
 var Code:byte;                   { Numeric result or status code }
 begin
  ClearScreen;
  SendLn(AnsiColor(11)+'-[==- Meat Darts Score Board -==]-');
  SendCRLF;
  SendLn(AnsiColor(10)+'Players             Points');
  SendLn(AnsiColor(2)+'~~~~~~~             ~~~~~~');
  SendStr(AnsiColor(15));
  for Code:=1 to 4 do begin
   SendStr(PadStr(names[Code],false,22));
   SendLn(IntToStr(points[Code]));
  end;
 end;
begin
 ClearScreen;
 for Tmp:=1 to 4 do begin
  points[Tmp]:=0;
  names[Tmp]:='';
  g[Tmp]:=0;
 end;
 Slot:=0;
 g[4]:=player.f120[1];
 names[4]:=player.f0;
 SendLn(AnsiColor(15)+'Gathering 3 other recruits...');
 SendCRLF;
 Col:=0;
 repeat
  SendStr(AnsiColor(13));
  inc(Col);
  Tmp:=RandInt(TotalPlayers);
  seek(f_player,Tmp);
  read(f_player,player2);
  if (length(player2.f0)>0) and ((player2.f117=0) and ((player2.f122[1]>0) and ((names[1]<>player2.f0) and ((
  names[2]<>player2.f0) and ((names[3]<>player2.f0) and ((names[4]<>player2.f0) and (player2.f121>1))))))) then begin
   inc(Slot);
   g[Slot]:=player2.f121;
   names[Slot]:=player2.f0;
   SendStr(PadStr('Player #'+IntToStr(Slot)+' :[ '+names[Slot],false,34));
   SendLn('Dexterity :[ '+IntToStr(g[Slot]));
  end;
 until (Slot=3) or ((Col=TotalPlayers) or (not CommCarrier or GameOverFlag));
 if Slot=3 then begin
  SendCRLF;
  SendStr(AnsiColor(9)+'Challenge these recruits?  é ');
  AskYesNo(Ch,'N');
  if Ch='Y' then begin
   ClearScreen;
   Slot:=1;
   Col:=1;
   TermLineFlags[5]:=0;
   SendStr(AnsiColor(3));
   SendLn('Meat Darts -- Instead of a dart board as the target, a mean little skrawny');
   SendLn('Hydrite is the target.  Each player has four darts in which to score the');
   SendLn('highest possible points.');
   SendCRLF;
   SendLn(AnsiColor(10)+'Hydrite Part       Points');
   SendLn(AnsiColor(2)+'~~~~~~~~~~~~       ~~~~~~');
   SendLn('Feet/Claws             1 ');
   SendLn('Arms/Legs              3 ');
   SendLn('Privy''s                5 ');
   SendLn('Chest                  7 ');
   SendLn('Head                   9 ');
   SendLn('Eyes                  12 ');
   PausePrompt;
   repeat
    CheckTimeLeft;
    if not GameOverFlag then begin
     TermLineFlags[5]:=0;
     DrawDartsBoard;
     SendCRLF;
     SendLn(AnsiColor(5)+names[Slot]+'''s turn...');
     Delay(200);
     for Row:=1 to 4 do begin
      SendCRLF;
      SendStr(AnsiColor(10));
      SendStr('Z');
      Delay(20);
      SendStr('Z');
      Delay(20);
      SendStr('I');
      Delay(20);
      SendStr('N');
      Delay(20);
      SendStr('G');
      Delay(20);
      SendStr('! ');
      Delay(20);
      SendStr(AnsiColor(1));
      for Tmp:=1 to 12 do begin
       SendStr('.');
       Delay(20);
      end;
      SendStr(' ');
      if player.f120[1]>30 then Tmp:=RandInt(player.f120[1]+10)
      else Tmp:=RandInt(40);
      if g[Slot]>Tmp then begin
       Tmp:=40-g[Slot];
       if g[Slot]>40 then Tmp:=5;
       if RandByte(2)=1 then Tmp:=RandInt(5)+Tmp
       else Tmp:=Tmp-RandInt(5);
      end
      else Tmp:=0;
      case Tmp of
       0: begin
        SendStr(AnsiColor(6)+'TWANG!      ');
        Delay(300);
        SendStr('  0 Points!');
        Delay(300);
        case RandByte(5) of
         1: SendStr('  All wood... No Hydrite.');
         2: SendStr('  Missed ''im by THAT much.');
         3: SendStr('  Close, but no cigar.');
         4: SendStr('  The Hydrite; aim for the Hydrite.');
         5: SendStr('  A little more to the left.');
        end;
        Delay(700);
       end;
       1..9: begin
        SendStr(AnsiColor(12)+'sssssquuish!');
        Delay(300);
        SendStr(' 12 Points!');
        Delay(300);
        case RandByte(5) of
         1: SendStr('  Drooling eyes!!');
         2: SendStr('  He didn''t need that eye anymore!');
         3: SendStr('  Wonderful shot, recruit!');
         4: SendStr('  Anyone for soup a-la-pupil?');
         5: SendStr('  Great shot!  Touche''!');
        end;
        Delay(700);
        points[Slot]:=points[Slot]+12;
       end;
       10..12: begin
        SendStr(AnsiColor(12)+'ttttthunk!  ');
        Delay(300);
        SendStr('  9 Points!');
        Delay(300);
        case RandByte(5) of
         1: SendStr('  Right between the eyes!');
         2: SendStr('  Bingo!  Nailed the forehead!');
         3: SendStr('  Thanks for the labotamy!');
         4: SendStr('  One extra hole in his head!');
         5: SendStr('  Give him another lizard haircut!');
        end;
        Delay(700);
        points[Slot]:=points[Slot]+9;
       end;
       13..15: begin
        SendStr(AnsiColor(12)+'ssssSSSINK! ');
        Delay(300);
        SendStr('  7 Points!');
        Delay(300);
        case RandByte(5) of
         1: SendStr('  Right in the heart!');
         2: SendStr('  Another belly-button!');
         3: SendStr('  A little higher for more points!');
         4: SendStr('  Tatooed his chest!');
         5: SendStr('  I hope he ate well earlier!');
        end;
        Delay(700);
        points[Slot]:=points[Slot]+7;
       end;
       16..18: begin
        SendStr(AnsiColor(4)+'sssssszzZIP!');
        Delay(300);
        SendStr('  5 Points!');
        Delay(300);
        case RandByte(5) of
         1: SendStr('  Hit ''im where it counts!');
         2: SendStr('  Oof.  Too bad he''s a male!');
         3: SendStr('  So much for any baby Hydrites!');
         4: SendStr('  I sure hope he''s not engaged!');
         5: SendStr('  Got ''em where the sun don''t shine!');
        end;
        Delay(700);
        points[Slot]:=points[Slot]+5;
       end;
       19..21: begin
        SendStr(AnsiColor(4)+'ssssSSSHUNK!');
        Delay(300);
        SendStr('  3 Points.');
        Delay(300);
        case RandByte(4) of
         1: SendStr('  In the leg -- Good shot!');
         2: SendStr('  Right above the kneecap!');
         3: SendStr('  How about another limp?');
         4: SendStr('  Stuck right into his leg!');
        end;
        Delay(700);
        points[Slot]:=points[Slot]+3;
       end;
       22..24: begin
        SendStr(AnsiColor(4)+'ssssSSSHANK!');
        Delay(300);
        SendStr('  3 Points.');
        Delay(300);
        case RandByte(4) of
         1: SendStr('  In the arm -- Not bad.');
         2: SendStr('  Winged him in the shoulder.');
         3: SendStr('  Poked into his forearm.');
         4: SendStr('  Stung against his biceps.');
        end;
        Delay(700);
        points[Slot]:=points[Slot]+3;
       end;
       25..27: begin
        SendStr(AnsiColor(4)+'sssss-thud! ');
        Delay(300);
        SendStr('  1 Point. ');
        Delay(300);
        case RandByte(4) of
         1: SendStr('  Aww.  Broke his nail.');
         2: SendStr('  A little low on the dexterity.');
         3: SendStr('  Nailed his hand to the wall.');
         4: SendStr('  One less finger... Ouch!');
        end;
        Delay(700);
        points[Slot]:=points[Slot]+1;
       end;
       else
        SendStr(AnsiColor(4)+'ssss-thud!  ');
        Delay(300);
        SendStr('  1 Point. ');
        Delay(300);
        SendStr('  The BIG toe.  Ouch.');
        Delay(700);
        points[Slot]:=points[Slot]+1;
      end;
     end;
     inc(Slot);
     if Slot<5 then begin
      SendCRLF;
      PausePrompt;
     end;
    end;
   until (Slot=5) or (not CommCarrier or GameOverFlag);
   if Slot=5 then begin
    SendCRLF;
    SendCRLF;
    SendLn(AnsiColor(11)+'End of the game!');
    PausePrompt;
    DrawDartsBoard;
    SendCRLF;
    SendStr(AnsiColor(10)+'The final winner is ... ');
    Delay(1000);
    SendStr(AnsiColor(12));
    if (points[1]>points[2]) and ((points[1]>points[3]) and (points[1]>points[4])) then Slot:=1
    else if (points[2]>points[1]) and ((points[2]>points[3]) and (points[2]>points[4])) then Slot:=2
    else if (points[3]>points[1]) and ((points[3]>points[2]) and (points[3]>points[4])) then Slot:=3
    else if (points[4]>points[1]) and ((points[4]>points[2]) and (points[4]>points[3])) then Slot:=4
    else begin
     Slot:=0;
     SendLn('NO ONE wins in a tie!');
     PausePrompt;
    end;
    if Slot>0 then begin
     SendLn(names[Slot]+'!!');
     SendCRLF;
     Tmp:=g[1]*4+g[2]*4+g[3]*4+g[4]*4;
     SendLn(AnsiColor(11)+IntToStr(Tmp)+' water crystals are awarded.');
     if Slot<4 then begin
      if FindPlayerByName(true,names[Slot]) then begin
       seek(f_player,OpponentRecNum);
       read(f_player,player2);
       inc(player2.f77,Tmp);
       inc(player2.f81,RandLong(300));
       seek(f_player,OpponentRecNum);
       write(f_player,player2);
      end;
     end
     else begin
      inc(player.f77,Tmp);
      inc(player.f81,RandLong(300));
     end;
     PausePrompt;
    end;
    dec(player.f175);
   end;
  end;
 end
 else ShowAlert('Sorry, but no one seems up to it today.');
end;
{ PickpocketRecruit - Pickpocket recruit }
procedure PickpocketRecruit;
var Line:Str20;                   { Current line of text }
 Amt:longint;                     { Amount under consideration }
 Factor:real;                     { Factor }
 Ch:char;                         { Input character or menu response }
begin
 Line:='';
 SelectPlayer(3,Line);
 if length(Line)<=0 then exit;
 if Line=player.f0 then exit;
 if not FindPlayerByName(true,Line) then ShowAlert('That person is not on the recruiting list.')
 else begin
  seek(f_player,OpponentRecNum);
  read(f_player,player2);
  if player2.f117<>0 then ShowAlert('That person is stationed in the wastelands.')
  else if player2.f122[1]<1 then ShowAlert(player2.f0+' is a little cold under the collar today.')
  else begin
   SetGenderPronouns(player2.f66);
   if player.f77>49 then begin
    SendCRLF;
    SendLn(AnsiColor(15)+player2.f0+' has '+IntToStr(player2.f77)+' crystals on hand.');
    SendCRLF;
    Amt:=ReadNumber(AnsiColor(14)+'How many crystals to steal?  é ');
    if Amt>player2.f77 then ShowAlert(PronounHeCap+' doesn''t have that many crystals.')
    else if Amt>0 then begin
     Factor:=player.f120[1]/(Amt/4.0)*100.0;
     if Factor>90.0 then Factor:=90.0;
     SendCRLF;
     SendStr(AnsiColor(11));
     SendLn('You have a '+IntToStr(trunc(Factor))+'% chance of stealing '+IntToStr(Amt)+' crystals.');
     SendCRLF;
     SendStr(AnsiColor(9)+'Attempt to steal them?  é ');
     AskYesNo(Ch,'N');
     if Ch<>'Y' then exit;
     SendCRLF;
     SendStr(AnsiColor(15)+'Stealing!');
     Delay(1000);
     SendStr('  Careful!');
     Delay(1500);
     SendStr('  Almost!');
     Delay(2000);
     SendStr('  Just a little more! ... ');
     Delay(2500);
     if RandByte(100)<Factor then begin
      SendLn(AnsiColor(13)+'GOT IT!');
      Delay(500);
      SendCRLF;
      inc(player.f77,Amt);
      dec(player2.f77,Amt);
      seek(f_player,OpponentRecNum);
      write(f_player,player2);
      SendStr(AnsiColor(10));
      SendLn('You walk off whistling with '+IntToStr(Amt)+' crystals and a total of '+IntToStr(player.f77)+
  ' crystals.');
      inc(player.f81,RandLong(100));
      PausePrompt;
     end
     else begin
      SendLn(AnsiColor(12)+'OOPS!');
      Delay(500);
      SendCRLF;
      Amt:=RandLong(player.f77);
      dec(player.f77,Amt);
      inc(player2.f77,Amt);
      SendStr(AnsiColor(2));
      SendLn(player2.f0+' grabs your neck and picks you up against the wall.  Your');
      SendLn('suit catches onto a hook and leaves you dangling helplessly.  '+PronounHeCap+' smirks');
      SendLn('as '+PronounHe+' scrambles through your pack collecting '+IntToStr(Amt)+' crystals for');
      SendLn(PronounHim+'self.');
      SendCRLF;
      SendLn(AnsiColor(15)+'"Nice doin'' bidness witchya, pardner," '+PronounHe+' chuckles as '+PronounHe+' walks off.');
      PausePrompt;
      inc(player2.f81,RandLong(300));
      seek(f_player,OpponentRecNum);
      write(f_player,player2);
     end;
     dec(player.f175);
    end;
   end;
  end;
 end;
end;
{ ArmWrestleRecruit - Arm wrestle recruit }
procedure ArmWrestleRecruit;
var Line:Str20;                   { Current line of text }
 Ch:char;                         { Input character or menu response }
 I:integer;
 J:integer;
begin
 Line:='';
 SelectPlayer(4,Line);
 if length(Line)<=0 then exit;
 if Line=player.f0 then exit;
 if FindPlayerByName(true,Line) then begin
  seek(f_player,OpponentRecNum);
  read(f_player,player2);
  if player2.f117<>0 then ShowAlert('Sorry, but '+player2.f0+' is on duty in the wastelands.')
  else if player2.f122[1]<0 then ShowAlert('Sorry, but '+player2.f0+' is a little on the stiff side today.')
  else begin
   ClearScreen;
   SetGenderPronouns(player2.f66);
   SendLn(AnsiColor(10)+'Wrestlers             Strength');
   SendLn(AnsiColor(2)+'~~~~~~~~~             ~~~~~~~~');
   SendStr(AnsiColor(15));
   SendStr(PadStr(player.f0,false,24));
   SendLn(IntToStr(player.f118[1]));
   SendStr(PadStr(player2.f0,false,24));
   SendLn(IntToStr(player2.f119));
   SendCRLF;
   SendStr(AnsiColor(9)+'Do you want to challenge '+PronounHim+'?  é ');
   AskYesNo(Ch,'N');
   if Ch='Y' then begin
    I:=0;
    J:=0;
    SendCRLF;
    SendStr(AnsiColor(14));
    SendLn('"Welcome to '+ComplexName+'''s fabulous Arm Wrestling event!" croaks an old');
    SendLn('referee.  You and '+player2.f0+' approach the table and sit down facing');
    SendLn('one another and firmly lock grips.');
    Delay(1500);
    SendCRLF;
    SendStr(AnsiColor(15)+'"Ready...');
    Delay(1000);
    SendStr(' set...');
    Delay(1000);
    SendLn(' GO!"');
    SendCRLF;
    SendStr(AnsiColor(11)+'Grr');
    repeat
     if player2.f119>=RandInt(player2.f119+player.f118[1]) then begin
      inc(J,2);
      dec(I);
      SendStr(AnsiColor(3)+'U');
      Delay(200);
     end;
     if player.f118[1]>=RandInt(player2.f119+player.f118[1]) then begin
      inc(I,2);
      dec(J);
      SendStr(AnsiColor(11)+'u');
      Delay(200);
     end;
    until (I>=25) or ((J>=25) or (not CommCarrier or GameOverFlag));
    SendLn('nntt!!');
    Delay(1000);
    SendCRLF;
    SendStr(AnsiColor(15)+'And the winner is ... ');
    Delay(1500);
    if J>=25 then begin
     SendLn(AnsiColor(13)+player2.f0+'!');
     SendCRLF;
     inc(player2.f77,(player2.f119+player.f118[1])*2*3);
     SendLn(AnsiColor(10)+PronounHeCap+' wins '+IntToStr((player2.f119+player.f118[1])*2*3)+
  ' water crystals from the event!');
     SendCRLF;
     SendLn('In all, '+PronounHe+' has a grand total of '+IntToStr(player2.f77)+' crystals.');
     inc(player2.f81,RandLong(100));
     seek(f_player,OpponentRecNum);
     write(f_player,player2);
    end
    else begin
     SendLn(AnsiColor(13)+player.f0+'!');
     SendCRLF;
     inc(player.f77,(player2.f119+player.f118[1])*2*3);
     SendStr(AnsiColor(10));
     SendLn('You win '+IntToStr((player2.f119+player.f118[1])*2*3)+' water crystals from the event!');
     SendCRLF;
     SendLn('In all, you have a grand total of '+IntToStr(player.f77)+' crystals.');
     inc(player.f81,RandLong(100));
    end;
    PausePrompt;
    dec(player.f175);
   end;
  end;
 end
 else ShowAlert('That person is not on the recruit list.');
end;
{ CheckBarTurnsLeft - Check bar turns left }
function CheckBarTurnsLeft:boolean;
begin
 if player.f175>0 then CheckBarTurnsLeft:=false
 else begin
  CheckBarTurnsLeft:=true;
  SendCRLF;
  SendStr(AnsiColor(15));
  SendLn('"If you wanna play games the whole time, try the wastelands!" says the');
  SendLn('old timer sitting against the wall.');
  PausePrompt;
 end;
end;
{ PlayRoachRaces - Play roach races }
procedure PlayRoachRaces;
var g:Tarray_1_4_of_byte;
 names:array[1..4] of Str20;      { Names }
 pos_:array[1..4] of integer;     { Position }
 I:integer;
 J:byte;
 Ch:char;                         { Input character or menu response }
 K:integer;
 Idx:byte;                        { Selected entry number }
 Num:integer;
 Done:boolean;                    { Loop termination flag }
begin
 ClearScreen;
 for I:=1 to 4 do begin
  pos_[I]:=0;
  names[I]:='';
  g[I]:=0;
 end;
 J:=0;
 g[4]:=lo(player.f124);
 names[4]:=player.f0;
 K:=0;
 SendLn(AnsiColor(6)+'Gathering 3 other roaches...');
 SendCRLF;
 SendStr(AnsiColor(2));
 repeat
  inc(K);
  I:=RandInt(TotalPlayers);
  seek(f_player,I);
  read(f_player,player2);
  if (length(player2.f0)>0) and ((player2.f117=0) and ((player2.f122[1]>0) and ((names[1]<>player2.f0) and ((
  names[2]<>player2.f0) and ((names[3]<>player2.f0) and ((names[4]<>player2.f0) and (player2.f124>0))))))) then begin
   inc(J);
   g[J]:=lo(player2.f124);
   names[J]:=player2.f0;
   SendStr(PadStr('Player #'+IntToStr(J)+' :[ '+names[J],false,34));
   SendLn('Hit Points :[ '+IntToStr(g[J]));
  end;
 until (J=3) or ((TotalPlayers=K) or (not CommCarrier or GameOverFlag));
 if J=3 then begin
  SendCRLF;
  SendStr(AnsiColor(9)+'Challenge their roaches?  é ');
  AskYesNo(Ch,'N');
  if Ch='Y' then begin
   SendCRLF;
   TermLineFlags[5]:=0;
   SendStr(AnsiColor(10));
   SendLn('The object of Roach Races is to have your roach crawl 300 centimeters');
   SendLn('before any other person''s roach crawls that far.  Of course, minor flooks');
   SendLn('may happen in the course of the race.  If two roaches should pass the 300');
   SendLn('centimeter mark, then the Roach who crawls the furthest passed the mark is');
   SendLn('declared the winner.');
   PausePrompt;
   ClearScreen;
   SendStr(AnsiColor(15)+'...');
   Delay(800);
   SendLn('And they''re off!');
   Delay(1500);
   SendCRLF;
   J:=0;
   Idx:=0;
   Num:=0;
   SendStr(AnsiColor(11));
   repeat
    CheckTimeLeft;
    if not GameOverFlag then begin
     Done:=true;
     inc(J);
     if J=5 then J:=1;
     Num:=RandInt(g[J]);
     SendCRLF;
     SendStr(AnsiColor(13));
     case RandByte(50) of
      1: begin
       SendLn('The roach gets stuck between a crack in the floor.');
       dec(Num,15);
       if Num<1 then Num:=1;
      end;
      2: begin
       SendLn('The roach gets turned on its back when someone sneezes.');
       dec(Num,20);
       if Num<1 then Num:=1;
      end;
      3: begin
       SendLn('The roach decides to take a small pit stop.');
       dec(Num,25);
       if Num<1 then Num:=1;
      end;
      4: begin
       SendLn('The roach stops to munch on a nearby flea.');
       dec(Num,30);
       if Num<1 then Num:=1;
      end;
      5: begin
       SendLn('The roach gets woozy after a sipping a puddle of vermouth.');
       dec(Num,35);
       if Num<1 then Num:=1;
      end;
      6: begin
       SendLn('The roach gets wild and mounts another roach for a free ride!');
       inc(Num,10);
      end;
      7: begin
       SendLn('The roach catches a nice breeze and skims along a few extra steps!');
       inc(Num,15);
      end;
      8: begin
       SendLn('The roach''s turbo kicks in as the steroids take effect!');
       inc(Num,20);
      end;
      9: begin
       SendLn('The roach spots an ant ahead and hurries to catch it!');
       inc(Num,25);
      end;
      10: begin
       SendLn('The roach scurries faster as '+names[J]+' secretly blows on it.');
       inc(Num,30);
      end;
     end;
     inc(pos_[J],Num);
     SendStr(AnsiColor(11));
     SendLn(names[J]+'''s roach is at '+IntToStr(pos_[J])+' cms.');
     for I:=1 to 4 do if (pos_[I]>=300) and (J=4) then Done:=false;
     if J=4 then begin
      PausePrompt;
      if Done then ClearScreen;
     end
     else Delay(200);
    end;
   until not Done or (not CommCarrier or GameOverFlag);
   Idx:=0;
   if (pos_[1]>pos_[2]) and ((pos_[1]>pos_[3]) and (pos_[1]>pos_[4])) then Idx:=1
   else if (pos_[2]>pos_[1]) and ((pos_[2]>pos_[3]) and (pos_[2]>pos_[4])) then Idx:=2
   else if (pos_[3]>pos_[1]) and ((pos_[3]>pos_[2]) and (pos_[3]>pos_[4])) then Idx:=3
   else Idx:=4;
   Delay(500);
   SendCRLF;
   SendStr(AnsiColor(13)+'And we have a WINNER! -- ');
   Delay(1000);
   SendLn(AnsiColor(15)+names[Idx]+'''s roach!');
   Delay(500);
   I:=g[4]*7+(g[1]*7+g[2]*7+g[3]*7);
   SendCRLF;
   SendLn(AnsiColor(14)+IntToStr(I)+' water crystals are awarded.');
   if Idx<4 then begin
    if FindPlayerByName(true,names[Idx]) then begin
     seek(f_player,OpponentRecNum);
     read(f_player,player2);
     inc(player2.f77,I);
     inc(player2.f81,RandLong(200));
     seek(f_player,OpponentRecNum);
     write(f_player,player2);
    end;
   end
   else begin
    inc(player.f77,I);
    inc(player.f81,RandLong(200));
   end;
   PausePrompt;
   dec(player.f175);
  end;
 end
 else ShowAlert('Sorry, but no one seems up to it today.');
end;
{ ShowBarlonIntro - Show Barlon Tavern intro }
procedure ShowBarlonIntro;
var I:byte;
 Amt:longint;                     { Amount under consideration }
begin
 ClearScreen;
 if AnsiTermActive then SendTermCmd('1')
 else begin
  SendLn(AnsiColor(6)+'You mosey on over to the bar and take a seat on a scuffed barstool.  The');
  SendLn('slighty deformed keeper grunts, "Woth ja leeke?"  A Galacticom on the top');
  SendLn('shelf behind him translates his jumble into "What would you like?"  You');
  SendLn('start to wonder what ever happened to the old standard human language.');
  SendCRLF;
  SendLn(AnsiColor(10)+'"Give me the House Special," you smirk.');
  SendCRLF;
  SendLn(AnsiColor(2)+'The bartender stares at you with one eye and then drools in agreement.  He');
  SendLn('vanishes from behind the bar and pops back up a few seconds later.  He');
  SendLn('slides you the mysterious drink as he begins to chuckle.  White smoke');
  SendLn('slithers from the bubbling green slime over onto the bar counter.');
  SendCRLF;
  SendStr(AnsiColor(10));
  SendLn('"What do I owe you?" you inquire to the barman.  He promptly responds');
  SendLn('with that same smirk on his face, "Youkla telph me."');
 end;
 ShowCrystals;
 SendCRLF;
 Amt:=ReadNumber(AnsiColor(9)+'How many crystals do you want to pay for the drink?  é ');
 if Amt>0 then begin
  if player.f77-Amt>=0 then begin
   player.f77:=player.f77-Amt;
   SendCRLF;
   SendLn(AnsiColor(2)+'He grins and gestures toward the foaming liquid.  You reluctantly smile');
   SendLn('back at the dribbling bartender as you gulp down the drink.  And to much');
   SendLn('to your surprise, you survive the intoxication.');
   if Amt>=65 then begin
    player.f173:=0;
    inc(player.f122[1]);
    if player.f122[1]>player.f124 then player.f122[1]:=player.f124;
   end;
   if (Amt>=50000) and (RandByte(100)<=30) then begin
    I:=0;
    repeat
     inc(I);
     if player.f149[I]=0 then begin
      SendCRLF;
      SendLn(AnsiColor(10)+'Barl gazes in disbelief as he hauls the crystals back behind the bar.');
      SendLn('He quickly slips you an odd-looking skeleton key.  Without asking any');
      SendLn('questions, you slip it into your pack.');
      player.f149[I]:=22;
      I:=MaxCarrySlots(player.f118[1]);
     end;
    until MaxCarrySlots(player.f118[1])=I;
   end;
   PausePrompt;
   SendLn(AnsiColor(11)+'"So, heard anything interesting lately?" you innocently probe.  The keeper');
   SendLn('quickly scans the room and then whispers into your ear:');
   SendCRLF;
   Delay(1000);
   SendStr(AnsiColor(15));
   if HasItemType(8) then begin
    assign(f_str,quotesfn);
    reset(f_str);
    seek(f_str,RandWord(50)+99);
    read(f_str,r_str);
    SendLn(AnsiColor(15)+'"'+r_str+'"');
    close(f_str);
   end
   else SendLn('"Jea no Galacticom a traslotion devo tan masta grasolina."');
   PausePrompt;
  end
  else ShowAlert('You don''t have that many crystals.');
 end
 else begin
  SendCRLF;
  SendLn(AnsiColor(3)+'Barl mumbles something about "wimp", or something to that effect');
  SendLn('according to your semi-translation of Gurdish.  You head back to the');
  SendLn('game room.');
  PausePrompt;
 end;
end;
{ ShowBarlonRules - Show Barlon Tavern rules }
procedure ShowBarlonRules;
var Ch:char;                      { Input character or menu response }
 I:integer;
 J:byte;
begin
 SendCRLF;
 SendLn(AnsiColor(2)+'Similar to the training procedures in the Recruit Chambers, you strap into');
 SendLn('a bulky combat suit as the lights in the room dim.  You hear a growl from');
 SendLn('behind the bar as Barl tries to pour a drink in the darkened room.  "Time');
 SendLn('for plenty of drinking after the Hydrites are disposed of, my friend!" you');
 SendLn('assure Barl before target practice begins.  A fainted hologram of a Hydrite');
 SendLn('appears in front of you.');
 PausePrompt;
 J:=player.f120[1];
 CurMonsterIdx:=20;
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   SendLn(AnsiColor(10)+'Sharp Shooter:');
   SendLn(AnsiColor(2)+'~~~~~~~~~~~~~');
   SendLn(AnsiColor(15)+'-[A]  Attack Target!');
   SendCRLF;
   SendStr('-[D]  Adjust SimuDex    '+AnsiColor(13)+'(at '+AnsiColor(7)+IntToStr(player.f120[1]));
   SendLn(AnsiColor(13)+', with range of '+AnsiColor(7)+'1-255'+AnsiColor(13)+')');
   SendStr(AnsiColor(15)+'-[S]  Adjust SimuSpeed  '+AnsiColor(13)+'(at '+AnsiColor(7)+IntToStr(CurMonsterIdx));
   SendLn(AnsiColor(13)+', with range of '+AnsiColor(7)+'11-215'+AnsiColor(13)+')');
   SendCRLF;
   SendLn(AnsiColor(15)+'-[?]  What is "Action Combat?"');
   SendCRLF;
   SendLn(AnsiColor(15)+'-[*]  Return to Games Room');
   SendCRLF;
   SendStr(AnsiColor(9)+'-<SharpShooter>  é ');
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'!','*','?','A','D','S']) or (GameOverFlag or not CommCarrier);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'A': begin
     if RunActionCombat(false) then begin
      SendCRLF;
      SendLn(AnsiColor(11)+'You have hit the hologram Hydrite and defused it!');
     end
     else begin
      SendCRLF;
      SendLn(AnsiColor(3)+'You miss the hologram completely.  Try again!');
     end;
     PausePrompt;
    end;
    'D': begin
     SendCRLF;
     I:=ReadNumber(AnsiColor(13)+'Enter your desired SimuDex setting (currently '+IntToStr(player.f120[1])+')  é ');
     if I>0 then begin
      if I>255 then I:=255;
      player.f120[1]:=lo(I);
     end;
    end;
    'S': begin
     SendCRLF;
     I:=ReadNumber(AnsiColor(13)+'Enter your desired SimuSpeed setting (currently '+IntToStr(CurMonsterIdx)+')  é ');
     if I>0 then begin
      if I<11 then I:=11;
      if MonsterCntLvl5+200<I then I:=MonsterCntLvl5+200;
      CurMonsterIdx:=I;
     end;
    end;
    '?': begin
     ShowFile(1,TextFilePath+'COMBAT.ASC',2,false,22);
     PausePrompt;
    end;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
 player.f120[1]:=J;
end;
{ BarlonTavernMenu - Barlon Tavern tavern menu }
procedure BarlonTavernMenu;
var Ch:char;                      { Input character or menu response }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   if AnsiTermActive then SendTermCmd('e'+IntToStr(player.f175))
   else begin
    SendLn(AnsiColor(14)+'You are now in the Games Room, a delightful place to leisurely relax from');
    SendLn('the everyday hack n'' slash.   A small bar is located on the south wall.');
    SendCRLF;
    SendStr(AnsiColor(9)+'Games left :[ ');
    SendLn(AnsiColor(11)+IntToStr(player.f175));
    SendCRLF;
    SendLn(AnsiColor(10)+'-[A]  Arm Wrestling');
    SendLn('-[B]  Barl''s Bar');
    SendLn('-[L]  Loot Crystals');
    SendLn('-[M]  Meat Darts');
    SendLn('-[R]  Roach Races');
    SendLn('-[S]  SharpShooter');
    SendCRLF;
    SendLn('-[*]  Exit to Barracks');
    SendCRLF;
    SendStr(AnsiColor(9)+'-<Games Room>  é ');
   end;
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'!','*','?','A'..'B','L'..'M','R'..'S']) or (not CommCarrier or GameOverFlag);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'A': if not CheckBarTurnsLeft then ArmWrestleRecruit;
    'B': ShowBarlonIntro;
    'M': if not CheckBarTurnsLeft then PlayMeatDarts;
    'L': if not CheckBarTurnsLeft then PickpocketRecruit;
    'R': if not CheckBarTurnsLeft then PlayRoachRaces;
    'S': ShowBarlonRules;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
end.
