; Extended page allocation. Compact tags skip the 24 new page addresses.
ISCELL  CMP #$78
        BCC ICEND
        CMP #$9C
        BCC ICYES
        CMP #$B4
ICEND   RTS
ICYES   SEC
        RTS
ENCCELL CLC
        ADC #$78
        CMP #$9C
        BCC ICEND
        ADC #$17
        RTS
DECCELL CMP #$B4
        BCC DECLOW
        SBC #$18
DECLOW  SEC
        SBC #$78
        RTS
CLEAREX LDY #$17
        LDA #$00
CLEARLP STA EXTRA,Y
        DEY
        BPL CLEARLP
        RTS
MOREPAGES LDY #$A2
MPLOOP  CPY #$AC
        BNE MPNORMAL
        LDA $2E85
        BNE MPFULL
MPNORMAL LDA EXBASE,Y
        BEQ MPFOUND
        INY
        CPY #$B4
        BNE MPLOOP
MPFULL  LDY #$44
MPRES   LDA $2E00,Y
        ORA $2E80,Y
        BEQ MPFOUND
        INY
        CPY #$50
        BNE MPRES
        JMP TYPEERR
MPFOUND JMP ALLOCOK
MARKHIGH CMP #$9C
        BCC MHEND
        CMP #$B4
        BCS MHEND
        STY SAVY
        TAY
        STA EXBASE,Y
        JSR CHILDREN
        LDY SAVY
MHEND   RTS
CHECKMARK CPY #$9C
        BCS HIGHK
        LDA $2E00,Y
        BNE MHEND
        TYA
        STA $2E00,Y
        LDA #$00
        RTS
HIGHK   LDA EXBASE,Y
        BNE MHEND
        TYA
        STA EXBASE,Y
        LDA #$00
        RTS
; Share live identical immutable literal strings.
INTERN  LDA $17
        PHA
        LDA $16
        PHA
        LDA #$00
        STA $16
        LDA #$36
        STA $17
IMORE   LDY $17
        CPY #$44
        BCS IHIGH
        LDA $2E00,Y
        BEQ ISKIP
        BNE ITEST
IHIGH   LDA EXBASE,Y
        BEQ ISKIP
ITEST   LDY #$FF
        LDA ($16),Y
        BNE ISKIP
        INY
        LDA ($16),Y
        CMP STRLEN
        BNE ISKIP
        TAY
ICHECK  LDA ($16),Y
        CMP ($14),Y
        BNE ISKIP
        DEY
        CPY #$FF
        BNE ICHECK
        LDA $17
        STA $15
        JMP IMEND
ISKIP   INC $17
        LDA $17
        CMP #$44
        BNE ITOP
        LDA #$A2
        STA $17
ITOP    CMP #$B4
        BNE IMORE
IMEND    PLA
        STA $16
        PLA
        STA $17
        RTS
EXTRA   DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
EXTRA16 DFB $00,$00,$00,$00,$00,$00,$00,$00
; Physical lines stay packed. A parser request at the end of an open
; expression fetches the next source line without unwinding block state.
SCANBR  LDA ACTIVE
        CMP #$01
        BNE SBEXIT
        LDA IMPORTING
        BNE SBEXIT
        STA BQUOTE
        LDX #$00
SBNEXT  LDA $2000,X
        BEQ SBEXIT
        LDY BQUOTE
        BEQ SBOUT
        CMP #$5C
        BNE SBCHECK
        INX
        LDA $2000,X
        BEQ SBEXIT
        BNE SBGO
SBCHECK CMP BQUOTE
        BNE SBGO
        LDA #$00
        BEQ SBSET
SBOUT   CMP #$22
        BEQ SBSET
        CMP #$27
        BEQ SBSET
        CMP #$23
        BEQ SBCOMMENT
        CMP #$7B
        BEQ SBOPEN
        CMP #$5B
        BEQ SBOPEN
        CMP #$28
        BEQ SBOPEN
        CMP #$29
        BEQ SBCLOSE
        CMP #$5D
        BEQ SBCLOSE
        CMP #$7D
        BNE SBGO
