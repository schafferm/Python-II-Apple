        JMP TDISPATCH
        JMP LISTCONT
        JMP TINFO
        JMP TADD
        JMP TLOAD
        JMP TLOOK
        JMP TPUTAT
TTAG    DFB $00
TLEN    DFB $00
TPOS    DFB $00
        JMP SQWIDE
TDISPATCH CMP #$68
        BCC TOLD
        JMP BUILTINVM
TOLD    CMP #$60
        JEQ CONTAINS
        CMP #$40
        BCC TORD
        JMP XMEXEC
TORD    CMP #$34
        JEQ TCBEGIN
        CMP #$35
        JEQ TCEND
        CMP #$18
        JCC WIDE
        CMP #$31
        JEQ TAPP
        CMP #$18
        JEQ TMAKE
        CMP #$19
        JEQ TGET
        CMP #$1A
        JEQ TSUM
        CMP #$1B
        JEQ TSET
        CMP #$23
        JEQ TAPP
        CMP #$2F
        JEQ TSHOW
        CMP #$30
        JEQ TBOOL
        CMP #$2E
        JEQ TSLICE
        CMP #$2B
        JCS TMAKE
        JMP STRMETHOD
; Lists use tag 1 for integer and tag 3 for mixed, 4 tuple, 5 set, 6 dict.
TMAKE   JSR FETCH
        STA TEND
        JSR ALLOC
        LDA OVOP
        CMP #$18
        BNE TCUSTOM
        LDA #$01
        BNE TKIND
TCUSTOM SEC
        SBC #$27
TKIND   LDY #$FE
        PHA
        LDA #$00
        STA ($14),Y
        PLA
        LDY #$FF
        STA ($14),Y
        STX TTOP
        TXA
        SEC
        SBC TEND
        JCC TERROR
        TAX
        STX TBASE
TLOOP   CPX TTOP
        BEQ TMADE
        JSR TINFO
        LDA TTAG
        CMP #$05
        BCC TPUT
        JSR TLOOK
        BCC TPUT
        LDA TTAG
        CMP #$05
        BEQ TSKIP
        INX
        INC TPOS
        JSR TPUTAT
        JMP TSKIP
TPUT    JSR TADD
        LDA TTAG
        CMP #$06
        BNE TSKIP
        INX
        CPX TTOP
        JCS TERROR
        JSR TADD
TSKIP   INX
        JMP TLOOP
TMADE   LDX TBASE
        JMP OBJUP
TERROR  JMP TYPEERR
TINFO   LDY #$FF
        LDA ($14),Y
        STA TTAG
        INY
        LDA ($14),Y
        STA TLEN
        RTS
TADD    LDY #$00
        LDA ($14),Y
        CLC
        ADC #$01
        STA TPOS
        JSR TPUTAT
        LDY #$00
        LDA TPOS
        STA ($14),Y
        RTS
TPUTAT  LDA $2D00,X
        CMP #$01
        BEQ TINT
        CMP #$04
        BCC TFLAT
        CMP #$30
        JCC TERROR
TFLAT   LDA TTAG
        CMP #$01
        BNE TMIX
        LDY #$00
        LDA ($14),Y
        CMP #$40
        JCS TERROR
        LDY #$FF
        LDA #$03
        STA TTAG
        STA ($14),Y
        LDA #$01
        LDY #$7F
TCLEAR  STA ($14),Y
        DEY
        CPY #$40
        BNE TCLEAR
        BEQ TMIX
TINT    LDA TTAG
        CMP #$01
        BEQ TWORD
TMIX    LDA TPOS
        CMP #$40
        JCS TERROR
        ORA #$40
        TAY
        LDA $2D00,X
        STA ($14),Y
TWORD   LDY TPOS
        CPY #$7F
        JCS TERROR
        LDA $2800,X
        STA ($14),Y
        TYA
        ORA #$80
        TAY
        LDA $2900,X
        STA ($14),Y
        RTS
TLOAD   LDY TPOS
        LDA ($14),Y
        STA $2800,X
        TYA
        ORA #$80
        TAY
        LDA ($14),Y
        STA $2900,X
        LDA TTAG
        CMP #$01
        BEQ TTYPE
        LDA TPOS
        ORA #$40
        TAY
        LDA ($14),Y
TTYPE   STA $2D00,X
        RTS
