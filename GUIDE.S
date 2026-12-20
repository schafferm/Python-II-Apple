; Disk overlay. Scratch $9400-$B3FF is shared with LOAD.
        LDA $2000
        JSR UPPER
        CMP #$4D
        BNE GNH
        JMP MEMORY
GNH     CMP #$48
        BNE GNU
        LDY $2004
        CPY #$28
        BEQ GNU
        JMP CHELP
GNU     CMP #$4C
        BEQ GCAT
        JMP GQUERY
GCAT    NOP
        JSR $BF00
        DFB $C7
        DA PREFIXP
        BIT $C082
        BCC GOPEN
        JMP DISKERR
GOPEN   JSR OPENIT
        LDA #$94
        STA BUFHI
        LDA #$08
        JSR READBLOCK
        JSR SHUT
        LDA #$94
        STA $11
        LDA #$2B
        STA $10
GENTRY  LDY #$00
        LDA ($10),Y
        BEQ GSKIP
        AND #$0F
        CMP #$05
        BCC GSKIP
        STA GLEN
        SEC
        SBC #$03
        TAY
        LDA ($10),Y
        CMP #$2E
        BNE GSKIP
        LDX #$02
GEXT    LDY GLEN
        LDA ($10),Y
        CMP EXTC,X
        BNE GBAD
        DEY
        LDA ($10),Y
        CMP EXTB,X
        BNE GBAD
        DEY
        LDA ($10),Y
        CMP EXTS,X
        BEQ GPRINT
GBAD    DEX
        BPL GEXT
        BMI GSKIP
GPRINT  LDY #$00
GPN     INY
        LDA ($10),Y
        JSR CHAR
        CPY GLEN
        BNE GPN
        JSR CR
GSKIP   CLC
        LDA $10
        ADC #$27
        STA $10
        BCC GCHECK
        INC $11
GCHECK  LDA $10
        CMP #$FF
        BNE GENTRY
        LDA $11
        AND #$01
        BEQ GENTRY
        INC $11
        LDA #$04
        STA $10
        LDA $11
        CMP #$9C
        BCS GDONE
        JMP GENTRY
GDONE   JMP PROMPT
GQUERY  LDX #$04
        CMP #$44
        BEQ GPARSE
        INX
GPARSE  LDY #$00
GNAME   LDA $2000,X
        JSR UPPER
        INX
        CMP #$29
        BEQ GALL
        CMP #$2E
        BEQ GMEMBER
        CMP #$30
        BCC GERR
        CMP #$5B
        BCS GERR
        INY
        CPY #$0C
        BCS GERR
        STA $1B00,Y
        STA GMATCHER,Y
        JMP GNAME
GALL    STY GLEN
        LDY #$00
        BEQ GCLOSE
GMEMBER STY GLEN
        LDY #$00
GGET    LDA $2000,X
        JSR UPPER
        INX
        CMP #$29
        BEQ GEND
        CMP #$30
        BCC GERR
        CPY #$08
        BCS GERR
        STA GWORD,Y
        INY
        BNE GGET
GEND    CPY #$00
        BEQ GERR
GCLOSE  LDA $2000,X
        BNE GERR
        LDA GLEN
        BEQ GERR
        LDX #$00
        BEQ GFIND
GERR    JMP SYNTAX
GFIND   JSR GBUILT
        STX GNUM
        LDY GLEN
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
        BCC GHDR
        CMP #$46
        BEQ GAGAIN
        JMP DISKERR
GAGAIN  LDX GNUM
        INX
        CPX #$03
        BNE GFIND
        LDX #$00
GNO     LDA GMISS,X
        BEQ GDONE2
        JSR CHAR
        INX
        BNE GNO
GDONE2  JMP PROMPT
GHDR    LDA REFNO
        STA IOREF
        STA CLOSEREF
        LDA #$94
        STA BUFHI
        LDA #$01
        JSR READBLOCK
        JSR SHUT
        LDA GOTH
        BEQ GERR
        LDA $9400
        CMP #$D2
        BNE GERR
        LDA $9403
        CMP #$16
        BCS GERR
        STA GCOUNT
        LDA #$10
        STA GOFF