SBCLOSE LDA BRDEP
        BEQ SBGO
        DEC BRDEP
        JMP SBGO
SBOPEN  INC BRDEP
        JMP SBGO
SBSET   STA BQUOTE
SBGO    INX
        BNE SBNEXT
SBEXIT  RTS
SBCOMMENT LDA BRDEP
        BEQ SBEXIT
        LDA #$00
        STA $2000,X
        RTS
CONTROW LDA BRDEP
        BEQ SBEXIT
        JSR NEXTLINE
        BEQ SBERR
        INC ROW
        BNE SBROW
        INC ROWH
SBROW   LDA XREF
        BNE SBNEW
        LDY #$00
SBREAD  JSR ASRC
        STA $2000,Y
        BEQ SBDONE
        INY
        BNE SBREAD
SBERR   JMP SYNTAX
SBDONE  JSR ADVANCE
SBNEW   JSR SCANBR
        LDA #$00
        STA CUR
        JMP PEEK
BRDEP   DFB $00
BQUOTE  DFB $00
; Interpolate expression fields with ordinary STR and ADD opcodes.
FSTRING CMP #$46
        BNE SBEXIT
        LDX CUR
        LDA $2001,X
        CMP #$22
        BEQ FSBEGIN
        CMP #$27
        BNE SBEXIT
FSBEGIN STA FSQUOTE
        PLA
        PLA
        INC CUR
        LDA #$12
        JSR PUT
        LDA #$00
        JSR PUT
        LDA #$12
        JSR PUT
        INC CUR
FSTAIL  LDX CUR
        LDA $2000,X
        BEQ SBERR
        CMP FSQUOTE
        BEQ FSFINAL
        CMP #$7B
        BEQ FSNEXT
        CMP #$7D
        BEQ FSDOUBLE
        CMP #$5C
        BNE FSSTORE
        INC CUR
        LDA $2001,X
        CMP #$6E
        BNE FSSTORE
        LDA #$0D
FSSTORE JSR PUT
        INC CUR
        JMP FSTAIL
FSDOUBLE CMP $2001,X
        BEQ JX7317
        JMP SBERR
JX7317 INC CUR
        JMP FSSTORE
FSNEXT  CMP $2001,X
        BEQ FSDOUBLE
        JSR FSADD
        JMP FSFIELD2
FSFIELD2 INC CUR
        LDA FSQUOTE
        PHA
        JSR EXPR
        JSR PEEK
        CMP #$7D
        BEQ JX7348
        JMP SBERR
JX7348 PLA
        STA FSQUOTE
        LDA #$14
        JSR PUT
        LDA #$04
        JSR PUT
        LDA #$12
        JSR PUT
        INC CUR
        JMP FSTAIL
FSFINAL INC CUR
FSADD   LDA #$00
        JSR PUT
        LDA #$04
        JMP PUT
FSEND   INC CUR
        LDA #$00
        JMP PUT
FSQUOTE DFB $00
CHECKIN JSR PEEK
        LDX #$90
        JSR WORD
        PHP
        JSR PEEK
        LDX #$1E
        JSR WORD
        BCS INCOMPILE
        PLP
        BCC CIEND
        JMP SYNTAX
INCOMPILE JSR BITOR
        LDA #$60
        JSR PUT
        PLP
        BCC CIEND
        LDA #$39
        JSR PUT
CIEND   RTS
EXTRAVM CMP #$67
        BNE EXORIG
        JMP RANGEVECTOR
EXORIG  CMP #$65
        BNE NOCLASSID
        JMP SETCLASSID
NOCLASSID CMP #$66
        BNE NOMETHOD
        JMP DYNCALL
NOMETHOD CMP #$63
        BNE NOTSLICE
        JMP SLICERUN
NOTSLICE CMP #$64
        BNE NOTFMT
        JMP FMTRUN
NOTFMT  CMP #$61
        BNE JX11168
        JMP GLOBALSET
JX11168 CMP #$62
        BNE JX11201
        JMP RAISEVM
