        ORG $5000
EXPLAIN LDX ERR
        CPX #$05
        BCC EXRET
        CPX #$0A
        BCS EXRET
        LDA EXIDS,X
        TAX
EXMORE  LDA EXTEXT,X
        BEQ EXDONE
        JSR CHAR
        INX
        BNE EXMORE
EXDONE  JMP CR
EXRET   RTS
EXIDS   DFB $00,$00,$00,$00,$00,$00,$0A,$18,$2A,$30
EXTEXT  DFB $4E,$61,$6D,$65,$45,$72,$72,$6F,$72,$00,$4F,$76,$65,$72,$66,$6C,$6F,$77,$45,$72,$72,$6F,$72,$00,$5A,$65,$72,$6F,$44,$69,$76,$69,$73,$69,$6F,$6E,$45,$72,$72,$6F,$72,$00,$42,$72,$65,$61,$6B,$00,$54,$79,$70,$65,$2F,$49,$6E,$64,$65,$78,$00
; 24 KB staging uses the unused instruction bank then the main scratch area.
STAGEW  PHA
        LDA $11
        CMP #$C0
        BCS MSW
        PLA
        STA $C005
        STA ($10),Y
        STA $C004
        RTS
MSW     JSR STAGEGUARD
        CMP #$C8
        BCC MSNORMAL
        CMP #$D0
        BCS MSNORMAL
        JMP CELLSTAGE
MSNORMAL NOP
        SEC
        SBC #$2C
        STA $11
        PLA
        STA ($10),Y
        JMP MSTBACK
STAGER  LDA $11
        CMP #$C0
        BCS MSR
        JMP ASTAGE
MSR     CMP #$C8
        BCC MRNORMAL
        CMP #$D0
        BCS MRNORMAL
        JMP CELLREAD
MRNORMAL SEC
        SBC #$2C
        STA $11
        LDA ($10),Y
MSTBACK PHA
        CLC
        LDA $11
        ADC #$2C
        STA $11
        PLA
        RTS
SAVEALL JSR $BF00
        DFB $C0
        DA CREATEP
        BIT $C082
        BCC SAVENEW
        JMP DISKERR
SAVENEW JSR OPENIT
SAVECHUNK LDA #$94
        STA $11
        STA BUFHI
        LDA #$00
        STA $10
        TAY
SAVEBYTE JSR ASRC
        BNE SAVECHAR
        LDA #$0D
SAVECHAR STA ($10),Y
        JSR INCSTAGE
        JSR ADVANCE
        JSR ATEND
        BEQ FLUSH
        LDA $11
        CMP #$9C
        BNE SAVEBYTE
FLUSH   LDA $10
        STA REQL
        LDA $11
        SEC
        SBC #$94
        STA REQH
        JSR $BF00
        DFB $CB
        DA IOP
        BIT $C082
        BCS SFAIL
        JSR ATEND
        BNE SAVECHUNK
        CLC
SFAIL   JSR SHUT
        JMP DISKOK
LOADALL JSR OPENIT
        JSR FIRST
        JSR STAGE
        LDA #$00
        STA NEWLEN
        STA NEWLENH
        STA LWIDTH
        STA LPART
LREAD   LDA #$10
        STA BUFHI
        LDA #$00
        STA REQL
        LDA LPART
        CMP #$0B
        BNE LDO
        INC REQL
LDO     LDA #$08
        STA REQH
        JSR $BF00
        DFB $CA
        DA IOP
        BIT $C082
        BCC LGOT
        CMP #$4C
        BNE LNOTEOF
        JMP LALL
LNOTEOF SEC
        JMP SHUT
LGOT    LDA GOTH
        CMP #$08
        BNE LSTART
        LDA GOTL
        BNE LTOOBIG
LSTART  LDA #$00
        STA $12
        LDA #$10
        STA $13
        LDY #$00
        LDX LWIDTH
LNEXT   LDA $13
        SEC
        SBC #$10
        CMP GOTH
        BNE LBYTE
        LDA $12
        CMP GOTL
        BEQ LPASS
LBYTE   LDA ($12),Y
        AND #$7F
        CMP #$0D
        BEQ LEOL
        CMP #$0A
        BEQ LEOL
        CMP #$20
        BCC LINVALID
        CPX #$7F
        BCS LINVALID
        INX
        JSR LPACK
        JMP LMOVE
LEOL    JSR LENDLINE
LMOVE   INC $12
        BNE LNEXT
        INC $13
        JMP LNEXT
