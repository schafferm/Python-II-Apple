; Approximately one second per iteration at stock speed.
TSLEEP  JSR POP
        LDA $2D00,X
        CMP #$01
        BNE TSFAIL
        LDA $2900,X
        BNE TSFAIL
        LDA $2800,X
        STA TSECONDS
        BEQ TSRETURN
        STX TSREG
TSMORE  LDA #$03
        STA TSPASS
TSAGAIN LDX #$00
TSOUT   LDY #$00
TSIN    DEY
        BNE TSIN
        LDA $C000
        CMP #$83
        BEQ TSSTOP
        DEX
        BNE TSOUT
        DEC TSPASS
        BNE TSAGAIN
        DEC TSECONDS
        BNE TSMORE
        LDX TSREG
TSRETURN LDA #$3C
        JMP LOGVM
TSSTOP  BIT $C010
        LDA #$08
        JMP FAIL
TSFAIL  JMP TYPEERR
TSREG DFB $00
TSECONDS DFB $00
TSPASS DFB $00
