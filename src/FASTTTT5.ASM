; FastTTT5 screen primitives: direct video writes with optional CGA snow
; suppression (wait for horizontal retrace before every cell).
; Assembled with TASM and linked by FASTTTT5.PAS through $L.

DATA    SEGMENT WORD PUBLIC
        EXTRN   SnowProne:BYTE          ; Pascal boolean
        EXTRN   VSeg:WORD               ; active screen segment
        EXTRN   VOfs:WORD               ; active screen offset
DATA    ENDS

CODE    SEGMENT BYTE PUBLIC
        ASSUME  CS:CODE,DS:DATA

        PUBLIC  FastWrite,PlainWrite,Attribute

CGASTAT EQU     3DAh                    ; CGA status port

; CalcOffset - in: CH = row, BL = column (1 based); out: ES:DI -> cell
CalcOffset PROC NEAR
        xor     ax,ax
        mov     cl,al                   ; CX = row * 256
        mov     bh,al
        dec     ch
        shr     cx,1                    ; row * 128
        mov     di,cx
        shr     di,1
        shr     di,1                    ; row * 32
        add     di,cx                   ; row * 160
        dec     bx
        shl     bx,1
        add     di,bx
        add     di,VOfs
        mov     es,VSeg
        ret
CalcOffset ENDP

; FastWrite(Col,Row,Attr:byte; St:StrScreen)
FastWrite PROC  FAR
        push    bp
        mov     bp,sp
        push    ds
        mov     ch,[bp+12]              ; Row
        mov     bl,[bp+14]              ; Col
        call    CalcOffset
        mov     cl,SnowProne
        lds     si,[bp+6]               ; St
        cld
        lodsb
        xchg    cx,ax                   ; CX = length, AL = SnowProne
        jcxz    fwDone
        mov     ah,[bp+10]              ; Attr
        rcr     al,1
        jnc     fwMono
        mov     dx,CGASTAT
fwNext: lodsb
        mov     bx,ax
        cli
fwLow:  in      al,dx
        test    al,8                    ; vertical retrace: write at once
        jnz     fwPut
        rcr     al,1
        jc      fwLow
fwHigh: in      al,dx
        rcr     al,1
        jnc     fwHigh
fwPut:  mov     ax,bx
        stosw
        sti
        loop    fwNext
        jmp     fwDone
fwMono: lodsb
        stosw
        loop    fwMono
fwDone: pop     ds
        mov     sp,bp
        pop     bp
        ret     10
FastWrite ENDP

; PlainWrite(Col,Row:byte; St:StrScreen) - leaves the attributes alone
PlainWrite PROC FAR
        push    bp
        mov     bp,sp
        push    ds
        mov     ch,[bp+10]              ; Row
        mov     bl,[bp+12]              ; Col
        call    CalcOffset
        mov     cl,SnowProne
        lds     si,[bp+6]               ; St
        cld
        lodsb
        xchg    cx,ax
        jcxz    pwDone
        rcr     al,1
        jnc     pwMono
        mov     dx,CGASTAT
pwNext: lodsb
        mov     ah,al
        cli
pwLow:  in      al,dx
        test    al,8
        jnz     pwPut
        rcr     al,1
        jc      pwLow
pwHigh: in      al,dx
        rcr     al,1
        jnc     pwHigh
pwPut:  mov     al,ah
        stosb
        sti
        inc     di
        loop    pwNext
        jmp     pwDone
pwMono: movsb
        inc     di
        loop    pwMono
pwDone: pop     ds
        mov     sp,bp
        pop     bp
        ret     8
PlainWrite ENDP

; Attribute(Col,Row,Attr:byte; Number:word) - recolours Number cells
Attribute PROC  FAR
        push    bp
        mov     bp,sp
        mov     ch,[bp+10]              ; Row
        mov     bl,[bp+12]              ; Col
        call    CalcOffset
        inc     di                      ; first attribute byte
        cld
        mov     cx,[bp+6]               ; Number
        jcxz    atDone
        mov     al,[bp+8]               ; Attr
        cmp     SnowProne,1
        jne     atMono
        mov     ah,al
        mov     dx,CGASTAT
atNext: cli
atLow:  in      al,dx
        test    al,8
        jnz     atPut
        rcr     al,1
        jc      atLow
atHigh: in      al,dx
        rcr     al,1
        jnc     atHigh
atPut:  mov     al,ah
        stosb
        sti
        inc     di
        loop    atNext
        jmp     atDone
atMono: stosb
        inc     di
        loop    atMono
atDone: mov     sp,bp
        pop     bp
        ret     8
Attribute ENDP

CODE    ENDS
        END
