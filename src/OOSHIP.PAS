{ =========================================================================== }
{  OOSHIP.PAS                                                                 }
{  Hydrite transport ship boarding and deck exploration                       }
{ =========================================================================== }
unit OOSHIP;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
procedure ShowShipArrival(var Flag:boolean);
procedure EnterShipDeckRoom(Num:byte; Idx:byte);
procedure PromptShipDoor(var Num:byte; SlotList:Tarray_1_4_of_byte; ItemList:Tarray_0_4_of_boolean);
procedure ShuffleShipDoors(var SlotList:Tarray_1_4_of_byte);
procedure ClearOpponentGear;
implementation
uses OOLIB,OODISP,OODATE,OOIO;
{ ShuffleShipDoors - Shuffle ship doors }
procedure ShuffleShipDoors(var SlotList:Tarray_1_4_of_byte);
var Done:boolean;                 { Loop termination flag }
 I:byte;
 J:byte;
 K:byte;
begin
 for K:=1 to 4 do SlotList[K]:=0;
 for K:=1 to 4 do
  repeat
   randomize;
   I:=RandByte(4);
   J:=0;
   Done:=true;
   repeat
    inc(J);
    if SlotList[J]=I then Done:=false;
   until (J=4) or not Done;
   if Done then SlotList[K]:=I;
  until Done;
end;
{ ShowShipArrival - Show ship arrival }
procedure ShowShipArrival(var Flag:boolean);
var Amt:longint;                  { Amount under consideration }
 Ch:char;                         { Input character or menu response }
begin
 Flag:=false;
 if not r_r65.f0 then exit;
 if player.f114<>5 then exit;
 SyncSystemClock;
 Amt:=MinutesElapsed(CurJulianDay,today.hour,today.min,r_r33.f15,r_r33.f17,r_r33.f19);
 if (Amt>=11) and ((Amt<=14) and ((r_r33.f13=player.f115) and (r_r33.f14=player.f116))) then begin
  Flag:=true;
  if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
  inc(TermCursorRow,11);
  SendCRLF;
  Delay(1000);
  SendLn(AnsiColor(15)+'From a distance, you spy on a Hydrite transport ship which has recently');
  SendLn('landed in this sector.  Magnificent spotlights atop the ship slowly sway');
  SendLn('to and fro, lighting up most of the surrounding area.  The ship''s open');
  SendLn('entrance platform seems almost too inviting as you only notice a few');
  SendLn('roaming H''dryzoid robots inside.  Steam exhaust bellows from underneath');
  SendLn('the gigantic spacecraft, which could easily cover your movements if you');
  SendLn('were to attempt to board the ship.');
  SendCRLF;
  SendStr(AnsiColor(9)+'Do you wish to get a closer look?  é ');
  AskYesNo(Ch,'N');
  if Ch='Y' then begin
   ClearScreen;
   if AnsiTermActive then SendTermCmd('$P');
   SendLn(AnsiColor(13)+'You skim along the wastelands as rapidly as you can toward the ship,');
   SendLn('keeping an eye on the large spotlights.  Weaving and dodging around the');
   SendLn('metal landing gear legs, you crouch underneath the belly of the transport.');
   SendLn('Your ears perk as a blast of hot steam shoots from an exhauster near the');
   SendLn('entrance.  Alerted, a H''dryzoid robot rolls halfway down the platform and');
   SendLn('suddenly stops.  Its eyes light up to a bright green with nightscan vision');
   SendLn('as he slowly turns in your direction.  With a gasp, you press yourself');
   SendLn('tightly against the ship, hoping to blend in with the shadows.  The robot');
   SendLn('scans directly at you, quirking with excited beeps.  Its green eyes protrude');
   SendLn('from its metal head, zooming in on you for a closer look.  A loud shout');
   SendLn('from inside the ship quickly attains the H''dryzoid''s attention.  The robot');
   SendLn('whimpers and turns to continue scanning the dark for a cargo hold.  After a');
   SendLn('few seconds, the robot rolls back up the platform and disappears into the');
   SendLn('entrance way.  You wipe the sweat from your forehead and make a quick gut');
   SendLn('check.');
   SendCRLF;
   SendStr(AnsiColor(9)+'Do you wish to sneak up the entrance platform?  é ');
   AskYesNo(Ch,'N');
   if Ch='Y' then begin
    SendCRLF;
    Delay(1000);
    SendLn(AnsiColor(15)+'Adjusting your heavy pack, you quietly jump onto the entrance platform,');
    SendLn('scanning in all directions for any Hydrites or robot scouts.  You patiently');
    SendLn('wait a few seconds for a steam blast to cover your movements and then streak');
    SendLn('into the main entrance room...');
    player.f117:=6;
    PausePrompt;
   end
   else begin
    SendCRLF;
    SendLn(AnsiColor(7)+'Your stomach churns with nausea, and you decide to rethink the situation');
    SendLn('as you sneak out from under the ship and slip into the darkness.');
   end;
  end
  else begin
   SendCRLF;
   SendLn(AnsiColor(7)+'"Now is not the time..." you murmor as you check your pack and take');
   SendLn('a quick inventory.  You slowly back off into the darkness and slip away');
   SendLn('from the transport ship.');
  end;
 end;
