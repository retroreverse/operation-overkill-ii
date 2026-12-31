; WinTTT5 block moves between a screen and a buffer, with optional CGA snow
; suppression.  Assembled with TASM and linked by WINTTT5.PAS through $L.

DATA    SEGMENT WORD PUBLIC
        EXTRN   SnowProne:BYTE          ; Pascal boolean
DATA    ENDS

CODE    SEGMENT BYTE PUBLIC
        ASSUME  CS:CODE,DS:DATA

        PUBLIC  MoveToScreen,MoveFromScreen

CGASTAT EQU     3DAh                    ; CGA status port

; MoveFromScreen(var Source,Dest; Length:word) - Length in words
MoveFromScreen PROC FAR
        push    bp
        mov     bp,sp
        mov     bx,ds
        mov     al,SnowProne
        les     di,[bp+8]               ; Dest
        lds     si,[bp+12]              ; Source
        mov     cx,[bp+6]               ; Length
        cld
        rcr     al,1
        jnc     mfFast
        mov     dx,CGASTAT
mfNext: cli
mfLow:  in      al,dx
        test    al,8
        jnz     mfGet
        rcr     al,1
        jc      mfLow
mfHigh: in      al,dx
        rcr     al,1
        jnc     mfHigh
mfGet:  lodsw
        sti
        stosw
        loop    mfNext
        jmp     mfDone
mfFast: rep     movsw
mfDone: mov     ds,bx
        mov     sp,bp
        pop     bp
        ret     10
MoveFromScreen ENDP

; MoveToScreen(var Source,Dest; Length:word) - Length in words
MoveToScreen PROC FAR
        push    bp
        mov     bp,sp
        push    ds
        mov     al,SnowProne
        les     di,[bp+8]               ; Dest
        lds     si,[bp+12]              ; Source
        mov     cx,[bp+6]               ; Length
        cld
        rcr     al,1
        jnc     mtFast
        mov     dx,CGASTAT
mtNext: lodsw
        mov     bx,ax
        cli
mtLow:  in      al,dx
        test    al,8
        jnz     mtPut
        rcr     al,1
        jc      mtLow
mtHigh: in      al,dx
        rcr     al,1
        jnc     mtHigh
mtPut:  mov     ax,bx
        stosw
        sti
        loop    mtNext
        jmp     mtDone
mtFast: rep     movsw
mtDone: pop     ds
        mov     sp,bp
        pop     bp
        ret     10
MoveToScreen ENDP

CODE    ENDS
        END
