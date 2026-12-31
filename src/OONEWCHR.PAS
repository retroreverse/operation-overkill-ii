{ =========================================================================== }
{  OONEWCHR.PAS                                                               }
{  New recruit creation and attribute rolling                                 }
{ =========================================================================== }
unit OONEWCHR;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
procedure CreateNewCharacter;
implementation
uses OOSTATUS,OOLIB,OOIO,OOCOMM;
procedure RollNewAttributes; forward;
{ RollNewAttributes - Roll new attributes }
procedure RollNewAttributes;
var I:byte;
 fill1:byte;                      { Preserve data segment spacing }
 Ch:char;                         { Input character or menu response }
 fill3:byte;                      { Preserve data segment spacing }
 J:byte;
 K:byte;
 Idx:byte;                        { Selected entry number }
 Line:Str20;                      { Current line of text }
begin
 J:=RandByte(8)+14;
 K:=RandByte(8)+14;
 Idx:=RandByte(8)+14;
 I:=J+K+Idx;
 while I<>StartLevel do begin
  while I>StartLevel do begin
   case RandByte(3) of
    1: dec(J);
    2: dec(K);
    3: dec(Idx);
   end;
   I:=J+K+Idx;
  end;
  while I<StartLevel do begin
   case RandByte(3) of
    1: inc(J);
    2: inc(K);
    3: inc(Idx);
   end;
   I:=J+K+Idx;
  end;
 end;
 ClearScreen;
 repeat
  player.f119:=J;
  player.f121:=K;
  player.f124:=Idx;
  SendLn(AnsiColor(15)+'Set Attributes:');
  SendLn(AnsiColor(7)+'~~~~~~~~~~~~~~');
  SendStr(AnsiColor(11)+'Strength     [: '+AnsiColor(15)+IntToStr(player.f119)+AnsiColor(13));
  SendLn('           The training from each program');
  SendStr(AnsiColor(11)+'Dexterity    [: '+AnsiColor(15)+IntToStr(player.f121)+AnsiColor(13));
  SendLn('           will enchance  your attributes');
  SendStr(AnsiColor(11)+'Hit Points   [: '+AnsiColor(15)+IntToStr(player.f124)+AnsiColor(13));
  SendLn('                  by the following:');
  SendCRLF;
  SendStr(AnsiColor(15)+'Attributes     ');
  SendStr(AnsiColor(3)+'('+AnsiColor(15)+'S'+AnsiColor(3)+')'+AnsiColor(7)+'avian     ');
  SendStr(AnsiColor(3)+'('+AnsiColor(15)+'X'+AnsiColor(3)+')'+AnsiColor(7)+'ynthian     ');
  SendStr(AnsiColor(3)+'('+AnsiColor(15)+'Z'+AnsiColor(3)+')'+AnsiColor(7)+'ilenian     ');
  SendStr(AnsiColor(3)+'('+AnsiColor(15)+'D'+AnsiColor(3)+')'+AnsiColor(7)+'ygamorian');
  SendCRLF;
  SendLn(AnsiColor(8)+'~~~~~~~~~~     ~~~~~~~~     ~~~~~~~~~~     ~~~~~~~~~~     ~~~~~~~~~~~~');
  SendStr(AnsiColor(11)+'  Strength      +0 ('+IntToStr(player.f119)+')');
  SendStr('       +2 ('+IntToStr(player.f119+1+1)+')');
  SendStr('        +2 ('+IntToStr(player.f119+1+1)+')');
  SendLn('         -4 ('+IntToStr(player.f119-4)+')');
  SendStr(AnsiColor(11)+' Dexterity      +0 ('+IntToStr(player.f121)+')');
  SendStr('       +2 ('+IntToStr(player.f121+1+1)+')');
  SendStr('        -4 ('+IntToStr(player.f121-4)+')');
  SendLn('         +2 ('+IntToStr(player.f121+1+1)+')');
  SendStr(AnsiColor(11)+'Hit Points      +0 ('+IntToStr(player.f124)+')');
  SendStr('       -4 ('+IntToStr(player.f124-4)+')');
  SendStr('        +2 ('+IntToStr(player.f124+1+1)+')');
  SendLn('         +2 ('+IntToStr(player.f124+1+1)+')');
  SendCRLF;
  SendStr(AnsiColor(10)+'Choose your training program.  é '+AnsiColor(15));
  repeat
   Ch:=upcase(GetKey);
  until (Ch in [#13,'D','S','X','Z']) or (not CommCarrier or GameOverFlag);
  if Ch=#13 then Ch:='S';
  case Ch of
   'S': SendLn('Savian');
   'X': SendLn('Xynthian');
   'Z': SendLn('Zilenian');
   'D': SendLn('Dygamorian');
  end;
  SendCRLF;
  SendStr(AnsiColor(2));
  case Ch of
   'S': begin
    SendLn('This training is available for recruits who are ready for immediate involve-');
    SendLn('ment in combat.  No adjustments are made to your attributes.');
    Line:=racenames[1];
   end;
   'X': begin
    SendLn('This program focuses on the developing skills of strength and dexterity.');
    SendLn('These soldiers excel in combat but tire easily due to lack of stamina.');
    Line:=racenames[2];
    inc(player.f119,2);
    inc(player.f121,2);
    dec(player.f124,4);
   end;
   'Z': begin
    SendLn('This program focuses on the developing skills of strength and stamina.  These');
    SendLn('soldiers do exceptionally well in combat if the fight is not long.');
    Line:=racenames[3];
    inc(player.f119,2);
    dec(player.f121,4);
    inc(player.f124,2);
   end;
   'D': begin
    SendLn('This program focuses on the developing skills of dexterity and stamina.  These');
    SendLn('soldiers can fight for long periods of time, but the amount of damage is low.');
    Line:=racenames[4];
    dec(player.f119,4);
    inc(player.f121,2);
    inc(player.f124,2);
   end;
  end;
  SendCRLF;
  SendLn(AnsiColor(15)+'New Attributes:');
  SendLn(AnsiColor(7)+'~~~~~~~~~~~~~~');
  SendLn(AnsiColor(11)+'Strength    [: '+IntToStr(player.f119));
  SendLn('Dexterity   [: '+IntToStr(player.f121));
  SendLn('Hit Points  [: '+IntToStr(player.f124));
  SendCRLF;
  SendStr(AnsiColor(9));
  TypeSlow('Study this training?  é ');
  AskYesNo(Ch,'N');
  if Ch<>'Y' then ClearScreen;
 until (Ch='Y') or (not CommCarrier or GameOverFlag);
 SendCRLF;
 player.f93:=Line;
 player.f81:=1;
 player.f77:=StartCrystals;
 if GuardStartWpn1>0 then begin
  player.f132[1]:=GuardStartWpn1;
  if GuardStartWpn1>3 then begin
   case GuardStartWpn1 of
    4..5: player.f134:=2;
    6: player.f134:=3;
   end;
   player.f136:=50;
  end;
 end;
 if GuardStartWpn2>0 then begin
  player.f138[1]:=GuardStartWpn2;
  case GuardStartWpn2 of
   8..9: player.f140:=1;
   10..11: player.f140:=2;
   12..13: player.f140:=3;
  end;
  player.f142:=50;
 end;
 if GuardStartArmor>0 then begin
  player.f144[1]:=GuardStartArmor;
  player.f146:=50;
 end;
 player.f122[1]:=player.f124;
 player.f118[1]:=player.f119;
 player.f120[1]:=player.f121;
 player.f117:=0;
 seek(f_player,CurPlayerRec);
 write(f_player,player);
end;
{ CreateNewCharacter - Create new character }
procedure CreateNewCharacter;
var fill0:array[1..44] of byte;   { Preserve data segment spacing }
 Done:boolean;                    { Loop termination flag }
 I:integer;
 J:integer;
 Line:Str10;                      { Current line of text }
 PlrRec:TPlayer;                  { Player record }
 K:integer;
 Ch:char;                         { Input character or menu response }
 Found:boolean;                   { Indicates a matching entry }
begin
 Done:=false;
 Line:=player.f52;
 Found:=player.f66;
 I:=1;
 repeat
  seek(f_player,I);
  read(f_player,player);
  if CurJulianDay-InactiveDaysMax>player.f71[1] then Done:=true
  else inc(I);
 until Done or (MaxPlayers+1=I);
 if not Done then begin
  SendCRLF;
  SendLn(AnsiColor(12)+'Sorry, currently no more room for new users.');
  SendCRLF;
  if MaxPlayers=10 then SendLn('Overkill II must be registered to allow more than 10 players!');
  GameOverFlag:=true;
  player.f0:='DEAD';
  CurHandle:='DEAD';
 end
 else begin
  K:=I;
  seek(f_player,K);
  read(f_player,player2);
  if length(player2.f0)>0 then begin
   if (player2.f114=7) and (player2.f117=3) then begin
    assign(f_r24,DataPath+prisonfn);
    reset(f_r24);
    for J:=1 to 9 do begin
     seek(f_r24,J);
     read(f_r24,r_r24);
     if r_r24.f0=player2.f0 then begin
      r_r24.f0:='';
      r_r24.f22:=0;
      WriteGameLog('N',player2.f0+' presumed dead in the Hydrite Prison');
      seek(f_r24,J);
      write(f_r24,r_r24);
     end;
    end;
    close(f_r24);
   end;
   if player2.f176>0 then begin
    assign(f_r57,DataPath+squadronfn);
    reset(f_r57);
    if player2.f176>10 then begin
     WriteGameLog('N',player2.f0+' not reporting -- Squadron #'+IntToStr(player2.f176-10)+' disbanded');
     WriteGameLog('N','Squadron bank account dissolved into '+ComplexName+'''s mainstream depository');
     for I:=1 to 100 do begin
      seek(f_player,I);
      read(f_player,PlrRec);
      if PlrRec.f176=player2.f176-10 then begin
       PlrRec.f176:=0;
       LogBulletin(#18,'',PlrRec.f0,player2.f0);
       seek(f_player,I);
       write(f_player,PlrRec);
      end;
     end;
     r_r57.f0:='';
     r_r57.f21:='';
     r_r57.f42:='';
     r_r57.f53:=0;
     seek(f_r57,player2.f176-10);
     write(f_r57,r_r57);
    end
    else begin
     WriteGameLog('N',player2.f0+' not reporting -- disbanded from Squadron #'+IntToStr(player2.f176));
     seek(f_r57,player2.f176);
     read(f_r57,r_r57);
     LogBulletin(#17,'',r_r57.f21,player2.f0);
    end;
    player2.f176:=0;
    close(f_r57);
   end;
   for I:=1 to 40 do
    if bases[I].f32=player2.f0 then begin
     WriteGameLog('N',bases[I].f0+' abandoned');
     bases[I].f32:='UNKNOWN';
     bases[I].f54:=0;
    end;
  end;
  CurPlayerRec:=lo(K);
  CurHandle:=UpStr(CurHandle);
  BbsUserName:=UpStr(BbsUserName);
  ClearPlayerSlot;
  player.f0:=CurHandle;
  player.f21:=BbsUserName;
  player.f52:=Line;
  player.f93:='New User';
  player.f66:=Found;
  seek(f_player,CurPlayerRec);
  write(f_player,player);
  r26[CurPlayerRec].f0:=player.f0;
  r26[CurPlayerRec].f21:=ComplexX;
  r26[CurPlayerRec].f22:=ComplexY;
  r26[CurPlayerRec].f23:=0;
  r26[CurPlayerRec].f24:=0;
  r26[CurPlayerRec].f25:=false;
  inc(TotalPlayers);
  SendCRLF;
  SendStr(AnsiColor(15)+'Do you need to be briefed on the operations?  é ');
  AskYesNo(Ch,'Y');
  if Ch='Y' then begin
   if AnsiEnabled then ShowFile(1,TextFilePath+'SCENARIO.ANS',0,false,22)
   else ShowFile(1,TextFilePath+'SCENARIO.ASC',0,false,22);
   PausePrompt;
  end;
  RollNewAttributes;
  ClearScreen;
  SendLn('The following list of manuals are necessary to read for all new users.  You');
  SendLn('may turn your buffer/capture on if you wish to save the documents into a');
  SendLn('file for later reference.');
  ShowHelpMenu;
  ClearScreen;
  SendStr(AnsiColor(15)+'Are you familiar with "Action Combat" in this game?  é ');
  AskYesNo(Ch,'N');
  if Ch='N' then begin
   ShowFile(1,TextFilePath+'COMBAT.ASC',2,true,22);
   PausePrompt;
  end;
 end;
end;
end.