end;
{ EnterShipDeckRoom - Enter ship deck room }
procedure EnterShipDeckRoom(Num:byte; Idx:byte);
var I:byte;
 Found:boolean;                   { Indicates a matching entry }
begin
 ClearScreen;
 case Num of
  0: begin
   SendLn(AnsiColor(10)+'The main room of the transport ship, the cargo loading dock, is constructed');
   SendLn('in a pentagon shape with five doors located in each segment.  Large cargo');
   SendLn('holds are propped against walls, most likely filled with water crystals.');
   if Idx=1 then begin
    SendCRLF;
    SendLn(AnsiColor(2)+'Five Hydrite Soldiers, packaging up a cargo hold, glance in your direction');
    SendLn('as you enter the room.  Surprised, the larger of the lizardmen shouts a');
    SendLn('brutal war cry, not even translatable by galacticom.  The other Hydrites');
    SendLn('run for their weapons while the armed Hydrite Soldier charges!!');
    PausePrompt;
   end
   else begin
    SendCRLF;
    SendLn(AnsiColor(14)+'Claw marks, outlined in green Hydrite blood, are etched into several of');
    SendLn('the doors.');
   end;
  end;
  1: begin
   SendLn(AnsiColor(10)+'As you bolt through the door with your weapons in hand, your foot sticks');
   SendLn('into a splotch of transparent ooze.  Appendage scales and loops of slimy');
   SendLn('entrails grossly decorate this darkened room.  An abhorred smell reaches');
   SendLn('your senses and nearly makes you gag.  Large pods, almost egglike, are');
   SendLn('attached to the moldy floor.');
   if Idx=1 then begin
    SendCRLF;
    SendLn(AnsiColor(2)+'Oozing from the womb of the Hydrite Queen, an egg slowly emerges and');
    SendLn('securely implants itself to the floor.  The Queen''s appendage breaks');
    SendLn('from her body, and her shiny black eyes find you!  Her reptilian tongue');
    SendLn('flickers at you, smelling your humanoid flesh.  Being aware that most');
    SendLn('females of the reptilian race are stronger than the males, a thought');
    SendLn('rushes through your mind that this female would be harder to battle than');
    SendLn('Overkill if she was armed.  The Hydrite Queen leaps from the far side of');
    SendLn('room towards you!!');
   end
   else begin
    SendCRLF;
    SendLn(AnsiColor(14)+'You cautiously walk over to the slain Hydrite Queen.  As you approach,');
    SendLn('weapons ready, you notice that her left eye is open, but black with death.');
    SendLn('You wince as a greenish blood drips from her lifeless tongue.  Assured that');
    SendLn('she is dead, you make your way back to the loading dock.');
   end;
   PausePrompt;
  end;
  2: begin
   SendLn(AnsiColor(10)+'Placing your ear against the cold steel door, you hear the sounds of drills');
   SendLn('grinding and saws cutting -- but against what; you are clueless.  Slowly,');
   SendLn('the door cracks open and your eye catches the scenario; an experimental lab');
   SendLn('filled with barred cages, brown-stained table slabs, strange operation');
   SendLn('tools, and isolation holds.');
   if Idx=1 then begin
    SendCRLF;
    SendLn(AnsiColor(2)+'On the far side of the room next to the large cages, two Hydrite Soldiers');
    SendLn('argue over a spare limb part that appears to have been sliced from a Beserker.');
    SendLn('As predicted, you spot three Beserkers trying to claw their way out from the');
    SendLn('isolation holds.  Stationed behind the steel entrance door, a H''dryzoid');
    SendLn('quickly grabs your arm with an iron grasp!  In reflex, your elbow proves to');
    SendLn('be an excellent bludgeon as you knock the H''dryzoid powerless!  Dropping');
    SendLn('the spare limb, the Hydrite Soldiers unlock the laser key of the isolation');
    SendLn('holds, releasing the three Beserkers.  They sprint for the entrance door');
    SendLn('looking to escape from the treacherous experiment lab, and you are');
    SendLn('blocking their only escape route!!');
   end
   else begin
    SendCRLF;
    SendLn(AnsiColor(14)+'Strewn with lifeless bodies, you search the experiment lab for supplies');
    SendLn('or equipment.  Unfortunately, most of the items are useless except for');
    SendLn('operational uses.  The smell from the Beserkers forces you to return to the');
    SendLn('loading dock.');
   end;
   PausePrompt;
  end;
  3: begin
   SendLn(AnsiColor(10)+'With a swift kick, the panel on the wall fuses out and the door to the');
   SendLn('Engine Room slides open.  Miles of cables and pipes are entwined in the');
   SendLn('ceilings, floors, and walls.  A spiral staircase leads down to the lower');
   SendLn('level of the Engine Room.');
   if Idx=1 then begin
    SendCRLF;
    SendLn(AnsiColor(2)+'Alerted by the previous fight on the loading dock, the Hydrite Captain,');
    SendLn('stationed on the lower section of this bi-level room, manually raises the');
    SendLn('hover controls of the spacecraft!  You quickly grab onto a railing to');
    SendLn('stabilize yourself as the ship begins to sway and jerk as it hovers off');
    SendLn('the ground.');
    SendCRLF;
    if HasItemType(8) then SendLn(AnsiColor(15)+
  '"Back to Hydrania, Human...we''ll need you there in the mines!  HAHAH!"')
    else SendLn(AnsiColor(15)+'"Bleesf a Dreenai, hoomassssf!  Afsss shoon addda meins!!  HAHAH!"');
    SendCRLF;
    SendLn(AnsiColor(2)+'"Eat lead, Hydrite!!" you yell as you draw your weapons to dispose of');
    SendLn('him before he can enter the destination coordinates to Hydrania.');
   end
   else begin
    SendCRLF;
    SendLn(AnsiColor(14)+'The lifeless Hydrite Captain lies slumped over a hydraulic pipe on the');
    SendLn('lower level of the Engine Room.  Everything is secure in this room, so you');
    SendLn('return to the loading dock.');
   end;
   PausePrompt;
  end;
  4: begin
   SendLn(AnsiColor(10)+'Blind in the dark, you cautiously step into the room with your hands tight');
   SendLn('on your weapons.  As you recall from your experiences in the Hydrite Prison,');
   SendLn('the Hydrites are deadliest in the dark.  You squint into the blackness,');
   SendLn('expecting a surprise attack from a lizard guard at any moment.');
   if Idx=1 then begin
    SendCRLF;
    SendLn(AnsiColor(2)+'As you move along the nearest wall searching for a light switch, your');
    SendLn('hands run across the cold bars of a cell.  A ruffling sound from inside');
    SendLn('cell causes you to crouch back and draw your weapons.  Your ears perk when');
    SendLn('you hear the sound of a flint.  Suddenly, a match sparks up to light the');
    SendLn('inside of the cell!  Your eyes strain as they try to focus on what appears');
    SendLn('to be a trapped creature.  Then, a pale face of a battered human shines');
    SendLn('against the flicker of the matchlight!');
    PausePrompt;
    ClearScreen;
    SendLn(AnsiColor(2)+'You kneel down beside the cage and hold onto the bars, facing the old man.');
    SendLn('His eyes are full of sadness and his face is drawn with lines of agony and');
    SendLn('sorrow.  You can only imagine what pain this soul has been through.');
    SendCRLF;
    SendLn(AnsiColor(15)+'"You...you... you are the one."');
    SendCRLF;
    SendLn(AnsiColor(7)+'"What?!  What do you mean, old man?" you ask, confused.');
    SendCRLF;
    SendLn(AnsiColor(15)+'"I...I am ZZilen.  I haven''t much time to talk, nor y...you to stay here');
    SendLn('and...," the old man gasps, struggling for breath.');
    SendCRLF;
    SendLn(AnsiColor(2)+'ZZilen -- the name sounds familiar from a mission log you once read.  His');
    SendLn('body is bloodied and badly beaten.  His fingers are rough and bloodstained.');
    SendLn('The dim matchlight reveals a missing thumb from his left hand, and the other');
    SendLn('appears to be deformed, broken badly.  The match burns out...');
    PausePrompt;
    ClearScreen;
    SendLn(AnsiColor(2)+'He gives you the matches, and you quickly spark one up.  You glance around');
    SendLn('the rest of the room in search of something to burn for a torch.  ZZilen');
    SendLn('tears a portion from his ragged clothes and lights it.  Seeing your face');
    SendLn('more clearly now, he sighs, assured of your human characteristics.');
    SendCRLF;
    SendLn(AnsiColor(15)+'"I''ve seen so maa...many Hydrite faces all these years.  Now seeing');
    SendLn('another human''s face for once... we''re pretty damn ugly," ZZilen chuckles');
    SendLn('under a cough.');
    SendCRLF;
    SendLn(AnsiColor(7)+'"Commander," you laugh as he looks up at you, "I know of your credentials');
    SendLn('with the HX Force.  I''ve read a report that you did not survive Operation:');
    SendLn('Rapidstrike from the Hydrite Prison.  Why did the log reports show that you');
    SendLn('were killed?!"');
    SendCRLF;
    SendLn(AnsiColor(2)+'ZZilen looks you dead in the eye, and a tear rolls down his cheek.');
    PausePrompt;
    ClearScreen;
    SendLn(AnsiColor(7)+'"I''m sorry, Commander," you say as the teardrop passes his scarred lips.');
    SendCRLF;
    SendLn(AnsiColor(15)+'"Wars...," ZZilen says as he shakes his head in disbelief.  "The Human');
    SendLn('race has...has become almost as greedy as the Hydrites.  Wars amongst our..');
    SendLn('ourselves.  Power, status, gre..greed.  Sanctions against our fellow man;');
    SendLn('corruption... does the world not care anymore?!!"');
    SendCRLF;
    SendLn(AnsiColor(2)+'You sit silent in the dark, contemplating what he has said, wondering');
    SendLn('yourself why you have attacked, or even verbally attacked another human,');
    SendLn('not so long ago.  You sit for quite some time, listening to the old man');
    SendLn('pour out his heart for what he believes in, and what the world should');
    SendLn('believe in.  Peace, harmony, unification.');
    SendCRLF;
    SendLn(AnsiColor(15)+'"The Hydrite leader... if we destroy the Hydrite leader, we can reunify');
    SendLn('the world aga..again.  We can lead the Human race to a new direction, with');
    SendLn('a new sense of being.  We still have a chance, my..my friend," ZZilen says.');
    PausePrompt;
    ClearScreen;
    SendLn(AnsiColor(7)+'"OVERKILL!! YES!!  Do you know where I can find him, ZZilen?!" you ask');
    SendLn('anxiously.');
    SendCRLF;
    SendStr(AnsiColor(15)+'"Yes...yes, but listen.  You musn''t face him without a... ');
    if r_r43.f0=28 then SendLn('Hydrite skull!"')
    else SendLn('a lizard egg!"');
    SendCRLF;
    if not HasItemType(r_r43.f0) then begin
     SendLn(AnsiColor(7)+'"...and if I don''t have one, what will happen?" you inquire, but somehow');
     SendLn('guessing a torturous answer.');
     SendCRLF;
     SendLn(AnsiColor(15)+'"You will en...end up like me... dying in vain," ZZilen says as he lowers');
     SendLn('his head.');
    end
    else begin
     SendLn(AnsiColor(7)+'"I''ve got one, ZZilen!  Do you know which room he is in?"');
     SendCRLF;
     SendLn(AnsiColor(15)+'"I...believe he is in the briii..."');
    end;
    Delay(3000);
    SendCRLF;
    if AnsiTermActive then SendTermCmd('$E');
    SendStr(AnsiColor(12)+'<BLAAAAM!!>');
    Delay(4000);
    if AnsiTermActive then SendTermCmd('$U');
    SendLn(AnsiColor(2)+' ZZilen''s chest explodes as he flies back against the rear');
    SendLn('of the cell!  Your eyes widen in shock as the lights switch on and a');
    SendLn('Handroid Guard draws a second shot with his Z-Tempest!  Quickly, you');
    SendLn('duck to the left as the cell explodes from the guard''s Cirze impact!');
    PausePrompt;
   end
   else begin
    SendCRLF;
    SendLn(AnsiColor(14)+'You duck back under the doorway and return to the loading dock.');
    PausePrompt;
   end;
  end;
  5: begin
   if AnsiTermActive then SendTermCmd('$P');
   SendLn(AnsiColor(10)+'As you enter back into the cargo dock, a segment of the far wall slides up,');
   SendLn('revealing a dark hallway.  Having been into all of the other rooms from the');
   SendLn('main cargo dock, you enter into this new passageway...');
   SendCRLF;
   SendLn(AnsiColor(2)+'An eerie mist flows along the cold floor as you cautiously step into a dimly');
   SendLn('lit hall.  A soft tone catches your ear, sounding almost like music, but a');
   SendLn('muffled scream from beyond the walls reminds you of a torturous experiment');
   SendLn('device.  A huge lump forms in your throat as you realize you''ve entered the');
   SendLn('hallway to the bridge room, which most likely holds the contents of the evil');
   SendLn('and tyranus Hydrite leader.');
   SendCRLF;
   SendLn('Forcing down a swallow, you hold your hand-to-hand weapon close against your');
   SendLn('rough face.  Your forehead begins to perspire like a fever as you feel the');
   SendLn('actual presence of Death lurking within the shadows somewhere.  With its');
   SendLn('grimly reaper in hand and its solemn expression, it knows that a soul will');
   SendLn('be his to keep soon.');
   SendCRLF;
   SendLn('Step after step, you lightly prowl towards a flickering light that dances');
   SendLn('from the main bridge room.  Your eyes move with glancing excitement, growing');
   SendLn('wider and wider in anticipation, and the adrenaline streaks through your');
   SendLn('veins like sharp pins on your neck.  Closer and closer.');
   PausePrompt;
   ClearScreen;
   SendLn(AnsiColor(3)+'Twitching, your eyes catch a glimpse of a black shadow that streaks across');
   SendLn('the end of the hallway.  Your knees shake uncontrollably as you quickly');
   SendLn('crouch to the floor with your hand tight on your weapon.  A whisk of air');
   SendLn('blows down the hallway, stirring up the heavy mist into ghostly shapes.');
   SendLn('The air against your wet face slightly cools your nerves, "Closer!"');
   SendCRLF;
   SendLn('Wiping the sweat from your palms, you regrip your weapon and slowly rise back');
   SendLn('up to a standing position.  "Still closer."  Poised, you continue to glide');
   SendLn('along the hallway, checking over your shoulder every few seconds.  Step by');
   SendLn('step.  Inch by inch.  Closer and closer.');
   SendCRLF;
   SendLn(AnsiColor(3)+'The black shadows streak across in front of you again, and an evil laughter');
   SendLn('echoes from the bridge room.  Your grip tightens even more as you near the');
   SendLn('end of dark hallway.  The haunting laughter sounds like the demon Overkill');
   SendLn('himself.  "I shall cease his laughter once and for all," you whisper, "and');
   SendLn('destroy his sinister plans."  Your heart pounds fiercly against your chest');
   SendLn('as you feel the steam of anger and revenge pour through your veins.  With a');
   SendLn('steadfast leap, you lunge yourself from the hallway into the bridge room!!!');
   PausePrompt;
   ClearScreen;
   SendLn(AnsiColor(12)+'"You should look before you leap, pathetic earthling," a deep voice rumbles.');
   SendCRLF;
   SendLn(AnsiColor(3)+'Overkill steps out from the shadows behind the bridge controls.  He raises a');
   SendLn('massive, scaly hand in the air and majestically strides down the bridge ramp');
   SendLn('towards you.  His black cloak swirls around him, almost like a living demon,');
   SendLn('and all you can see of his face are his white, lifeless eyes.  Again, a lump');
   SendLn('forms in your tight throat as you stand in awe of his overwhelming presence.');
   SendCRLF;
   SendLn(AnsiColor(12)+'"It humors me that such a pathetic organism as yourself could defeat my');
   SendLn('inevitable plans.  Your integrity proves strong though, Human.  You shall do');
   SendLn('nicely among your friends in the mines of Hydrania," Overkill laughs.');
   SendCRLF;
   SendLn(AnsiColor(3)+'Seeing an opportunity to strike, you draw back your hand-to-hand to swing');
   SendLn('through the disgusting vile, but before you have time to attack, at least');
   SendLn('thirty Hydrite Guards jump out from the shadows and rush to the perimeter of');
   SendLn('the room, surrounding you entirely.  You quickly spin in circles, sparring');
   SendLn('your weapon at the Hydrites, backing them off as quickly as you can.  Fear');
   SendLn('and panic streak through your mind, and you are truly scared for the first');
   SendLn('time in all your journeys.  The air feels thin as you try to breathe, and');
   SendLn('your eyes lock in on Overkill.  Surrounded by the enemy, with their leader');
   SendLn('at the helm; your death appears to be certain...');
   PausePrompt;
   SetGenderPronouns(player.f66);
   ClearScreen;
   SendLn(AnsiColor(3)+'Overkill''s voice breaks the chaos of the jaunting Hydrites:');
   SendCRLF;
   SendLn(AnsiColor(12)+'"Enough, fools!  There will be plenty of time later to play with our new,');
   SendLn('Human friend.  Lock '+PronounHis+' tiny hands up and strip '+PronounHim+' of those worthless');
   SendLn('items.  THEN, you can have your fun with '+PronounHim+' in the Experimental Room!!"');
   SendCRLF;
   SendLn(AnsiColor(3)+'You grimace as Overkill''s laughter booms throughout the bridge room.  A');
   SendLn('war cry sounds from the Hydrite Guards as they giddishly circle around you,');
   SendLn('occasionally poking you with their Bahns.  Their piercing laughter nearly');
   SendLn('causes you to be sick to your stomach.  Helpless, you fall to your knees...');
   PausePrompt;
   if HasItemType(r_r43.f0) then begin
    SendLn(AnsiColor(5)+'Suddenly, an idea strikes you, and you reach into your backpack and pull out');
    SendLn('the '+itemnames[r_r43.f0]+'.  You grip it tightly in one hand and raise it briskly over');
    SendLn('your head as you leap to your feet.  The roar of the Hydrites quickly ceases');
    SendLn('to complete silence.  Firmly, you hold up the trophy and slowly wave your');
    SendLn('hand around in circles, making sure every Hydrite in the dark room sees it.');
    SendLn('The Hydrites stand in awe, stunned and hypnotized, staring at you with a');
    SendLn('look of disbelief.  They helplessly turn to Overkill, awaiting a command');
    SendLn('or response from their leader.');
    PausePrompt;
    ClearScreen;
    SendLn(AnsiColor(5)+'Overkill raises his robed arms and waves the Hydrites back from their');
    SendLn('vulturing circle.  Your eyes lock onto his again, and you feel the evil');
    SendLn('intensity from his stare.  His scaly hands grasp onto a Trignet beneath his');
    SendLn('ghostly robes as his lizard mouth opens wide and grotesquely hisses:');
    SendCRLF;
    SendLn(AnsiColor(12)+'"GUARDS!!!!!!!!!"');
    SendCRLF;
    SendLn(AnsiColor(5)+'You quickly turn around with your weapon in hand, ready for a merciless');
    SendLn('attack!');
    SendCRLF;
    SendLn(AnsiColor(12)+'"Secure the rooms in the transport ship and scan the surrounding sector for');
    SendLn('any penetrating HX Forces...  This....this insulting Human, who defaces our');
    SendStr('Hydranian race with the offensive proclamation of ');
    if r_r43.f0=28 then SendStr('a Hydrite skull')
    else SendStr('a Hydrite egg');
    SendLn(', shall die');
    SendLn('a humiliating death!  I shall feed you the bones of the old HX Force regime');
    SendLn('as you lie on the cold floor, drowning in your own...Human...BLOOD!!!!"');
    SendCRLF;
    SendLn(AnsiColor(5)+'The Hydrite Guards salute their leader and run down the bridge hallway');
    SendLn('to fulfill their duties.  Slowly, you take a step backwards from Overkill,');
    SendLn('sensing that his anger will soon lead him to draw his Trignet range weapon.');
    if AnsiTermActive then SendTermCmd('$5');
   end
   else begin
    SendLn(AnsiColor(14)+'The myriad of Hydrites jump on you and wrestle you to the ground.  Although');
    SendLn('you know that you could take out five or six of the Hydrite Guards, their');
    SendLn('numbers would eventually overpower you, and you would have made this long');
    SendLn('and treacherous journey in vain.  You wisely choose to fight another day,');
    SendLn('and hope for a task force to save you from the Hydrite Prison.  Overkill');
    SendLn('sounds off several commands to his faithful guards, and they eagerly comply');
    SendLn('by dragging you to the ship''s cargo dock.  This is the last thing that you');
    SendLn('remember...');
    assign(f_r24,DataPath+prisonfn);
    reset(f_r24);
    Found:=false;
    I:=0;
    repeat
     inc(I);
     seek(f_r24,I);
     read(f_r24,r_r24);
     if length(r_r24.f0)=0 then begin
      r_r24.f0:=player.f0;
      r_r24.f22:=player.f85 shr 1+CurJulianDay;
      Found:=true;
      seek(f_r24,I);
      write(f_r24,r_r24);
      player.f114:=7;
      player.f117:=3;
      SaveMapData('PRISONS.MAP',r_r43.f1);
      CalcHitChance(I+1+1,player.f115,player.f116);
      I:=9;
      WriteGameLog('N','Captured by Overkill in the Transport Ship!');
     end;
    until I=9;
    close(f_r24);
    if not Found then begin
     player.f114:=3;
     player.f117:=1;
     player.f115:=PrisonExitX;
     player.f116:=PrisonExitY;
     SaveMapData(WorldMapFile,3);
    end;
   end;
   PausePrompt;
  end;
 end;