; Find a string or integer key.
TLOOK   LDA $2801,X
        PHA
        LDA $2901,X
        PHA
        LDA $2D01,X
        PHA
        JSR TLOOK2
        PLA
        STA $2D01,X
        PLA
        STA $2901,X
        PLA
        STA $2801,X
        RTS
TLOOK2  LDA #$01
        STA TPOS
TSCAN   LDA TLEN
        CMP TPOS
        BCC TMISS
        INX
        JSR TLOAD
        DEX
        CMP #$01
        BNE TSTRCMP
        CMP $2D00,X
        BNE TNEXT
        LDA $2800,X
        CMP $2801,X
        BNE TNEXT
        LDA $2900,X
        CMP $2901,X
        BEQ THIT
        BNE TNEXT
TSTRCMP CMP #$30
        BCC TNEXT
        STA $17
        LDA $2D00,X
        CMP #$30
        BCC TNEXT
        STA $19
        LDY #$00
        LDA ($16),Y
        TAY
TCMP    LDA ($16),Y
        CMP ($18),Y
        BNE TNEXT
        DEY
        CPY #$FF
        BNE TCMP
THIT    SEC
        RTS
TNEXT   INC TPOS
        LDA TTAG
        CMP #$06
        BNE TSCAN
        INC TPOS
        JMP TSCAN
TMISS   CLC
        RTS
TAPP    JSR POP
        JSR OBJARG
        JSR TINFO
        LDA TTAG
        JEQ TERROR
        CMP #$04
        JCS TERROR
        INX
        JSR TADD
        LDA OVOP
        CMP #$31
        BNE TAPPORD
        JMP NEXT
TAPPORD NOP
        DEX
        LDA #$00
        STA $2800,X
        STA $2900,X
        JMP UP
TSET    JSR POP
TGET    JSR POP
        JSR OBJARG
        JSR TINFO
        INX
        LDA TTAG
        CMP #$06
        BNE TINDEX
        JSR TLOOK
        BCS TKEY
        LDA OVOP
        CMP #$1B
        JNE KEYMISS
        LDA TLEN
        CMP #$3E
        JCS TERROR
        JSR TADD
        INX
        JSR TADD
        DEX
        DEX
        JMP NEXT
TKEY    INC TPOS
        JMP TFOUND
TINDEX  CMP #$05
        JEQ TERROR
        LDA $2D00,X
        CMP #$01
        JNE TERROR
        LDA $2900,X
        BMI TNEG
        JNE INDEXMISS
        LDA $2800,X
        JMP TCHECK
TNEG    CLC
        LDA $2800,X
        ADC TLEN
        TAY
        LDA $2900,X
        ADC #$00
        JNE INDEXMISS
        TYA
TCHECK  CMP TLEN
        JCS INDEXMISS
        TAY
        INY
        STY TPOS
TFOUND  LDA OVOP
        CMP #$1B
        BEQ TASSIGN
        DEX
        LDA TTAG
        BEQ TCHAR
        JSR TLOAD
        JMP TAGUP
TCHAR   LDY TPOS
        LDA ($14),Y
        PHA
        JSR ALLOC
        INY
        PLA
        STA ($14),Y
        TYA
        DEY
        STA ($14),Y
        JMP OBJUP
TASSIGN LDA TTAG
        JEQ TERROR
        CMP #$04
        JEQ TERROR
        INX
        JSR TPUTAT
        DEX
        DEX
        JMP NEXT
TSUM    JSR OBJARG
        JSR TINFO
        LDA TTAG
        JEQ TERROR
        LDA #$00
        STA TPOS
        STA $2800,X
        STA $2900,X
        INX
TSUMLP  LDA TPOS
        CMP TLEN
        BCS TSUMEND
        INC TPOS
        JSR TLOAD
        CMP #$01
        JNE TERROR
        JSR PLUS
        JMP TSUMLP
TSUMEND DEX
        JMP UP
TSHOW   LDA #$00
        STA TDEPTH
TSUBSHOW JSR TINFO
        LDA #$00
        STA TPOS
        LDY TTAG
        LDA TOPEN,Y
        JSR CHAR
TDISPLAY LDA TPOS
        CMP TLEN
        JEQ TCLOSE
        INC TPOS
        JSR TLOAD
        CMP #$01
        BNE TQUOTED
        STA CAPTURE
        JMP FORMAT
TQUOTED CMP #$04
        JCC SHOWSMALL
        STA $17
        LDY #$FF
        LDA ($16),Y
        CMP #$07
        BEQ TISWIDE
        CMP #$02
        BNE TNOTFLOAT
        JSR REQUIRE
        JSR $44CC
        JMP LISTCONT
