; Integer Counter using the VM mixed dictionary layout.
CCOUNT  JSR ALLOC
        LDA $15
        STA CDST
        LDY #$FF
        LDA #$06
        STA ($14),Y
        JSR OBJARG
        STA CSIZE
        LDY #$FF
        LDA ($14),Y
        CMP #$01
        BNE CBAD
        LDA $15
        STA $17
        LDA CDST
        STA $15
        LDA #$00
        STA CPOS
CLOOP   LDY CPOS
        CPY CSIZE
        BEQ CFIN
        INY
        STY CPOS
        LDA ($16),Y
        STA CKEYLO
        TYA
        ORA #$80
        TAY
        LDA ($16),Y
        STA CKEYHI
        LDY #$00
        LDA ($14),Y
        STA CEND
CSEEK   CPY CEND
        BEQ CNEW
        INY
        LDA ($14),Y
        CMP CKEYLO
        BNE CSKIP
        TYA
        ORA #$80
        TAY
        LDA ($14),Y
        CMP CKEYHI
        PHP
        TYA
        AND #$7F
        TAY
        PLP
        BEQ CHIT
CSKIP   INY
        JMP CSEEK
CHIT    INY
        LDA ($14),Y
        CLC
        ADC #$01
        STA ($14),Y
        JMP CLOOP
CBAD    JMP TYPEERR
CFIN    JMP OBJUP
CNEW    CPY #$3E
        BCS CBAD
        INY
        LDA CKEYLO
        STA ($14),Y
        TYA
        ORA #$40
        TAY
        LDA #$01
        STA ($14),Y
        INY
        STA ($14),Y
        TYA
        AND #$3F
        TAY
        LDA #$01
        STA ($14),Y
        TYA
        PHA
        ORA #$80
        TAY
        LDA #$00
        STA ($14),Y
        DEY
        LDA CKEYHI
        STA ($14),Y
        LDY #$00
        PLA
        STA ($14),Y
        JMP CLOOP
CDST DFB $00
CSIZE DFB $00
CPOS DFB $00
CEND DFB $00
CKEYLO DFB $00
CKEYHI DFB $00
