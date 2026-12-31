{ =========================================================================== }
{  OOTRADER.PAS                                                               }
{  Wasteland camping and friendly recruit encounters                          }
{ =========================================================================== }
unit OOTRADER;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
procedure SetUpFieldCamp;
procedure PromptReturnComplex;
procedure GiveItemToPlayer(Flag:boolean);
function AttemptAidPlayer(Num:byte):boolean;
procedure FindPlayerSlotByName(TextStr:Str20);
procedure FindNearbyPlayer;
function IsPlayer2Alive:boolean;
procedure HealPlayer2Field;
implementation
uses OOLIB,OOIO,OOCOMM;
{ SetUpFieldCamp - Set up field camp }
procedure SetUpFieldCamp;
var Ch:char;                      { Input character or menu response }
begin
 if player.f117<>3 then begin
  if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
  inc(TermCursorRow,2);
 end;
 SendCRLF;
 SendStr(AnsiColor(15)+'Do you wish to set up camp here?  é ');
 AskYesNo(Ch,'N');
 if Ch<>'Y' then exit;
 SendCRLF;
 SendStr(AnsiColor(6));
 if player.f117=4 then begin
  SendLn('Protected from the horrors of the wasteland, you are able to sleep with');
  SendLn('both eyes closed, for once.  However, you are still wary of other');
  SendLn('travellers that might stray your way...');
 end
 else if player.f117=1 then begin
  SendLn('You manage to find some rotting wood to use as a fire.  You can hear the');
  SendLn('howling of creatures nearby as you drift to sleep with one eye open...');
 end
 else if player.f117=3 then begin
  SendLn('Although you know that camping in enemy territory is not the wisest of');
  SendLn('choices, a dark niche in the wall may hide you from any passing Hydrites.');
  SendLn('Your eyes daze into a stare as you try to sleep with both eyes open...');
 end;
 PausePrompt;
 GameOverFlag:=true;
end;
{ PromptReturnComplex - Prompt return complex }
procedure PromptReturnComplex;
var Ch:char;                      { Input character or menu response }
 I:byte;
begin
 if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
 inc(TermCursorRow,6);
 SendCRLF;
 SendLn(AnsiColor(15)+'You approach the guard at the gate.  He scopes you with a geiger counter.');
 if player.f130<=50 then begin
  SendCRLF;
  SendLn(AnsiColor(10)+'"Under 50% radiation; clear for entry back into the Complex."');
  SendCRLF;
  SendStr(AnsiColor(14)+'Do you want to go back into '+ComplexName+'?  é ');
  AskYesNo(Ch,'Y');
  if Ch='Y' then begin
   player.f114:=0;
   r26[CurPlayerRec].f23:=0;
   r26[CurPlayerRec].f24:=0;
   player.f117:=0;
   ClearScreen;
  end
  else begin
   player.f115:=ComplexX;
   player.f116:=ComplexY-1;
   player.f117:=1;
   for I:=9 to 25 do TermLineFlags[I]:=0;
   MarkTermLines(13,TermCursorRow);
   ClearTermLines;
  end;
 end
 else begin
  SendCRLF;
  SendLn(AnsiColor(12)+'"Over 50%, '+player.f93+' NO CLEARANCE for entry to the Complex!"');
  PausePrompt;
  MarkTermLines(13,TermCursorRow);
  ClearTermLines;
  player.f115:=ComplexX;
  player.f116:=ComplexY-1;
 end;
end;
{ GiveItemToPlayer - Give item to player }
procedure GiveItemToPlayer(Flag:boolean);
var I:byte;
 Amt:longint;                     { Amount under consideration }
 J:byte;
 Line:Str20;                      { Current line of text }
 Found:boolean;                   { Indicates a matching entry }
 Ok:boolean;                      { Result of the current operation }
 SlotList:Tarray_1_20_of_byte;    { Slot list }
 Buf:Str80;