GLOOP   LDA GCOUNT
        BEQ GFINAL
        LDX GOFF
        LDA GWORD
        BEQ GSHOW
        LDY #$00
GCOMPARE LDA $9400,X
        CMP GWORD,Y
        BNE GADV
        INX
        INY
        CPY #$08
        BNE GCOMPARE
        JMP GDETAIL
GSHOW   JSR GSIG
        JSR CR
GADV    CLC
        LDA GOFF
        ADC #$0B
        STA GOFF
        DEC GCOUNT
        JMP GLOOP
GFINAL  LDX #$0B
GPIMOD  LDA GMATCHER,X
        CMP GPINAME,X
        BNE GNOTPI
        DEX
        BPL GPIMOD
        LDA GWORD
        BEQ GPILIST
        LDX #$07
GPIWORD LDA GWORD,X
        CMP GPIKEY,X
        BNE GNOTPI
        DEX
        BPL GPIWORD
        LDX #$00
GPIMORE LDA GPITEXT,X
        BEQ GPIEXIT
        JSR CHAR
        INX
        BNE GPIMORE
GPILIST LDA #$50
        JSR CHAR
        LDA #$49
        JSR CHAR
        JSR CR
GPIEXIT JMP PROMPT
GNOTPI  LDA GWORD
        BNE GUNKNOWN
        JMP PROMPT
GUNKNOWN LDX #$00
        JMP GNO
GSIG    LDX GOFF
        LDY #$08
GSYMBOL LDA $9400,X
        BEQ GARGS
        JSR CHAR
        INX
        DEY
        BNE GSYMBOL
GARGS   LDA #$28
        JSR CHAR
        LDX GOFF
        LDY $9408,X
        BEQ GRIGHT
        CPY #$0B
        BCS GRIGHT
        LDX #$41
GARG    TXA
        JSR CHAR
        INX
        DEY
        BEQ GRIGHT
        LDA #$2C
        JSR CHAR
        JMP GARG
GRIGHT  LDA #$29
        JMP CHAR
; Fixed 128-byte help records, keyed by module and export.
GDETAIL LDX #$08
GDCOPY  LDA GBOOK,X
        STA $1B00,X
        DEX
        BPL GDCOPY
        LDX #$03
        JSR CACHEOPEN
        LDA #$96
        STA BUFHI
GCHUNK  LDA #$06
        JSR READBLOCK
        LDA GOTH
        ORA GOTL
        BEQ GLOSE
        LDA #$00
        STA $10
        LDA #$96
        STA $11
GSEEK   LDY #$00
GTEST   LDA ($10),Y
        CMP GMATCHER,Y
        BNE GINC
        INY
        CPY #$14
        BNE GTEST
GOUT    LDA ($10),Y
        BEQ GFIN
        JSR CHAR
        INY
        BPL GOUT
GFIN    CLC
        JSR SHUT
        JMP PROMPT
GINC    LDA $10
        EOR #$80
        STA $10
        BNE GSEEK
        INC $11
        LDA $11
        CMP #$9C
        BCC GSEEK
        JMP GCHUNK
GLOSE   CLC
        JSR SHUT
        JSR GSIG
        JSR CR
        JMP PROMPT
GBOOK   DFB $08,$48,$45,$4C,$50,$2E,$42,$49,$4E
GMISS   DFB $3F,$20,$55,$4E,$4B,$4E,$4F,$57,$4E,$20,$4D,$4F,$44,$55,$4C,$45,$20,$4F,$52,$20,$4E,$41,$4D,$45,$0D,$00
GCOUNT  DFB $00
GOFF    DFB $00
GNUM    DFB $00
GLEN    DFB $00
GMATCHER DFB $00
GMOD    DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
GWORD   DFB $00,$00,$00,$00,$00,$00,$00,$00

