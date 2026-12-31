{ OOCRT.PAS - CRT services shared by the game and setup programs. }

unit OOCRT;
{ Turbo Pascal 7.0 CRT unit with a 32 bit Delay calibration; see OOCRT.ASM. }
{$S-,I-,R-,B-,V-,G-,F-,A+}
interface
const
 { CRT modes }
 BW40=0; CO40=1; BW80=2; CO80=3; Mono=7; Font8x8=256; C40=CO40; C80=CO80;
 { colours }
 Black=0; Blue=1; Green=2; Cyan=3; Red=4; Magenta=5; Brown=6; LightGray=7;
 DarkGray=8; LightBlue=9; LightGreen=10; LightCyan=11; LightRed=12;
 LightMagenta=13; Yellow=14; White=15; Blink=128;
var
 DelayLo,DelayHi:word;      { delay loops per millisecond }
 CheckBreak:boolean;              { Enable Ctrl-Break checks }
 CheckEOF:boolean;                { Treat Ctrl-Z as end of input }
 DirectVideo:boolean;             { Permit direct video memory writes }
 CheckSnow:boolean;               { Avoid display snow on CGA }
 LastMode:word;                   { Previous text mode }
 TextAttr:byte;                   { Current text color and intensity }
 WindMin:word;                    { Upper left corner of the text window }
 WindMax:word;                    { Lower right corner of the text window }
procedure AssignCrt(var f:text);
function KeyPressed:boolean;
function ReadKey:char;
procedure TextMode(mode:integer);
procedure Window(x1,y1,x2,y2:byte);
procedure GotoXY(x,y:byte);
function WhereX:byte;
function WhereY:byte;
procedure ClrScr;
procedure ClrEol;
procedure InsLine;
procedure DelLine;
procedure TextColor(color:byte);
procedure TextBackground(color:byte);
procedure LowVideo;
procedure HighVideo;
procedure NormVideo;
procedure Delay(ms:word);
procedure Sound(hz:word);
procedure NoSound;
implementation
var
 ScreenMax:word;            { last column and row of the screen }
 NormAttr:byte;                   { Norm attribute }
 ScanCode:char;                   { Scan code }
 BreakFlag:boolean;               { Break indicator }
{$L OOCRT.OBJ}
procedure Initialize; near; external;
procedure AssignCrt(var f:text); external;
function KeyPressed:boolean; external;
function ReadKey:char; external;
procedure TextMode(mode:integer); external;
procedure Window(x1,y1,x2,y2:byte); external;
procedure GotoXY(x,y:byte); external;
function WhereX:byte; external;
function WhereY:byte; external;
procedure ClrScr; external;
procedure ClrEol; external;
procedure InsLine; external;
procedure DelLine; external;
procedure TextColor(color:byte); external;
procedure TextBackground(color:byte); external;
procedure LowVideo; external;
procedure HighVideo; external;
procedure NormVideo; external;
procedure Delay(ms:word); external;
procedure Sound(hz:word); external;
procedure NoSound; external;
{ Handle a break request during console I/O. }
procedure BreakExit; near;
begin
 halt(255);
end;
begin
 Initialize;
 AssignCrt(input);
 reset(input);
 AssignCrt(output);
 rewrite(output);
end.
