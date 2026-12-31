; Interrupt handler and character level entry points of the ASYNC unit.
; Ports are numbered from 1; every table is indexed with (port-1).
;
; AsyFlags bits              HandShake bits
;   01 input buffer empty      01 RTS follows the input buffer
;   02 input buffer full       02 output waits for CTS
;   04 output buffer empty     04 start/stop characters
;   08 output buffer full
;   10 receive overrun
;   20 transmit overrun
;   40 output held by CTS
;   80 output held by a stop character

DATA    SEGMENT WORD PUBLIC
        EXTRN   MaxPorts:BYTE,PortBase:WORD
        EXTRN   InBuf:DWORD,OutBuf:DWORD
        EXTRN   InHead:WORD,InTail:WORD,OutHead:WORD,OutTail:WORD
        EXTRN   InSize:WORD,OutSize:WORD,RtsOnAt:WORD,RtsOffAt:WORD
        EXTRN   StartChar:BYTE,StopChar:BYTE,AsyFlags:BYTE,HandShake:BYTE
        EXTRN   PortOpen:BYTE,OutCount:WORD
DATA    ENDS

CODE    SEGMENT BYTE PUBLIC
        ASSUME  CS:CODE,DS:DATA
        PUBLIC  AsyncISR,AsyncGetChar,AsyncPutChar

; Service UART interrupts and move characters through the port queues.
AsyncISR PROC FAR
        push    ax
        push    bx
        push    cx
        push    dx
        push    si
        push    di
        push    ds
        push    es
        push    bp
        mov     ax,SEG DATA
        mov     ds,ax
Rescan: xor     bx,bx
NextPort:
        mov     al,PortOpen[bx]
        cmp     al,0
        je      Skip
        shl     bl,1
        mov     dx,PortBase[bx]
        shr     bl,1
        add     dl,2                    ; interrupt identification
        in      al,dx
        test    al,1
        je      Service
Skip:   inc     bl
        cmp     bl,MaxPorts
        jb      NextPort
        mov     al,20h
        out     20h,al
        pop     bp
        pop     es
        pop     ds
        pop     di
        pop     si
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        iret

Service:
        dec     dx
        dec     dx
        cmp     al,0
        je      ModemStatus
        cmp     al,2
        je      Transmit
        cmp     al,4
        jne     Svc1
        jmp     Receive
Svc1:   cmp     al,6
        je      LineStatus
        jmp     Rescan
LineStatus:
        add     dl,5
        in      al,dx
        sub     dl,5
        add     dl,1
        in      al,dx
        mov     ah,al
        and     al,0FDh
        out     dx,al
        mov     al,ah
        nop
        nop
        out     dx,al
        jmp     Rescan

ModemStatus:
        nop
CheckCts:
        add     dl,6
        in      al,dx
        sub     dl,6
        mov     cl,AsyFlags[bx]
        mov     ch,HandShake[bx]
        test    ch,2
        je      SetTx
        test    al,10h
        jne     CtsUp
        or      cl,40h
        jmp     SetTx
CtsUp:  and     cl,0BFh
SetTx:  mov     AsyFlags[bx],cl
        add     dl,1
        in      al,dx
        or      al,2
        test    cl,0C4h
        je      SetTx1
        and     al,0FDh
SetTx1: out     dx,al
        jmp     Rescan

Transmit:
        mov     ah,AsyFlags[bx]
        test    ah,4
        jne     TxDone
        push    bx
        shl     bl,1
        mov     si,OutTail[bx]
        mov     di,OutHead[bx]
        inc     si
        cmp     si,OutSize[bx]
        jb      Tx1
        xor     si,si
Tx1:    mov     OutTail[bx],si
        dec     OutCount[bx]
        shl     bl,1
        les     bx,OutBuf[bx]
        mov     al,es:[bx+si]
        out     dx,al
        pop     bx
        cmp     di,si
        jne     TxDone
        or      ah,4
TxDone: and     ah,0D7h
        mov     AsyFlags[bx],ah
        jmp     CheckCts

Receive:
        in      al,dx
        mov     cl,al
        mov     al,AsyFlags[bx]
        mov     ah,HandShake[bx]
        test    ah,4
        je      Store
        cmp     cl,StopChar[bx]
        je      GotStop
        cmp     cl,StartChar[bx]
        jne     Store
        and     al,7Fh
        jmp     Toggle
GotStop:
        or      al,80h
Toggle: mov     cl,al
        jmp     SetTx

Store:  and     al,0FEh
        test    al,2
        je      Rx1
        or      al,10h
        jmp     RxExit
Rx1:    shl     bl,1
        mov     di,InHead[bx]
        mov     si,InTail[bx]
        inc     di
        cmp     di,InSize[bx]
        jb      Rx2
        xor     di,di
Rx2:    push    bx
        mov     InHead[bx],di
        shl     bl,1
        les     bx,InBuf[bx]
        mov     es:[bx+di],cl
        pop     bx
        cmp     si,di
        jne     Rx3
        or      al,2
        jmp     DropRts
Rx3:    cmp     si,di
        jbe     Rx4
        sub     si,di
        mov     di,InSize[bx]
Rx4:    sub     di,si
        cmp     di,RtsOffAt[bx]
        jb      Rx5
