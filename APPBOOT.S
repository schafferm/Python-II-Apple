; Enter with main banks selected, interrupts masked, /RAM detached.
APPLOAD CLD
        LDX #$00
ABSTUB  LDA $2200,X
        STA $0200,X
        STA $C005
        STA $0200,X
        STA $C004
        CPX #$78
        BCS ABSKIP
        LDA $2300,X
        STA $0300,X
ABSKIP  NOP
        INX
        BNE ABSTUB
        LDA #$00
        STA $08
        STA $10
        LDA #$24
        STA $09
        LDA #$0C
        STA $11
        LDY #$00
        LDX $23F0
        STA $C005
        JSR ABPAGES
        LDA #$80
        STA $11
        LDX $23F1
        JSR ABPAGES
        STA $C004
        JMP $0200
ABPAGES LDA ($08),Y
        STA ($10),Y
        INY
        BNE ABPAGES
        INC $09
        INC $11
        DEX
        BNE ABPAGES
        RTS
        ORG $0200
ABMOVE  LDA #$0C
        STA $09
        LDX #$00
ABNEXT  LDA $0300,X
        STA $11
ABCOPY  STA $C003
        LDA ($08),Y
        STA $C002
        STA ($10),Y
        INY
        BNE ABCOPY
        INC $09
        INX
        CPX $23F0
        BNE ABNEXT
        LDA $23F2
        STA BOOTSLOT
        LDX #$7F
        STA $C005
ABMIRROR LDA $0800,X
        STA $0800,X
        DEX
        BPL ABMIRROR
        STA $C004
        PLP
        JMP APPMAIN