LPASS   STX LWIDTH
        INC LPART
        LDA LPART
        CMP #$0C
        BEQ LALL
        LDA GOTH
        CMP #$08
        BNE LALL
        JMP LREAD
LTOOBIG CLC
        JSR SHUT
        JMP SRCFULL
LINVALID CLC
        JSR SHUT
        JMP SYNTAX
LALL    CLC
        JSR SHUT
        LDX LWIDTH
        LDY #$00
        JSR LENDLINE
        LDA $09
        CMP #$80
        BCC LFITS
        LDA $08
        BEQ LFITS
        JMP SRCFULL
LFITS   LDA $08
        STA TAIL
        LDA $09
        STA TAILH
        LDA NEWLEN
        STA COUNT
        LDA NEWLENH
        STA COUNTH
        JSR FIRST
        JSR STAGE
        JSR RESTTAIL
        JSR RESET
        LDA #$00
        STA RECORD
        STA LASTBC
        STA LASTBCH
        JMP DISKOK
LENDLINE CPX #$00
        BEQ LFIN
        LDX #$00
        INC NEWLEN
        BNE LPZERO
        INC NEWLENH
LPZERO  LDA #$00
LPACK   JSR STAGEW
        JSR INCSTAGE
        JSR ADVANCE
LFIN    RTS
LWIDTH  DFB $00
LPART   DFB $00
; Short immutable strings and wide integers in 112 reusable 48-byte auxiliary cells.
; Stored tags $80..$EF represent cells. Reconstitute a page on operand load.
COMPACT LDA $2D00,X
        CMP #$36
        BCC CRET
        JSR ISCELL
        BCS CRET
        STA $15
        STY CSLOT
        LDY #$FF
        LDA ($14),Y
        BEQ COK
        CMP #$07
        BNE CBACK
COK     STA CKIND
        INY
        LDA ($14),Y
        CMP #$2F
        BCS CBACK
        STA CLEN
        JSR CMARK
        LDY #$00
CFIND   LDA $2F40,Y
        BEQ CCHOOSE
        INY
        CPY #$70
        BNE CFIND
CBACK   LDY CSLOT
CRET    RTS
CCHOOSE TYA
        JSR ENCCELL
        STA $2D00,X
        JSR CELLADDR
        LDY #$2F
        LDA CKIND
        PHP
        SEI
        STA $C005
        STA ($1C),Y
        LDY CLEN
CCOPY   LDA ($14),Y
        STA ($1C),Y
        DEY
        BPL CCOPY
        STA $C004
        PLP
        LDY CSLOT
        RTS
CELLADDR JSR DECCELL
        STA CCELL
        LDA #$00
        STA $1D
        LDA CCELL
        ASL A
        CLC
        ADC CCELL
        ROL $1D
        ASL A
        ROL $1D
        ASL A
        ROL $1D
        ASL A
        ROL $1D
        ASL A
        ROL $1D
        STA $1C
        LDA $1D
        CLC
        ADC #$09
        STA $1D
        RTS
EXPANDOBJ JSR CELLADDR
        JSR ALLOC
        LDY #$2F
        JSR AHEAP
        LDY #$FF
        STA ($14),Y
        LDY #$00
        JSR AHEAP
        TAY
CUNPACK JSR AHEAP
        STA ($14),Y
        DEY
        BPL CUNPACK
        JMP OBJUP
CMARK   STX CREG
        LDY #$6F
        LDA #$00
CCLEAR  STA $2F40,Y
        DEY
        BPL CCLEAR
        LDY #$00
CMV     LDA $2C00,Y
        JSR CMONE
        INY
        BNE CMV
CML     CPY LOGTOP
        BEQ CMSTACK
        LDA $2700,Y
        JSR CMONE
        INY
        JMP CML
CMSTACK LDY #$00
CMS     CPY CREG
        BEQ CMDONE
        LDA $2D00,Y
        JSR CMONE
        INY
        JMP CMS
CMDONE  LDX CREG
        RTS
CMONE   JSR ISCELL
        BCC CME
        JSR DECCELL
        TAX
        LDA #$01
        STA $2F40,X
CME     RTS
RCSTAT  LDX #$00
        JSR CMARK
        LDX #$00
RCNEXT  LDA RCLABEL,X
        BEQ RCTALLY
        JSR CHAR
        INX
        JMP RCNEXT
RCTALLY LDX #$6F
        LDA #$70
RCLOOP  SEC
        SBC $2F40,X
        DEX
        BPL RCLOOP
        LDY #$00
        JSR DECOUT
        JMP CR
