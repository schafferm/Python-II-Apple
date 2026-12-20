; 16-bit Galois generator for games, with rejection for bounded integer choices.
RSEED   JSR POP
        LDA $2800,X
        STA RLO
        LDA $2900,X
        STA RHI
        ORA RLO
        BNE RNONE
        INC RLO
RNONE   LDA #$3C
        JMP LOGVM
RSTEP   LDA RHI
        LSR A
        ROR RLO
        BCC RKEEP
        EOR #$B4
RKEEP   STA RHI
        RTS
RBOUND  CMP #$00
        BEQ RBAD
        STA RMAX
        SEC
        SBC #$01
        STA RMASK
        LDA #$01
RMORE   CMP RMASK
        BCS RSET
        SEC
        ROL A
        JMP RMORE
RSET    STA RMASK
RRETRY  LDY #$08
RLP     JSR RSTEP
        DEY
        BNE RLP
        LDA RLO
        AND RMASK
        CMP RMAX
        BCS RRETRY
        RTS
RBAD    JMP TYPEERR
RBYTE   JSR POP
        LDA $2D00,X
        CMP #$01
        BNE RBAD
        LDA $2900,X
        BNE RBAD
        LDA $2800,X
        RTS
RRANGE  JSR RBYTE
        JSR RBOUND
        JMP RRESULT
RINT    JSR RBYTE
        STA REND
        JSR RBYTE
        STA RBASE
        LDA REND
        SEC
        SBC RBASE
        BCC RBAD
        CLC
        ADC #$01
        JSR RBOUND
        CLC
        ADC RBASE
RRESULT STA $2800,X
        LDA #$00
        STA $2900,X
        JMP UP
RCHOICE JSR OBJARG
        JSR RBOUND
        INX
        STA $2800,X
        LDA #$00
        STA $2900,X
        LDA #$01
        STA $2D00,X
        INX
        LDA #$19
        JMP OVER
RLO DFB $6D
RHI DFB $B7
RBASE DFB $00
REND DFB $00
RMASK DFB $00
RMAX DFB $00