end;
{ PromptShipDoor - Prompt ship door }
procedure PromptShipDoor(var Num:byte; SlotList:Tarray_1_4_of_byte; ItemList:Tarray_0_4_of_boolean);
var fill6:byte;                   { Preserve data segment spacing }
 Ch:char;                         { Input character or menu response }
 fill8:array[1..44] of byte;      { Preserve data segment spacing }
begin
 if player.f122[1]<=0 then exit;
 repeat
  SendCRLF;
  Num:=ReadNumber(AnsiColor(9)+'-<Cargo Dock>  '+AnsiColor(3)+'(doors #1-4, 0 = Leave Ship)  '+AnsiColor(9)+'é ');
  if Num>4 then Num:=0;
  if Num=0 then begin
   SendCRLF;
   SendStr(AnsiColor(15)+'Are you sure you want to leave the transport ship?  é ');
   AskYesNo(Ch,'N');
   if Ch='Y' then begin
    if AnsiTermActive then SendTermCmd('$J');
    player.f117:=1;
    r_r33.f15:=0;
    r_r33.f17:=0;
    r_r33.f19:=0;
    SendCRLF;
    SendLn(AnsiColor(13)+'While sliding down the entrance platform, a laser fired from a Hydrite');
    SendLn('Guard zips across your shoulder and explodes into the ground.  In reflex,');
    SendLn('you cover your head and zig-zag out of range.  Looking over your shouler,');
    SendLn('you see the platform rise up as the transport ship slowly hovers off the');
    SendLn('ground and flies into the dark sky.');
    if AnsiTermActive then SendTermCmd('$N');
    PausePrompt;
   end;
  end
  else if AnsiTermActive then SendTermCmd('$J');
 until (player.f117<>6) or (Num>0);
end;
{ ClearOpponentGear - Clear opponent gear }
procedure ClearOpponentGear;
var I:byte;
begin
 for I:=1 to MaxCarrySlots(player2.f119) do begin
  player2.f149[I]:=0;
  player2.f161[I]:=0;
 end;
end;
end.