CSLOT   DFB $00
CKIND   DFB $00
CLEN    DFB $00
CCELL   DFB $00
CREG    DFB $00
RCLABEL DFB $41,$55,$58,$20,$43,$45,$4C,$4C,$53,$20,$46,$52,$45,$45,$3A,$20,$00
; Python precedence and conditional value-preserving jumps.
EXPR    JSR LOGAND
ORLOOP  JSR PEEK
        LDX #$89
        JSR WORD
        BCC LOGEND
        LDA #$36
        JSR PUT
        LDA $0A
        PHA
        LDA $0B
        PHA
        JSR SKIPADDR
        JSR LOGAND
        PLA
        STA $0F
        PLA
        STA $0E
        JSR PATCH
        JMP ORLOOP
LOGAND  JSR LOGNOT
ANDLOOP JSR PEEK
        LDX #$8C
        JSR WORD
        BCC LOGEND
        LDA #$37
        JSR PUT
        LDA $0A
        PHA
        LDA $0B
        PHA
        JSR SKIPADDR
        JSR LOGNOT
        PLA
        STA $0F
        PLA
        STA $0E
        JSR PATCH
        JMP ANDLOOP
LOGEND  RTS
SKIPADDR LDA #$00
        JSR PUT
        LDA #$00
        JMP PUT
LOGNOT  JSR PEEK
        LDX #$90
        JSR WORD
        BCS NEGATED
        JMP COMPARE
NEGATED JSR LOGNOT
        LDA #$39
        JMP PUT
IDENTITY JSR PEEK
        LDX #$90
        JSR WORD
        PHP
        JSR BITOR
        LDA #$0C
        JSR PUT
        PLP
        BCC IDNUM
        LDA #$39
        JMP PUT
IDNUM   JMP TOBOOL
CONSTKEY LDX #$94
        JSR WORD
        BCC CFALSE
        LDA #$3A
        BNE CKEY
CFALSE  LDX #$99
        JSR WORD
        BCC CNONE
        LDA #$3B
        BNE CKEY
CNONE   LDX #$9F
        JSR WORD
        BCC LOGEND
        LDA #$3C
CKEY    TAX
        PLA
        PLA
        TXA
        JMP PUT
EQPREP  LDA $2CFE,X
        CMP #$03
        BEQ EQNONE
        LDA $2CFF,X
        CMP #$03
        BEQ EQNONE
        LDA $2CFE,X
        CMP #$02
        BNE EQSEC
        DEC $2CFE,X
EQSEC   LDA $2CFF,X
        CMP #$02
        BNE EQR
        DEC $2CFF,X
EQR     RTS
EQNONE  PLA
        PLA
        DEX
        LDA $2CFF,X
        CMP $2D00,X
        PHP
        LDA #$01
        STA $2CFF,X
        PLP
        BNE EQNNO
        JMP YES
EQNNO   JMP NO
EXTVM   CMP #$60
        BCC ORDVM
        JMP EXTRAVM
ORDVM   CMP #$3D
        BCC LOGVM
        JMP NEWVM
LOGVM   CMP #$3A
        BCC LOGCHECK
        LDY #$02
        CMP #$3C
        BNE LOGCONST
        INY
LOGCONST CMP #$3A
        BNE LOGFALSE
        LDA #$01
        BNE LOGSTORE
LOGFALSE LDA #$00
LOGSTORE STA $2800,X
        LDA #$00
        STA $2900,X
        TYA
        STA $2D00,X
        JMP TAGUP
LOGCHECK STA LKIND
        JSR POP
        LDA $2D00,X
        CMP #$04
        BCC LOGWORD
        STA $15
        LDY #$00
        LDA ($14),Y
        JMP LOGTRUTH
LOGWORD LDA $2800,X
        ORA $2900,X
LOGTRUTH BEQ LOGZERO
        LDA #$01
LOGZERO LDY LKIND
        CPY #$38
        BCS LOGCONV
        CPY #$37
        BNE LOGOR
        EOR #$01
LOGOR   CMP #$00
        BEQ LOGPASS
        INX
        JMP JUMP
LOGPASS JMP NOTZERO
LOGCONV CPY #$39
        BNE LOGNORMAL
        EOR #$01
LOGNORMAL LDY #$02
        JMP LOGSTORE
LKIND   DFB $00
SHNONE  LDY #$00
SHNL    LDA NONETXT,Y
        JSR CHAR
        INY
        CPY #$04
        BNE SHNL
        JMP LINE
