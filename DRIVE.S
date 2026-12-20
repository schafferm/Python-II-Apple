; A drive prefix is resolved to the current volume every time.
BOOTSLOT DFB $00
CATARG  LDA $2007
        BEQ CATGO
        CMP #$20
        BEQ CATGO
        CMP #$2C
        BNE CATNOT
CATGO   PLA
        PLA
        JMP CATALOG
CATNOT  RTS
DPATH   LDY $1B00
        CPY #$03
        BCC DRTS
        LDA $1B01
        CMP #$53
        BEQ DSLOT
        CMP #$44
        BNE DTAIL
        LDA $1B03
        CMP #$3A
        BNE DTAIL
        LDA $1B02
        PHA
        LDX #$00
DSHIFT  LDA $1B04,X
        STA $1B01,X
        INX
        CPX $1B00
        BCC DSHIFT
        PLA
        JMP DNUMBER
DTAIL   LDA $1AFE,Y
        CMP #$2C
        BNE DRTS
        LDA $1AFF,Y
        CMP #$44
        BNE DRTS
        LDA $1B00,Y
DNUMBER DEC $1B00
        DEC $1B00
        DEC $1B00
        CMP #$32
        BEQ DSECOND
        CMP #$31
        BNE DBAD
DRTS    RTS
DBAD    LDA #$40
        JMP DISKERR
DSLOT   LDA $1B03
        CMP #$3A
        BNE DTAIL
        LDA $1B02
        CMP #$31
        BCC DBAD
        CMP #$38
        BCS DBAD
        ASL A
        ASL A
        ASL A
        ASL A
        AND #$70
        PHA
        LDX #$00
DSS     LDA $1B04,X
        STA $1B01,X
        INX
        CPX $1B00
        BCC DSS
        DEC $1B00
        DEC $1B00
        DEC $1B00
        PLA
        BNE DRESOLVE
DSECOND LDA BOOTSLOT
        BEQ DNODISK
        ORA #$80
DRESOLVE STA DUNIT
        JSR $BF00
        DFB $C5
        DA DONLINE
        BIT $C082
        BCC DOK
        JMP DISKERR
DNODISK LDA #$28
        JMP DISKERR
DOK     LDA DVOL
        AND #$0F
        BEQ DNODISK
        TAX
        INX
        STX DLEN
        CLC
        ADC $1B00
        ADC #$02
        CMP #$40
        BCS DBAD
        TAY
        LDX $1B00
        BEQ DROOT
DCOPY   LDA $1B00,X
        STA $1B00,Y
        DEY
        DEX
        BNE DCOPY
        LDA #$2F
        STA $1B00,Y
        LDA DLEN
        SEC
        ADC $1B00
        BNE DNAME
DROOT   LDA DLEN
DNAME   STA $1B00
        LDA #$2F
        STA $1B01
        LDX DLEN
        DEX
DVNAME  LDA DVOL,X
        STA $1B01,X
        DEX
        BNE DVNAME
        RTS
DLEN    DFB $00
DONLINE DFB $02
DUNIT   DFB $00
        DA DVOL
DVOL    DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
; Compile a source stream directly from ProDOS. No raw RAM disk writes.
XCMD    LDX #$04
XTEST   LDA $2000,X
        JSR UPPER
        CMP XWORD,X
        BNE XRET
        DEX
        BPL XTEST
        LDX #$00
XPATH   LDA $2005,X
        BEQ XSET
        JSR UPPER
        STA $1B01,X
        INX
        CPX #$40
        BCC XPATH
        JMP SYNTAX
XSET    STX $1B00
        JSR DPATH
        JSR $BF00
        DFB $C8
        DA XOPEN
        BIT $C082
        BCC XREADY
        JMP DISKERR
XREADY  LDA XREF
        STA XRDREF
        LDA #$00
        STA XPOS
        STA XRCOUNT
        STA XRCOUNTH
        STA XEOF
        JSR RESET
        JMP CRUN
XCLOSE  LDA XREF
        BEQ XRET
        STA XCLREF
        LDA #$00
        STA XREF
        JSR $BF00
        DFB $CC
        DA XCL
        BIT $C082
XRET    RTS
NEXTLINE LDA XREF
        BNE XLINE
        JMP ATEND
XLINE   LDX #$00
XGET    LDA XEOF
        BNE XFINAL
        LDA XRCOUNT
        ORA XRCOUNTH
        BNE XBYTE
        STX XSAV
        JSR $BF00
        DFB $CA
        DA XREAD
        BIT $C082
        LDX XSAV
        BCC XFILL
        CMP #$4C
        BEQ XFIN
        JMP DISKERR
XFILL   LDA XRCOUNT
        ORA XRCOUNTH
        BEQ XFIN
        LDA #$00
        STA XPOS
        LDA #$94
        STA XHIGH
XBYTE   LDA XRCOUNT
        BNE XDEC
        DEC XRCOUNTH
