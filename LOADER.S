        ORG $0800
ASRC PHP
        SEI
        STA $C003
        LDA ($08),Y
        STA $C002
        PLP
        ORA #$00
        RTS
FETCH   LDA $07
        CMP #$C0
        BCC FSAFE
        LDA #$02
        JMP FAIL
FSAFE   LDY #$00
        PHP
        SEI
        STA $C003
        LDA ($06),Y
        STA $C002
        PLP
        INC $06
        BNE FOK
        INC $07
FOK     NOP
        ORA #$00
        RTS
AOUT PHP
        SEI
        STA $C003
        LDA ($0A),Y
        STA $C002
        PLP
        ORA #$00
        RTS
ASTAGE PHP
        SEI
        STA $C003
        LDA ($10),Y
        STA $C002
        PLP
        ORA #$00
        RTS
AHEAP PHP
        SEI
        STA $C003
        LDA ($1C),Y
        STA $C002
        PLP
        ORA #$00
        RTS
LIBINIT LDX #$7F
        LDA #$00
LIBZERO STA $2E80,X
        DEX
        BPL LIBZERO
        RTS
MODCOMMAND LDX #$00
MCL     LDA $2000,X
        JSR UPPER
        CMP MCNAME,X
        BNE MCUN
        INX
        CPX #$08
        BNE MCL
        PLA
        PLA
        PLA
        PLA
        JMP SHOWMODS
MCUN    LDX #$00
MCUL    LDA $2000,X
        JSR UPPER
        CMP MUNAME,X
        BNE NOTMOD
        INX
        CPX #$07
        BNE MCUL
        PLA
        PLA
        PLA
        PLA
        LDY #$00
MCREAD  LDA $2000,X
        JSR UPPER
        INY
        CPY #$0D
        BCC DIST34
        JMP SYNTAX
DIST34 NOP
        STA $1B00,Y
        INX
        CMP #$00
        BNE MCREAD
        DEY
        STY MODLEN
        JSR FINDMOD
        BCS DIST35
        JMP SYNTAX
DIST35 NOP
        LDA #$00
        JSR FLAGS
        JMP DISKOK
NOTMOD  RTS
MCNAME  DFB $4D,$4F,$44,$55,$4C,$45,$53,$00
MUNAME  DFB $55,$4E,$4C,$4F,$41,$44,$20
; Header bytes magic, slot, version, export count, name (12), export records
BASES   DFB $3A,$3B,$3C,$44,$4C
PAGES   DFB $01,$01,$08,$08,$04
LIBPTR  LDA #$00
        STA $1C
        LDA BASES,X
        STA $1D
        RTS
SHOWMODS LDX #$00
NEXTMOD LDA $2E80,X
        BEQ NOSHOW
        JSR LIBPTR
        STX MODINDEX
        LDY #$04
SHOWLABEL LDA ($1C),Y
        BEQ SHOWSIZE
        JSR CHAR
        INY
        CPY #$10
        BNE SHOWLABEL
SHOWSIZE LDA #$20
        JSR CHAR
        LDX MODINDEX
        LDY PAGES,X
        LDA #$00
        JSR DECOUT
        JSR CR
        LDX MODINDEX
NOSHOW  INX
        CPX #$05
        BNE NEXTMOD
        JMP PROMPT
FINDMOD LDX #$00
MODSCAN LDA $2E80,X
        BEQ SKIPMOD
        JSR LIBPTR
        JSR MATCHNAME
        BCS HIT
SKIPMOD INX
        CPX #$05
        BNE MODSCAN
        CLC
HIT     RTS
MATCHNAME STX MODINDEX
        LDY #$04
        LDX #$00
TESTNAME LDA ($1C),Y
        BEQ NAMEEND
        CMP $1B01,X
        BNE WRONG
        INX
        INY
        CPY #$10
        BNE TESTNAME
NAMEEND CPX MODLEN
        BNE WRONG
        LDX MODINDEX
        SEC
        RTS