GPINAME DFB $00,$4D,$41,$54,$48,$00,$00,$00,$00,$00,$00,$00
GPIKEY  DFB $50,$49,$00,$00,$00,$00,$00,$00
GPITEXT DFB $4D,$41,$54,$48,$2E,$50,$49,$0D,$43,$49,$52,$43,$4C,$45,$20,$43,$4F,$4E,$53,$54,$41,$4E,$54,$2C,$20,$41,$50,$50,$52,$4F,$58,$2E,$20,$33,$2E,$31,$34,$31,$35,$39,$32,$36,$35,$0D,$3E,$3E,$3E,$20,$50,$52,$49,$4E,$54,$28,$4D,$41,$54,$48,$2E,$50,$49,$29,$0D,$00

CHELP   JMP TOPICS
MEMORY  LDX #$00
        JSR LABELTEXT
        LDA COUNT
        LDY COUNTH
        JSR DECOUT
        JSR CR
        LDX #$00
        JSR LABELTEXT
        LDA #$00
        SEC
        SBC TAIL
        PHA
        LDA #$80
        SBC TAILH
        TAY
        PLA
        JSR DECOUT
        JSR CR
        LDX #$00
        JSR LABELTEXT
        LDA LASTBC
        LDY LASTBCH
        JSR DECOUT
        JSR CR
        LDX #$00
        JSR LABELTEXT
        SEC
        LDA #$FF
        SBC LASTBC
        PHA
        LDA #$3F
        SBC LASTBCH
        TAY
        PLA
        JSR DECOUT
        JSR CR
        LDA #$00
        STA LABELPOS
        JSR RCSTAT
        JMP SHOWMODS
LABELTEXT LDX LABELPOS
LABELMORE LDA MEMTEXT,X
        INX
        CMP #$00
        BEQ LABELDONE
        JSR CHAR
        JMP LABELMORE
LABELDONE STX LABELPOS
        RTS
MEMTEXT DFB $4C,$49,$4E,$45,$53,$3A,$20,$00,$53,$4F,$55,$52,$43,$45,$20,$46,$52,$45,$45,$3A,$20,$00,$4C,$41,$53,$54,$20,$52,$55,$4E,$20,$43,$4F,$44,$45,$3A,$20,$00,$43,$4F,$44,$45,$20,$46,$52,$45,$45,$3A,$20,$00
LABELPOS   DFB $00

GBUILT  CPX #$00
        BNE GBRET
        LDA GMATCHER
        BNE GBRET
        LDY #$00
GBNEXT  LDX #$00
GBMATCH LDA GMOD,X
        CMP GBTABLE,Y
        BNE GBSKIP
        INY
        INX
        CMP #$00
        BNE GBMATCH
        LDA GWORD
        BEQ GBSHOW
        JMP GUNKNOWN
GBSHOW  LDA GBTABLE,Y
        BEQ GBEND
        JSR CHAR
        INY
        BNE GBSHOW
GBEND   JMP PROMPT
GBSKIP  LDA GBTABLE,Y
        INY
        CMP #$00
        BNE GBSKIP
GBSKIP2 LDA GBTABLE,Y
        INY
        CMP #$00
        BNE GBSKIP2
        LDA GBTABLE,Y
        BNE GBNEXT
        LDX #$00