XDEC    DEC XRCOUNT
XPOSINS LDA $9400
        INC XPOS
        BNE XLS
        INC XHIGH
XLS     AND #$7F
        CMP #$0D
        BEQ XEND
        CMP #$0A
        BEQ XEND
        CMP #$20
        BCC XERR
        CPX #$7F
        BCS XERR
        STA $2000,X
        INX
        BNE XGET
XERR    JMP SYNTAX
XEND    CPX #$00
        BEQ XGET
        BNE XFINAL
XFIN    INC XEOF
XFINAL  LDA #$00
        STA $2000,X
        TXA
        RTS
XWORD DFB $58,$52,$55,$4E,$20
XOPEN DFB $03,$00,$1B,$00,$98
XREF DFB $00
XREAD DFB $04
XRDREF DFB $00,$00,$94,$00,$04
XRCOUNT DFB $00
XRCOUNTH DFB $00
XCL DFB $01
XCLREF DFB $00
XSAV DFB $00
XEOF DFB $00
SHOWSMALL CMP #$03
        BEQ SHN
        LDA $2800,X
        BEQ SHF
        LDY #$00
        BEQ SHSM
SHF     LDY #$05
        BNE SHSM
SHN     LDY #$0B
SHSM    LDA TXTTAB,Y
        BEQ SHEND
        JSR CHAR
        INY
        BNE SHSM
SHEND   JMP $1003
NEWCTOR LDY #$00
        JSR MATCHCTOR
        BCS MAKEKW
        LDY #$05
        JSR MATCHCTOR
        BCC NOTCTOR
        JSR PEEK
        LDX #$21
        JSR WORD
        BCC JX25322
        JMP MAKEVEC
JX25322 NOP
        JSR PEEK
        CMP #$29
        BEQ JX25323
        JMP NOLIST
JX25323 NOP
        PLA
        PLA
        INC CUR
        LDA #$18
        JSR PUT
        LDA #$00
        JMP PUT
NOLIST  JMP SYNTAX
NOTCTOR JMP PEEK
MATCHCTOR LDX CUR
        LDA #$05
        STA MTLEFT
MCLOOP  LDA $2000,X
        JSR UPPER
        CMP CTWORDS,Y
        BNE MCMISS
        INX
        INY
        DEC MTLEFT
        BNE MCLOOP
        STX CUR
        SEC
        RTS
MCMISS  CLC
        RTS
MTLEFT  DFB $00
CTWORDS DFB $44,$49,$43,$54,$28,$4C,$49,$53,$54,$28
MAKEKW  PLA
        PLA
        LDA #$00
        PHA
KWNEXT  JSR PEEK
        CMP #$29
        BEQ KWDONE
        JSR LETTERQ
        BCC NOLIST
        LDA #$12
        JSR PUT
KWLET   LDX CUR
        LDA $2000,X
        JSR UPPER
        JSR ALNUM
        BCC KWEQ
        LDX CUR
        LDA $2000,X
        JSR PUT
        INC CUR
        JMP KWLET
KWEQ    LDA #$00
        JSR PUT
        JSR PEEK
        CMP #$3D
        BEQ JX25324
        JMP NOLIST
JX25324 NOP
        INC CUR
        JSR EXPR
        PLA
        CLC
        ADC #$02
        PHA
        JSR PEEK
        CMP #$29
        BEQ KWDONE
        CMP #$2C
        BEQ JX25325
        JMP NOLIST
JX25325 NOP
        INC CUR
        JMP KWNEXT
KWDONE  INC CUR
        LDA #$2D
        JSR PUT
        PLA
        JMP PUT
MAKEVEC PLA
        PLA
        JSR PEEK
        CMP #$28
        BEQ JX25326
        JMP NOLIST
JX25326 NOP
        INC CUR
        JSR EXPR
        JSR PEEK
        CMP #$2C
        BEQ VECSECOND
        JSR PUSHZERO
        JSR SWAP
        JMP VECDEFAULT
VECSECOND INC CUR
        JSR EXPR
        JSR PEEK
        CMP #$2C
        BNE VECDEFAULT
        INC CUR
        JSR EXPR
        JMP VECDONE
VECDEFAULT LDA #$01
        JSR PUT
        LDA #$01
        JSR PUT
        LDA #$00
        JSR PUT
VECDONE JSR RIGHT
        JSR RIGHT
        LDA #$67
        JMP PUT
RANGEVECTOR JSR ALLOC
        JSR POP
        JSR POP
        JSR POP
        LDA $2D00,X
        AND $2D01,X
        AND $2D02,X
        CMP #$01
        BNE VECERROR
        LDA $2802,X
        ORA $2902,X
        BEQ VECERROR
        LDY #$FF
        LDA #$01
        STA ($14),Y
        INY
VECCMP  LDA $2800,X
        CMP $2801,X
        BNE VECSUB
        LDA $2900,X
        CMP $2901,X
        BEQ VECEND
