; APPLE.LIB. 40x40 low-resolution graphics, hardware and slot access
APINT   JSR POP
        LDA $2D00,X
        CMP #$01
        BEQ LONGER10
        JMP TYPEERR
LONGER10 NOP
        LDA $2800,X
        RTS
APBYTE  JSR APINT
        LDY $2900,X
        BEQ LONGER11
        JMP TYPEERR
LONGER11 NOP
        RTS
APZERO  LDA #$00
APRESULT STA $2800,X
        LDA #$00
        STA $2900,X
        JMP UP
APBAD   LDA #$FF
        STA $2800,X
        STA $2900,X
        JMP UP
APADDR  JSR APINT
        STA $1C
        LDA $2900,X
        STA $1D
        LDY #$00
        RTS
APPEEK  JSR APADDR
        LDA ($1C),Y
        JMP APRESULT
APPOKE  JSR APBYTE
        PHA
        JSR APADDR
        PLA
        STA ($1C),Y
        JMP APZERO
APKEY   LDA $C000
        BPL APZERO
        BIT $C010
        AND #$7F
        JMP APRESULT
APBUTTON JSR APBYTE
        CMP #$03
        BCC LONGER12
        JMP TYPEERR
LONGER12 NOP
        TAY
        LDA $C061,Y
        ASL A
        LDA #$00
        ROL A
        JMP APRESULT
APPADDLE JSR APBYTE
        CMP #$04
        BCC LONGER13
        JMP TYPEERR
LONGER13 NOP
        STX APREG
        TAX
        JSR $FB1E
        LDX APREG
        TYA
        JMP APRESULT
APTONE  JSR APBYTE
        STA APCOUNT
        JSR APBYTE
        STA APDELAY
APWAVE  BIT $C030
        LDY APDELAY
APWAIT  DEY
        BNE APWAIT
        DEC APCOUNT
        BNE APWAVE
        JMP APZERO
APSLOT  JSR APBYTE
        CMP #$01
        BCS LONGER14
        JMP TYPEERR
LONGER14 NOP
        CMP #$08
        BCC LONGER15
        JMP TYPEERR
LONGER15 NOP
        STA APSNUM
        ASL A
        ASL A
        ASL A
        ASL A
        TAY
        RTS
APPORT  JSR APBYTE
        CMP #$10
        BCC LONGER16
        JMP TYPEERR
LONGER16 NOP
        STA APOFF
        JSR APSLOT
        TYA
        ORA APOFF
        TAY
        RTS
APSLOTIN JSR APPORT
        LDA $C080,Y
        JMP APRESULT
APSLOTOUT JSR APBYTE
        PHA
        JSR APPORT
        PLA
        STA $C080,Y
        JMP APZERO
; Super Serial Card, 6551 registers 8..11. Non-blocking.
APSERINIT JSR APSLOT
        LDA #$1E
        STA $C08B,Y
        LDA #$0B
        STA $C08A,Y
        JMP APZERO
APRX    JSR APSLOT
        LDA $C089,Y
        AND #$08
        BNE LONGER17
        JMP APBAD
LONGER17 NOP
        LDA $C088,Y
        JMP APRESULT
APTX    JSR APBYTE
        STA APDATA
        JSR APSLOT
        LDA $C089,Y
        AND #$10
        BNE LONGER18
        JMP APBAD
LONGER18 NOP
        LDA APDATA
        STA $C088,Y
        JMP APRESULT
; Apple 341-0059-A ROM preflight and TMS9914 bus status
APIEEE  JSR APSLOT
        STY APOFF
        LDA APSNUM
        ORA #$C0
        STA $1D
        LDA #$38
        STA $1C
        LDY #$07
APCHECK LDA ($1C),Y
        CMP APSIG,Y
        BEQ LONGER19
        JMP APBAD
LONGER19 NOP
        DEY
        BPL APCHECK
        LDY APOFF
        LDA $C083,Y
        JMP APRESULT
APSIG   DFB $A9,$03,$85,$38,$A9,$06,$85,$36
APGR    STX APREG
        LDA #$28
        STA $21
        STA $C00C
        BIT $C056
        BIT $C054
        JSR $FB40
        JSR $FC58
        LDX APREG
        JMP APZERO