JX11201 JMP OVER
CONTAINS JSR OBJARG
        JSR $1006
        DEX
        LDA $1015
        BNE JX25160
        JMP SUBSTR
JX25160 JSR $100F
INRESULT LDA #$00
        ROL A
        STA $2800,X
        LDA #$00
        STA $2900,X
        LDA #$02
        STA $2D00,X
        JMP TAGUP
; Maintain a chain of successful arm exits until the last elif/else closes.
FIXCHAIN LDX DEPTH
        LDA LASTK
        CMP #$01
        BNE CLOSECHAIN
        LDA INDENT
        CMP $2200,X
        BNE CLOSECHAIN
        LDX CUR
        LDA $2000,X
        JSR UPPER
        CMP #$45
        BNE CLOSECHAIN
        LDA $2001,X
        JSR UPPER
        CMP #$4C
        BNE CLOSECHAIN
        INC CHAINKEEP
        RTS
CLOSECHAIN JMP PATCHBREAK
CLEARFRAME LDY CHAINKEEP
        BEQ CLEARBOTH
        STA CHAINKEEP
        RTS
CLEARBOTH STA $2FB0,X
        STA $2FD0,X
        RTS
ELIFTEST LDA PREV
        CMP #$01
        BEQ JX11234
        JMP CIEND
JX11234 LDX CUR
        LDY #$00
ELNEXT  LDA $2000,X
        JSR UPPER
        CMP ELWORD,Y
        BEQ JX11267
        JMP CIEND
JX11267 INX
        INY
        CPY #$04
        BNE ELNEXT
        STX CUR
        PLA
        PLA
        LDX DEPTH
        LDA #$09
        JSR PUT
        LDA $2FB0,X
        PHA
        LDA $0A
        STA $2FB0,X
        PLA
        JSR PUT
        LDA $2FD0,X
        PHA
        LDA $0B
        STA $2FD0,X
        PLA
        JSR PUT
        JSR PATCH
        JSR TAGLINE
        LDA #$01
        JMP TEST
ELWORD  DFB $45,$4C,$49,$46
CHAINKEEP DFB $00
; Filter the accumulator append without skipping the increment.
FILTER  JSR PEEK
        LDX #$06
        JSR WORD
        BCS FILYES
        LDA #$00
        STA FILHI
        RTS
FILYES  JSR EXPR
        LDA #$0A
        JSR PUT
        LDA $0A
        STA FILLO
        LDA $0B
        STA FILHI
        JMP SKIPADDR
FILTEREND LDA FILHI
        BEQ FILRET
        STA $0F
        LDA FILLO
        STA $0E
        JMP PATCH
FILRET  RTS
FILLO   DFB $00
FILHI   DFB $00
; Single inheritance uses the base constructor until the subclass defines one.
INHERIT JSR PEEK
        CMP #$28
        BNE FILRET
        INC CUR
        JSR PEEK
        JSR NAME
        TAX
        LDY CLSNAME
        LDA CLASSIDS,X
        BEQ KEYERR
        TXA
        CLC
        ADC #$01
        STA CLASSIDS,Y
        LDA $1D00,X
        STA $1D00,Y
        LDA $1C00,X
        STA $1C00,Y
        LDA $1E00,X
        STA $1E00,Y
        LDA $1F00,X
        STA $1F00,Y
        LDA $1F80,X
        STA $1F80,Y
        JMP RIGHT
; Additional keywords share a NUL-delimited token table.
EXTRAKEYS LDX #$00
        JSR TOKENMATCH
        BCS GLOBALDECL
        JSR TOKENMATCH
        BCS RAISEDECL
        RTS
GLOBALDECL LDA DEPTH
        BEQ KEYERR
GLOBNEXT JSR PEEK
        JSR LETTERQ
        BCC KEYERR
        JSR NAME
        LDX GLOBALNUM
        CPX #$10
        BCS KEYERR
        STA GLOBALNAMES,X
        INC GLOBALNUM
        JSR PEEK
        CMP #$2C
        BNE KEYDONE
        INC CUR
        JMP GLOBNEXT
