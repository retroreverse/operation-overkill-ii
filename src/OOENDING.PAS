{ =========================================================================== }
{  OOENDING.PAS                                                               }
{  Hydrite mothership finale and victory sequence                             }
{ =========================================================================== }
unit OOENDING;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
function PromptFinalSwitch:boolean;
procedure ShowVictoryStory;
procedure RunOverkillEnding;
implementation
uses OOLIB,OODISP,OODATE,OOIO;
{ ShowVictoryStory - Show victory story }
procedure ShowVictoryStory;
begin
 Delay(2000);
 SendCRLF;
 SendLn(AnsiColor(15)+'As Overkill collapses to the ground, his head cracks open, revealing a');
 SendLn('cobweb of springs and twirling mechanisms.  Off in the distance, the');
 SendLn('spacecraft fades into an illusion and dematerializes.');
 Delay(4000);
 SendCRLF;
 SendLn(AnsiColor(14)+'Your mouth drops wide open in disbelief.  "Was he just a ROBOT!?"  You begin');
 SendLn('to think that all of this has just been a bad dream.');
end;
{ PromptFinalSwitch - Prompt final switch }
function PromptFinalSwitch:boolean;
var Ch:char;                      { Input character or menu response }
 Found:boolean;                   { Indicates a matching entry }
begin
 Found:=false;
 SendCRLF;
 Delay(1000);
 SendLn(AnsiColor(11)+'You hear the rumbling of a spaceship behind you.  As you turn to look, you');
 SendLn('see the monstrous mothership of the Hydrites.  The docking panel slowly');
 SendLn('comes open, and bright light and mist flow from the entrance.');
 SendCRLF;
 SendStr(AnsiColor(9)+'Do you want to run away from the spaceship?  é ');
 AskYesNo(Ch,'Y');
 if Ch='N' then begin
  SendCRLF;
  SendLn(AnsiColor(14)+'Adventurous as you are, you spy on the Hydrite spaceship.');
  Delay(1500);
  SendCRLF;
  if player.f85<8 then begin
   SendLn('The docking panel reverses its function and starts to close back up as');
   SendLn('a low echoing voice rumbles from the darkness...');
   Delay(1500);
   SendCRLF;
   SendLn(AnsiColor(12)+'"Maybe when you are capable of causing damage to my operations');
   SendLn(' will you be worth my effort of challenge... pathetic lifeform."');
   PausePrompt;
  end
  else begin
   SendLn(AnsiColor(12)+'"Your time has come, mortal!" a sinister voice rumbles.');
   Delay(1500);
   SendCRLF;
   SendLn(AnsiColor(11)+'The voice sounds anything but inviting as you slowly back away.');
   Delay(1500);
   SendCRLF;
   SendStr(AnsiColor(12));
   SendLn('"It humors me that such a pathetic organism as yourself could defeat me."');
   Delay(1500);
   SendCRLF;
   SendLn(AnsiColor(11)+'You realize that this must be the evil ruler of the Hydrites who has');
   SendLn('tormented Earth for so many years.  It is the Overlord who seeks the');
   SendLn('precious water crystals for his own inhuman race.  It is the slave driver');
   SendLn('that captured the HeXonium force in the midst of the Revolution.  It is the');
   SendLn('embodiment of all evil, Overkill himself.');
   PausePrompt;
   SendLn('Overkill''s eyes glint for a second, scanning through your inventory.');
   if HasItemType(r_r43.f0) then begin
    SendCRLF;
    SendLn(AnsiColor(12)+'"You have caused me enough problems destroying my Hydrite fleets, and you');
    SendLn(' foolishly hold a token of your appreciation: the '+itemnames[r_r43.f0]+' in your');
    SendLn(' pack.  It is now time you had a taste of your own medicine.  Consider');
    SendLn(' it a token of MY appreciation, as I claim your own head as a trophy."');
    Delay(1500);
    SendCRLF;
    SendLn(AnsiColor(11)+'You grin at the thought of the number of Hydrites you have butchered.  Your');
    SendLn('hand grips tightly around your weapon as the adrenaline starts pumping.');
    Delay(1500);
    SendCRLF;
    SendLn('Overkill raises a massive, scaly hand in the air and majestically strides');
    SendLn('down the landing ramp onto the ground.  His black cloak swirls around him,');
    SendLn('almost like a living thing.  All you can see of his face are his white,');
    SendLn('lifeless eyes.');
    PausePrompt;
    SendCRLF;
    SendLn(AnsiColor(12)+'"Do you have what it takes, pathetic human?  Or are you like the rest of');
    SendLn(' them, scared of your own fate?  Come, I want to hear you scream."');
    Delay(1500);
    SendCRLF;
    Found:=true;
   end
   else begin
    Delay(1500);
    SendCRLF;
    SendLn(AnsiColor(12)+'"I see my faithful Hydrites are still at work, pounding the Humans into');
    SendLn(' the destiny they deserve.  You pose no threat to my operations.  I can');
    SendLn(' find no reason to pity your life and end it as of yet."');
    SendCRLF;
    SendLn('"As of yet...Human."');
    Delay(1500);
    SendCRLF;
    SendLn(AnsiColor(11)+'The docking panel reverses its function and starts to close back up as');
    SendLn('the low echoing voice fades...  The Hydrite ship jumps into hyperspace.');
    PausePrompt;
   end;
  end;
 end;
 PromptFinalSwitch:=Found;
