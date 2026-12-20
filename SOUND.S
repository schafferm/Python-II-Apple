; Built-in speaker at stock speed. Notes 48..84, duration in tenths.
SNARG   JSR POP
        LDA $2D00,X
        CMP #$01
        BNE SNBAD
        LDA $2900,X
        BNE SNBAD
        LDA $2800,X
        RTS
SNBAD   JMP TYPEERR
SNNUM   JSR SNARG
        SEC
        SBC #$30
        BCC SNBAD
        CMP #$25
        BCS SNBAD
        TAY
        RTS
SNDUR   JSR SNARG
        CMP #$00
        BEQ SNBAD
        CMP #$33
        BCS SNBAD
        STA SNTIME
        RTS
SNNOTE  JSR SNDUR
        JSR SNNUM
        STX SNSTACK
        STY SNIDX
SNTICK  LDY SNIDX
        LDA SNSPEED,Y
        STA SNDELAY
        LDA SNHIGH,Y
        STA SNEXT
        LDA SNHALF,Y
        STA SNCOUNT
SNWAVE  BIT $C030
        LDX SNEXT
        LDY SNDELAY
SNLOOP  DEY
        BNE SNLOOP
        DEX
        BPL SNLOOP
        DEC SNCOUNT
        BNE SNWAVE
        DEC SNTIME
        BNE SNTICK
        LDX SNSTACK
SNZERO  LDA #$00
        STA $2800,X
        STA $2900,X
        JMP UP
SNEFFECT JSR SNARG
        STA SNSTEP
        JSR SNARG
        STA SNCOUNT
        JSR SNARG
        STA SNDELAY
SNELOOP BIT $C030
        LDY SNDELAY
SNEW    DEY
        BNE SNEW
        CLC
        LDA SNDELAY
        ADC SNSTEP
        STA SNDELAY
        DEC SNCOUNT
        BNE SNELOOP
        JMP SNZERO
SNREST  JSR SNDUR
        JSR SNPAUSE
        JMP SNZERO
SNPAUSE STX SNSTACK
SNUNIT  LDX #$50
SNOUT   LDY #$FF
SNIN    DEY
        BNE SNIN
        DEX
        BNE SNOUT
        DEC SNTIME
        BNE SNUNIT
        LDX SNSTACK
        RTS
; Explicit opt-in for a known Mockingboard in slot 4 or 5, first VIA only.
SNMBINIT JSR SNARG
        CMP #$04
        BEQ SNCONFIG
        CMP #$05
        BEQ SNCONFIG
SNFAIL  JMP TYPEERR
SNCONFIG ORA #$C0
        STA SNSLOT
        JSR SNPTR
        LDY #$03
        LDA #$FF
        STA ($1C),Y
        DEY
        LDA #$07
        STA ($1C),Y
        LDY #$00
        LDA #$00
        STA ($1C),Y
        NOP
        NOP
        LDA #$04
        STA ($1C),Y
        LDA #$07
        LDY #$3E
        JSR SNWRITE
        JMP SNMUTE
SNPTR   LDA SNSLOT
        BEQ SNFAIL
        STA $1D
        LDA #$00
        STA $1C
        RTS
SNMBPLAY JSR SNDUR
        JSR SNNUM
        STY SNIDX
        JSR SNPTR
        LDY SNIDX
        LDA SNFINE,Y
        TAY
        LDA #$00
        JSR SNWRITE
        LDY SNIDX
        LDA SNCOARSE,Y
        TAY
        LDA #$01
        JSR SNWRITE
        LDA #$08
        LDY #$0C
        JSR SNWRITE
        JSR SNPAUSE
SNMUTE  JSR SNPTR
        LDA #$08
        LDY #$00
        JSR SNWRITE
        JMP SNZERO
SNWRITE STY SNDATA
        PHP
        SEI
        LDY #$01
        STA ($1C),Y
        DEY
        LDA #$07
        STA ($1C),Y
        LDA #$04
        STA ($1C),Y
        INY
        LDA SNDATA
        STA ($1C),Y
        DEY
        LDA #$06
        STA ($1C),Y
        LDA #$04
        STA ($1C),Y
        PLP
        RTS
SNSTACK DFB $00
SNTIME DFB $00
SNIDX DFB $00
SNCOUNT DFB $00
SNDELAY DFB $00
SNEXT DFB $00
SNSTEP DFB $00
SNSLOT DFB $00
SNDATA DFB $00
SNSPEED DFB $09,$DE,$B4,$8D,$68,$45,$24,$05,$E8,$CC,$B2,$9A,$82,$6C,$58,$44,$32,$20,$10,$00,$F2,$E4,$D7,$CB,$BF,$B4,$AA,$A0,$97,$8E,$86,$7E,$77,$70,$69,$63,$5D
SNHIGH DFB $03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
SNHALF DFB $1A,$1C,$1E,$20,$20,$22,$24,$28,$2A,$2C,$2E,$32,$34,$38,$3A,$3E,$42,$46,$4A,$4E,$54,$58,$5E,$62,$68,$6E,$76,$7C,$84,$8C,$94,$9C,$A6,$B0,$BA,$C6,$D2
SNFINE DFB $E9,$CD,$B3,$9B,$84,$6E,$5A,$46,$34,$23,$12,$03,$F4,$E7,$DA,$CE,$C2,$B7,$AD,$A3,$9A,$91,$89,$81,$7A,$73,$6D,$67,$61,$5C,$56,$52,$4D,$49,$45,$41,$3D
SNCOARSE DFB $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
