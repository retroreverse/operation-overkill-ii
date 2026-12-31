; CRT primitives for OOCRT.PAS.
; This is the Turbo Pascal 7.0 CRT unit with a 32 bit Delay calibration, which avoids
; run-time error 200 on fast processors and masks the other interrupts while it counts.

DATA    SEGMENT WORD PUBLIC
        EXTRN   DelayLo:WORD,DelayHi:WORD
        EXTRN   CheckBreak:BYTE,CheckEOF:BYTE,DirectVideo:BYTE,CheckSnow:BYTE
        EXTRN   LastMode:WORD,TextAttr:BYTE,WindMin:WORD,WindMax:WORD
        EXTRN   ScreenMax:WORD,NormAttr:BYTE,ScanCode:BYTE,BreakFlag:BYTE
        EXTRN   Seg0040:WORD,SegB000:WORD,SegB800:WORD
DATA    ENDS

CODE    SEGMENT BYTE PUBLIC
        ASSUME  CS:CODE,DS:DATA
        EXTRN   BreakExit:NEAR
        PUBLIC  Initialize,TextMode,Window,ClrScr,ClrEol,InsLine,DelLine
        PUBLIC  GotoXY,WhereX,WhereY,TextColor,TextBackground,LowVideo
        PUBLIC  HighVideo,NormVideo,Delay,Sound,NoSound,KeyPressed,ReadKey
        PUBLIC  AssignCrt

; read the video state, calibrate Delay and hook Ctrl-Break
Initialize PROC NEAR
        mov     ah,0Fh
        call    VideoInt
        cmp     al,7
        je      Initialize1
        cmp     al,3
        jbe     Initialize1
        mov     ax,3
        call    CrtSetup
Initialize1:
        call    WindowSetup
        mov     ah,8
        xor     bh,bh
        call    VideoInt
        mov     al,ah
        and     al,7Fh
        mov     NormAttr,al
        mov     TextAttr,al
        xor     ax,ax
        mov     CheckEOF,al
        mov     ScanCode,al
        mov     BreakFlag,al
        inc     ax
        mov     CheckBreak,al
        mov     es,Seg0040
        mov     di,6Ch
; mask everything but the timer while calibrating
        in      al,21h
        push    ax
        mov     al,0FEh
        out     21h,al
        mov     bl,es:[di]
Initialize2:
        cmp     bl,es:[di]
        je      Initialize2
        mov     bl,es:[di]
        mov     ax,0FFE4h
        cwd
        call    DelayLoop
        not     ax
        not     dx
; dx:ax = ticks*1193/65536: loops per millisecond as a 32 bit count,
; so a fast processor does not overflow the original division by 55
        xchg    dx,cx
        mov     bx,4A9h
        mul     bx
        xchg    cx,dx
        xchg    dx,ax
        mul     bx
        add     ax,cx
        adc     dx,0
        mov     DelayLo,ax
        mov     DelayHi,dx
        pop     ax
        out     21h,al
        push    ds
        push    cs
        pop     ds
        mov     dx,OFFSET Int1BHandler
        mov     ax,251Bh
        int     21h
        pop     ds
        ret
Initialize ENDP

; select a text mode; al = mode, ah = 1 for the 8x8 font
CrtSetup PROC NEAR
        mov     es,Seg0040
        and     byte ptr es:[87h],0FEh
        cmp     al,7
        je      CrtSetup1
        cmp     al,4
        jb      CrtSetup1
        mov     al,3
CrtSetup1:
        push    ax
        mov     ah,0
        call    VideoInt
        pop     ax
        or      ah,ah
        je      CrtSetup2
        mov     ax,1112h
        mov     bl,0
        call    VideoInt
        mov     ax,1130h
        mov     bh,0
        mov     dl,0
        call    VideoInt
        cmp     dl,2Ah
        jne     CrtSetup2
        or      byte ptr es:[87h],1
        mov     ax,100h
        mov     cx,600h
        call    VideoInt
        mov     ah,12h
        mov     bl,20h
        call    VideoInt
CrtSetup2:
        ret
CrtSetup ENDP

; set up the window variables for the current mode
WindowSetup PROC NEAR
        mov     ah,0Fh
        call    VideoInt
        push    ax
        mov     ax,1130h
        mov     bh,0
        mov     dl,0
        call    VideoInt
        pop     ax
        mov     cl,0
        or      dl,dl
        jne     WindowSetup1
        mov     dl,18h
        cmp     al,3
        ja      WindowSetup1
        mov     cl,1