WRONG   LDX MODINDEX
        CLC
        RTS
FLAGS   STA $2E80,X
        LDY BASES,X
        PHA
        LDA PAGES,X
        TAX
        PLA
FLAGONE STA $2E80,Y
        INY
        DEX
        BNE FLAGONE
        RTS
LIBIMPORT STY MODLEN
        JSR FINDMOD
        BCC DIST36
        JMP ALREADY
DIST36 NOP
        LDA MODLEN
        CMP #$0C
        BCC DIST37
        JMP FALLBACK
DIST37 NOP
        LDX #$00
EXTLOOP STX EXTNUM
        LDY MODLEN
        LDA #$2E
        STA $1B01,Y
        LDA EXTS,X
        STA $1B02,Y
        LDA EXTB,X
        STA $1B03,Y
        LDA EXTC,X
        STA $1B04,Y
        TYA
        CLC
        ADC #$04
        STA $1B00
        JSR $BF00
        DFB $C8
        DA OPENP
        BIT $C082
        BCC LOADELF
        CMP #$46
        BEQ DIST38
        JMP DISKERR
DIST38 NOP
        LDX EXTNUM
        INX
        CPX #$03
        BNE EXTLOOP
FALLBACK CLC
        RTS
LOADELF LDA REFNO
        STA IOREF
        STA CLOSEREF
        LDA #$09
        JSR GETDATA
        JSR SHUT
        LDA $1000
        CMP #$D2
        BEQ DIST39
        JMP SYNTAX
DIST39 NOP
        LDA $1002
        CMP #$E7
        BEQ DIST40
        JMP SYNTAX
DIST40 NOP
        LDX $1001
        CPX #$05
        BCC DIST41
        JMP SYNTAX
DIST41 NOP
        LDA $2E80,X
        BEQ DIST42
        JMP SYNTAX
DIST42 NOP
        LDA GOTL
        CMP #$00
        BEQ DIST43
        JMP SYNTAX
DIST43 NOP
        LDA GOTH
        CMP PAGES,X
        BEQ DIST44
        JMP SYNTAX
DIST44 NOP
        LDA $1003
        CMP #$15
        BCC DIST45
        JMP SYNTAX
DIST45 NOP
        LDA #$00
        STA $1C
        LDA #$10
        STA $1D
        JSR MATCHNAME
        BCS DIST46
        JMP SYNTAX
DIST46 NOP
        JSR LIBPTR
        LDA $1D
        STA $1F
        CLC
        ADC PAGES,X
        STA PAGELIMIT
        LDY #$00
OBJSCAN LDA $2C00,Y
        CMP $1F
        BCC OBJNEXT
        CMP PAGELIMIT
        BCS DIST47
        JMP SYNTAX
DIST47 NOP
OBJNEXT INY
        BNE OBJSCAN
        LDA #$10
        STA $1D
        STY $1E
CPYMOD  LDA ($1C),Y
        STA ($1E),Y
        INY
        BNE CPYMOD
        INC $1D
        INC $1F
        LDA $1F
        CMP PAGELIMIT
        BNE CPYMOD
        LDA #$01
        JSR FLAGS
ALREADY SEC
        RTS
EXTS    DFB $4C,$44,$50
EXTB    DFB $49,$52,$59
EXTC    DFB $42,$56,$43
; Look up the name in the compiler's intern table
EXTCALL LDA $1E80,X
        BEQ SHORTEXT
        JMP SYNTAX
SHORTEXT TXA
        LDX #$00
        STX $1F
        ASL A
        ASL A
        ROL $1F
        ASL A
        ROL $1F
        STA $1E
        LDA $1F
        ORA #$70
        STA $1F
        LDY CONTEXT
        CPY #$FF
        BEQ FINDLIB
        LDX CONTEXT
