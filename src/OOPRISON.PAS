{ =========================================================================== }
{  OOPRISON.PAS                                                               }
{  Hydrite Prison rooms, descriptions, and lockpicking                        }
{ =========================================================================== }
unit OOPRISON;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
procedure ShowPrisonArrival;
procedure ShowPrisonRoomDesc;
function PickPrisonLock(Num:byte):boolean;
implementation
uses OOLIB,OODISP,OOIO,OOCOMM;
{ ShowPrisonArrival - Show prison arrival }
procedure ShowPrisonArrival;
begin
 SendCRLF;
 SendStr(AnsiColor(10));
 if HasItemType(8) then SendLn('"Luckily for you, we tire of your worthlessness, human."')
 else SendLn('"Looklef a ewr, shoz treeah ja asj withlisf, hoomin."');
 SendCRLF;
 SendLn('The Hydrites blindfold you and lead you to the exit of the Prison.');
 player.f117:=1;
 player.f115:=PrisonExitX;
 player.f116:=PrisonExitY;
 player.f114:=3;
 SaveMapData(WorldMapFile,3);
 LoadPrisoners;
 PausePrompt;
end;
{ ShowPrisonRoomDesc - Show prison room description }
procedure ShowPrisonRoomDesc;
begin
 if (map[player.f115][player.f116]^=#2) or (map[player.f115][player.f116]^=#15) then
  case RandByte(40) of
   1: SendLn(AnsiColor(13)+chr(LineFeedChar)+'Darkness looms over and swirls around you.');
   2: SendLn(AnsiColor(13)+chr(LineFeedChar)+'Hydrite cackles echo throughout this dark hallway.');
   3: SendLn(AnsiColor(13)+chr(LineFeedChar)+'Your foot splotches through something oozy here.');
   4: SendLn(AnsiColor(13)+chr(LineFeedChar)+'Echoing cries of help can be heard down the hall.');
   5: SendLn(AnsiColor(13)+chr(LineFeedChar)+'You try to adjust your eyes to this overwhelming darkness.');
   6: SendLn(AnsiColor(13)+chr(LineFeedChar)+'The smell of Hydrites makes you ill to your stomach.');
   7: SendLn(AnsiColor(13)+chr(LineFeedChar)+'You become nervous as you hear scuffling of footsteps.');
   8: SendLn(AnsiColor(13)+chr(LineFeedChar)+'A small winged beast swoops by your head.');
   9: SendLn(AnsiColor(13)+chr(LineFeedChar)+'A loud hissing sound lurks through the darkness.');
  end
 else SendLn(chr(LineFeedChar)+AnsiColor(14)+'You have arrived at cell '+chr(ord(map[player.f115][player.f116]^)+62)+
  '.');
end;
{ PickPrisonLock - Pick prison lock }
function PickPrisonLock(Num:byte):boolean;
var I:byte;
 J:byte;
 K:integer;
 Found:boolean;                   { Indicates a matching entry }
 Ok:boolean;                      { Result of the current operation }
begin
 Found:=false;
 if player.f117=3 then begin
  if map[player.f115][player.f116]^>#2 then begin
   SendCRLF;
   SendStr(AnsiColor(14));
   SendLn('You jam the '+itemnames[Num]+' into the rusted lock and try to open the cell.');
   SendCRLF;
   Delay(1000);
   SendStr(AnsiColor(11)+'"Hm');
   for J:=1 to 20 do begin
    SendStr('m');
    Delay(200);
   end;
   Ok:=false;
   if r_r43.f2[ord(map[player.f115][player.f116]^)-1-1]=Num then Ok:=true;
   if Ok then begin
    SendLn('m!!! GOT IT!"');
    Delay(2000);
    Found:=true;
    SendCRLF;
    if player.f114=8 then begin
     SendLn(AnsiColor(10)+'You slide back the cell gate and wander into the dark cell.');
     Delay(2000);
     assign(f_r24,DataPath+prisonfn);
     reset(f_r24);
     seek(f_r24,ord(map[player.f115][player.f116]^)-1-1);
     read(f_r24,r_r24);
     if length(r_r24.f0)>0 then begin
      if FindPlayerByName(true,r_r24.f0) then begin
       seek(f_player,OpponentRecNum);
       read(f_player,player2);
       SetGenderPronouns(player.f66);
       SendCRLF;
       SendLn(AnsiColor(13)+'Here, you find '+r_r24.f0+' ready to pounce on you, expecting you to');
       SendLn('be a Hydrite guard!  As '+PronounHe+' lunges, you take a quick step to the right');
       SendLn('and dodge the attack.  '+r_r24.f0+' vanishes passed the cell gate...');
       SendCRLF;
       K:=RandInt(20000)+1000;
       inc(player.f77,K);
       inc(player.f81,RandLong(10000));
       if AnsiTermActive then SendTermCmd('$S');
       SendLn(AnsiColor(3)+'(You receive '+IntToStr(K)+' crystals for your brave efforts!)');
       WriteGameLog('N','Released '+r_r24.f0+' from the Hydrite Prison!');
       player2.f114:=8;
       seek(f_player,OpponentRecNum);
       write(f_player,player2);
       LogBulletin(#27,'',player2.f0,player.f0);
       r26[OpponentRecNum].f21:=player2.f115;
       r26[OpponentRecNum].f22:=player2.f116;
       r26[OpponentRecNum].f23:=8;
       r26[OpponentRecNum].f24:=3;
       r26[OpponentRecNum].f25:=false;
      end;
      r_r24.f0:='';
      r_r24.f22:=0;
      seek(f_r24,ord(map[player.f115][player.f116]^)-1-1);
      write(f_r24,r_r24);
      PausePrompt;
     end
     else if map[player.f115][player.f116]^=#11 then begin
      SendCRLF;
      SendLn(AnsiColor(3)+'Although no other being is found in this damp cell, you spy a shiny ivory');
      SendStr('card key, with the symbol of '+AnsiColor(12)+'®HX¯ '+AnsiColor(3)+'engraved into it.');
      J:=0;
      I:=0;
      repeat
       inc(J);
       if player.f149[J]=0 then I:=J;
      until (I=J) or ((MaxCarrySlots(player.f118[1])=J) or (not CommCarrier or GameOverFlag));
      if I=J then begin
       player.f149[I]:=22;
       SendLn('  Made of platinum,');
       SendLn('you place the heavy key into your pack.');
      end
      else begin
       SendLn('  Unfortunately,');
       SendLn('you don''t have any room left in your backpack.');
      end;
      PausePrompt;
     end
     else begin
      SendCRLF;
      SendStr(AnsiColor(7));
      case RandByte(5) of
       1: SendLn('You search the cell but find nothing but decomposed skeleton bones.');
       2: SendLn('After a quick search of the cell, you find nothing but strange cobwebs.');
       3: SendLn('Broken keys and rotten rations lie in the corner of this empty cell.');
       4: SendLn('A few claws marks are scratched into the cell wall, but nothing else.');
       5: SendLn('A green fluorescent moss glows on the ceilings of this dirt filled cell.');
      end;
      PausePrompt;
     end;
     close(f_r24);
    end
    else begin
     SendLn(AnsiColor(10)+'You slide back the creaky cell gate and wander into the dark halls of the');
     SendLn('Hydrite Prison.  You smirk at the lizards'' foolishness for not searching');
     SendLn('your pack for cell keys.  Quickly, you feel your way along the narrow halls.');
     Delay(2000);
     LoadPrisoners;
     player.f114:=8;
     WriteGameLog('N','Escaped from cell '+r_r24.f21+' of the Hydrite Prison with keys!');
     player.f117:=3;
     PausePrompt;
    end;
   end
   else begin
    SendLn('mph!  Wrong key."');
    PausePrompt;
   end;
  end
  else ShowAlert('There isn''t a cell here.');
 end
 else if map[player.f115][player.f116]^=#9 then ShowAlert(
  'This door does requires a key, but this particular key doesn''t fit.')
 else ShowAlert('There isn''t anything here that needs a key.');
 PickPrisonLock:=Found;
end;
end.