begin
 I:=0;
 for J:=1 to 20 do SlotList[J]:=0;
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   Found:=false;
   Line:='';
   if SlotList[1]=0 then begin
    ClearScreen;
    ShowPlayerWeapons(player);
    SendCRLF;
    SendStr(AnsiColor(9)+'Which item to give away?  é ');
    Buf:=ReadLineCRLF;
    if length(Buf)>0 then ParseNumList(Buf,SlotList);
   end;
   I:=SlotList[1];
   if (I>0) and (I<18) then begin
    case I of
     1: begin
      if player.f132[1]>0 then
       if Flag then begin
        if (player.f132[1]<=7) or (player.f132[1]>=16) then begin
         if (player2.f132[1]<player.f132[1]) or ((player2.f132[1]=player.f132[1]) and (player2.f136<player.f136)) then 
  begin
          Line:=handnames[player.f132[1]];
          for J:=1 to 3 do player2.f132[J]:=player.f132[J];
          for J:=1 to 3 do player.f132[J]:=0;
          Found:=true;
         end
         else begin
          SendCRLF;
          SendLn(AnsiColor(12)+player2.f0+' already has a better weapon.');
         end;
        end
        else if (player.f132[1]<=15) and (player.f132[1]>=8) then
         if (player2.f138[1]<player.f132[1]) or ((player2.f138[1]=player.f132[1]) and (player2.f142<player.f136)) then 
  begin
          Line:=handnames[player.f132[1]];
          for J:=1 to 3 do player2.f138[J]:=player.f132[J];
          for J:=1 to 3 do player.f132[J]:=0;
          Found:=true;
         end
         else begin
          SendCRLF;
          SendLn(AnsiColor(12)+player2.f0+' already has a better weapon.');
         end;
       end
       else if player2.f132[1]=0 then begin
        Line:=handnames[player.f132[1]];
        for J:=1 to 3 do player2.f132[J]:=player.f132[J];
        for J:=1 to 3 do player.f132[J]:=0;
        Found:=true;
       end
       else if player2.f138[1]=0 then begin
        Line:=handnames[player.f132[1]];
        for J:=1 to 3 do player2.f138[J]:=player.f132[J];
        for J:=1 to 3 do player.f132[J]:=0;
        Found:=true;
       end
       else begin
        SendCRLF;
        SendLn(AnsiColor(12)+player2.f0+' does not have room for your weapon.');
       end;
     end;
     2: begin
      if player.f138[1]>0 then
       if Flag then begin
        if (player.f138[1]<=7) or (player.f138[1]>=15) then begin
         if (player2.f132[1]<player.f138[1]) or ((player2.f132[1]=player.f138[1]) and (player2.f136<player.f142)) then 
  begin
          Line:=handnames[player.f138[1]];
          for J:=1 to 3 do player2.f132[J]:=player.f138[J];
          for J:=1 to 3 do player.f138[J]:=0;
          Found:=true;
         end
         else begin
          SendCRLF;
          SendLn(AnsiColor(12)+player2.f0+' already has a better weapon.');
         end;
        end
        else if (player.f138[1]<=15) and (player.f138[1]>=8) then
         if (player2.f138[1]<player.f138[1]) or ((player2.f138[1]=player.f138[1]) and (player2.f142<player.f142)) then 
  begin
          Line:=handnames[player.f138[1]];
          for J:=1 to 3 do player2.f138[J]:=player.f138[J];
          for J:=1 to 3 do player.f138[J]:=0;
          Found:=true;
         end
         else begin
          SendCRLF;
          SendLn(AnsiColor(12)+player2.f0+' already has a better weapon.');
         end;
       end
       else if player2.f132[1]=0 then begin
        Line:=handnames[player.f138[1]];
        for J:=1 to 3 do player2.f132[J]:=player.f138[J];
        for J:=1 to 3 do player.f138[J]:=0;
        Found:=true;
       end
       else if player2.f138[1]=0 then begin
        Line:=handnames[player.f138[1]];
        for J:=1 to 3 do player2.f138[J]:=player.f138[J];
        for J:=1 to 3 do player.f138[J]:=0;
        Found:=true;
       end
       else begin
        SendCRLF;
        SendLn(AnsiColor(12)+player2.f0+' does not have room for your weapon.');
       end;
     end;
     3: begin
      if player.f144[1]>0 then
       if player2.f144[1]=0 then begin
        Line:=armournames[player.f144[1]];
        for J:=1 to 2 do begin
         player2.f144[J]:=player.f144[J];
         player.f144[J]:=0;
         Found:=true;
        end;
       end
       else if Flag and ((player2.f144[1]<player.f144[1]) or ((player2.f144[1]=player.f144[1]) and (
  player2.f146<player.f146))) then begin
        Line:=armournames[player.f144[1]];
        for J:=1 to 2 do player2.f144[J]:=player.f144[J];
        for J:=1 to 2 do player.f144[J]:=0;
        Found:=true;
       end
       else begin
        SendCRLF;
        SendLn(AnsiColor(12)+player2.f0+' already has protective armor.');
       end;
     end;
     4: begin
      if player.f148>0 then
       if player2.f148=0 then begin
        if player.f148=1 then Line:='Env. Suit'
        else Line:=suitnames[player.f148];
        player2.f148:=player.f148;
        player.f148:=0;
        Found:=true;
       end
       else begin
        SendCRLF;
        SendLn(AnsiColor(12)+player2.f0+' is already wearing an outfit.');
       end;
     end;
     5..16: begin
      Ok:=false;
      if player.f149[I-4]>0 then begin
       J:=0;
       repeat
        inc(J);
        if player2.f149[J]=0 then begin
         player2.f149[J]:=player.f149[I-4];
         if player.f149[I-4]=6 then begin
          player2.f161[J]:=player.f161[I-4];
          player.f161[I-4]:=0;
         end;
         Line:=itemnames[player.f149[I-4]];
         player.f149[I-4]:=0;
         Ok:=true;
         J:=MaxCarrySlots(player2.f119);
        end;
       until MaxCarrySlots(player2.f119)=J;
       if not Ok then begin
        SendCRLF;
        SendLn(AnsiColor(12)+player2.f0+'''s equipment pack is completely full.');
       end
       else Found:=true;
      end;
     end;
     17: begin
      if player.f77>0 then begin
       ShowCrystals;
       SendCRLF;
       Amt:=ReadNumber(AnsiColor(5)+'How many to give away?  é ');
       if (Amt>0) and (Amt<=player.f77) then begin
        dec(player.f77,Amt);
        inc(player2.f77,Amt);
        Line:=IntToStr(Amt)+' crystals';
        if Amt=1 then delete(Line,length(Line),1);
        Found:=true;
       end;
      end;
     end;
    end;
    if Found then begin
     SendCRLF;
     if I<17 then
      if Line[1] in ['A','E','I','O','U'] then insert('an ',Line,1)
      else insert('a ',Line,1);
     SendLn(AnsiColor(15)+'You generously give '+Line+' to '+player2.f0+'.');
     LogBulletin('3',Line,player2.f0,player.f0);
    end;
    for J:=1 to 19 do SlotList[J]:=SlotList[J+1];
    SlotList[20]:=0;
    if not HasAnySlot(SlotList) then PausePrompt;
   end
   else I:=0;
  end;
 until (I=0) or (GameOverFlag or not CommCarrier);
end;
{ AttemptAidPlayer - Attempt aid player }
function AttemptAidPlayer(Num:byte):boolean;
var Done:boolean;                 { Loop termination flag }
 I:byte;
begin
 Done:=false;
 if player2.f122[1]>0 then begin
  I:=0;
  repeat
   inc(I);
   if VisitedPlayers[I]=player2.f0 then Done:=true;
  until Done or (I=5);
  if Done then
   if Num=1 then begin
    SendCRLF;
    SendLn(AnsiColor(13)+'Suddenly, you feel cold metal touch the side of your temple.  You dare not');
    SendLn('to look out of the corner of your eye.');
    SendCRLF;
    SendLn(AnsiColor(5)+'Using the most common sense you could possibly have, you back away with your');
    SendLn('hands held high.');
    NeedRedrawMap:=true;
    PausePrompt;
   end
   else if Num=2 then begin
    SendCRLF;
    SendLn(AnsiColor(13)+'As you step into the unprotected doorway of the base, you feel cold metal');
    SendLn('touch the side of your temple.  You dare not look out of the corner of');
    SendLn('your eye.  You clinch your fists in anger, knowing that you should have');
    SendLn('taken out this base defender when you had the chance.');
    SendCRLF;
    SendLn(AnsiColor(5)+'Using the most common sense you could possibly have, you back away with your');
    SendLn('hands held high and retreat out of firing range of the base.');
    PausePrompt;
   end
   else if Num=3 then begin
    SendCRLF;
    SendLn(AnsiColor(14)+'"DON''T even try it!" '+VisitedPlayers[I]+' bellows from atop of the base, tooling');
    SendLn('up a new gun for mounting.  You quickly spring out of range before your head');
    SendLn('becomes decapitated.');
    PausePrompt;
   end;
 end;
 AttemptAidPlayer:=Done;
end;
{ FindPlayerSlotByName - Find player slot by name }
procedure FindPlayerSlotByName(TextStr:Str20);
var I:byte;
 Done:boolean;                    { Loop termination flag }
begin
 I:=0;
 Done:=false;
 repeat
  inc(I);
  if length(VisitedPlayers[I])=0 then begin
   VisitedPlayers[I]:=TextStr;
   Done:=true;
  end;
 until Done or (I=5);
 if not Done then begin
  for I:=1 to 4 do VisitedPlayers[I]:=VisitedPlayers[I+1];
  VisitedPlayers[5]:=TextStr;
 end;
end;
{ FindNearbyPlayer - Find nearby player }
procedure FindNearbyPlayer;
var I:byte;
 Done:boolean;                    { Loop termination flag }
begin
 I:=0;
 Done:=false;
 repeat
  inc(I);
  if AidedPlayers[I]=0 then begin
   AidedPlayers[I]:=CurBaseIdx;
   Done:=true;
  end;
 until Done or (I=10);
 if not Done then begin
  for I:=1 to 9 do AidedPlayers[I]:=AidedPlayers[I+1];
  LastBaseIdx:=CurBaseIdx;
 end;
end;
{ IsPlayer2Alive - Is player 2 alive }
function IsPlayer2Alive:boolean;
var I:byte;
 Done:boolean;                    { Loop termination flag }
begin
 Done:=false;
 I:=0;
 repeat
  inc(I);
  if AidedPlayers[I]=CurBaseIdx then Done:=true;
 until Done or (I=10);
 IsPlayer2Alive:=Done;
end;
{ HealPlayer2Field - Heal player 2 field }
procedure HealPlayer2Field;
var I:byte;
 J:byte;
 K:byte;
 Idx:byte;                        { Selected entry number }
 Found:boolean;                   { Indicates a matching entry }
begin
 if player2.f122[1]<=0 then exit;
 if player2.f122[1]=player2.f124 then exit;
 Found:=false;
 J:=0;
 repeat
  K:=0;
  for Idx:=1 to MaxCarrySlots(player2.f119) do inc(K,player2.f161[Idx]);
  Idx:=0;
  I:=0;
  repeat
   inc(Idx);
   if player2.f161[Idx]>0 then I:=Idx;
  until (Idx=12) or (I>0);
  if I>0 then begin
   dec(player2.f161[I]);
   if player2.f161[I]=0 then player2.f149[I]:=0;
   inc(player2.f122[1],RandInt(14));
   if player2.f122[1]>player2.f124 then player2.f122[1]:=player2.f124;
   if player2.f130>=3 then dec(player2.f130,RandByte(3));
   inc(J);
   Found:=true;
  end;
 until (player2.f122[1]=player2.f124) or (K=0);
 if Found then LogBulletin('+',IntToStr(J),player2.f0,IntToStr(player2.f122[1]));
end;
end.
