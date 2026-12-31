; Call gate for the Creative Voice driver (CT-VOICE.DRV, loaded at VoxDriver).
DATA    SEGMENT WORD PUBLIC
        EXTRN   VoxResult:WORD,VoxDriver:DWORD
SaveAX  DW      ?
SaveES  DW      ?
SaveDI  DW      ?
DATA    ENDS

CODE    SEGMENT BYTE PUBLIC
        ASSUME  CS:CODE,DS:DATA
        PUBLIC  CallVoice

; the driver returns here with the arguments of CallVoice still on the stack
VoxReturn PROC FAR
        push    bp
        mov     bp,sp
        pop     bp
        mov     VoxResult,ax
        ret     12
VoxReturn ENDP

; procedure CallVoice(rax,rbx,rcx,rdx,rdi,res:word);
CallVoice PROC FAR
        push    bp
        mov     bp,sp
        mov     ax,[bp+16]
        mov     bx,[bp+14]
        mov     cx,[bp+12]
        mov     dx,[bp+10]
        mov     di,[bp+8]
        mov     es,[bp+6]
        pop     bp
        mov     SaveAX,ax
        mov     SaveES,es
        mov     SaveDI,di
        push    cs
        mov     ax,OFFSET VoxReturn
        push    ax
        mov     ax,SEG VoxDriver
        mov     es,ax
        ASSUME  ES:DATA
        mov     di,OFFSET VoxDriver
        push    word ptr es:[di+2]
        push    word ptr es:[di]
        mov     ax,SaveAX
        mov     es,SaveES
        mov     di,SaveDI
        ret
CallVoice ENDP
CODE    ENDS
        END
