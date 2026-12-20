; Only the interactive compiler uses this page. Standalone apps replace it.
        ORG $6F00
TRAILIMP LDA $2000,X
        BEQ TRDONE
        CMP #$20
        BNE TRERR
        INX
        BNE TRAILIMP
TRERR   JMP SYNTAX
TRDONE  JMP MODULEPATH
; Inspect reachable objects, including nested containers, before reserving HGR.
OBJGUARD CPX #$05
        BEQ GUARD5
        JMP STRGUARD
GUARD5  NOP
        CPX #$05
        BNE OBJOK
        LDX #$00
        STX LOGTOP
        JSR ROOTMARK
        LDX #$07
OBJWATCH LDA EXTRA16,X
        BNE LIVEOBJ
        DEX
        BPL OBJWATCH
        LDX #$05
OBJOK   RTS
BUSYLIB JSR LIBPTR
        LDY #$04
BUSYPR  LDA ($1C),Y
        BEQ BUSYEND
        JSR CHAR
        INY
        CPY #$10
        BNE BUSYPR
BUSYEND LDX #$00
        BEQ IMPPRINT
MISSLIB LDX #$01
        BNE IMPPRINT
BADLIB  LDX #$02
        BNE IMPPRINT
LIVEOBJ LDX #$03
IMPPRINT LDY #$00
IMPSKIP CPX #$00
        BEQ IMPMSG
IMPNEXT LDA IMPTEXT,Y
        INY
        CMP #$00
        BNE IMPNEXT
        DEX
        JMP IMPSKIP
IMPMSG  LDA IMPTEXT,Y
        BEQ IMPQUIT
        JSR CHAR
        INY
        BNE IMPMSG
IMPQUIT LDX TOP
        TXS
        JSR WHERE
        JMP PROMPT
IMPTEXT DFB $20,$41,$4C,$52,$45,$41,$44,$59,$20,$49,$4E,$20,$54,$48,$49,$53,$20,$52,$45,$47,$49,$4F,$4E,$2E,$20,$55,$4E,$4C,$4F,$41,$44,$20,$46,$49,$52,$53,$54,$00,$3F,$20,$4D,$4F,$44,$55,$4C,$45,$20,$4E,$4F,$54,$20,$46,$4F,$55,$4E,$44,$00,$3F,$20,$49,$4E,$56,$41,$4C,$49,$44,$20,$4C,$49,$42,$52,$41,$52,$59,$20,$4F,$52,$20,$56,$45,$52,$53,$49,$4F,$4E,$00,$3F,$20,$4C,$49,$56,$45,$20,$44,$41,$54,$41,$20,$49,$4E,$20,$52,$45,$47,$49,$4F,$4E,$2E,$20,$53,$41,$56,$45,$20,$42,$45,$46,$4F,$52,$45,$20,$4E,$45,$57,$00