NONETXT DFB $4E,$6F,$6E,$65
; Branch out of or restart the nearest loop. Chain exit patches through bytecode.
CONTROL JSR PEEK
        LDX #$CC
        JSR WORD
        BCS CDONE
        LDX #$A7
        JSR WORD
        BCS CBRK
        LDX #$AD
        JSR WORD
        BCS CCONT
        JMP MORECTL
CBRK    JSR FINDLOOP
        LDA #$09
        JSR PUT
        LDA $2FB0,X
        PHA
        LDA $0A
        STA $2FB0,X
        LDA $0B
        STA $2FD0,X
        PLA
        JSR PUT
        LDA CHAINHI
        JSR PUT
CDONE   PLA
        PLA
        PLA
        PLA
        JMP FINISH
CCONT   JSR FINDLOOP
        LDA DEPTH
        PHA
        STX DEPTH
        LDA $2240,X
        CMP #$04
        BNE CBACKEDGE
        JSR STEP
CBACKEDGE LDX DEPTH
        PLA
        STA DEPTH
        LDA #$09
        JSR PUT
        LDA $22A0,X
        JSR PUT
        LDA $22C0,X
        JSR PUT
        JMP CDONE
FINDLOOP LDX DEPTH
FLNEXT  DEX
        BMI FLERR
        LDA $2240,X
        CMP #$03
        BEQ FLYES
        CMP #$04
        BNE FLNEXT
FLYES   LDA $2FD0,X
        STA CHAINHI
        RTS
FLERR   JMP SYNTAX
CHAINHI DFB $00
PATCHBREAK LDA $0A
        STA PBL
        LDA $0B
        STA PBH
        LDX DEPTH
PBMORE  LDA $2FD0,X
        BEQ PBDONE
        STA $0B
        LDA $2FB0,X
        STA $0A
        LDY #$00
        JSR AOUT
        STA $2FB0,X
        INY
        JSR AOUT
        STA $2FD0,X
        LDA $0A
        STA $0E
        LDA $0B
        STA $0F
        LDA PBL
        STA $0A
        LDA PBH
        STA $0B
        JSR PATCH
        JMP PBMORE
PBDONE  RTS
PBL     DFB $00
PBH     DFB $00
NEWVM   CMP #$3D
        BNE METHVM
        JSR PAIR
        LDA $2900,X
        CMP $28FF,X
        BCC ZSHORT
        BNE ZDONE
        LDA $2800,X
        CMP $27FF,X
        BCS ZDONE
ZSHORT  LDA $2800,X
        STA $27FF,X
        LDA $2900,X
        STA $28FF,X
ZDONE   JMP NEXT
METHVM  JMP EXTMORE
MORECTL JMP WITHCLASS
POSTALL JSR POSTFIX
        JSR PEEK
        CMP #$5B
        BNE POSTEND
        JSR READINDEX
        JMP POSTALL
POSTEND RTS
; enumerate and zip unpacking use separate hidden iterable slots per loop.
PAIRFOR INC CUR
        JSR PEEK
        JSR LETTERQ
        BCC BADPAIR
        JSR NAME
        STA VARB
        JSR PEEK
        LDX #$1E
        JSR WORD
        BCC BADPAIR
        JSR PEEK
        LDX #$B6
        JSR WORD
        BCC ZIPTRY
        LDA #$01
        BNE PAIRIN
ZIPTRY  LDX #$C0
        JSR WORD
        BCC BADPAIR
        LDA #$02
PAIRIN  STA PAIRFLAG
        JSR PEEK
        CMP #$28
        BNE BADPAIR
        INC CUR
        JSR PUSHZERO
        JSR EXPR
        LDA #$03
        JSR EACHOP
        LDA #$02
        JSR EACHOP
        LDA #$13
        JSR PUT
        LDA PAIRFLAG
        CMP #$02
        BNE PAIREND
        JSR PEEK
        CMP #$2C
        BNE BADPAIR
        INC CUR
        JSR EXPR
        LDA #$03
        JSR EACHB
        LDA #$02
        JSR EACHB
        LDA #$13
        JSR PUT
        LDA #$3D
        JSR PUT
PAIREND JSR RIGHT
        LDA #$01
        STA EACHFLAG
        JMP RANGEBOTH
BADPAIR JMP SYNTAX
EACHB   JSR PUT
        LDA DEPTH
        ORA #$E0
        JMP PUT
GETPAIR LDA PAIRFLAG
        BNE DOGET
        JMP GETELEMENT
DOGET   CMP #$02
        BEQ BOTHVAL
        JSR GETIDX
        JMP SETFIRST