WindowSetup1:
        mov     dh,dl
        mov     dl,ah
        dec     dl
        mov     ah,0
        cmp     dh,18h
        jbe     WindowSetup2
        mov     ah,1
WindowSetup2:
        mov     LastMode,ax
        mov     ScreenMax,dx
        mov     CheckSnow,cl
        mov     DirectVideo,1
        xor     ax,ax
        mov     WindMin,ax
        mov     WindMax,dx
        ret
WindowSetup ENDP

; Ctrl-Break interrupt: only note the break
Int1BHandler PROC FAR
        push    ax
        push    ds
        mov     ax,SEG DATA
        mov     ds,ax
        cmp     CheckBreak,0
        je      Int1BHandler1
        mov     BreakFlag,1
Int1BHandler1:
        pop     ds
        pop     ax
        iret
Int1BHandler ENDP

; terminate when a break was noted
BreakCheck PROC NEAR
        cmp     BreakFlag,0
        jne     BreakCheck1
        ret
BreakCheck1:
        mov     BreakFlag,0
BreakCheck2:
        mov     ah,1
        int     16h
        je      BreakCheck3
        mov     ah,0
        int     16h
        jmp     BreakCheck2
BreakCheck3:
        mov     al,5Eh
        call    PutChar
        mov     al,43h
        call    PutChar
        call    CrLf
        jmp     BreakExit
BreakCheck ENDP

; procedure TextMode(mode:integer);
TextMode PROC FAR
        mov     bx,sp
        mov     ax,ss:[bx+4]
        call    CrtSetup
        call    WindowSetup
        mov     al,NormAttr
        mov     TextAttr,al
        ret     2
TextMode ENDP

; procedure Window(x1,y1,x2,y2:byte);
Window PROC FAR
        mov     bx,sp
        mov     dl,ss:[bx+0Ah]
        mov     dh,ss:[bx+8]
        mov     cl,ss:[bx+6]
        mov     ch,ss:[bx+4]
        cmp     dl,cl
        ja      Window1
        cmp     dh,ch
        ja      Window1
        dec     dl
        js      Window1
        dec     dh
        js      Window1
        dec     cl
        cmp     cl,byte ptr ScreenMax
        ja      Window1
        dec     ch
        cmp     ch,byte ptr ScreenMax+1
        ja      Window1
        mov     WindMin,dx
        mov     WindMax,cx
        call    SetCursor
Window1:
        ret     8
Window ENDP

; procedure ClrScr;
ClrScr PROC FAR
        mov     ax,600h
        mov     bh,TextAttr
        mov     cx,WindMin
        mov     dx,WindMax
        call    VideoInt
        mov     dx,WindMin
        call    SetCursor
        ret
ClrScr ENDP

; procedure ClrEol;
ClrEol PROC FAR
        call    GetCursor
        mov     ax,600h
        mov     bh,TextAttr
        mov     cx,dx
        mov     dl,byte ptr WindMax
        call    VideoInt
        ret
ClrEol ENDP

; procedure InsLine;
InsLine PROC FAR
        mov     ax,701h
        jmp     short DelLine1
InsLine ENDP

; procedure DelLine;
DelLine PROC FAR
        mov     ax,601h
DelLine1:
        push    ax
        call    GetCursor
        pop     ax
        mov     bh,TextAttr
        mov     cl,byte ptr WindMin
        mov     ch,dh
        mov     dx,WindMax
        cmp     ch,dh
        jne     DelLine2
        xor     al,al
DelLine2:
        call    VideoInt
        ret
DelLine ENDP

; procedure GotoXY(x,y:byte);
GotoXY PROC FAR
        mov     bx,sp
        mov     dl,ss:[bx+6]
        mov     dh,ss:[bx+4]
        dec     dl
        add     dl,byte ptr WindMin
        jb      GotoXY1
        cmp     dl,byte ptr WindMax
        ja      GotoXY1
        dec     dh
        add     dh,byte ptr WindMin+1
        jb      GotoXY1
        cmp     dh,byte ptr WindMax+1
        ja      GotoXY1
        call    SetCursor
GotoXY1:
        ret     4
GotoXY ENDP

; function WhereX:byte;
WhereX PROC FAR
        call    GetCursor
        mov     al,dl
        sub     al,byte ptr WindMin
        inc     al
        ret
WhereX ENDP

; function WhereY:byte;
WhereY PROC FAR
        call    GetCursor
        mov     al,dh
        sub     al,byte ptr WindMin+1
        inc     al
        ret
WhereY ENDP

