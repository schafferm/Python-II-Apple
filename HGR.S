; Queue eight-byte records at $4000. SHOW borrows page 2 temporarily.
HGCLEAR LDA #$00
        STA HCOUNT
        LDA #$01
        STA HPEN
        JMP HGOK
HGPEN   JSR HGYARG
        CMP #$02
        BCS HGBAD
        STA HPEN
        JMP HGOK
HGYARG  JSR POP
        LDA $2D00,X
        CMP #$01
        BNE HGBAD
        LDA $2900,X
        BNE HGBAD
        LDA $2800,X
        CMP #$C0
        BCS HGBAD
        RTS
HGXY    JSR HGYARG
        STA HY
        JSR POP
        LDA $2D00,X
        CMP #$01
        BNE HGBAD
        LDA $2800,X
        STA HX
        LDA $2900,X
        STA HXH
        BEQ HGRET
        CMP #$01
        BNE HGBAD
        LDA HX
        CMP #$18
        BCS HGBAD
HGRET   RTS
HGBAD   JMP TYPEERR
HGPLOTXY  JSR HGXY
        JSR HCLONE
        LDA #$00
        BEQ HQUEUE
HGRECT  LDA #$01
        BNE HPAIR
HGDRAW  LDA #$00
HPAIR   PHA
        JSR HGXY
        JSR HCLONE
        JSR HGXY
        PLA
HQUEUE  STA HKIND
        LDA HPEN
        STA HINK
        LDA HCOUNT
        BMI HGBAD
        JSR HINDEX
        LDA $1D
        SEC
        SBC #$60
        STA $1D
        LDY #$07
HSTORE  LDA HX,Y
        STA ($1C),Y
        DEY
        BPL HSTORE
        INC HCOUNT
HGOK    LDA #$00
        STA $2800,X
        STA $2900,X
        JMP UP
HCLONE  LDA HX
        STA HBX
        LDA HXH
        STA HBH
        LDA HY
        STA HBY
        RTS
HINDEX  LDY #$00
        STY $1D
        ASL A
        ROL $1D
        ASL A
        ROL $1D
        ASL A
        ROL $1D
        STA $1C
        LDA $1D
        ORA #$A0
        STA $1D
        RTS
HGSHOW  LDA BCENDHI
        CMP #$A0
        BCS HGBAD
        STX HSTACK
        PHP
        SEI
        JSR HPTR
HSAVE   LDA ($1C),Y
        STA $C005
        STA ($10),Y
        STA $C004
        LDA #$00
        STA ($1C),Y
        INY
        BNE HSAVE
        INC $1D
        INC $11
        LDA $1D
        CMP #$60
        BNE HSAVE
        STY HIROW
HNEXT   LDA HIROW
        CMP HCOUNT
        BEQ HVIEW
        JSR HINDEX
        LDY #$07
HLOAD   JSR AHEAP
        STA HX,Y
        DEY
        BPL HLOAD
        LDA HKIND
        BEQ HSTRAIGHT
        LDX #$02
HKEEP   LDA HX,X
        STA HORG,X
        LDA HBX,X
        STA HEND,X
        DEX
        BPL HKEEP
        LDA HY
        STA HBY
        JSR HDRAW
        LDA HENDY
        STA HBY
        JSR HDRAW
        LDA HORG
        STA HBX
        LDA HORGH
        STA HBH
        JSR HDRAW
        LDA HORGY
        STA HBY
HSTRAIGHT JSR HDRAW
        INC HIROW
        JMP HNEXT
HVIEW   STA $C00C
        STA $C057
        STA $C052
        STA $C055
        STA $C050
HWAIT   LDA $C000
        BPL HWAIT
        BIT $C010
        STA $C051
        STA $C054
        STA $C056
        STA $C00D
        JSR HPTR
HREST   JSR ASTAGE
        STA ($1C),Y
        INY
        BNE HREST
        INC $1D
        INC $11
        LDA $1D
        CMP #$60
        BNE HREST
        PLP
        LDX HSTACK
        JMP HGOK