BOTHVAL JSR GETELEMENT
SETFIRST LDA #$03
        JSR PUT
        LDA FCVAR
        JSR PUT
        LDA VARB
        STA FCVAR
        LDA PAIRFLAG
        CMP #$02
        BEQ GETB
        JMP GETELEMENT
GETB    LDA #$02
        JSR EACHB
        JSR GETIDX
        LDA #$19
        JMP PUT
PAIRFLAG DFB $00
VARB    DFB $00

; Extra method syntax. Retain the receiver on the evaluation stack.
XMETHOD JMP FMTTEST
NORMALMETHOD PHA
        LDX #$00
        LDA #$40
        STA XMID
XMNEXT  LDY #$00
XMSEARCH LDA XMTEXT,X
        CMP $2100,Y
        BNE XMMISS
        INX
        INY
        CMP #$00
        BNE XMSEARCH
        JSR PEEK
        CMP #$28
        BNE XMFAIL
        PLA
        PLA
        PLA
        INC CUR
        LDA XMID
        CMP #$4D
        BCS XMARG
        PHA
        JSR RIGHT
        PLA
        JMP MDONE
XMARG   PHA
        JSR EXPR
        JSR PEEK
        CMP #$2C
        BNE XMEND
        PLA
        CMP #$4F
        BNE XMFAIL
        INC CUR
        JSR EXPR
        LDA #$50
        PHA
XMEND   JSR RIGHT
        PLA
        JMP MDONE
XMMISS  LDA XMTEXT,X
        INX
        CMP #$00
        BNE XMMISS
        INC XMID
        LDA XMTEXT,X
        BNE XMNEXT
        PLA
        JMP METHODS
XMFAIL  JMP SYNTAX
XMID    DFB $00
XMTEXT  DFB $50,$4F,$50,$00,$52,$45,$56,$45,$52,$53,$45,$00,$53,$4F,$52,$54,$00,$43,$4C,$45,$41,$52,$00,$43,$4F,$50,$59,$00,$4B,$45,$59,$53,$00,$56,$41,$4C,$55,$45,$53,$00,$49,$53,$44,$49,$47,$49,$54,$00,$49,$53,$41,$4C,$50,$48,$41,$00,$49,$53,$53,$50,$41,$43,$45,$00,$49,$53,$41,$4C,$4E,$55,$4D,$00,$43,$41,$50,$49,$54,$41,$4C,$49,$5A,$45,$00,$53,$57,$41,$50,$43,$41,$53,$45,$00,$49,$4E,$44,$45,$58,$00,$45,$58,$54,$45,$4E,$44,$00,$47,$45,$54,$00,$00
; TYPES jump table at $1006..$1014. $1015 kind, $1016 length, $1017 index.
XMEXEC  CMP #$4D
        BCC XMNONE
        CMP #$4F
        BCS XMGET
        CMP #$4E
        BNE XMINDEX
        JMP XMEXTEND
XMINDEX JSR POP
        JSR OBJARG
        JSR $1006
        INX
        JSR $100F
        DEX
        BCC XMERROR
        LDA $1017
        SEC
        SBC #$01
        STA $2800,X
        LDA #$00
        STA $2900,X
        JMP UP
XMGET   CMP #$50
        BNE XMONE
        JSR POP
XMONE   JSR POP
        JSR OBJARG
        JSR $1006
        LDA $1015
        CMP #$06
        BNE XMERROR
        INX
        JSR $100F
        DEX
        BCC XMMISSING
        INC $1017
        JSR $100C
        JMP TAGUP
XMMISSING LDA OVOP
        CMP #$50
        BNE XMNIL
        LDA $2802,X
        STA $2800,X
        LDA $2902,X
        STA $2900,X
        LDA $2D02,X
        STA $2D00,X
        JMP TAGUP
XMNIL   LDA #$3C
        JMP LOGVM
XMERROR JMP TYPEERR
XMNONE  JSR OBJARG
        JSR $1006
        LDA OVOP
        CMP #$47
        BCC XMLIST
        JMP XMSTRING
XMLIST  LDA $1015
        BEQ XMERROR
        CMP #$02
        BEQ XMERROR
        CMP #$07
        BCS XMERROR
        LDA OVOP
        CMP #$44
        BCC XMCHANGE
        JMP XMCOPY
XMCHANGE LDY $1015
        CPY #$04
        BEQ XMERROR
        CMP #$43
        BNE XMCK
        LDY #$00
        TYA
        STA ($14),Y
        JMP XMNIL