; procedure TextColor(color:byte);
TextColor PROC FAR
        mov     bx,sp
        mov     al,ss:[bx+4]
        test    al,0F0h
        je      TextColor1
        and     al,0Fh
        or      al,80h
TextColor1:
        and     TextAttr,70h
        or      TextAttr,al
        ret     2
TextColor ENDP

; procedure TextBackground(color:byte);
TextBackground PROC FAR
        mov     bx,sp
        mov     al,ss:[bx+4]
        and     al,7
        mov     cl,4
        shl     al,cl
        and     TextAttr,8Fh
        or      TextAttr,al
        ret     2
TextBackground ENDP

; procedure LowVideo;
LowVideo PROC FAR
        and     TextAttr,0F7h
        ret
LowVideo ENDP

; procedure HighVideo;
HighVideo PROC FAR
        or      TextAttr,8
        ret
HighVideo ENDP

; procedure NormVideo;
NormVideo PROC FAR
        mov     al,NormAttr
        mov     TextAttr,al
        ret
NormVideo ENDP

; procedure Delay(ms:word);
Delay PROC FAR
        mov     bx,sp
        mov     cx,ss:[bx+4]
        jcxz    Delay2
        mov     es,Seg0040
        xor     di,di
        mov     bl,es:[di]
Delay1:
        mov     ax,DelayLo
        mov     dx,DelayHi
        call    DelayLoop
        loop    Delay1
Delay2:
        ret     2
Delay ENDP

; spin dx:ax times or until the timer tick at es:di leaves bl
DelayLoop PROC NEAR
        sub     ax,1
        sbb     dx,0
        jb      DelayLoop1
        cmp     bl,es:[di]
        je      DelayLoop
DelayLoop1:
        ret
DelayLoop ENDP

; procedure Sound(hz:word);
Sound PROC FAR
        mov     bx,sp
        mov     bx,ss:[bx+4]
        mov     ax,34DDh
        mov     dx,12h
        cmp     dx,bx
        jae     Sound2
        div     bx
        mov     bx,ax
        in      al,61h
        test    al,3
        jne     Sound1
        or      al,3
        out     61h,al
        mov     al,0B6h
        out     43h,al
Sound1:
        mov     al,bl
        out     42h,al
        mov     al,bh
        out     42h,al
Sound2:
        ret     2
Sound ENDP

; procedure NoSound;
NoSound PROC FAR
        in      al,61h
        and     al,0FCh
        out     61h,al
        ret
NoSound ENDP

; function KeyPressed:boolean;
KeyPressed PROC FAR
        cmp     ScanCode,0
        jne     KeyPressed1
        mov     ah,1
        int     16h
        mov     al,0
        je      KeyPressed2
KeyPressed1:
        mov     al,1
KeyPressed2:
        ret
KeyPressed ENDP

; function ReadKey:char;
ReadKey PROC FAR
        mov     al,ScanCode
        mov     ScanCode,0
        or      al,al
        jne     ReadKey1
        xor     ah,ah
        int     16h
        or      al,al
        jne     ReadKey1
        mov     ScanCode,ah
        or      ah,ah
        jne     ReadKey1
        mov     al,3
ReadKey1:
        call    BreakCheck
        ret
ReadKey ENDP

; procedure AssignCrt(var f:text);
AssignCrt PROC FAR
        mov     bx,sp
        push    ds
        lds     di,ss:[bx+4]
        mov     word ptr [di+2],0D7B0h
        mov     word ptr [di+4],80h
        lea     ax,[di+80h]
        mov     [di+0Ch],ax
        mov     [di+0Eh],ds
        mov     word ptr [di+10h],OFFSET CrtOpen
        mov     [di+12h],cs
        mov     byte ptr [di+30h],0
        pop     ds
        ret     4
AssignCrt ENDP

; text device: open
CrtOpen PROC FAR
        mov     bx,sp
        push    ds
        lds     di,ss:[bx+4]
        mov     ax,OFFSET CrtRead
        mov     bx,OFFSET CrtReturn
        mov     cx,bx
        cmp     word ptr [di+2],0D7B1h
        je      CrtOpen1
        mov     word ptr [di+2],0D7B2h
        mov     ax,OFFSET CrtWrite
        mov     bx,ax
CrtOpen1:
        mov     [di+14h],ax
        mov     [di+16h],cs
        mov     [di+18h],bx
        mov     [di+1Ah],cs
        mov     [di+1Ch],cx
        mov     [di+1Eh],cs
        xor     ax,ax
        pop     ds
        ret     4