TNOTFLOAT NOP
        CMP #$00
        BEQ TISSTR
        LDA TDEPTH
        CMP #$0E
        JCS TERROR
        INC TDEPTH
        LDA $15
        PHA
        LDA TPOS
        PHA
        LDA $17
        STA $15
        JMP TSUBSHOW
TISWIDE JSR WPRINT
        JMP LISTCONT
TISSTR  NOP
        LDA #$27
        JSR CHAR
        LDY #$00
        LDA ($16),Y
        STA TSLEN
TCHARS  CPY TSLEN
        BEQ TENDQ
        INY
        LDA ($16),Y
        CMP #$27
        BEQ TESC
        CMP #$5C
        BNE TRAW
TESC    PHA
        LDA #$5C
        JSR CHAR
        PLA
TRAW    JSR CHAR
        JMP TCHARS
TENDQ   LDA #$27
        JSR CHAR
LISTCONT LDA #$00
        STA CAPTURE
        LDA TPOS
        CMP TLEN
        JEQ TCLOSE
        LDA TTAG
        CMP #$06
        BNE TCOMMA
        LDA TPOS
        AND #$01
        BEQ TCOMMA
        LDA #$3A
        BNE TDELIM
TCOMMA  LDA #$2C
TDELIM  JSR CHAR
        LDA #$20
        JSR CHAR
        JMP TDISPLAY
TCLOSE  LDY TTAG
        CPY #$04
        BNE TCLOSE2
        LDA TLEN
        CMP #$01
        BNE TCLOSE2
        LDA #$2C
        JSR CHAR
TCLOSE2 LDA TCLOSER,Y
        JSR CHAR
        LDA TDEPTH
        BEQ TNESTDONE
        DEC TDEPTH
        PLA
        STA TPOS
        PLA
        STA $15
        JSR TINFO
        JMP LISTCONT
TNESTDONE JMP LINE
TDEPTH  DFB $00
TBOOL   LDY #$00
        LDA $2800,X
        BNE TBLOOP
        LDY #$05
TBLOOP  LDA TWORDS,Y
        BEQ TBEND
        JSR CHAR
        INY
        BNE TBLOOP
TBEND   JMP LINE
TWORDS  DFB $54,$72,$75,$65,$00,$46,$61,$6C,$73,$65,$00
TOPEN   DFB $00,$5B,$00,$5B,$28,$7B,$7B
TCLOSER DFB $00,$5D,$00,$5D,$29,$7D,$7D
TEND    DFB $00
TBASE   DFB $00
TTOP    DFB $00
TSLEN   DFB $00
; Contiguous slices. Clip Python bounds to [0,length].
TSLICE  JSR ALLOC
        LDA $15
        STA TDST
        JSR POP
        JSR POP
        JSR OBJARG
        JSR TINFO
        LDA TTAG
        CMP #$05
        JCS TERROR
        LDY #$FF
        LDA $15
        STA $17
        LDA TDST
        STA $15
        LDA TTAG
        STA ($14),Y
        INX
        JSR TBOUND
        STA TFIRST
        INX
        JSR TBOUND
        STA TLAST
        DEX
        DEX
        LDA #$00
        STA TNUM
TSLICELP LDA TFIRST
        CMP TLAST
        BCS TSLICED
        INC TFIRST
        INC TNUM
        LDY TFIRST
        LDA ($16),Y
        LDY TNUM
        STA ($14),Y
        LDA TTAG
        BEQ TSLICELP
        LDA TFIRST
        ORA #$80
        TAY
        LDA ($16),Y
        PHA
        LDA TNUM
        ORA #$80
        TAY
        PLA
        STA ($14),Y
        LDA TTAG
        CMP #$01
        BEQ TSLICELP
        LDA TFIRST
        ORA #$40
        TAY
        LDA ($16),Y
        PHA
        LDA TNUM
        ORA #$40
        TAY
        PLA
        STA ($14),Y
        JMP TSLICELP
TSLICED LDY #$00
        LDA TNUM
        STA ($14),Y
        JMP OBJUP
TBOUND  LDA $2D00,X
        CMP #$01
        JNE TERROR
        LDA $2900,X
        BMI TBNEG
        BNE TBMAX
        LDA $2800,X
        CMP TLEN
        BCC TBR
TBMAX   LDA TLEN
TBR     RTS
TBNEG   CLC
        LDA TLEN
        ADC $2800,X
        TAY
        LDA $2900,X
        ADC #$00
        BNE TBZERO
        TYA
        RTS