end;
{ RunOverkillEnding - Run Overkill ending }
procedure RunOverkillEnding;
var I:byte;
begin
 WriteGameLog('A',' ');
 WriteGameLog('A',' ************[ DEFEATED OVERKILL!! ]************');
 WriteGameLog('A',' ');
 assign(f_r65,DataPath+overkillfn);
 rewrite(f_r65);
 r_r65.f0:=false;
 r_r65.f3:=player.f0;
 GetDateTimeStr;
 r_r65.f24:=today.time+' '+today.date;
 write(f_r65,r_r65);
 close(f_r65);
 assign(f_r1022,DataPath+famefn);
 reset(f_r1022);
 read(f_r1022,r_r1022);
 I:=0;
 repeat
  inc(I);
  if length(r_r1022.f212[I])=0 then begin
   r_r1022.f212[I]:=player.f0;
   I:=10;
  end;
 until I=10;
 seek(f_r1022,0);
 write(f_r1022,r_r1022);
 close(f_r1022);
 inc(player.f91);
 PausePrompt;
 ClearScreen;
 if AnsiTermActive then SendTermCmd('$7');
 SendLn(AnsiColor(3)+'With the last swing of your weapon, Overkill screams; his voice echoes');
 SendLn('throughout the bloodied bridge room.  His black cloak drops to the ground,');
 SendLn('and an acidy slime begins to bubble around it.  His scaly skin begins to');
 SendLn('melt and shed from his skeleton.  Overkill''s eyes turn from pure white to');
 SendLn('a horrid reddish grey.  Blood sputters through his gaping mouth as he falls');
 SendLn('to his knees, grasping at his neck.  The ghostly mist from the hallway');
 SendLn('swirls into the bridge room and circles around the fallen Hydrite leader.');
 SendLn('Overkill''s head falls heavily against the hard floor, and his eyes gaze');
 SendLn('upwards.  The grey mist dances upon his melting body, and seeps into his');
 SendLn('scorned mouth.  Overkill clutches to his throat again as the mist enters');
 SendLn('into his body.  His coarse tongue flickers wildly, tasting his last bit of');
 SendLn('oxygen.  You grimace at the grotesque sight, but the anger and revenge');
 SendLn('that screams through your head causes you to watch Overkill suffer till his');
 SendLn('last, gasping breath........');
 PausePrompt;
 SendLn(AnsiColor(13)+'The grey mist flows out from Overkill''s stiffened mouth and swirls playfully');
 SendLn('around the corpse.  Wearily, you fall to your knees facing Overkill and sigh');
 SendLn('quietly in relief.  Your weapon clanks to the floor as you drop it, having');
 SendLn('seen enough blood shed in a lifetime.  You feel the weight on your sore');
 SendLn('shoulders relieved as you slip out of your battered armor.  You rummage');
 SendLn('through your backpack and take need to your battle wounds.  You don''t mind');
 SendLn('the sting from the cleansing alcohol now as you smile victoriously, and even');
 SendLn('the rations you once hated to eat now have a distinct, yet pleasant taste.');
 PausePrompt;
 ClearScreen;
 if AnsiTermActive then SendTermCmd('$P');
 SendLn(AnsiColor(15)+'While tending to your wounds and enjoying your meal, the strange mist begins');
 SendLn('to swirl around you.  Fearing that it might choke you, as it appeared to do');
 SendLn('to Overkill, you quickly jump to your feet and run behind the control panel.');
 SendLn('Mysteriously, the hazy mist begins to rise up in a spiral fashion and hover');
 SendLn('above the floor!  Confused, you crouch below the panel and peer over its');
 SendLn('edge, keeping the ghostly mist in clear sight.  Before your eyes, an image');
 SendLn('of an old man materializes from the mist!  A soothing voice reigns from the');
 SendLn('illusion:');
 SendCRLF;
 SendLn(AnsiColor(13)+'"The Fates have served you well, young warrior.  You have survived the');
 SendLn('temptation of death and the associations of evil.  Your victory is great,');
 SendLn('and it gives the souls of the long defeated HeXonium Force back to us!  You');
 SendLn('have proven to us that we did not die in vain.  And I, myself, am grateful');
 SendLn('for your extraordinary courage and witting intelligence!  I hope my humble');
 SendLn('blessings have helped you on your arduous task.  A long life to you, young');
 SendLn('warrior, and congratulations... May the Human race live in eternal peace."');
 PausePrompt;
 ClearScreen;
 SendLn(AnsiColor(10)+'You rise to your feet as the image of the Oracle fades.  A small brush of');
 SendLn('warm air against your face reminds you of the remaining tasks.  A tear drop');
 SendLn('rolls from your eye.  A smile forms on your face as you now know that you''re');
 SendLn('one step closer in rebuilding the Earth back to civilization.  With Overkill');
 SendLn('and his army of Hydrites defeated, life may be a bit easier for you and the');
 SendLn('remaining Complex population.  You hope that no longer must mankind face');
 SendLn('each other in fear, and you hope that you can lead the Human race to a');
 SendLn('peaceful and prosperous future...');
 SendCRLF;
 SendLn(AnsiColor(15)+'                            CONGRATULATIONS'+AnsiColor(143)+'!!');
 if AnsiTermActive then SendTermCmd('$S');
 player.f114:=0;
 player.f117:=0;
 player.f115:=ComplexX;
 player.f116:=ComplexY;
 SaveMapData(WorldMapFile,1);
 SendStr(AnsiColor(7));
 PausePrompt;
 GameOverFlag:=true;
end;
end.