XMCK    CPY #$04
        BCS XMERROR
        CMP #$40
        BNE XMFLIP
        LDA $1016
        BEQ XMERROR
        STA $1017
        SEC
        SBC #$01
        LDY #$00
        STA ($14),Y
        JSR $100C
        JMP TAGUP
XMFLIP  CMP #$42
        BEQ XMSORT
        LDA #$01
        STA XLEFT
        LDA $1016
        STA XRIGHT
XREVL   LDA XLEFT
        CMP XRIGHT
        BCS XRETDONE
        JSR XSWAP
        INC XLEFT
        DEC XRIGHT
        JMP XREVL
XRETDONE JMP XMNIL
XMSORT  LDA $1015
        CMP #$01
        BEQ JX21271
        JMP XMERROR
JX21271 NOP
XMSPASS LDA #$00
        STA XCHG
        LDA #$01
        STA XLEFT
XMSNEXT LDA XLEFT
        CMP $1016
        BCS XMSEND
        TAY
        INY
        STY XRIGHT
        TYA
        ORA #$80
        TAY
        LDA ($14),Y
        EOR #$80
        STA XF
        DEY
        LDA ($14),Y
        EOR #$80
        CMP XF
        BCC XMSOK
        BNE XMSDO
        LDY XRIGHT
        LDA ($14),Y
        DEY
        CMP ($14),Y
        BCS XMSOK
XMSDO   JSR XSWAP
        INC XCHG
XMSOK   INC XLEFT
        JMP XMSNEXT
XMSEND  LDA XCHG
        BNE XMSPASS
        JMP XMNIL
XSWAP   LDA #$00
        JSR XINVERT
        LDA #$80
        JSR XINVERT
        LDA $1015
        CMP #$01
        BEQ XSWDONE
        LDA #$40
XINVERT STA XOFF
        ORA XLEFT
        TAY
        LDA ($14),Y
        PHA
        LDA XOFF
        ORA XRIGHT
        TAY
        LDA ($14),Y
        STA XF
        PLA
        STA ($14),Y
        LDA XOFF
        ORA XLEFT
        TAY
        LDA XF
        STA ($14),Y
XSWDONE RTS
XMCOPY  LDA $15
        STA XSRC
        INX
        JSR ALLOC
        DEX
        LDA OVOP
        CMP #$44
        BNE XMDICT
        LDA XSRC
        STA $17
        LDY #$00
XMCPLP  LDA ($16),Y
        STA ($14),Y
        INY
        BNE XMCPLP
        JMP OBJUP
XMDICT  LDA $1015
        CMP #$06
        BEQ JX21304
        JMP XMBAD
JX21304 LDA $15
        STA XDST
        LDY #$FF
        LDA #$03
        STA ($14),Y
        LDA OVOP
        SEC
        SBC #$44
        STA XNEXT
        LDA #$02
        STA XSTEP
        JMP XMTRANS
XMEXTEND JSR OBJARG
        STA XSIZE
        LDA $15
        STA XSRC
        JSR $1006
        LDA $1015
        BEQ XMBAD
        CMP #$05
        BCS XMBAD
        JSR OBJARG
        JSR $1006
        LDA $1015
        BEQ XMBAD
        CMP #$04
        BCS XMBAD
        LDA $15
        STA XDST
        LDA #$01
        STA XSTEP
        STA XNEXT
XMTRANS LDA XSRC
        STA $15
        JSR $1006
        LDA XSTEP
        CMP #$01
        BNE XMDLEN
        LDA XSIZE
        STA $1016
XMDLEN  LDA $1016
        CMP XNEXT
        BCC XMRETURN
        LDA XNEXT
        STA $1017
        JSR $100C
        LDA XDST
        STA $15
        JSR $1006
        JSR $1009
        CLC
        LDA XNEXT
        ADC XSTEP
        STA XNEXT
        JMP XMTRANS
XMRETURN LDA XDST
        STA $15
        LDA XSTEP
        CMP #$01
        BNE XMOBJ
        JMP XMNIL
XMOBJ   JMP OBJUP
XMBAD   JMP TYPEERR
XMSTRING LDA $1015
        BNE XMBAD
        LDA $15
        STA $17
        LDA OVOP
        CMP #$4B
        BCS XCONVERT
        LDY $1016
        BEQ XFALSE
XCHECK  LDA ($16),Y
        JSR UPPER
        CMP #$30
        BCC XSPACE
        CMP #$3A
        BCC XDIGIT
        CMP #$41
        BCC XFALSE
        CMP #$5B
        BCS XFALSE
        LDA OVOP
        CMP #$48
        BEQ XGOOD
        BNE XALNUM