VECSUB  LDA $2800,X
        CMP $2801,X
        LDA $2900,X
        SBC $2901,X
        BVC VECSIGN
        EOR #$80
VECSIGN EOR $2902,X
        BPL VECEND
        INY
        CPY #$7F
        BCS VECERROR
        LDA $2800,X
        STA ($14),Y
        TYA
        ORA #$80
        TAY
        LDA $2900,X
        STA ($14),Y
        TYA
        AND #$7F
        TAY
        CLC
        LDA $2800,X
        ADC $2802,X
        STA $2800,X
        LDA $2900,X
        ADC $2902,X
        STA $2900,X
        BVC VECCMP
VECEND  TYA
        LDY #$00
        STA ($14),Y
        JMP OBJUP
VECERROR JMP TYPEERR
DETAILERR LDA ERR
        CMP #$0A
        BCC DTERET
        CMP #$0D
        BCS DTERET
        SEC
        SBC #$0A
        TAX
        LDA DETKEY,X
        TAX
DTMORE  LDA KEYTABLE,X
        BEQ DTECR
        JSR CHAR
        INX
        BNE DTMORE
DTECR   JMP CR
DTERET  RTS
DETKEY DFB $17,$22,$2B

; 80 columns, even cells in auxiliary page one, odd cells in main.
TEXT80    STA $C051
        STA $C054
        STA $C00D
        STA $C00E
        LDA #$50
        STA $21
        LDA #$00
        STA $24
        STA $25
        LDA #$18
        STA $23
        LDX #$00
        BEQ WBOTH
PRINT80    CMP #$8D
        BEQ WCR
        CMP #$88
        BEQ WBACK
        CMP #$A0
        BCC WRET
        PHA
        LDX $25
        JSR WADDR
        JSR WSELECT
        PLA
        STA ($28),Y
        JSR WMAIN
        INC $24
        LDA $24
        CMP #$50
        BCC WRET
WCR     LDA #$00
        STA $24
        INC $25
        LDA $25
        CMP #$18
        BCC WRET
        DEC $25
        LDX #$01
WBOTH   TXA
        PHA
        JSR WBANK
        PLA
        TAX
        STA $C001
        STA $C055
        JSR WBANK
WMAIN   STA $C054
        STA $C000
WRET    RTS
WBACK   LDA $24
        BNE WDEC
        LDA $25
        BEQ WRET
        DEC $25
        LDA #$50
        STA $24
WDEC    DEC $24
        RTS
WSELECT LDA $24
        LSR A
        TAY
        BCS WRET
        STA $C001
        STA $C055
        RTS
; X=0 clears both windows, X=1 scrolls by a row.
WBANK   CPX #$00
        BEQ WBLANK
        DEX
        JSR WADDR
WROW    LDA $28
        STA $2A
        LDA $29
        STA $2B
        INX
        JSR WADDR
        LDY #$27
WCOPY   LDA ($28),Y
        STA ($2A),Y
        DEY
        BPL WCOPY
        CPX #$17
        BCC WROW
WBLANK  JSR WADDR
        LDY #$27
        LDA #$A0
WFILL   STA ($28),Y
        DEY
        BPL WFILL
        INX
        CPX #$18
        BCC WBLANK
        RTS
WADDR   LDA WLO,X
        STA $28
        LDA WHI,X
        STA $29
        RTS
WLO DFB $00,$80,$00,$80,$00,$80,$00,$80,$28,$A8,$28,$A8,$28,$A8,$28,$A8,$50,$D0,$50,$D0,$50,$D0,$50,$D0
WHI DFB $04,$04,$05,$05,$06,$06,$07,$07,$04,$04,$05,$05,$06,$06,$07,$07,$04,$04,$05,$05,$06,$06,$07,$07
SQTAG   LDA $19
        CMP #$30
        BCC SEQFAIL
        LDY #$FF
        LDA ($18),Y
        BEQ SQRETURN
        CMP #$04
        BEQ SQRETURN
        CMP #$03
        BEQ SQLIST
        CMP #$01
        BNE SEQFAIL
SQLIST  LDA #$01
SQRETURN RTS
SEQFAIL  JMP TYPEERR
SQNEXT  DFB $00
SQKIND  DFB $00
SQDEST  DFB $00
SQN     DFB $00
SQI     DFB $00
SEQLEN   DFB $00
SQOFF   DFB $00
AUTOMATH LDA $2E83
        BNE AMEND
        LDY #$04
AMCOPY  LDA AMNAME,Y
        STA $1B00,Y
        DEY
        BNE AMCOPY
        LDY #$04
        JMP ENSURE
AMEND   RTS
AMNAME  DFB $00,$4D,$41,$54,$48
SQTYPE  CMP #$30
        BCC SQDONE2
        STA $17
        LDY #$FF
        LDA ($16),Y
        CMP #$07
        BEQ SQINT32
        SEC
        RTS
SQINT32 CLC
SQDONE2 RTS
