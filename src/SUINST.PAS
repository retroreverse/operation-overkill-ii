{ =========================================================================== }
{  SUINST.PAS                                                                 }
{  Configuration file I/O, validation, and first-time install                 }
{ =========================================================================== }
unit SUINST;
{$S-,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos,OOGLOBAL;
const
 topics:array[1..13] of string[30]=('SPITFIRE     ','GAP          ','GT POWER 16.x','PCBOARD      ','RBBS         ',
  'WILDCAT!     ','WWIV         ','PHOENIX      ','GT POWER 15.x','REMOTEACCESS ','QUICKBBS     ','SEARCHLIGHT  ',
  'NO CHANGE    ');
var
 str1d74:Str80;                   { Used by InitDefaultFiles }
 list1:array[0..31] of Str80;     { List1 }
 list3:array[0..2] of Str80;      { List3 }
 list2:array[0..14] of Str80;     { List2 }
 str2d9a:Str80;                   { Shared by PromptSaveChanges and ReadConfigFile }
 str2dec:Str80;                   { Shared by PromptSaveChanges and ReadConfigFile }
function StripSetupLine(TextStr:Str80):Str80;
procedure PromptSaveChanges(var Flag:boolean);
procedure ReadConfigFile;
procedure CheckDiskSpace;
procedure InitDefaultFiles;
procedure RunFirstInstall(Num:byte);
procedure ParseSetupArgs;
implementation
uses SUMENU,LISTTTT5,SUHELP,SUGLOB,OOLIB,READTTT5,STRNTTT5,WINTTT5,KEYTTT5,FASTTTT5;
procedure ShowBbsTypeInfo(Num:byte); forward;
procedure ValidateConfig; forward;
function ParsePathSpec(var TextStr:string; var NameStr:Str80):boolean; forward;
procedure WriteConfigFile; forward;
{ StripSetupLine - Strip setup line }
function StripSetupLine(TextStr:Str80):Str80;
var Buf:string;
begin
 Buf:=TextStr;
 Buf:=Strip('B',' ',Buf);
 if Buf[1]='|' then Buf:='NOPE'
 else begin
  if pos('|',Buf)>0 then delete(Buf,pos('|',Buf),length(Buf)-pos('|',Buf)+1);
  Buf:=Strip('R',' ',Buf);
  if length(Buf)<1 then Buf:='NOPE';
 end;
 StripSetupLine:=Buf;
end;
{ ShowBbsTypeInfo - Show BBS type info }
procedure ShowBbsTypeInfo(Num:byte);
var Ch:char;                      { Input character or menu response }
begin
 DrawShadowWindow(7,5,75,20,15,1,4);
 GotoXY(1,1);
 case Num of
  1,2: begin
   if Num=1 then writeln('   An excessive number of lines were read in during the initial')
   else writeln('   Not enough lines of data were read in during the initial');
   writeln('   loading of the Configuration File.  This generally implies that');
   writeln('   the configuration was read incorrectly.  In order to correct');
   writeln('   this problem, the default values will be reset.  If you feel ');
   writeln('   that this is not the correct action, please exit OOSETUP and');
   writeln('   make the appropriate corrections to the configuration file.');
   writeln;
   writeln('   If you are upgrading to a new version, you may need to run the');
   writeln('   update program first before running OOSETUP and saving options.');
   writeln('   Please check the Overkill documents and contents for an upgrade');
   writeln('   program if you feel this is the problem.');
   writeln;
   TextColor(143);
   writeln('                 -< Press any key to continue >-');
   Ch:=ReadKey;
   InitSetupMenus;
  end;
 end;
 Window(1,1,80,24);
 DrawShadowBox(9,3,71,5,15,2,1);
 TextColor(15);
 TextBackground(2);
 GotoXY(11,4);
 write('OOSetup has just recovered from a Configuration Read Error.');
 Delay(3000);
end;
{ ValidateConfig - Validate config }
procedure ValidateConfig;
var fill0:byte;                   { Preserve data segment spacing }
 I:byte;
 J:byte;
 K:byte;
 Found:boolean;                   { Indicates a matching entry }
 Buf:Str80;
 Amt:longint;                     { Amount under consideration }
 fill5A:byte;                     { Preserve data segment spacing }
begin
 for I:=1 to 37 do
  case I of
   1,4,7,13: begin
   end;
   2,3: begin
   end;
   4: begin
    Found:=false;
    K:=1;
    while not Found and (K<=13) do begin
     if menus[1].value[4]=Strip('B',' ',topics[K]) then Found:=true;
     K:=K+1;
    end;
    if not Found then begin
     SaveScreen(4);
     DrawShadowBox(9,3,71,7,15,4,2);
     GotoXY(11,4);
     TextBackground(4);
     TextColor(15);
     write('The BBS type read from the configuration was ',menus[1].value[4]);
     GotoXY(11,5);
     write('This is NOT one of the valid selections.  In order to correct');
     GotoXY(11,6);
     write('this, please select one of the following valid BBS types:');
     LTTT.X:=30;
     LTTT.Y:=10;
     LTTT.Lines:=5;
     LTTT.BoxType:=2;
     LTTT.BoxFCol:=15;
     LTTT.BoxBCol:=4;
     LTTT.BacCol:=4;
     LTTT.NorFCol:=15;
     LTTT.HiFCol:=14;
     LTTT.HiBCol:=0;
     LTTT.End_Chars:=[#13,'…'];
     LTTT.AllowEsc:=false;
     Show_List(topics,30,13);
     if L_Pick=13 then menus[1].value[3]:=topics[1]
     else menus[1].value[3]:=topics[L_Pick];
     RestoreScreen(4);
     DisposeScreen(4);
    end;
   end;
   6,7,36,37: begin
    Found:=true;
    case I of
     6: if PathMissing(menus[1].value[6]) then Found:=false;
     7: if PathMissing(menus[1].value[7]) then Found:=false;
     36: if PathMissing(menus[1].value[15]) then Found:=false;
     37: if PathMissing(menus[1].value[16]) then Found:=false;
    end;
    if not Found then begin
     case I of
      6: begin
       msg[1]:='The path to the ANSI Color Bulletin is invalid.';
       menus[1].value[6]:='\BBS\';
      end;
      7: begin
       msg[1]:='The path to the Text Bulletin is invalid.';
       menus[1].value[7]:='\BBS\';
      end;
      36: begin
       msg[1]:='The path to the NEWS.ASC text file is invalid.';
       menus[1].value[15]:='\OOII\';
      end;
      37: begin
       msg[1]:='The path to the BANNED.DAT data file is invalid.';
       menus[1].value[16]:='\OOII\';
      end;
     end;
     msg[2]:=' ';
     msg[3]:='To correct this, the value has been reset to its default';
     msg[4]:='setting and can be changed in System Config.';
     msg[5]:='';
     ShowPopupMsg(msg,'[ INVALID PATH ]');
    end;
   end;
   9: begin
    Buf:=menus[1].value[9];
    if (Buf[1]<>'Y') and (Buf[1]<>'N') then begin
     msg[1]:='The value for MultiNode support is invalid.';
     msg[2]:=' ';
     msg[3]:='To correct this parameter, its value has been reset to the';
     msg[4]:='default value to ensure proper operation.';
     msg[5]:='';
     ShowPopupMsg(msg,'[ INVALID VALUE FOR MULTINODE SUPPORT ]');
     menus[1].value[9]:='NO';
    end;
   end;
   10: begin
    Buf:=menus[1].value[10];
    Found:=false;
    if Buf[1] in ['B','D'] then Found:=true;
    if not Found then begin
     msg[1]:='The value for Video Support is invalid.';
     msg[2]:=' ';
     msg[3]:='To correct this parameter its value has been reset to the';
     msg[4]:='default value to ensure proper operation.';
     msg[5]:='';
     ShowPopupMsg(msg,'[ INVALID VALUE FOR VIDEO MODE ]');
     menus[1].value[10]:='DIRECT';
    end;
   end;
   11: begin
    Buf:=menus[1].value[11];
    Found:=false;
    if Buf[1] in ['F','N'] then Found:=true;
    if not Found then begin
     msg[1]:='The value for Communications Support is invalid.';
     msg[2]:=' ';
     msg[2]:='To correct this parameter, its value has been reset to the';
     msg[3]:='default value to ensure proper operation.';
     msg[4]:='';
     ShowPopupMsg(msg,'[ INVALID VALUE FOR COMM SUPPORT ]');
     menus[1].value[11]:='NORMAL';
    end;
   end;
   14: begin
    Buf:=menus[2].value[2];
    Amt:=1;
    for K:=1 to 5 do if Amt=1 then Amt:=byte(CheckFileExists(DataPath+Buf));
    if Amt=0 then begin
     msg[1]:='An error was found while trying to verify the existance of the map';
     msg[2]:='file: '+DataPath+Buf;
     msg[3]:=' ';
     msg[4]:='For safety, this message has been shown, but the map name  has not';
     msg[5]:='been reset.  Please be aware that the game will not operate if the';
     msg[6]:='map file is missing.';
     msg[7]:='';
     ShowPopupMsg(msg,'[ WARNING!! MAP FILE ARE MISSING ]');
     if length(menus[2].value[2])<1 then menus[2].value[2]:='VIDLAND.MAP';
    end;
   end;
   15,16,20,22,24..27,34: begin
    case I of
     15,16: Buf:=menus[2].value[I-12];
     20,22: Buf:=menus[2].value[I-12];
     24..27: Buf:=menus[3].value[I-23];
     34: Buf:=menus[2].value[13];
    end;
    if not CheckIntRange(Buf) then begin
     case I of
      15: msg[1]:='The value for max number of Minutes Per Day';
      16: msg[1]:='The value for max number of Game Plays Per Day';
      20: msg[1]:='The value for min number of Player Kidnapping Level';
      22: msg[1]:='The value for the Oracle Threshold Point';
      24: msg[1]:='The value for number of Bases owned Per Player';
      25: msg[1]:='The value for max number of Game Plays in the Gaming Room';
      26: msg[1]:='The value for # of Turns Until Hungry in the wasteland';
      27: msg[1]:='The value for Starting Total Statistics for new players';
      34: msg[1]:='The value for min Average Player Level for Hydrite Attacks';
     end;
     msg[2]:='is invalid.  In order to correct this, its value has been reset';
     msg[3]:='to the default setting.';
     msg[4]:='';
     ShowPopupMsg(msg,'[ INVALID CONFIGURATION VALUE ]');
     case I of
      15: menus[2].value[3]:='35';
      16: menus[2].value[4]:='3';
      20: menus[2].value[7]:='4';
      22: menus[2].value[9]:='30';
      24: menus[3].value[1]:='10';
      25: menus[3].value[2]:='10';
      26: menus[3].value[3]:='90';
      27: menus[3].value[4]:='60';
      34: menus[2].value[12]:='4';
     end;
    end;
   end;
   18: begin
    Found:=true;
    Buf:=menus[2].value[7];
    if (pos(':',Buf)=0) or (pos(':',Buf)<>3) then Found:=false
    else begin
     delete(Buf,5,length(Buf)-5);
     Buf:=Strip('B',' ',Buf);
     if not CheckDirExists(Buf,4) then Found:=false
     else begin
      Buf:=menus[2].value[7];
      delete(Buf,1,length(Buf)-5);
      Buf:=Strip('B',' ',Buf);
      if pos(':',Buf)<>3 then Found:=false
      else if not CheckDirExists(Buf,4) then Found:=false;
     end;
    end;
    if not Found then begin
     msg[1]:='The value listed for Sysop Chat Hours is invalid.';
     msg[2]:=' ';
     msg[3]:='To correct this parameter, its value has been reset to the';
     msg[4]:='default value to ensure proper operation.';
     msg[5]:='';
     ShowPopupMsg(msg,'[ INVALID SYSOP CHAT HOURS ]');
     menus[2].value[7]:='16:00 - 22:00';
    end;
   end;
   12,17,23,28,35: begin
    case I of
     12: Buf:=menus[1].value[12];
     17: Buf:=menus[2].value[5];
     23: Buf:=menus[2].value[10];
     28: Buf:=menus[3].value[5];
     35: Buf:=menus[2].value[6];
    end;
    if not CheckLongRange(Buf) then begin
     case I of
      12: msg[1]:='The value for Combat Fight Delay is invalid.';
      17: msg[1]:='The value for Minutes Between Plays is invalid.';
      23: msg[1]:='The value for Length of the Frontier Log is invalid.';
      28: msg[1]:='The value for Starting Player Crystals is invalid.';
      35: msg[1]:='The value for Total Minutes per Day is invalid.';
     end;
     msg[2]:=' ';
     msg[2]:='Its value must be between 1 and 1000000.  To correct this, the';
     msg[3]:='field entry has been reset to the default setting.';
     msg[4]:='';
     case I of
      12: ShowPopupMsg(msg,'[ INVALID COMBAT DELAY ]');
      17: ShowPopupMsg(msg,'[ INVALID MINUTES BETWEEN PLAYS ]');
      23: ShowPopupMsg(msg,'[ INVALID LENGTH FOR LOG ]');
      28: ShowPopupMsg(msg,'[ INVALID STARTING CRYSTALS ]');
      35: ShowPopupMsg(msg,'[ INVALID TOTAL MINUTES PER DAY ]');
     end;
     case I of
      12: menus[1].value[12]:='42';
      17: menus[2].value[5]:='240';
      23: menus[2].value[9]:='150';
      28: menus[3].value[5]:='4000';
      35: menus[2].value[6]:='120';
     end;
    end;
   end;
   29: begin
    Found:=false;
    Buf:=UpStr(menus[3].value[6]);
    for J:=8 to 15 do if Buf=UpStr(handnames[J]) then Found:=true;
    if Buf='NIL' then Found:=true;
    if not Found then begin
     msg[1]:='The value for Starting Long Range Weapon is invalid.';
     msg[2]:=' ';
     msg[3]:='To correct this, its value has been reset to the default setting.';
     msg[4]:='';
     ShowPopupMsg(msg,'[ INVALID STARTING LONG RANGE WEAPON ]');
     menus[3].value[6]:='NIL';
    end;
   end;
   30: begin
    Found:=false;
    Buf:=UpStr(menus[3].value[7]);
    for J:=1 to 7 do if Buf=UpStr(handnames[J]) then Found:=true;
    if Buf='NIL' then Found:=true;
    if not Found then begin
     msg[1]:='The value for Starting Hand-To-Hand Weapon is invalid.';
     msg[2]:=' ';
     msg[3]:='Its value has been reset to the default starting value.';
     msg[4]:='';
     ShowPopupMsg(msg,'[ INVALID STARTING HAND TO HAND WEAPON ]');
     menus[3].value[7]:='NIL';
    end;
   end;
   31: begin
    Found:=false;
    Buf:=UpStr(menus[3].value[8]);
    for J:=0 to 4 do if Buf=UpStr(armournames[J]) then Found:=true;
    if Buf='NIL' then Found:=true;
    if not Found then begin
     msg[1]:='The value for Starting Armor is invalid.';
     msg[2]:=' ';
     msg[3]:='Its value has been reset to the default starting value.';
     msg[4]:='';
     ShowPopupMsg(msg,'[ INVALID STARTING ARMOR ]');
     menus[3].value[8]:='NIL';
    end;
   end;
  end;
end;
{ ParsePathSpec - Parse path specification }
function ParsePathSpec(var TextStr:string; var NameStr:Str80):boolean;
var Found:boolean;                { Indicates a matching entry }
 I:integer;
 J:integer;
 Ok:boolean;                      { Result of the current operation }
begin
 NameStr:='';
 Found:=false;
 I:=1;
 Ok:=false;
 while (length(TextStr)>I) and not Ok do begin
  if TextStr[I]='|' then begin
   J:=I-1;
   while (J>1) and (TextStr[J]=' ') do J:=J-1;
   J:=J+1;
   NameStr:=copy(TextStr,J,length(TextStr)-J+1);
   delete(TextStr,J,length(TextStr)-J+1);
   Ok:=true;
  end
  else if TextStr[I]<>' ' then Found:=true;
  I:=I+1;
 end;
 if I=1 then NameStr:=TextStr;
 ParsePathSpec:=Found;
end;
{ PromptSaveChanges - Prompt save changes }
procedure PromptSaveChanges(var Flag:boolean);
var TxtFile:text;                 { Text file handle }
 fout:text;                       { Fout }
 n:byte;
 line:Str80;                      { Line }
 Buf:Str80;
 BinFile:file;                    { Bin file handle }
 TmpStr:Str80;
begin
 Flag:=false;
 RTTT.FCol:=14;
 RTTT.BCol:=1;
 RTTT.BoxFCol:=15;
 RTTT.BoxBCol:=1;
 RTTT.PFcol:=14;
 RTTT.PBCol:=1;
 Read_YN(21,18,' Do you want to save any changes?  ',2,Flag);
 RestoreScreen(2);
 if not Flag then begin
  msg[1]:='Since the configuration was not saved, any changes will be discarded.';
  msg[2]:='';
  ShowPopupMsg(msg,'[ CONFIGURATION NOT SAVED ]');
  DataPath:=str2d9a;
  TextFilePath:=str2dec;
 end;
 if not Flag then exit;
 assign(TxtFile,ConfigFileName);
 reset(TxtFile);
 assign(fout,'NEWFILE.DAT');
 rewrite(fout);
 n:=1;
 while not eof(TxtFile) do begin
  readln(TxtFile,line);
  if ParsePathSpec(line,Buf) then begin
   case n of
    1..12: writeln(fout,menus[1].value[n],Buf);
    13..17: writeln(fout,menus[2].value[n-12],Buf);
    18: begin
     TmpStr:=copy(menus[2].value[7],1,5);
     writeln(fout,TmpStr,Buf);
    end;
    19: begin
     TmpStr:=copy(menus[2].value[7],pos('-',menus[2].value[7])+1+1,5);
     writeln(fout,TmpStr,Buf);
    end;
    20..23: writeln(fout,menus[2].value[n-12],Buf);
    24..31: writeln(fout,menus[3].value[n-23],Buf);
    32..33: writeln(fout,menus[1].value[n-19],Buf);
    34: writeln(fout,menus[2].value[13],Buf);
    35: writeln(fout,menus[2].value[6],Buf);
    36: writeln(fout,menus[1].value[n-21],Buf);
    37: writeln(fout,menus[1].value[16],Buf);
   end;
   inc(n);
  end
  else writeln(fout,Buf);
 end;
 close(TxtFile);
 close(fout);
 assign(BinFile,ConfigFileName);
 reset(BinFile,128);
 close(BinFile);
 erase(BinFile);
 assign(BinFile,'NEWFILE.DAT');
 rename(fout,ConfigFileName);
end;
{ WriteConfigFile - Write config file }
procedure WriteConfigFile;
var Buf:string;
 I:byte;
begin
 if (ConfigFileName[1]='\') or (ConfigFileName[2]=':') then begin
  Buf:=ConfigFileName;
  I:=length(Buf)+1;
  repeat
   dec(I);
   if Buf[I]<>'\' then delete(Buf,I,1);
  until (Buf[I]='\') or (I=1);
 end
 else begin
  {$I-}getdir(0,Buf){$I+};
  Buf:=Buf+'\';
  delete(Buf,1,2);
 end;
 DrawShadowBox(9,3,71,5,0,4,1);
 TextColor(0);
 TextBackground(4);
 GotoXY(11,4);
 write('Creating Config File: ');
 TextColor(14);
 if ((ConfigFileName[1]='\') or (ConfigFileName[2]=':')) and (ConfigFileName[length(ConfigFileName)]='\') then
  ConfigFileName:=ConfigFileName+'OOCONFIG.DAT';
 write(ConfigFileName);
 assign(WorkTextFile,ConfigFileName);
 rewrite(WorkTextFile);
 writeln(WorkTextFile,'BBS','              | Name of the BBS System |');
 writeln(WorkTextFile,'NONE','             | OOII Registration Code |');
 writeln(WorkTextFile,'NONE','             | Obsolete Reg Code |');
 writeln(WorkTextFile,'REMOTEACCESS','     | BBS System |');
 writeln(WorkTextFile,'\BBS\','            | Path to BBS Data Files |');
 writeln(WorkTextFile,Buf,'       | Path to TOP10/FRONTIER Ansi Bulletins |');
 writeln(WorkTextFile,Buf,'       | Path to TOP10/FRONTIER Ascii Bulletins |');
 writeln(WorkTextFile,'NONE','             | Pause String for Bulletins |');
 writeln(WorkTextFile,'NO','               | Multi-Node? |');
 writeln(WorkTextFile,'DIRECT','           | Video mode BIOS/DIRECT |');
 writeln(WorkTextFile,'NORMAL','           | Comm Support FOSSIL/NORMAL |');
 writeln(WorkTextFile,'42','               | Fight Delay |');
 writeln(WorkTextFile,'ZZEXLIA','          | Complex Name |');
 writeln(WorkTextFile,'VIDLAND.MAP','      | Map Files |');
 writeln(WorkTextFile,'35','               | Minutes per Play |');
 writeln(WorkTextFile,'3','                | Game Plays per Day |');
 writeln(WorkTextFile,'240','              | Minutes Between Plays |');
 writeln(WorkTextFile,'16:00            | Starting Chat Hour |');
 writeln(WorkTextFile,'22:00            | Ending Chat Hour |');
 writeln(WorkTextFile,'4','                | Player Level for Hydrite Kidnapping |');
 writeln(WorkTextFile,'21','               | Days Until Inactive Player Deleted |');
 writeln(WorkTextFile,'30','               | Oracle Threshold Point |');
 writeln(WorkTextFile,'150','              | Frontier Log Length |');
 writeln(WorkTextFile,'10','               | Bases per Player |');
 writeln(WorkTextFile,'10','               | Game Plays in Gaming Room |');
 writeln(WorkTextFile,'90','               | Hunger Moves |');
 writeln(WorkTextFile,'60','               | Total Stats New Players |');
 writeln(WorkTextFile,'4000','             | Crystals for New Players |');
 writeln(WorkTextFile,'NIL','              | LR Weapon for New Players |');
 writeln(WorkTextFile,'NIL','              | HTH Weapon for New Players |');
 writeln(WorkTextFile,'NIL','              | Armor for New Players |');
 writeln(WorkTextFile,Buf,'           | Path to Game''s Data Files |');
 writeln(WorkTextFile,Buf,'           | Path to Game''s Text Files |');
 writeln(WorkTextFile,'4','                | Minimum Average Player Level |');
 writeln(WorkTextFile,'120','              | Total Minutes per Day |');
 writeln(WorkTextFile,Buf,'           | Path to Game''s NEWS.ASC Text File |');
 writeln(WorkTextFile,Buf,'           | Path to Game''s BANNED.DAT Data File |');
 close(WorkTextFile);
 Delay(4500);
end;
{ ReadConfigFile - Read config file }
procedure ReadConfigFile;
var I:byte;
 Buf:Str80;
 Found:boolean;                   { Indicates a matching entry }
 fill53:byte;                     { Preserve data segment spacing }
 fill54:array[1..128] of byte;    { Preserve data segment spacing }
 fillD4:byte;                     { Preserve data segment spacing }
begin
 DrawShadowBox(9,7,71,9,15,2,1);
 GotoXY(11,8);
 WriteCenter(8,15,2,'Reading Config File: '+ConfigFileName);
 assign(WorkTextFile,ConfigFileName);
 reset(WorkTextFile);
 I:=0;
 while not eof(WorkTextFile) do begin
  inc(I);
  Found:=false;
  while not eof(WorkTextFile) and not Found do begin
   readln(WorkTextFile,Buf);
   Buf:=StripSetupLine(Buf);
   if Buf<>'NOPE' then Found:=true;
  end;
  if I<=37 then begin
   Buf:=UpStr(Buf);
   case I of
    1..12: menus[1].value[I]:=Buf;
    13..17: menus[2].value[I-12]:=Buf;
    18,19: begin
     if I=18 then menus[2].value[7]:=Buf
     else menus[2].value[7]:=menus[2].value[7]+' - '+Buf;
    end;
    20..23: menus[2].value[I-12]:=Buf;
    24..31: menus[3].value[I-23]:=Buf;
    32..33: menus[1].value[I-19]:=Buf;
    34: menus[2].value[13]:=Buf;
    35: menus[2].value[6]:=Buf;
    36: menus[1].value[15]:=Buf;
    37: menus[1].value[16]:=Buf;
   end;
  end;
 end;
 close(WorkTextFile);
 DataPath:=menus[1].value[13];
 TextFilePath:=menus[1].value[14];
 NewsPath:=menus[1].value[15];
 BanListPath:=menus[1].value[16];
 str2d9a:=DataPath;
 str2dec:=TextFilePath;
 Delay(1200);
 if I>37 then ShowBbsTypeInfo(1)
 else if I<37 then ShowBbsTypeInfo(2)
 else ValidateConfig;
 str5fbc:=menus[3].value[4];
 str600e:=menus[3].value[5];
 str6060:=menus[3].value[6];
 str60b2:=menus[3].value[7];
 str6104:=menus[3].value[8];
end;
{ CheckDiskSpace - Check disk space }
procedure CheckDiskSpace;
var Amt:longint;                  { Amount under consideration }
 Ch:char;                         { Input character or menu response }
begin
 Amt:=DiskFree(0);
 if Amt<47015 then begin
  DrawShadowBox(7,9,75,17,15,4,2);
  GotoXY(11,10);
  TextColor(15);
  TextBackground(4);
  write(' OOSetup has determined that there is not enough disk space ');
  GotoXY(11,11);
  write(' currently available to create the data files for Operation:');
  GotoXY(11,12);
  write(' Overkill.  In order to create the data files you will need');
  GotoXY(11,13);
  write(' to free up another ',47015-Amt,' bytes of available disk space');
  GotoXY(11,14);
  write(' or a total of ',47015,' bytes free.  OOSetup is exiting now');
  GotoXY(11,15);
  write(' to allow you to perform this action before continuing.');
  GotoXY(30,17);
  write('-( Press any key to exit OOSETUP )-');
  Ch:=GetKey;
  Reset_StartUp_Mode;
  halt;
 end;
end;
{ InitDefaultFiles - Initialize default files }
procedure InitDefaultFiles;
begin
 {$I-}getdir(0,str1d74){$I+};
 str1d74:=str1d74+'\';
 delete(str1d74,1,2);
 list1[0]:=str1d74+'OOII.EXE';
 list1[1]:=str1d74+'OOII.OVR';
 list1[2]:=str1d74+'MAINTOO.EXE';
 list1[3]:=str1d74+'OOINFO.EXE';
 list1[4]:=DataPath+monstersfn;
 list1[5]:=str1d74+'DESC.DAT';
 list1[6]:=str1d74+'BADNAME.DAT';
 list1[7]:=str1d74+quotesfn;
 list1[8]:=TextFilePath+'LOGON.ANS';
 list1[9]:=TextFilePath+'LOGON.ASC';
 list1[10]:=TextFilePath+'DEATH.ASC';
 list1[11]:=TextFilePath+'DISEASES.ASC';
 list1[12]:=TextFilePath+'INVNTORY.ASC';
 list1[13]:=TextFilePath+'CMENUS.ANS';
 list1[14]:=TextFilePath+'CMENUS.ASC';
 list1[15]:=TextFilePath+'BMENUS.ANS';
 list1[16]:=TextFilePath+'BMENUS.ASC';
 list1[17]:=TextFilePath+'USERDOCS.ASC';
 list1[18]:=TextFilePath+'ASSIST.ASC';
 list1[19]:=TextFilePath+'COMBAT.ASC';
 list1[20]:=DataPath+'PRISONS.MAP';
 list1[21]:=DataPath+'AFBS.MAP';
 list1[22]:=TextFilePath+'BASE.ANS';
 list1[23]:=TextFilePath+'BASE.ASC';
 list1[24]:=TextFilePath+'WASTELND.ANS';
 list1[25]:=TextFilePath+'COMPLEX.ASC';
 list1[26]:=TextFilePath+'COMPLEX.ANS';
 list1[27]:=TextFilePath+'SCENARIO.ASC';
 list1[28]:=TextFilePath+'WASTELND.ASC';
 list1[29]:=TextFilePath+'CHARINFO.ASC';
 list1[30]:=TextFilePath+'CHARINFO.ANS';
 list1[31]:=TextFilePath+'SCENARIO.ANS';
 list3[0]:=BanListPath+'BANNED.DAT';
 list3[1]:=TextFilePath+'TWONODES.ASC';
 list3[2]:=NewsPath+'NEWS.ASC';
 list2[0]:=DataPath+bankfn;
 list2[1]:=DataPath+basesfn;
 list2[2]:=DataPath+emailfn;
 list2[3]:=DataPath+frontierfn;
 list2[4]:=DataPath+informfn;
 list2[5]:=DataPath+itemsfn;
 list2[6]:=DataPath+messagesfn;
 list2[7]:=DataPath+nukemfn;
 list2[8]:=DataPath+overkillfn;
 list2[9]:=DataPath+prisonfn;
 list2[10]:=DataPath+squadronfn;
 list2[11]:=DataPath+userfn;
 list2[12]:=DataPath+controlfn;
 list2[13]:=DataPath+shipfn;
 list2[14]:=DataPath+famefn;
end;
{ RunFirstInstall - Run first install }
procedure RunFirstInstall(Num:byte);
var list1on:array[0..31] of boolean; { List1on }
 list3on:array[0..2] of boolean;  { List3on }
 list2on:array[0..14] of boolean; { List2on }
 n:byte;
 I:byte;
 J:byte;
 K:byte;
 Ch:char;                         { Input character or menu response }
 Found:boolean;                   { Indicates a matching entry }
 Ok:boolean;                      { Result of the current operation }
 Done:boolean;                    { Loop termination flag }
 Idx:byte;                        { Selected entry number }
begin
 InitDefaultFiles;
 if Num=1 then begin
  DrawShadowBox(9,11,71,13,15,2,1);
  TextBackground(2);
 end
 else begin
  DrawShadowBox(9,11,71,13,15,4,1);
  TextBackground(4);
 end;
 GotoXY(11,12);
 TextColor(15);
 write('Checking System Configuration and Verifying Game Files...');
 Delay(1000);
 for n:=0 to 31 do list1on[n]:=CheckFileExists(list1[n]);
 for n:=0 to 2 do list3on[n]:=CheckFileExists(list3[n]);
 for n:=0 to 14 do list2on[n]:=CheckFileExists(list2[n]);
 Found:=true;
 SetupAborted:=true;
 for n:=0 to 31 do if not list1on[n] then Found:=false;
 for n:=0 to 2 do if not list3on[n] then Found:=false;
 for n:=0 to 13 do if list2on[n] then SetupAborted:=false;
 if Num=1 then
  if SetupAborted then menus[2].value[12]:='First Install'
  else menus[2].value[12]:='In Progress';
 Ok:=false;
 TextBackground(1);
 TextColor(15);
 if not Found then begin
  DrawShadowBox(1,1,79,19,15,1,1);
  K:=0;
  I:=3;
  J:=3;
  GotoXY(I,J);
  ExitSetupFlag:=false;
  Idx:=1;
  n:=0;
  while not ExitSetupFlag do begin
   Done:=false;
   case Idx of
    1: if not list1on[n] then Done:=true;
    2: if not list3on[n] then Done:=true;
   end;
   if Done then begin
    if Idx=1 then TextColor(12)
    else TextColor(14);
    if Idx=1 then Ok:=true;
    case Idx of
     1: write(PadStr(list1[n],false,38));
     2: write(PadStr(list3[n],false,38));
    end;
    inc(K);
    if not odd(K) then begin
     inc(J);
     GotoXY(I,J);
     K:=0;
    end;
   end;
   inc(n);
   if (Idx=1) and (n>31) then begin
    Idx:=2;
    n:=0;
   end;
   if (Idx=2) and (n>2) then ExitSetupFlag:=true;
  end;
  WriteCenter(19,15,1,'( Press any key to continue )');
  DrawShadowBox(6,20,75,24,15,4,1);
  GotoXY(8,21);
  TextColor(15);
  TextBackground(4);
  write('  The files listed in');
  TextColor(12);
  write(' RED ');
  TextColor(15);
  write('are mandatory for proper execution of');
  GotoXY(8,22);
  write('  Operation: Overkill.  Any file listed in ');
  TextColor(14);
  write('YELLOW ');
  TextColor(15);
  write('is optional');
  GotoXY(8,23);
  write('  for setup, but highly recommended.');
  Ch:=ReadKey;
  if Ok and (Num=1) then begin
   DrawShadowBox(6,20,75,24,0,7,1);
   GotoXY(8,21);
   TextColor(0);
   TextBackground(7);
   write(' Since there are mandatory files missing for installation, please');
   GotoXY(8,22);
   write(' print this screen or write down these files to exit and move the');
   GotoXY(8,23);
   write(' files to their correct directories.  OOSETUP will now exit.');
   WriteCenter(24,4,7,'( Press any key to continue )');
   Ch:=ReadKey;
   Reset_StartUp_Mode;
   halt;
  end;
 end
 else if Num=1 then begin
  DrawShadowBox(28,15,50,17,15,4,1);
  GotoXY(30,16);
  TextBackground(4);
  write('OOSetup Initialized');
 end;
 Delay(1500);
end;
{ ParseSetupArgs - Parse setup command-line arguments }
procedure ParseSetupArgs;
begin
 if paramcount>0 then begin
  ConfigFileName:=UpStr(paramstr(1));
  if ((ConfigFileName[1]='\') or (ConfigFileName[2]=':')) and (ConfigFileName[length(ConfigFileName)]='\') then
   ConfigFileName:=ConfigFileName+'OOCONFIG.DAT';
 end
 else ConfigFileName:='OOCONFIG.DAT';
 if not FileExists(ConfigFileName) then WriteConfigFile;
end;
end.