XDIGIT  LDA OVOP
        CMP #$47
        BEQ XGOOD
XALNUM  CMP #$4A
        BEQ XGOOD
        BNE XFALSE
XSPACE  CMP #$20
        BEQ XISS
        CMP #$09
        BCC XFALSE
        CMP #$0E
        BCS XFALSE
XISS    LDA OVOP
        CMP #$49
        BNE XFALSE
XGOOD   DEY
        BNE XCHECK
        LDA #$3A
        JMP LOGVM
XFALSE  LDA #$3B
        JMP LOGVM
XCONVERT INX
        JSR ALLOC
        DEX
        LDA $1016
        STA ($14),Y
        TAY
        BEQ XMOBJ
XCLOOP  LDA ($16),Y
        JSR UPPER
        CMP #$41
        BCC XRAW
        CMP #$5B
        BCS XRAW
        LDA OVOP
        CMP #$4C
        BEQ XSWCASE
        LDA ($16),Y
        JSR UPPER
        CPY #$01
        BEQ XWRITE
        ORA #$20
        BNE XWRITE
XSWCASE LDA ($16),Y
        EOR #$20
        JMP XWRITE
XRAW    LDA ($16),Y
XWRITE  STA ($14),Y
        DEY
        BNE XCLOOP
        JMP OBJUP
XLEFT DFB $00
XRIGHT DFB $00
XSTEP DFB $00
XSIZE DFB $00
XNEXT DFB $00
XCHG DFB $00
XOFF DFB $00
XF DFB $00
XSRC DFB $00
XDST DFB $00
; Resolve globals through the oldest saved binding when a caller shadows a name.
VISIBLE JSR FETCH
        TAY
        LDA LEVEL
        CMP #$02
        BCC VISLOCAL
        STY VARN
        STX VARX
        TAX
        LDA $237F,X
        STA VBASE
        LDY LOGTOP
VSCOPE  CPY VBASE
        BEQ VGLOB
        DEY
        LDA $2400,Y
        CMP VARN
        BNE VSCOPE
        BEQ VHERE
VGLOB   LDY #$00
VFIRST  CPY VBASE
        BEQ VHERE
        LDA $2400,Y
        CMP VARN
        BEQ VUSE
        INY
        BNE VFIRST
VUSE    LDX VARX
        PLA
        PLA
        LDA $2700,Y
        BEQ VNIL
        JSR ISCELL
        BCS VHEAP
        STA $2D00,X
        LDA $2500,Y
        STA $2800,X
        LDA $2600,Y
        STA $2900,X
        JMP TAGUP
VHEAP   JMP EXPANDOBJ
VHERE   LDY VARN
        LDX VARX
VISLOCAL LDA $2C00,Y
        BNE VISRET
VNIL    LDA #$05
        JMP FAIL
VISRET  RTS
VARN    DFB $00
VARX    DFB $00
VBASE   DFB $00

; The single-file context owns a logical handle. ProDOS refs close after each I/O.
EXTMORE CMP #$3E
        BNE NOTOPEN
        LDA LEVEL
        STA WITHLEV
        INC WITHON
        JMP NEXT
NOTOPEN CMP #$3F
        BNE OTHERX
        JSR CLEANFILE
        JMP NEXT
OTHERX  JMP OVER
CLEANFILE LDA WITHON
        BEQ CLEANDONE
        LDA #$00
        STA WITHON
        JSR $3C86
CLEANDONE RTS
WITHON DFB $00
WITHLEV DFB $00
WITHCLASS JSR EXTRAKEYS
        LDX #$C4
        JSR WORD
        BCC CLASSCHECK
        JSR PEEK
        LDY #$00
CHECKOPEN LDA $2000,X
        JSR UPPER
        CMP OPENTEXT,Y
        BNE WCSYNTAX
        INX
        INY
        CPY #$04
        BNE CHECKOPEN
        JSR EXPR
        JSR PEEK
        LDX #$C9
        JSR WORD
        BCC WCSYNTAX
        JSR PEEK
        JSR LETTERQ
        BCC WCSYNTAX
        JSR NAME
        PHA
        LDA #$03
        JSR PUT
        PLA
        JSR PUT
        LDA #$3E
        JSR PUT
        PLA
        PLA
        LDA #$07
        JMP OPEN