HPTR    LDY #$00
        STY $10
        STY $1C
        LDA #$40
        STA $1D
        LDA #$A0
        STA $11
        RTS
; Integer Bresenham, dx and dy unsigned, signed 16-bit error.
HDRAW   SEC
        LDA HBX
        SBC HX
        STA HDX
        LDA HBH
        SBC HXH
        STA HDXH
        LDX #$01
        BCS HXPOS
        LDX #$FF
        SEC
        LDA #$00
        SBC HDX
        STA HDX
        LDA #$00
        SBC HDXH
        STA HDXH
HXPOS   STX HSX
        SEC
        LDA HBY
        SBC HY
        LDX #$01
        BCS HYPOS
        EOR #$FF
        ADC #$01
        LDX #$FF
HYPOS   STX HSY
        STA HDY
        SEC
        LDA HDX
        SBC HDY
        STA HERR
        LDA HDXH
        SBC #$00
        STA HERRH
HSTEP   JSR HPIX
        LDA HX
        CMP HBX
        BNE HDELTA
        LDA HXH
        CMP HBH
        BNE HDELTA
        LDA HY
        CMP HBY
        BNE HDELTA
        RTS
HDELTA  LDA HERR
        ASL A
        STA HTWO
        LDA HERRH
        ROL A
        STA HTWOH
        CLC
        LDA HTWO
        ADC HDY
        LDA HTWOH
        ADC #$00
        BMI HSKIPX
        SEC
        LDA HERR
        SBC HDY
        STA HERR
        LDA HERRH
        SBC #$00
        STA HERRH
        LDA HSX
        BMI HNEG
        INC HX
        BNE HSKIPX
        INC HXH
        JMP HSKIPX
HNEG    LDA HX
        BNE HDEC
        DEC HXH
HDEC    DEC HX
HSKIPX  SEC
        LDA HDX
        SBC HTWO
        LDA HDXH
        SBC HTWOH
        BMI HSTEP
        CLC
        LDA HERR
        ADC HDX
        STA HERR
        LDA HERRH
        ADC HDXH
        STA HERRH
        CLC
        LDA HY
        ADC HSY
        STA HY
        JMP HSTEP
HPIX    LDA HY
        AND #$07
        ASL A
        ASL A
        ORA #$40
        STA $1D
        LDA HY
        AND #$38
        LSR A
        LSR A
        LSR A
        LSR A
        PHP
        ORA $1D
        STA $1D
        LDA HY
        LSR A
        LSR A
        LSR A
        LSR A
        LSR A
        LSR A
        TAY
        LDA HROWS,Y
        PLP
        BCC HBASE
        ORA #$80
HBASE   STA $1C
        LDY #$00
        LDA HX
        LDX HXH
        BEQ HDIV
        LDY #$24
        CLC
        ADC #$04
HDIV    CMP #$07
        BCC HBIT
        SBC #$07
        INY
        BNE HDIV
HBIT    TAX
        LDA HMASK,X
        LDX HINK
        BEQ HERASE
        ORA ($1C),Y
        STA ($1C),Y
        RTS
HERASE  EOR #$FF
        AND ($1C),Y
        STA ($1C),Y
        RTS
HROWS   DFB $00,$28,$50
HMASK   DFB $01,$02,$04,$08,$10,$20,$40
HX DFB $00
HXH DFB $00
HY DFB $00
HBX DFB $00
HBH DFB $00
HBY DFB $00
HKIND DFB $00
HINK DFB $00
HORG DFB $00
HORGH DFB $00
HORGY DFB $00
HEND DFB $00
HENDH DFB $00
HENDY DFB $00
HDX DFB $00
HDXH DFB $00
HDY DFB $00
HSX DFB $00
HSY DFB $00
HERR DFB $00
HERRH DFB $00
HTWO DFB $00
HTWOH DFB $00
HSTACK DFB $00
HIROW DFB $00
HCOUNT DFB $00
HPEN DFB $01