TBZERO  LDA #$00
        RTS
; $16 source, $18 delimiter. Keep both rooted during allocation.
STRMETHOD STX TTOP
        CMP #$27
        JEQ TJOIN
        CMP #$26
        BEQ TWHITE
        JSR TSTRING
        STA TSEP
        LDA $15
        STA $19
TWHITE  JSR TSTRING
        STA TLEN
        LDA $15
        STA $17
        STX TBASE
        LDA #$00
        STA TFIRST
        STA TNUM
        LDA OVOP
        CMP #$28
        BCS TPRED
        CMP #$25
        BNE TSPLIT
        LDA TSEP
        JEQ TERROR
TSPLIT  LDX TTOP
        JSR ALLOC
        LDA $15
        STA TDST
        STA $2D00,X
        INX
        LDY #$FF
        LDA #$03
        STA ($14),Y
        LDA OVOP
        CMP #$26
        JEQ TSPACE
        JMP TLOOPMATCH
TSTRING JSR OBJARG
        LDY #$FF
        LDA ($14),Y
        JNE TERROR
        INY
        LDA ($14),Y
        RTS
TPRED   CMP #$2A
        BEQ TCOUNT
        CMP #$28
        BEQ TPREFIX
        SEC
        LDA TLEN
        SBC TSEP
        BCC TFALSE
        STA TFIRST
TPREFIX JSR TMATCH
        BCC TFALSE
        LDA #$01
        BNE TRESULT
TFALSE  LDA #$00
TRESULT STA $2800,X
        LDA #$00
        STA $2900,X
        LDA #$02
        STA $2D00,X
        JMP TAGUP
TCOUNT  LDA TSEP
        BNE TLOOPMATCH
        LDA TLEN
        CLC
        ADC #$01
        STA TNUM
        JMP TCOUNTEND
TLOOPMATCH LDA TFIRST
        STA TLAST
TSEARCH JSR TMATCH
        BCC TNOMATCH
        LDA OVOP
        CMP #$2A
        BEQ TINCC
        JSR TSEG
TINCC   INC TNUM
        CLC
        LDA TFIRST
        ADC TSEP
        STA TFIRST
        JMP TLOOPMATCH
TNOMATCH LDA TFIRST
        CMP TLEN
        BCS TLASTSEG
        INC TFIRST
        JMP TSEARCH
TLASTSEG LDA OVOP
        CMP #$2A
        BEQ TCOUNTEND
        JSR TSEG
        JMP TRET
TCOUNTEND LDA TNUM
        STA $2800,X
        LDA #$00
        STA $2900,X
        JMP UP
TMATCH  CLC
        LDA TFIRST
        ADC TSEP
        BCS TMNO
        CMP TLEN
        BEQ TMSTART
        BCS TMNO
TMSTART LDY TSEP
TMLOOP  CPY #$00
        BEQ TMYES
        STY TIDX
        TYA
        CLC
        ADC TFIRST
        TAY
        LDA ($16),Y
        LDY TIDX
        CMP ($18),Y
        BNE TMNO
        DEY
        JMP TMLOOP
TMYES   SEC
        RTS
TMNO    CLC
        RTS
TSPACE  LDY TFIRST
        CPY TLEN
        BEQ TRET
        INY
        LDA ($16),Y
        CMP #$21
        BCS TWORDIN
        INC TFIRST
        JMP TSPACE
TWORDIN LDA TFIRST
        STA TLAST
TWORDLP INC TFIRST
        LDY TFIRST
        CPY TLEN
        BEQ TWORDE
        INY
        LDA ($16),Y
        CMP #$21
        BCS TWORDLP
TWORDE  JSR TSEG
        JMP TSPACE
TRET    LDX TBASE
        LDA TDST
        STA $15
        JMP OBJUP
TSEG    JSR ALLOC
        SEC
        LDA TFIRST
        SBC TLAST
        STA ($14),Y
        TAY
TCOPY   CPY #$00
        BEQ TATTACH
        STY TIDX
        TYA
        CLC
        ADC TLAST
        TAY
        LDA ($16),Y
        LDY TIDX
        STA ($14),Y
        DEY
        JMP TCOPY
TATTACH LDA $15
        PHA
        LDA TDST
        STA $15
        LDA ($14),Y
        CLC
        ADC #$01
        STA ($14),Y
        ORA #$40
        TAY
        PLA
        STA ($14),Y
        RTS
