; Nonempty lists of signed words, sorted in a private copy for median.
STATIN  JSR OBJARG
        STA SN
        BEQ STATERR
        LDY #$FF
        LDA ($14),Y
        CMP #$01
        BNE STATERR
        LDY SN
SCOPYIN LDA ($14),Y
        STA SLO,Y
        TYA
        ORA #$80
        TAY
        LDA ($14),Y
        PHA
        TYA
        AND #$7F
        TAY
        PLA
        STA SHI,Y
        DEY
        BNE SCOPYIN
        RTS
STATERR JMP TYPEERR
SMEAN   JSR STATIN
        LDA #$00
        STA $2800,X
        STA $2900,X
        LDA #$01
        STA $2D00,X
        INX
        LDY SN
SMORE   JSR SGET
        JSR PLUS
        DEY
        BNE SMORE
        JMP SMEANEND
SDIV    STA $2800,X
        LDA #$00
        STA $2900,X
        LDA #$01
        STA $2D00,X
        INX
        JMP MATHDIV
SGET    LDA SLO,Y
        STA $2800,X
        LDA SHI,Y
        STA $2900,X
        LDA #$01
        STA $2D00,X
        RTS
SMEDIAN JSR STATIN
SSORT   LDA #$00
        STA SCHG
        LDY SN
SNEXT   CPY #$01
        BEQ SENDPASS
        LDA SHI,Y
        EOR #$80
        STA STEMP
        DEY
        LDA SHI,Y
        EOR #$80
        CMP STEMP
        BCC SNEXT
        BNE SSW
        LDA SLO,Y
        CMP SLO2,Y
        BCC SNEXT
        BEQ SNEXT
SSW     LDA SLO,Y
        PHA
        LDA SLO2,Y
        STA SLO,Y
        PLA
        STA SLO2,Y
        LDA SHI,Y
        PHA
        LDA SHI2,Y
        STA SHI,Y
        PLA
        STA SHI2,Y
        INC SCHG
        JMP SNEXT
SENDPASS LDA SCHG
        BNE SSORT
        LDA SN
        LSR A
        TAY
        BCC SEVEN
        INY
SVAL    JSR SGET
        JMP UP
SEVEN   JSR SGET
        INX
        INY
        JSR SGET
        JSR PLUS
        LDA #$02
        JMP SDIV
SMODE   JSR STATIN
        LDA #$00
        STA SBEST
        LDY #$01
SMOUT   STY SCUR
        LDA SLO,Y
        STA SKLO
        LDA SHI,Y
        STA SKHI
        LDA #$00
        STA SHITS
        LDY SN
SMIN    LDA SLO,Y
        CMP SKLO
        BNE SMN
        LDA SHI,Y
        CMP SKHI
        BNE SMN
        INC SHITS
SMN     DEY
        BNE SMIN
        LDY SCUR
        LDA SBEST
        CMP SHITS
        BCS SMCONT
        LDA SHITS
        STA SBEST
        STY SWIN
SMCONT  CPY SN
        BEQ SMEND
        INY
        JMP SMOUT
SMEND   LDY SWIN
        JMP SVAL
SN DFB $00
SCHG DFB $00
STEMP DFB $00
SCUR DFB $00
SBEST DFB $00
SHITS DFB $00
SWIN DFB $00
SKLO DFB $00
SKHI DFB $00
SLO DFB $00
SLO2 DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
SHI DFB $00
SHI2 DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
; statistics.mean returns an integer for an exact integer mean.
SMEANEND LDA $27FF,X
        STA LOW
        LDA $28FF,X
        STA HIGH
        BPL SMABS
        JSR NEG
SMABS   LDA #$00
        LDY #$10
SMBITS  ASL LOW
        ROL HIGH
        ROL A
        CMP SN
        BCC SMKEEP
        SBC SN
SMKEEP  DEY
        BNE SMBITS
        CMP #$00
        BEQ SMEXACT
        LDA SN
        JMP SDIV
SMEXACT LDA SN
        STA $2800,X
        LDA #$00
        STA $2900,X
        LDA #$01
        STA $2D00,X
        INX
        JMP DIVIDE