OPENTEXT DFB $4F,$50,$45,$4E
WCSYNTAX JMP SYNTAX
CLASSCHECK LDX #$D1
        JSR WORD
        BCC CLRET
        LDA INDENT
        BNE WCSYNTAX
        JSR PEEK
        JSR LETTERQ
        BCC WCSYNTAX
        JSR NAME
        STA CLSNAME
        TAX
        LDA #$FF
        STA CLASSIDS,X
        JSR INHERIT
        JSR PEEK
        CMP #$3A
        BNE WCSYNTAX
        INC CUR
        LDA #$01
        STA CLSACTIVE
        LDA #$00
        STA CLSIND
        JMP CDONE
CLRET   RTS
CLASSLINE LDA CLSACTIVE
        BEQ CLRET
        LDA INDENT
        BEQ CLSOUT
        LDY CLSIND
        BNE CLSET
        STA CLSIND
CLSET   CMP CLSIND
        BNE CLRET
        LDA #$00
        STA INDENT
        RTS
CLSOUT  STA CLSACTIVE
        RTS
INITNAME PHA
        LDA CLSACTIVE
        BEQ INORMAL
        LDX #$07
IMATCH  LDA $2100,X
        CMP INITTEXT,X
        BNE INORMAL
        DEX
        BPL IMATCH
        INC CTOR
        PLA
        LDA CLSNAME
        RTS
INORMAL PLA
        RTS
PARAMCOUNT LDA PARAMS
        LDY CTOR
        BEQ PCOUNTRET
        CMP #$00
        BNE JX11167
        JMP WCSYNTAX
JX11167 SEC
        SBC #$01
PCOUNTRET RTS
BINDSELF CMP #$01
        BNE SELFRET
        LDA CTOR
        BEQ SELFRET
        LDA $2110
        STA SELFID
        LDA #$2D
        JSR PUT
        LDA #$00
        JSR PUT
SELFRET RTS
FNEND   LDA CTOR
        BEQ FNZERO
        LDA #$00
        STA CTOR
        LDA #$02
        JSR PUT
        LDA SELFID
        JMP PUT
FNZERO  LDA #$3C
        JMP PUT
CLSNAME DFB $00
CLSIND  DFB $00
CLSACTIVE DFB $00
CTOR    DFB $00
SELFID  DFB $00
INITTEXT DFB $5F,$5F,$49,$4E,$49,$54,$5F,$5F
; Attribute names are case-folded like other identifiers.
ATTRIBUTE STA ATTNAME
        JSR PEEK
        CMP #$28
        BNE GETATT
        LDX ATTNAME
        LDA $1D00,X
        BEQ REGMETHOD
        PLA
        PLA
        TXA
        STA DOTNAME
        LDA #$FE
        STA CONTEXT
        LDA #$01
        JSR CALLMETHOD
        JMP POSTFIX
REGMETHOD LDA ATTNAME
        JMP NORMALMETHOD
GETATT  PLA
        PLA
        JSR FIELDKEY
        LDA #$19
        JSR PUT
        JMP POSTFIX
ATTNAME DFB $00
FIELDKEY LDA #$12
        JSR PUT
        LDX #$00
FKEY    LDA $2100,X
        JSR PUT
        LDA $2100,X
        BEQ FKEYEND
        INX
        CPX #$10
        BNE FKEY
        LDA #$00
        JSR PUT
FKEYEND RTS
ASSIGNPLUS JSR PEEK
        CMP #$2E
        BEQ MAYFIELD
        CMP #$2B
        BEQ XPLUS
        CMP #$2D
        BEQ XMINUS
        CMP #$2A
        BEQ XMULT
        JMP ORIGASSIGN
XPLUS   LDA #$04
        BNE XAUG
XMINUS  LDA #$05
        BNE XAUG
XMULT   LDA #$06
XAUG    LDY $2001,X
        CPY #$3D
        BNE NFIELD
        PHA
        INC CUR
        INC CUR
        LDA #$02
        JSR PUT
        LDA TARGET
        PHA
        JSR PUT
        JSR EXPR
        PLA
        TAX
        PLA
        JSR PUT
        TXA
        JSR WRITEVAR
        TXA
        JSR PUT
        JMP FINISH
MAYFIELD INC CUR
        JSR PEEK
        JSR NAME
        JSR PEEK
        CMP #$3D
        BNE NFIELD
        LDA $2001,X
        CMP #$3D
        BEQ NFIELD
        LDA #$02
        JSR PUT
        LDA TARGET
        JSR PUT
        JSR FIELDKEY
        INC CUR
        JSR EXPR
        LDA #$1B
        JSR PUT
        JMP FINISH
NFIELD  JMP BARE