KEYERR  JMP SYNTAX
KEYDONE PLA
        PLA
        JMP CDONE
RAISEDECL JSR PEEK
        JSR ERRTOKEN
        BCC KEYERR
        PHA
        JSR PEEK
        CMP #$28
        BNE RAISEEND
        INC CUR
        JSR RIGHT
RAISEEND LDA #$62
        JSR PUT
        PLA
        JSR PUT
        JMP KEYDONE
ERRTOKEN LDX #$0D
        LDA #$09
        STA ERRCODE
ERRNEXT JSR TOKENMATCH
        BCS ERRGOT
        INC ERRCODE
        LDA ERRCODE
        CMP #$0D
        BCC ERRNEXT
        CLC
        RTS
ERRGOT  LDA ERRCODE
        SEC
        RTS
TOKENMATCH LDY CUR
TKNEXT  LDA KEYTABLE,X
        BEQ TKCHECK
        LDA $2000,Y
        JSR UPPER
        CMP KEYTABLE,X
        BNE TKMISS
        INY
        INX
        BNE TKNEXT
TKCHECK LDA $2000,Y
        JSR UPPER
        JSR ALNUM
        BCS TKMISS
        STY CUR
        SEC
        RTS
TKMISS  LDA KEYTABLE,X
        INX
        CMP #$00
        BNE TKMISS
        CLC
        RTS
ERRCODE DFB $00
GLOBALNUM DFB $00
GLOBALNAMES DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
WRITEVAR LDY DEPTH
        BEQ WRNORMAL
        LDY GLOBALNUM
WRCHECK DEY
        BMI WRNORMAL
        CMP GLOBALNAMES,Y
        BNE WRCHECK
        LDA #$61
        JMP PUT
WRNORMAL LDA #$03
        JMP PUT
GLOBALSET JSR POP
        JSR FETCH
        STA GLOBALID
        LDY #$00
GLOG    CPY LOGTOP
        BEQ GUNSHADOW
        LDA $2400,Y
        CMP GLOBALID
        BEQ GSHADOW
        INY
        BNE GLOG
GSHADOW LDA $2800,X
        STA $2500,Y
        LDA $2900,X
        STA $2600,Y
        LDA $2D00,X
        STA $2700,Y
        JMP NEXT
GUNSHADOW LDY GLOBALID
        LDA $2800,X
        STA $2A00,Y
        LDA $2900,X
        STA $2B00,Y
        LDA $2D00,X
        STA $2C00,Y
        JMP NEXT
GLOBALID DFB $00
RAISEVM JSR FETCH
        JMP FAIL
HANDLV  DFB $00
HANDX   DFB $00
UNWINDEX LDA LEVEL
        CMP HANDLV
        BEQ EXDONE2
        BCC EXDONE2
        JSR RESTORE
        JMP UNWINDEX
RETURNEX LDA LEVEL
        CMP HANDLV
        BNE EXDONE2
        LDA #$00
        STA HANDHI
EXDONE2 RTS
KEYTABLE DFB $47,$4C,$4F,$42,$41,$4C,$00,$52,$41,$49,$53,$45,$00,$54,$59,$50,$45,$45,$52,$52,$4F,$52,$00,$56,$41,$4C,$55,$45,$45,$52,$52,$4F,$52,$00,$4B,$45,$59,$45,$52,$52,$4F,$52,$00,$49,$4E,$44,$45,$58,$45,$52,$52,$4F,$52,$00
; If an unusually large edit needs live object storage for staging,
; discard variable bindings before the first page can be overwritten.
STAGEGUARD CMP #$D8
        BNE STGTEST
        PHA
        LDA #$00
        STA $2E85
        PLA
STGTEST CMP #$C8
        BNE STGOK
        PHA
        LDA $10
        BNE STGPOP
        TXA
        PHA
        JSR RESET
        PLA
        TAX
STGPOP  PLA
STGOK   RTS
KEYMISS LDA #$0B
        JMP FAIL
INDEXMISS LDA #$0C
        JMP FAIL
CHECKPATH CMP #$2F
        BNE PATHOK
        CPY #$01
        BEQ PATHBAD