FINDLIB LDA $2E80,X
        BEQ NEXTLIB
        JSR LIBPTR
        LDY #$03
        LDA ($1C),Y
        STA REMAIN
        LDA #$10
        STA $1C
EXPMORE LDA REMAIN
        BEQ NEXTLIB
        LDY #$07
CMPNAME LDA ($1C),Y
        CMP ($1E),Y
        BNE NEXTEXP
        DEY
        BPL CMPNAME
        LDA PARAMS
        CMP #$FF
        BNE EXPARGS
        RTS
EXPARGS LDY #$08
        LDA ($1C),Y
        CMP PARAMS
        BEQ DIST48
        JMP ALTARGS
DIST48 NOP
        CPX #$00
        BEQ INLINE
        LDA #$1D
        JSR PUT
        LDY #$09
        LDA ($1C),Y
        JSR PUT
        LDY #$0A
        LDA ($1C),Y
        JMP PUT
INLINE  LDY #$09
        LDA ($1C),Y
        STA $1C
        LDY #$00
        LDA ($1C),Y
        STA REMAIN
        INC $1C
BYTECOPY LDY #$00
        LDA ($1C),Y
        JSR PUT
        INC $1C
        DEC REMAIN
        BNE BYTECOPY
        RTS
NEXTEXP CLC
        LDA $1C
        ADC #$0B
        STA $1C
        DEC REMAIN
        JMP EXPMORE
NEXTLIB LDY CONTEXT
        CPY #$FF
        BEQ LONGER29
        JMP SYNTAX
LONGER29 NOP
        INX
        CPX #$05
        BEQ LONGER30
        JMP FINDLIB
LONGER30 NOP
        JMP SYNTAX
MODINDEX DFB $00
MODLEN DFB $00
EXTNUM DFB $00
PAGELIMIT DFB $00
REMAIN DFB $00

CHECKDEC LDX CUR
SCANDIG LDA $2000,X
        CMP #$45
        BEQ REAL
        CMP #$65
        BEQ REAL
        CMP #$2E
        BEQ REAL
        CMP #$30
        BCC NODOT
        CMP #$3A
        BCS NODOT
        INX
        BNE SCANDIG
NODOT   RTS
REAL    LDA INPUTTING
        BEQ DIST49
        JMP SYNTAX
DIST49 JSR AUTOMATH
        PLA
        PLA
        LDA #$1F
        JSR PUT
        LDA #$00
        STA DOTS
        STA NDIG
REALMORE LDX CUR
        LDA $2000,X
        CMP #$2E
        BEQ DOT
        CMP #$30
        BCC REALEND
        CMP #$3A
        BCS REALEND
        INC NDIG
        JMP EMITD
DOT     INC DOTS
EMITD   JSR PUT
        INC CUR
        JMP REALMORE
REALEND JMP EXPTEST
REALFIN LDA NDIG
        CMP #$0C
        BCC DIST50
        JMP SYNTAX
DIST50 LDA DOTS
        CMP #$01
        BEQ DIST51
        JMP SYNTAX
DIST51 LDA #$00
        JMP PUT
DOTS    DFB $00
NDIG    DFB $00

CONTEXT DFB $FF
CTXTEMP DFB $00

PICONST PLA
        LDA $2100
        CMP #$50
        BEQ LONGER31
        JMP SYNTAX
LONGER31 NOP
        LDA $2101
        CMP #$49
        BEQ LONGER32
        JMP SYNTAX
LONGER32 NOP
        LDA $2102
        BEQ LONGER33
        JMP SYNTAX
LONGER33 NOP
        LDA #$00
        STA PIPOS
PIBYTE  LDX PIPOS
        LDA PIDATA,X
        JSR PUT
        INC PIPOS
        LDA PIPOS
        CMP #$0D
        BNE PIBYTE
        RTS
PIPOS   DFB $00
PIDATA  DFB $1F,$33,$2E,$31,$34,$31,$35,$39,$32,$36,$35,$34,$00