GBRET   RTS
GBTABLE DFB $53,$54,$52,$00,$53,$50,$4C,$49,$54,$28,$29,$20,$4F,$52,$20,$53,$50,$4C,$49,$54,$28,$53,$45,$50,$29,$0D,$4A,$4F,$49,$4E,$28,$49,$54,$45,$4D,$53,$29,$0D,$53,$54,$41,$52,$54,$53,$57,$49,$54,$48,$28,$50,$52,$45,$46,$49,$58,$29,$0D,$45,$4E,$44,$53,$57,$49,$54,$48,$28,$53,$55,$46,$46,$49,$58,$29,$0D,$43,$4F,$55,$4E,$54,$28,$53,$55,$42,$29,$0D,$55,$50,$50,$45,$52,$28,$29,$20,$4C,$4F,$57,$45,$52,$28,$29,$20,$53,$54,$52,$49,$50,$28,$29,$0D,$46,$49,$4E,$44,$28,$53,$55,$42,$29,$20,$52,$45,$50,$4C,$41,$43,$45,$28,$4F,$4C,$44,$2C,$4E,$45,$57,$29,$0D,$00,$4C,$49,$53,$54,$00,$41,$50,$50,$45,$4E,$44,$28,$49,$54,$45,$4D,$29,$0D,$4C,$45,$4E,$28,$4C,$29,$20,$53,$55,$4D,$28,$4C,$29,$20,$4C,$5B,$49,$5D,$20,$4C,$5B,$41,$3A,$42,$5D,$0D,$00,$00
TOPICS  LDX #$0A
TCFILE  LDA TCNAME,X
        STA $1B00,X
        DEX
        BPL TCFILE
        JSR OPENIT
        LDA #$94
        STA BUFHI
        LDX #$04
TCSPACE LDA $2000,X
        CMP #$20
        BNE TCSAVE
        INX
        BNE TCSPACE
TCSAVE  STX TCSTART
TCREAD  LDA #$02
        JSR READBLOCK
        LDA GOTH
        CMP #$02
        BNE TCSTOP
        LDX TCSTART
        LDA $2000,X
        CMP #$3F
        BNE TCEXACT
        JSR TCSEARCH
        JMP TCREAD
TCEXACT LDY #$00
TCNEXT  LDX TCSTART
TCMORE  LDA $2000,X
        BEQ TCENDKEY
        JSR UPPER
        CMP $9400,Y
        BNE TCSKIP
        INX
        INY
        BNE TCMORE
TCENDKEY LDA $9400,Y
        BEQ TCFOUND
TCSKIP  LDA $9400,Y
        INY
        CMP #$FF
        BEQ TCREAD
        CMP #$00
        BNE TCSKIP
        BEQ TCNEXT
TCFOUND INC TCHIT
        LDA #$40
        STA $10
        LDA #$94
        STA $11
        LDY #$00
TCCHAR  LDA ($10),Y
        BEQ TCREAD
        JSR CHAR
        INY
        BNE TCCHAR
        INC $11
        BNE TCCHAR
TCSTOP  CLC
        JSR SHUT
        LDA TCHIT
        BNE TCOK
        LDX #$00
TCMSG   LDA TCMISS,X
        BEQ TCOK
        JSR CHAR
        INX
        BNE TCMSG
TCOK    JMP PROMPT
TCSTART DFB $00
TCHIT   DFB $00
TCNAME  DFB $0A,$4D,$41,$4E,$55,$41,$4C,$2E,$54,$58,$54
TCMISS  DFB $3F,$20,$54,$4F,$50,$49,$43,$20,$20,$54,$52,$59,$20,$48,$45,$4C,$50,$0D,$00
; HELP ?text searches the bodies of all reference pages.
TCSEARCH LDA #$40
        STA $10
        LDA #$94
        STA $11
TCAT    LDY #$00
        LDA ($10),Y
        BEQ TCDONE
        LDX TCSTART
        INX
TCWORDS LDA $2000,X
        BEQ TCYES
        JSR UPPER
        STA TCCHR
        LDA ($10),Y
        BEQ TCDONE
        JSR UPPER
        CMP TCCHR
        BNE TCINC
        INX
        INY
        BNE TCWORDS
TCINC   INC $10
        BNE TCAT
        INC $11
        BNE TCAT
TCYES   INC TCHIT
        LDX #$00
TCALIAS LDA $9400,X
        BEQ TCSPL
        CMP #$FF
        BEQ TCOUTEND
        JSR CHAR
        JMP TCINCR
TCSPL   LDA #$20
        JSR CHAR
TCINCR  INX
        CPX #$40
        BCC TCALIAS
TCOUTEND JSR CR
TCDONE  RTS
TCCHR   DFB $00