PATHOK  RTS
PATHBAD JMP TYPEERR
; Read up to four directory blocks. Object roots stay on the operand stack.
DIRLIST STX DIRREG
        JSR OPENIT
        LDA #$94
        STA BUFHI
        LDA #$08
        JSR READBLOCK
        JSR SHUT
        LDX DIRREG
        LDA $9404
        AND #$F0
        CMP #$E0
        BEQ DIRGOOD
        CMP #$F0
        BEQ DIRGOOD
DIRBAD  JMP TYPEERR
DIRGOOD LDA GOTH
        CLC
        ADC #$94
        STA DIREND
        JSR ALLOC
        LDA $15
        STA $2D00,X
        STA DIRPAGE
        LDY #$FF
        LDA #$03
        STA ($14),Y
        INX
        LDA #$94
        STA $11
        LDA #$2B
        STA $10
DIRLOOP LDA $11
        CMP DIREND
        BCS DIRDONE
        LDY #$00
        LDA ($10),Y
        AND #$0F
        BEQ DIRSKIP
        PHA
        JSR ALLOC
        PLA
        TAY
        STA DIRLEN
DIRBYTE LDA ($10),Y
        STA ($14),Y
        DEY
        BNE DIRBYTE
        LDA DIRLEN
        STA ($14),Y
        LDA $15
        PHA
        LDA DIRPAGE
        STA $15
        LDA ($14),Y
        CLC
        ADC #$01
        STA ($14),Y
        ORA #$40
        TAY
        PLA
        STA ($14),Y
DIRSKIP LDA $10
        CLC
        ADC #$27
        STA $10
        BCC DIRCHK
        INC $11
DIRCHK  LDA $10
        CMP #$FF
        BNE DIRLOOP
        LDA $11
        AND #$01
        BEQ DIRLOOP
        INC $11
        LDA #$04
        STA $10
        JMP DIRLOOP
DIRDONE JMP NEXT
DIRREG DFB $00
DIREND DFB $00
DIRPAGE DFB $00
DIRLEN DFB $00
; Store imported source prefixes separately. Exported defs share the source namespace.
REMEMBERMOD LDA MODLEN
        CMP #$0C
        BCS RMDONE
        LDX QUALCOUNT
        CPX #$60
        BCS RMDONE
        STA QUALTAB,X
        LDY #$00
RMLOOP  INY
        LDA $1B00,Y
        STA QUALDATA,X
        INX
        CPY MODLEN
        BNE RMLOOP
        INX
        STX QUALCOUNT
RMDONE  RTS
SOURCEQUAL LDX #$00
SQLOOP  CPX QUALCOUNT
        BCS SQFAIL
        LDA QUALTAB,X
        STA SQLEN
        CMP MODLEN
        BNE SQSKIP
        LDY #$00
SQCHAR  INY
        LDA $1B00,Y
        CMP QUALDATA,X
        BNE SQDIFF
        INX
        CPY MODLEN
        BNE SQCHAR
        INC CUR
        JSR PEEK
        JMP LONGER34
SQDIFF  DEY
        TYA
        STA SQPOS
        TXA
        SEC
        SBC SQPOS
        TAX
SQSKIP  TXA
        CLC
        ADC SQLEN
        TAX
        INX
        JMP SQLOOP
SQFAIL  JMP EXISTRES
SQLEN DFB $00
SQPOS DFB $00
QUALCOUNT DFB $00
QUALTAB DFB $00
QUALDATA DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
; Optional slice fields use the None tag. All bounds are evaluated before allocation.
SLICEREAD INC CUR
        JSR PEEK
        CMP #$3A
        BEQ SOMIT
        JSR EXPR
        JSR PEEK
        CMP #$3A
        BEQ SSTOP
        JSR RIGHTBR
        LDA #$19
        JMP PUT
SOMIT   LDA #$3C
        JSR PUT
SSTOP   INC CUR
        JSR SOPTION
        JSR PEEK
        CMP #$3A
        BNE SDEFAULT
        INC CUR
        JSR SOPTION
        JMP SEMIT