CrtOpen ENDP

; text device: read a line with editing
CrtRead PROC FAR
        push    bp
        mov     bp,sp
        les     di,[bp+6]
        mov     dx,es:[di+4]
        dec     dx
        dec     dx
        mov     si,es:[di+8]
        les     di,es:[di+0Ch]
        xor     bx,bx
CrtRead1:
        mov     ScanCode,0
        push    cs
        call    near ptr ReadKey
        mov     cx,1
        cmp     al,8
        je      CrtRead2
        cmp     al,13h
        je      CrtRead2
        cmp     al,4
        je      CrtRead3
        dec     cx
        cmp     al,1Bh
        je      CrtRead2
        cmp     al,1
        je      CrtRead2
        cmp     al,6
        je      CrtRead3
        cmp     al,1Ah
        je      CrtRead4
        cmp     al,0Dh
        je      CrtRead5
        cmp     al,20h
        jb      CrtRead1
        cmp     bx,dx
        je      CrtRead1
        mov     es:[bx+di],al
        inc     bx
        call    PutChar
        cmp     bx,si
        jbe     CrtRead1
        mov     si,bx
        jmp     CrtRead1
CrtRead2:
        or      bx,bx
        je      CrtRead1
        mov     al,8
        call    PutChar
        mov     al,20h
        call    PutChar
        mov     al,8
        call    PutChar
        dec     bx
        loop    CrtRead2
        jmp     CrtRead1
CrtRead3:
        cmp     bx,si
        je      CrtRead1
        mov     al,es:[bx+di]
        cmp     al,20h
        jb      CrtRead1
        call    PutChar
        inc     bx
        loop    CrtRead3
        jmp     CrtRead1
CrtRead4:
        cmp     CheckEOF,0
        je      CrtRead1
        mov     es:[bx+di],al
        inc     bx
        jmp     short CrtRead6
CrtRead5:
        call    CrLf
        mov     word ptr es:[bx+di],0A0Dh
        inc     bx
        inc     bx
CrtRead6:
        les     di,[bp+6]
        xor     ax,ax
        mov     es:[di+8],ax
        mov     es:[di+0Ah],bx
        pop     bp
        ret     4
CrtRead ENDP

; text device: write
CrtWrite PROC FAR
        mov     bx,sp
        les     di,ss:[bx+4]
        mov     cx,es:[di+8]
        sub     es:[di+8],cx
        jcxz    CrtWrite3
        les     di,es:[di+0Ch]
        cmp     DirectVideo,0
        jne     CrtWrite2
CrtWrite1:
        mov     al,es:[di]
        call    PutChar
        inc     di
        loop    CrtWrite1
        jmp     short CrtWrite3
CrtWrite2:
        call    DirectWrite
CrtWrite3:
        call    BreakCheck
        xor     ax,ax
        ret     4
CrtWrite ENDP

; text device: nothing to do
CrtReturn PROC FAR
        xor     ax,ax
        ret     4
CrtReturn ENDP

; write a line break
CrLf PROC NEAR
        mov     al,0Dh
        call    PutChar
        mov     al,0Ah
CrLf ENDP

; write the character in al
PutChar PROC NEAR
        push    bx
        push    cx
        push    dx
        push    es
        push    ax
        call    GetCursor
        pop     ax
        cmp     al,7
        je      PutChar1
        cmp     al,8
        je      PutChar2
        cmp     al,0Dh
        je      PutChar3
        cmp     al,0Ah
        je      PutChar4
        mov     ah,9
        mov     bl,TextAttr
        xor     bh,bh
        mov     cx,1
        push    dx
        call    VideoInt
        pop     dx
        inc     dl
        cmp     dl,byte ptr WindMax
        jbe     PutChar5
        mov     dl,byte ptr WindMin
        jmp     short PutChar4
PutChar1:
        mov     ah,0Eh
        call    VideoInt
        jmp     short PutChar5
PutChar2:
        cmp     dl,byte ptr WindMin
        je      PutChar5
        dec     dl
        jmp     short PutChar5
PutChar3:
        mov     dl,byte ptr WindMin
        jmp     short PutChar5
PutChar4:
        call    LineDown
PutChar5:
        call    SetCursor
        pop     es
        pop     dx
        pop     cx
        pop     bx
        ret
PutChar ENDP

; move the cursor down, scrolling the window at the bottom
LineDown PROC NEAR
        inc     dh
        cmp     dh,byte ptr WindMax+1
        jbe     LineDown1
        dec     dh
        push    cx
        push    dx
        mov     ax,601h
        mov     bh,TextAttr
        mov     cx,WindMin
        mov     dx,WindMax
        call    VideoInt
        pop     dx
        pop     cx