DropRts:
        test    ah,1
        je      Rx5
        mov     ch,al
        add     dl,4
        in      al,dx
        and     al,0FDh
        out     dx,al
        sub     dl,4
        mov     al,ch
Rx5:    shr     bl,1
RxExit: mov     AsyFlags[bx],al
        add     dl,1
        in      al,dx
        mov     ah,al
        and     al,0FDh
        out     dx,al
        mov     al,ah
        nop
        nop
        out     dx,al
        jmp     Rescan
AsyncISR ENDP

; function AsyncGetChar(port:byte):char;   #0 when nothing is waiting
AsyncGetChar PROC FAR
        cli
        mov     bx,sp
        mov     al,ss:[bx+4]
        dec     al
        xor     bh,bh
        mov     bl,al
        shl     bl,1
        mov     dx,PortBase[bx]
        shr     bl,1
        mov     ah,AsyFlags[bx]
        test    ah,1
        je      Fetch
        mov     ch,0
GetExit:
        mov     al,ch
        sti
        ret     2
Fetch:  shl     bl,1
        mov     si,InTail[bx]
        mov     di,InHead[bx]
        inc     si
        cmp     si,InSize[bx]
        jb      Get1
        xor     si,si
Get1:   mov     InTail[bx],si
        shl     bl,1
        les     bx,InBuf[bx]
        mov     ch,es:[bx+si]
        xor     bh,bh
        mov     bl,al
        and     ah,0EDh
        cmp     di,si
        jne     Get2
        or      ah,1
Get2:   mov     AsyFlags[bx],ah
        mov     al,HandShake[bx]
        test    al,1
        je      GetExit
        shl     bl,1
        cmp     di,si
        jae     Get3
        sub     si,di
        mov     di,InSize[bx]
Get3:   sub     di,si
        cmp     di,RtsOnAt[bx]
        ja      GetExit
        add     dl,4
        in      al,dx
        or      al,2
        nop
        nop
        out     dx,al
        jmp     GetExit
AsyncGetChar ENDP

; wait for a character, then return it (not used by the game)
AsyncWaitChar PROC FAR
        mov     bx,sp
        mov     al,ss:[bx+4]
        dec     al
        xor     bh,bh
        mov     bl,al
        shl     bl,1
        mov     dx,PortBase[bx]
        shr     bl,1
Wait1:  mov     ah,AsyFlags[bx]
        test    ah,1
        jne     Wait1
        cli
        jmp     Fetch
AsyncWaitChar ENDP

; queue a character without waiting for room (not used by the game)
AsyncTryPut PROC FAR
        mov     bx,sp
        mov     al,ss:[bx+6]
        mov     ch,ss:[bx+4]
        dec     al
        xor     bh,bh
        mov     bl,al
        shl     bl,1
        mov     dx,PortBase[bx]
        shr     bl,1
        mov     ah,AsyFlags[bx]
        cli
        test    ah,8
        je      Try1
        or      ah,20h
        jmp     Try4
Try1:   shl     bl,1
        mov     di,OutHead[bx]
        mov     si,OutTail[bx]
        inc     di
        cmp     di,OutSize[bx]
        jb      Try2
        xor     di,di
Try2:   mov     OutHead[bx],di
        inc     OutCount[bx]
        shl     bl,1
        les     bx,OutBuf[bx]
        mov     es:[bx+di],ch
        cmp     di,si
        jne     Try3
        or      ah,8
Try3:   xor     bh,bh
        mov     bl,al
        test    ah,0C0h
        jne     Try4
        and     ah,0FBh
        inc     dl
        in      al,dx
        or      al,2
        nop
        nop
        out     dx,al
        dec     dl
Try4:   mov     AsyFlags[bx],ah
        sti
        ret     4
AsyncTryPut ENDP

; procedure AsyncPutChar(port:byte; ch:char);   waits for room in the buffer
AsyncPutChar PROC FAR
        mov     bx,sp
        mov     al,ss:[bx+6]
        mov     ch,ss:[bx+4]
        dec     al
        xor     bh,bh
        mov     bl,al
        shl     bl,1
        mov     dx,PortBase[bx]
        shr     bl,1
Put1:   mov     ah,AsyFlags[bx]
        test    ah,28h
        jne     Put1
        cli
        test    ah,8
        je      Put2
        or      ah,20h
        jmp     Put5
Put2:   shl     bl,1
        mov     di,OutHead[bx]
        mov     si,OutTail[bx]
        inc     di
        cmp     di,OutSize[bx]
        jb      Put3
        xor     di,di
Put3:   mov     OutHead[bx],di
        inc     OutCount[bx]
        shl     bl,1
        les     bx,OutBuf[bx]
        mov     es:[bx+di],ch
        cmp     di,si
        jne     Put4
        or      ah,8
Put4:   xor     bh,bh
        mov     bl,al
        test    ah,0C0h
        jne     Put5
        and     ah,0FBh
        inc     dl
        in      al,dx
        or      al,2
        nop
        nop
        out     dx,al
        dec     dl
Put5:   mov     AsyFlags[bx],ah
        sti
        ret     4
AsyncPutChar ENDP
CODE    ENDS
        END