TJOIN   JSR OBJARG
        JSR TINFO
        LDA TTAG
        JEQ TERROR
        CMP #$05
        JCS TERROR
        LDA $15
        STA TJLIST
        JSR TSTRING
        LDA $15
        STA TJSEP
        STX TBASE
        LDX TTOP
        JSR ALLOC
        LDA #$00
        STA TNUM
        STA TPOS
        LDA TJLIST
        STA $17
TJLOOP  LDA TPOS
        CMP TLEN
        BEQ TJEND
        CMP #$00
        BEQ TJITEM
        LDA TJSEP
        JSR TJADD
TJITEM  INC TPOS
        LDA TTAG
        CMP #$01
        JEQ TERROR
        LDA TPOS
        ORA #$40
        TAY
        LDA ($16),Y
        CMP #$30
        JCC TERROR
        JSR TJADD
        JMP TJLOOP
TJEND   LDY #$00
        LDA TNUM
        STA ($14),Y
        LDX TBASE
        JMP OBJUP
TJADD   STA $19
        LDY #$00
        LDA ($18),Y
        STA TSLEN
        CLC
        ADC TNUM
        JCS TERROR
        CMP #$FF
        JEQ TERROR
TJMORE  CPY TSLEN
        BEQ TJRET
        INY
        STY TIDX
        LDA ($18),Y
        INC TNUM
        LDY TNUM
        STA ($14),Y
        LDY TIDX
        JMP TJMORE
TJRET   RTS
TFIRST  DFB $00
TLAST   DFB $00
TDST    DFB $00
TNUM    DFB $00
TSEP    DFB $00
TIDX    DFB $00
TJLIST  DFB $00
TJSEP   DFB $00
; Wide signed arithmetic. Normalize back into VM words whenever possible.
WIDE    CMP #$06
        BNE SQWIDE
        JMP SQCHECK
SQWIDE  CMP #$07
        BEQ WOUT
        CMP #$15
        BEQ WKEEP
        CMP #$14
        BEQ WSTR
        JSR POP
        JSR WREAD
        LDY #$03
WSAVE   LDA WA,Y
        STA WB,Y
        DEY
        BPL WSAVE
        JSR POP
        JSR WREAD
        LDA OVOP
        CMP #$06
        JEQ WMUL
        CMP #$04
        BEQ WADD
        CMP #$0C
        BEQ WEQ
        SEC
        LDY #$00
WSUB    LDA WA,Y
        SBC WB,Y
        STA WA,Y
        INY
        TYA
        EOR #$04
        BNE WSUB
        LDA OVOP
        CMP #$0B
        BEQ WLESS
        JVS WERR
        JMP WPACK
WKEEP   JMP NEXT
WOUT    JSR POP
        LDA $2D00,X
        STA $17
        JSR WPRINT
        JMP LINE
WSTR    JSR POP
        LDA $2D00,X
        STA $17
        JSR WPRINT
        JMP OBJUP
WADD    CLC
        LDY #$00
WADC    LDA WA,Y
        ADC WB,Y
        STA WA,Y
        INY
        TYA
        EOR #$04
        BNE WADC
        JVS WERR
        JMP WPACK
WEQ     LDY #$03
WEC     LDA WA,Y
        CMP WB,Y
        BNE WFALSE
        DEY
        BPL WEC
        BMI WTRUE
WLESS   LDA WA3
        BVC WLSIGN
        EOR #$80
WLSIGN  BMI WTRUE
WFALSE  LDA #$00
        BEQ WBOOL
WTRUE   LDA #$01
WBOOL   STA $2800,X
        LDA #$00
        STA $2900,X
        JMP UP
WREAD   LDA $2D00,X
        CMP #$01
        BEQ WSMALL
        CMP #$30
        JCC TERROR
        STA $17
        LDY #$FF
        LDA ($16),Y
        CMP #$07
        JNE TERROR
WGET    LDY #$04
WGETLP  LDA ($16),Y
        DEY
        STA WA,Y
        TYA
        BNE WGETLP
        RTS
WSMALL  LDA $2800,X
        STA WA
        LDA $2900,X
        STA WA1
        ASL A
        LDA #$00
        SBC #$00
        EOR #$FF
        STA WA2
        STA WA3
        RTS
WNEG    SEC
        LDY #$00
WNEGLOOP LDA #$00
        SBC WA,Y
        STA WA,Y
        INY
        TYA
        EOR #$04
        BNE WNEGLOOP
        RTS
