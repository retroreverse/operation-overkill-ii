{ =========================================================================== }
{  OOANSI.PAS                                                                 }
{  Local screen ANSI escape sequence emulator                                 }
{ =========================================================================== }
unit OOANSI;
{$S-,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos,OOGLOBAL;
var
 AnsiEscBuf:string;                   { Accumulated ESC [ sequence buffer }
 SavedCurY:integer;                   { Saved cursor row (ESC[s / ESC[u) }
 SavedCurX:integer;                   { Saved cursor column (ESC[s / ESC[u) }
 AnsiFgColor:integer;                 { Current foreground color (0..15) }
 AnsiBgColor:integer;                 { Current background color (0..7) }
 AnsiAttrDirty:boolean;               { True when SGR attributes need applying }
 AnsiBold:boolean;                    { High-intensity foreground flag }
 AnsiBlink:boolean;                   { Blinking attribute flag }
 AnsiReverse:boolean;                 { Reverse-video attribute flag }
 AnsiParam:integer;                   { Last parsed numeric CSI parameter }
 AnsiCol:integer;                     { Target column for cursor positioning }
 AnsiRow:integer;                     { Target row for cursor positioning }
procedure AnsiWriteChar(Key:char);
implementation
{ AnsiWriteChar - Process one character through the local ANSI emulator }
procedure AnsiWriteChar(Key:char);
 { Advance the terminal cursor to the next tab stop. }
 procedure AnsiTab;
 var I:integer;
 begin
  I:=WhereX;
  if I<80 then
   repeat
    inc(I);
   until I mod 8=0;
  if I=80 then I:=1;
  GotoXY(lo(I),WhereY);
  if I=1 then writeln;
 end;
 { Move the terminal cursor back one column. }
 procedure AnsiBackspace;
 var fill0:array[1..2] of byte;   { Preserve data segment spacing }
 begin
  if WhereX>1 then write(#8,' ',#8)
  else if WhereY>1 then begin
   GotoXY(80,WhereY-1);
   write(' ');
   GotoXY(80,WhereY-1);
  end;
 end;
 { Process one character of the terminal output stream. }
 procedure AnsiPutChar(Ch:char);
 var I:integer;
 begin
  if AnsiAttrDirty then begin
   if AnsiBold then AnsiFgColor:=AnsiFgColor or 8;
   if AnsiBlink then AnsiFgColor:=AnsiFgColor or 16;
   if AnsiReverse then begin
    I:=AnsiFgColor;
    AnsiFgColor:=AnsiBgColor;
    AnsiBgColor:=I;
   end;
   AnsiAttrDirty:=false;
  end;
  TextColor(lo(AnsiFgColor));
  TextBackground(lo(AnsiBgColor));
  case Ch of
   #7: begin
   end;
   #8: AnsiBackspace;
   #9: AnsiTab;
   #10: begin
    TextBackground(0);
    write(#10);
   end;
   #11: GotoXY(1,1);
   #12: begin
    TextBackground(0);
    ClrScr;
   end;
   #13: begin
    TextBackground(0);
    write(#13);
   end;
   else
    write(Ch);
  end;
 end;
 { Feed a string through the ANSI character handler. }
 procedure AnsiPutStr(Line:string);
 var I:integer;
 begin
  for I:=1 to length(Line) do AnsiPutChar(Line[I]);
 end;
 { Advance to the next ANSI escape parameter. }
 function AnsiNextParam:integer;
 var Line:string;                 { Current line of text }
  I:integer;
  J:integer;
  Done:boolean;                   { Loop termination flag }
 begin
  Done:=false;
  for I:=3 to length(AnsiEscBuf) do if AnsiEscBuf[I] in ['0'..'9'] then Done:=true;
  if not Done then AnsiNextParam:=-1
  else begin
   Line:='';
   I:=3;
   if AnsiEscBuf[3]=';' then begin
    AnsiNextParam:=0;
    delete(AnsiEscBuf,3,1);
   end
   else begin
    repeat
     Line:=Line+AnsiEscBuf[I];
     I:=I+1;
    until not (AnsiEscBuf[I] in ['0'..'9']) or ((length(Line)>2) or (length(AnsiEscBuf)<I));
    if length(Line)>2 then begin
     AnsiPutStr(AnsiEscBuf+Key);
     AnsiEscBuf:='';
     AnsiNextParam:=-1;
    end
    else begin
     delete(AnsiEscBuf,3,length(Line));
     if AnsiEscBuf[3]=';' then delete(AnsiEscBuf,3,1);
     val(Line,I,J);
     AnsiNextParam:=I;
    end;
   end;
  end;
 end;
begin
 if (Key<>#27) and (length(AnsiEscBuf)=0) then AnsiPutChar(Key)
 else if Key=#27 then begin
  if length(AnsiEscBuf)<>0 then begin
   AnsiPutStr(AnsiEscBuf+#27);
   AnsiEscBuf:='';
  end
  else AnsiEscBuf:=#27;
 end
 else if AnsiEscBuf=#27 then begin
  if Key='[' then AnsiEscBuf:=#27'['
  else begin
   AnsiPutStr(AnsiEscBuf+Key);
   AnsiEscBuf:='';
  end;
 end
 else if (Key='[') and (length(AnsiEscBuf)<>0) then begin
  AnsiPutStr(AnsiEscBuf+'[');
  AnsiEscBuf:='';
 end
 else if not (Key in ['0'..'9',';','A'..'D','H','J','K','f','m','s','u']) then begin
  AnsiPutStr(AnsiEscBuf+Key);
  AnsiEscBuf:='';
 end
 else if Key in ['A'..'D','H','J'..'K','f','m','s','u'] then begin
  case Key of
   'A': begin
    AnsiParam:=AnsiNextParam;
    if AnsiParam=-1 then AnsiParam:=1;
    if WhereY-AnsiParam<1 then GotoXY(WhereX,1)
    else GotoXY(WhereX,WhereY-AnsiParam);
   end;
   'B': begin
    AnsiParam:=AnsiNextParam;
    if AnsiParam=-1 then AnsiParam:=1;
    if WhereY+AnsiParam>25 then GotoXY(WhereX,25)
    else GotoXY(WhereX,WhereY+AnsiParam);
   end;
   'C': begin
    AnsiParam:=AnsiNextParam;
    if AnsiParam=-1 then AnsiParam:=1;
    if WhereX+AnsiParam>80 then GotoXY(80,WhereY)
    else GotoXY(WhereX+AnsiParam,WhereY);
   end;
   'D': begin
    AnsiParam:=AnsiNextParam;
    if AnsiParam=-1 then AnsiParam:=1;
    if WhereX-AnsiParam<1 then GotoXY(1,WhereY)
    else GotoXY(WhereX-AnsiParam,WhereY);
   end;
   'H','f': begin
    AnsiRow:=AnsiNextParam-1;
    AnsiCol:=AnsiNextParam;
    if AnsiRow<1 then AnsiRow:=1;
    if AnsiCol<1 then AnsiCol:=1;
    if (AnsiCol>80) or ((AnsiCol<1) or ((AnsiRow>25) or (AnsiRow<1))) then begin
     AnsiEscBuf:='';
     exit;
    end;
    GotoXY(lo(AnsiCol),lo(AnsiRow));
   end;
   'J': begin
    AnsiParam:=AnsiNextParam;
    if AnsiParam=2 then begin
     TextBackground(0);
     ClrScr;
    end;
    if AnsiParam=0 then begin
     AnsiCol:=WhereX;
     AnsiRow:=WhereY;
     Window(1,lo(AnsiRow),80,25);
     TextBackground(0);
     ClrScr;
     Window(1,1,80,25);
     GotoXY(lo(AnsiCol),lo(AnsiRow));
    end;
    if AnsiParam=1 then begin
     AnsiCol:=WhereX;
     AnsiRow:=WhereY;
     Window(1,1,80,WhereY);
     TextBackground(0);
     ClrScr;
     Window(1,1,80,25);
     GotoXY(lo(AnsiCol),lo(AnsiRow));
    end;
   end;
   'K': begin
    TextBackground(0);
    ClrEol;
   end;
   'm': begin
    if AnsiEscBuf=#27'[' then begin
     AnsiFgColor:=7;
     AnsiBgColor:=0;
     AnsiBold:=false;
     AnsiBlink:=false;
     AnsiReverse:=false;
    end;
    repeat
     AnsiParam:=AnsiNextParam;
     case AnsiParam of
      -1: begin
      end;
      0: begin
       AnsiFgColor:=7;
       AnsiBgColor:=0;
       AnsiBold:=false;
       AnsiReverse:=false;
       AnsiBlink:=false;
      end;
      1: AnsiBold:=true;
      5: AnsiBlink:=true;
      7: AnsiReverse:=true;
      30: AnsiFgColor:=0;
      31: AnsiFgColor:=4;
      32: AnsiFgColor:=2;
      33: AnsiFgColor:=6;
      34: AnsiFgColor:=1;
      35: AnsiFgColor:=5;
      36: AnsiFgColor:=3;
      37: AnsiFgColor:=7;
      40: AnsiBgColor:=0;
      41: AnsiBgColor:=4;
      42: AnsiBgColor:=2;
      43: AnsiBgColor:=6;
      44: AnsiBgColor:=1;
      45: AnsiBgColor:=5;
      46: AnsiBgColor:=3;
      47: AnsiBgColor:=7;
     end;
     if ((AnsiParam>=30) and (AnsiParam<=47)) or ((AnsiParam=1) or ((AnsiParam=5) or (AnsiParam=7))) then
      AnsiAttrDirty:=true;
    until AnsiParam=-1;
   end;
   's': begin
    SavedCurY:=WhereY;
    SavedCurX:=WhereX;
   end;
   'u': begin
    if SavedCurY>-1 then GotoXY(lo(SavedCurX),lo(SavedCurY));
    SavedCurY:=-1;
    SavedCurX:=-1;
   end;
  end;
  AnsiEscBuf:='';
 end
 else begin
  if Key in ['0'..'9',';'] then AnsiEscBuf:=AnsiEscBuf+Key;
  if length(AnsiEscBuf)>50 then begin
   AnsiPutStr(AnsiEscBuf);
   AnsiEscBuf:='';
   exit;
  end;
 end;
end;
begin
 AnsiEscBuf:='';
 SavedCurY:=-1;
 SavedCurX:=-1;
 AnsiFgColor:=7;
 AnsiBgColor:=0;
 AnsiAttrDirty:=false;
 AnsiBold:=false;
 AnsiBlink:=false;
 AnsiReverse:=false;
end.
