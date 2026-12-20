        ORG $1000
CACHEBOOT CLD
        LDA $BF30
        AND #$70
        STA BOOTSLOT
        LDA $BF98
        AND #$30
        CMP #$30
        BNE BOOTNO
        LDX $BF31
        BEQ BOOTNO
BFIND   LDA $BF32,X
        CMP #$BF
        BEQ BFOUND
        DEX
        BPL BFIND
BOOTNO  JMP NOBANK
BFOUND  STX BDEV
        JSR $BF00
        DFB $80
        DA BLOCKTWO
        BIT $C082
        BCS BOOTNO
        LDX #$03
BTEST   LDA $4004,X
        CMP BNAME,X
        BNE BOOTNO
        DEX
        BPL BTEST
        LDA $402A
        BNE BOOTNO
        LDA $4029
        CMP #$81
        BCS BOOTNO
        LDA $4025
        ORA $4026
        BNE BNONEMPTY
        PHP
        SEI
        LDX BDEV
BSHIFT  CPX $BF31
        BEQ BREMOVE
        LDA $BF33,X
        STA $BF32,X
        INX
        BNE BSHIFT
BREMOVE LDA #$00
        STA $BF32,X
        DEC $BF31
        LDA $BF10
        STA $BF26
        LDA $BF11
        STA $BF27
        STA $C000
        STA $C002
        LDX #$7F
        STA $C005
BMIRROR LDA $0800,X
        STA $0800,X
        DEX
        BPL BMIRROR
        STA $C004
        PLP
        JMP START
BNONEMPTY LDX #$00
        BEQ BMSG
NOBANK  LDX #$00
BMSG    LDA BERRMSG,X
        BEQ BHOLD
        ORA #$80
        JSR $FDED
        INX
        BNE BMSG
BHOLD   JMP BHOLD
BLOCKTWO DFB $03,$B0,$00,$40,$02,$00
BDEV    DFB $00
BNAME   DFB $F3,$52,$41,$4D
BERRMSG DFB $0D,$50,$59,$54,$48,$4F,$4E,$20,$5D,$5B,$20,$34,$2E,$38,$20,$53,$54,$4F,$50,$50,$45,$44,$0D,$4E,$45,$45,$44,$20,$31,$32,$38,$4B,$20,$41,$4E,$44,$20,$45,$4D,$50,$54,$59,$20,$53,$54,$41,$4E,$44,$41,$52,$44,$20,$2F,$52,$41,$4D,$0D,$53,$41,$56,$45,$20,$52,$41,$4D,$20,$46,$49,$4C,$45,$53,$20,$42,$45,$46,$4F,$52,$45,$20,$52,$45,$42,$4F,$4F,$54,$49,$4E,$47,$0D,$00