SDEFAULT LDA #$3C
        JSR PUT
SEMIT   JSR RIGHTBR
        LDA #$63
        JMP PUT
SOPTION JSR PEEK
        CMP #$3A
        BEQ SNONE
        CMP #$5D
        BEQ SNONE
        JMP EXPR
SNONE   LDA #$3C
        JMP PUT
SLICERUN JSR ALLOC
        LDA $15
        STA SDST
        JSR POP
        LDA $2D00,X
        CMP #$03
        BNE SSTRIDE
        LDA #$01
        BNE SSTEP
SSTRIDE CMP #$01
        BNE SFAILBAD
        LDA $2800,X
        BEQ SZERO
        ASL A
        LDA #$00
        SBC #$00
        EOR #$FF
        CMP $2900,X
        BNE SFAILBAD
        LDA $2800,X
SSTEP   STA STRIDE
        JSR POP
        JSR POP
        JSR OBJARG
        STA SLENGTH
        LDY #$FF
        LDA ($14),Y
        CMP #$05
        BCS SFAILBAD
        CMP #$02
        BEQ SFAILBAD
        STA SKIND
        LDA $15
        STA $17
        LDA SDST
        STA $15
        LDA SKIND
        STA ($14),Y
        LDA #$00
        LDY SLENGTH
        BIT STRIDE
        BPL SBOUNDS
        TYA
        LDY #$00
SBOUNDS STY SDEF
        INX
        JSR SCLIP
        STA SIDX
        INX
        LDA SDEF
        JSR SCLIP
        STA SSTOPAT
        DEX
        DEX
        LDA #$00
        STA SCOUNT
        JMP SNEXT
SZERO   LDA #$0A
        JMP FAIL
SFAILBAD JMP TYPEERR
; Negative strides use one-based endpoints to include the virtual -1 stop.
SCLIP   LDY $2D00,X
        CPY #$03
        BEQ SRET
        CPY #$01
        BNE SFAILBAD
        LDA $2900,X
        STA SHIGH
        LDA $2800,X
        BIT SHIGH
        BPL SPOS
        CLC
        ADC SLENGTH
        BCC SPOS
        INC SHIGH
SPOS    BIT STRIDE
        BPL SCHECK
        CLC
        ADC #$01
        BCC SCHECK
        INC SHIGH
SCHECK  LDY SHIGH
        BMI SMIN
        BNE SMAX
        CMP SLENGTH
        BCC SRET
SMAX    LDA SLENGTH
SRET    RTS
SMIN    LDA #$00
        RTS
SNEXT   LDA SIDX
        CMP SSTOPAT
        BEQ SFIN
        BIT STRIDE
        BMI SREV
        BCS SFIN
        TAY
        INY
        JMP SLCPY
SREV    BCC SFIN
        TAY
SLCPY   INC SCOUNT
        STY SSRC
        LDA ($16),Y
        LDY SCOUNT
        STA ($14),Y
        LDA SKIND
        BEQ SADV
        LDA #$80
        JSR SCOMPONENT
        LDA SKIND
        CMP #$01
        BEQ SADV
        LDA #$40
        JSR SCOMPONENT
SADV    LDA SIDX
        CLC
        ADC STRIDE
        STA SIDX
        BIT STRIDE
        BMI SDEC
        BCC SNEXT
        BCS SFIN
SDEC    BCS SNEXT
SFIN    LDY #$00
        LDA SCOUNT
        STA ($14),Y
        JMP OBJUP
SCOMPONENT PHA
        ORA SSRC
        TAY
        PLA
        ORA SCOUNT
        STA SOFF
        LDA ($16),Y
        LDY SOFF
        STA ($14),Y
        RTS
SDST DFB $00
STRIDE DFB $00
SLENGTH DFB $00
SKIND DFB $00
SDEF DFB $00
SIDX DFB $00
SSTOPAT DFB $00
SCOUNT DFB $00
SHIGH DFB $00
SSRC DFB $00
SOFF DFB $00
; Compile positional {} fields. Format arguments are converted in evaluation order.
FMTTEST PHA
        LDX #$06