WMUL    LDA WA3
        EOR WB3
        STA WNEGATIVE
        BIT WA3
        BPL WABS2
        JSR WNEG
WABS2   BIT WB3
        BPL WMSTART
        SEC
        LDY #$00
WBNEG   LDA #$00
        SBC WB,Y
        STA WB,Y
        INY
        TYA
        EOR #$04
        BNE WBNEG
WMSTART LDY #$03
WZERO   LDA #$00
        STA WR,Y
        DEY
        BPL WZERO
WMSTEP  LSR WB3
        ROR WB2
        ROR WB1
        ROR WB
        BCC WSHIFT
        CLC
        LDY #$00
WMADD   LDA WA,Y
        ADC WR,Y
        STA WR,Y
        INY
        TYA
        EOR #$04
        BNE WMADD
        BCS WERR
WSHIFT  LDA WB
        ORA WB1
        ORA WB2
        ORA WB3
        BEQ WMDONE
        ASL WA
        ROL WA1
        ROL WA2
        ROL WA3
        BCS WERR
        JMP WMSTEP
WMDONE  LDY #$03
WMRES   LDA WR,Y
        STA WA,Y
        DEY
        BPL WMRES
        BIT WNEGATIVE
        BPL WPOS
        JSR WNEG
        BIT WA3
        BMI WPACK
        LDA WA
        ORA WA1
        ORA WA2
        ORA WA3
        BEQ WPACK
WERR    LDA #$06
        JMP FAIL
WPOS    BIT WA3
        BMI WERR
WPACK   LDA WA1
        ASL A
        LDA #$00
        SBC #$00
        EOR #$FF
        CMP WA2
        BNE WLARGE
        CMP WA3
        BNE WLARGE
        LDA WA
        STA $2800,X
        LDA WA1
        STA $2900,X
        JMP UP
WLARGE  JSR ALLOC
        LDA #$04
        STA ($14),Y
        LDY #$FF
        LDA #$07
        STA ($14),Y
        LDY #$00
WSTORE  LDA WA,Y
        INY
        STA ($14),Y
        CPY #$04
        BNE WSTORE
        JMP OBJUP
WPRINT  JSR WGET
        LDA WA3
        STA WMINUS
        LDA #$00
        STA WN
        BIT WA3
        BPL WDIV
        JSR WNEG
        LDA OVOP
        CMP #$14
        BEQ WDIV
        LDA #$2D
        JSR WPUT
WDIV    LDY #$20
        LDA #$00
WBIT    ASL WA
        ROL WA1
        ROL WA2
        ROL WA3
        ROL A
        CMP #$0A
        BCC WBITNEXT
        SBC #$0A
        INC WA
WBITNEXT DEY
        BNE WBIT
        ORA #$30
        PHA
        INC WN
        LDA WA
        ORA WA1
        ORA WA2
        ORA WA3
        BNE WDIV
        LDA OVOP
        CMP #$14
        BNE WPOP
        JSR ALLOC
        LDA #$00
        STA WLEN
        BIT WMINUS
        BPL WPOP
        LDA #$2D
        JSR WPUT
WPOP    PLA
        JSR WPUT
        DEC WN
        BNE WPOP
        RTS
WPUT    LDY OVOP
        CPY #$14
        BEQ WWSTR
        JMP CHAR
WWSTR   INC WLEN
        LDY WLEN
        STA ($14),Y
        TYA
        LDY #$00
        STA ($14),Y
        RTS
WA      DFB $00
WA1     DFB $00
WA2     DFB $00
WA3     DFB $00
WB      DFB $00
WB1     DFB $00
WB2     DFB $00
WB3     DFB $00
WR      DFB $00,$00,$00,$00
WNEGATIVE DFB $00
WN      DFB $00
WLEN    DFB $00
WMINUS  DFB $00

; The binding below a comprehension accumulator stays visible to the collector.
TCBEGIN JSR FETCH
        TAY
        LDA $2A00,Y
        STA $2800,X
        LDA $2B00,Y
        STA $2900,X
        LDA $2C00,Y
        STA $2D00,X
        JMP TAGUP
TCEND   JSR FETCH
        TAY
        DEX
        DEX
        LDA $2800,X
        STA $2A00,Y
        LDA $2900,X
        STA $2B00,Y
        LDA $2D00,X
        STA $2C00,Y
        LDA $2D01,X
        STA $2D00,X
        JMP TAGUP