APTEXT  STX APREG
        JSR $FB2F
        JSR TEXT80
        LDX APREG
        JMP APZERO
APCOLOR JSR APBYTE
        CMP #$10
        BCC LONGER20
        JMP TYPEERR
LONGER20 NOP
        JSR $F864
        JMP APZERO
APCOORD JSR APBYTE
        CMP #$28
        BCC LONGER21
        JMP TYPEERR
LONGER21 NOP
        RTS
APXY    JSR APCOORD
        STA APY
        JSR APCOORD
        STA APX
        STX APREG
        RTS
APPOINT LDY APX
        LDA APY
        JSR $F800
        RTS
APPLOT  JSR APXY
        JSR APPOINT
APDONE  LDX APREG
        JMP APZERO
APPIXEL JSR APXY
        LDY APX
        LDA APY
        JSR $F871
        LDX APREG
        AND #$0F
        JMP APRESULT
; Bresenham signed deltas fit an 8-bit accumulator for 0..39
APLINE  JSR APCOORD
        STA APYEND
        JSR APCOORD
        STA APXEND
        JSR APXY
        LDY #$01
        SEC
        LDA APXEND
        SBC APX
        BPL APDXOK
        LDY #$FF
        EOR #$FF
        CLC
        ADC #$01
APDXOK  STY APSX
        STA APDX
        LDY #$01
        SEC
        LDA APY
        SBC APYEND
        BMI APDYOK
        LDY #$FF
        EOR #$FF
        CLC
        ADC #$01
APDYOK  STY APSY
        STA APDY
        CLC
        ADC APDX
        STA APERR
APMORE  JSR APPOINT
        LDA APX
        CMP APXEND
        BNE APNEXT
        LDA APY
        CMP APYEND
        BEQ APDONE
APNEXT  LDA APERR
        ASL A
        STA APDOUBLE
        SEC
        SBC APDY
        BMI APSKIP
        LDA APERR
        CLC
        ADC APDY
        STA APERR
        LDA APX
        CLC
        ADC APSX
        STA APX
APSKIP  SEC
        LDA APDX
        SBC APDOUBLE
        BMI APMORE
        CLC
        LDA APERR
        ADC APDX
        STA APERR
        LDA APY
        CLC
        ADC APSY
        STA APY
        JMP APMORE
APCIRCLE JSR APCOORD
        STA APR
        JSR APXY
        LDA #$00
        STA APJ
        SEC
        LDA #$01
        SBC APR
        STA APERR
APARC   LDX #$07
APOCT   TXA
        AND #$04
        BEQ APCXY
        LDA APJ
        LDY APR
        JMP APSYM
APCXY   LDA APR
        LDY APJ
APSYM   STA APDX
        STY APDY
        TXA
        AND #$01
        BEQ APXPOS
        SEC
        LDA #$00
        SBC APDX
        STA APDX
APXPOS  LDA APX
        CLC
        ADC APDX
        CMP #$28
        BCS APCLIP
        TAY
        TXA
        AND #$02
        BEQ APYPOS
        SEC
        LDA #$00
        SBC APDY
        STA APDY
APYPOS  CLC
        LDA APY
        ADC APDY
        CMP #$28
        BCS APCLIP
        JSR $F800
APCLIP  DEX
        BPL APOCT
        INC APJ
        LDA APERR
        BMI APADJ
        DEC APR
        LDA APR
        ASL A
        STA APDX
        SEC
        LDA APERR
        SBC APDX
        STA APERR
APADJ   LDA APJ
        ASL A
        SEC
        ADC APERR
        STA APERR
        LDA APR
        CMP APJ
        BCC LONGER22
        JMP APARC
LONGER22 NOP
        JMP APDONE
APREG DFB $00
APCOUNT DFB $00
APDELAY DFB $00
APOFF DFB $00
APDATA DFB $00
APSNUM DFB $00
APX DFB $00
APY DFB $00
APXEND DFB $00
APYEND DFB $00
APSX DFB $00
APSY DFB $00
APDX DFB $00
APDY DFB $00
APDOUBLE DFB $00
APERR DFB $00
APR DFB $00
APJ DFB $00