LineDown1:
        ret
LineDown ENDP

; dx = cursor position
GetCursor PROC NEAR
        mov     ah,3
        xor     bh,bh
        jmp     VideoInt
GetCursor ENDP

; move the cursor to dx
SetCursor PROC NEAR
        mov     ah,2
        xor     bh,bh
        jmp     VideoInt
SetCursor ENDP

; write cx characters at es:di directly to video memory
DirectWrite PROC NEAR
        push    ds
        mov     ds,Seg0040
        mov     dx,word ptr ds:[50h]
        pop     ds
        mov     bx,dx
        mov     si,di
DirectWrite1:
        mov     al,es:[di]
        cmp     al,7
        je      DirectWrite2
        cmp     al,8
        je      DirectWrite3
        cmp     al,0Ah
        je      DirectWrite4
        cmp     al,0Dh
        je      DirectWrite5
        inc     di
        inc     dl
        cmp     dl,byte ptr WindMax
        jbe     DirectWrite8
        call    FlushRun
        call    LineDown
        mov     dl,byte ptr WindMin
        jmp     short DirectWrite7
DirectWrite2:
        call    FlushRun
        push    cx
        push    dx
        mov     ax,0E07h
        call    VideoInt
        pop     dx
        pop     cx
        jmp     short DirectWrite6
DirectWrite3:
        call    FlushRun
        cmp     dl,byte ptr WindMin
        je      DirectWrite6
        dec     dl
        jmp     short DirectWrite6
DirectWrite4:
        call    FlushRun
        call    LineDown
        jmp     short DirectWrite6
DirectWrite5:
        call    FlushRun
        mov     dl,byte ptr WindMin
DirectWrite6:
        inc     di
DirectWrite7:
        mov     si,di
        mov     bx,dx
DirectWrite8:
        loop    DirectWrite1
        call    FlushRun
        push    ds
        mov     ds,Seg0040
        mov     word ptr ds:[50h],dx
        mov     al,dh
        mul     byte ptr ds:[4Ah]
        xor     dh,dh
        add     ax,dx
        mov     cx,ax
        mov     dx,word ptr ds:[63h]
        mov     al,0Eh
        out     dx,al
        jmp     short DirectWrite9
DirectWrite9:
        mov     al,ch
        inc     dx
        out     dx,al
        jmp     short DirectWrite10
DirectWrite10:
        dec     dx
        mov     al,0Fh
        out     dx,al
        jmp     short DirectWrite11
DirectWrite11:
        mov     al,cl
        inc     dx
        out     dx,al
        pop     ds
        ret
DirectWrite ENDP

; flush the pending run es:si..di at position bx
FlushRun PROC NEAR
        cmp     si,di
        je      FlushRun8
        push    cx
        push    dx
        push    di
        push    ds
        push    es
        mov     cx,di
        sub     cx,si
        push    ds
        mov     ds,Seg0040
        mov     al,bh
        mul     byte ptr ds:[4Ah]
        xor     bh,bh
        add     ax,bx
        shl     ax,1
        mov     di,ax
        mov     dx,word ptr ds:[63h]
        add     dx,6
        cmp     byte ptr ds:[49h],7
        pop     ds
        mov     ax,SegB800
        jne     FlushRun1
        mov     ax,SegB000
FlushRun1:
        mov     bl,CheckSnow
        mov     bh,TextAttr
        push    es
        pop     ds
        mov     es,ax
        cld
        or      bl,bl
        je      FlushRun5
FlushRun2:
        lodsb
        mov     bl,al
FlushRun3:
        in      al,dx
        test    al,1
        jne     FlushRun3
        cli
FlushRun4:
        in      al,dx
        test    al,1
        je      FlushRun4
        mov     ax,bx
        stosw
        sti
        loop    FlushRun2
        jmp     short FlushRun7
FlushRun5:
        mov     ah,bh
FlushRun6:
        lodsb
        stosw
        loop    FlushRun6
FlushRun7:
        pop     es
        pop     ds
        pop     di
        pop     dx
        pop     cx
FlushRun8:
        ret
FlushRun ENDP

; call the video BIOS
VideoInt PROC NEAR
        push    si
        push    di
        push    bp
        push    es
        int     10h
        pop     es
        pop     bp
        pop     di
        pop     si
        ret
VideoInt ENDP
CODE    ENDS
        END