FMTLOOK LDA $2100,X
        CMP FMTWORD,X
        BNE FMTNO
        DEX
        BPL FMTLOOK
        PLA
        PLA
        PLA
        JSR PEEK
        CMP #$28
        BNE FMTBAD
        INC CUR
        LDA #$00
        PHA
FMTARG  JSR EXPR
        LDA #$14
        JSR PUT
        PLA
        CLC
        ADC #$01
        PHA
        JSR PEEK
        CMP #$2C
        BNE FMTCLOSE
        INC CUR
        JMP FMTARG
FMTCLOSE JSR RIGHT
        LDA #$64
        JSR PUT
        PLA
        JMP MDONE
FMTNO   PLA
        JMP ATTRIBUTE
FMTBAD  JMP SYNTAX
FMTWORD DFB $46,$4F,$52,$4D,$41,$54,$00
FMTRUN  JSR ALLOC
        JSR FETCH
        STA FMTN
        STX FMTTOP
        TXA
        SEC
        SBC FMTN
        TAX
        JSR POP
        STX FMTBASE
        LDA $2D00,X
        CMP #$30
        BCC FMTERR
        STA $17
        LDY #$00
        LDA ($16),Y
        STA FMTLEN
FMTNEXT CPY FMTLEN
        BEQ FMTDONE
        INY
        LDA ($16),Y
        CMP #$7B
        BNE FMTPLAIN
        INY
        LDA ($16),Y
        CMP #$7B
        BEQ FMTPLAIN
        CMP #$7D
        BNE FMTERR
        INX
        CPX FMTTOP
        BCS FMTERR
        STY FMTCUR
        LDA $2D00,X
        CMP #$30
        BCC FMTERR
        STA $19
        LDY #$00
        LDA ($18),Y
        STA FMTALEN
FMTMORE CPY FMTALEN
        BEQ FMTRES
        INY
        LDA ($18),Y
        JSR FMTADD
        JMP FMTMORE
FMTRES  LDY FMTCUR
        JMP FMTNEXT
FMTPLAIN JSR FMTADD
        JMP FMTNEXT
FMTDONE LDX FMTBASE
        JMP OBJUP
FMTERR  LDA #$0A
        JMP FAIL
FMTADD  STY FMTSAV
        PHA
        LDY #$00
        LDA ($14),Y
        CMP #$FE
        BCS FMTERR
        CLC
        ADC #$01
        STA ($14),Y
        TAY
        PLA
        STA ($14),Y
        LDY FMTSAV
        RTS
FMTN DFB $00
FMTTOP DFB $00
FMTBASE DFB $00
FMTLEN DFB $00
FMTCUR DFB $00
FMTALEN DFB $00
FMTSAV DFB $00
; Instance dictionary byte $FE stores class name slot + 1.
CLEARCLASSES LDA #$00
        STA METHODN
        LDX #$7F
CCLOOP  STA CLASSIDS,X
        DEX
        BPL CCLOOP
        RTS
SAVEMETHOD LDA CLSACTIVE
        BEQ CCEND
        LDA CTOR
        BNE CCEND
        LDY METHODN
        CPY #$20
        BCS CCFULL
        LDA CLSNAME
        STA OWNER,Y
        TXA
        STA MNAME,Y
        LDA $1C00,X
        STA MLO,Y
        LDA $1D00,X
        STA MHI,Y
        LDA $1E00,X
        STA MARITY,Y
        INC METHODN
CCEND   RTS
CCFULL  JMP SYNTAX
EMITMETHOD LDA #$66
        JSR PUT
        TXA
        JSR PUT
        LDA PARAMS
        JMP PUT
EMPTYCTOR LDA PARAMS
        BNE CCFULL
        LDA #$2D
        JSR PUT
        LDA #$00
        JSR PUT
CTORTAG LDA CLASSIDS,X
        BEQ CCEND
        LDA #$65
        JSR PUT
        TXA
        CLC
        ADC #$01
        JMP PUT
SETCLASSID LDA $2CFF,X
        CMP #$30
        BCC DYNERROR
        STA $15
        JSR FETCH
        LDY #$FE
        STA ($14),Y
        JMP NEXT
DYNERROR JMP TYPEERR
DYNCALL JSR SAVEFRAME
        JSR FETCH
        STA WANTMETHOD
        JSR FETCH
        STA WANTCOUNT
        TXA
        SEC
        SBC WANTCOUNT
        BCC DYNERROR
        TAY
        LDA $2D00,Y
        CMP #$30
        BCC DYNERROR
        STA $15
        LDY #$FF
        LDA ($14),Y
        CMP #$06
        BNE DYNERROR
        DEY
        LDA ($14),Y
        LDY #$20
        STY WALKDEPTH
DYNPARENT CMP #$00
        BEQ DYNERROR
        CMP #$81
        BCS DYNERROR
        SEC
        SBC #$01
        STA WANTCLASS
        LDY METHODN
DYNLOOK DEY
        BMI DYNBASE
        LDA OWNER,Y
        CMP WANTCLASS
        BNE DYNLOOK
        LDA MNAME,Y
        CMP WANTMETHOD
        BNE DYNLOOK
        LDA MARITY,Y
        CMP WANTCOUNT
        BNE DYNERROR
        LDA MLO,Y
        STA $06
        LDA MHI,Y
        STA $07
        JMP NEXT
DYNBASE DEC WALKDEPTH
        BEQ DYNERROR
        LDY WANTCLASS
        LDA CLASSIDS,Y
        JMP DYNPARENT
WALKDEPTH DFB $00
WANTCLASS DFB $00
WANTCOUNT DFB $00
WANTMETHOD DFB $00
METHODN DFB $00
CLASSIDS DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
OWNER DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
MNAME DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
MLO DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
MHI DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
MARITY DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
SUBSTR  LDA $2D00,X
        CMP #$30
        BCC INBAD
        STA $17
        LDY #$FF
        LDA ($16),Y
        BNE INBAD
        INY
        LDA ($16),Y
        STA INLEN
        LDA ($14),Y
        SEC
        SBC INLEN
        BCS JX25193
        JMP INRESULT
JX25193 STA INLAST
        STY INAT
INSUBMORE  LDY #$00
INLOOP  CPY INLEN
        BEQ INFOUND
        INY
        LDA ($16),Y
        CMP ($14),Y
        BEQ INLOOP
        INC $14
        LDA INAT
        CMP INLAST
        BCS INABSENT
        INC INAT
        JMP INSUBMORE
INBAD   JMP TYPEERR
INABSENT CLC
        BCC INRESET
INFOUND SEC
INRESET LDA #$00
        STA $14
        JMP INRESULT
INLEN DFB $00
INAT DFB $00
INLAST DFB $00
TEXTATOM CMP #$02
        BEQ TXTBOOL
        CMP #$03
        BEQ TXTNONE
        JMP TAGUP
TXTBOOL LDY #$00
        LDA $2800,X
        BNE TXTDO
        LDY #$05
        BNE TXTDO
TXTNONE LDY #$0B
TXTDO   TYA
        PHA
        JSR ALLOC
        STX TXTREG
        PLA
        TAX
        LDY #$00
TXTNEXT LDA TXTTAB,X
        BEQ TXTEND
        INY
        STA ($14),Y
        INX
        BNE TXTNEXT
TXTEND  TYA
        LDY #$00
        STA ($14),Y
        LDX TXTREG
        JMP OBJUP
TXTREG DFB $00
TXTTAB DFB $54,$72,$75,$65,$00,$46,$61,$6C,$73,$65,$00,$4E,$6F,$6E,$65,$00

STRGUARD TXA
        PHA
        LDX #$00
        STX LOGTOP
        JSR ROOTMARK
        PLA
        TAX
        LDY BASES,X
STRROOT LDA $2E00,Y
        BNE STRBUSY
        INY
        CPY PAGELIMIT
        BNE STRROOT
        RTS
STRBUSY JMP LIVEOBJ
