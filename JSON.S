; JSON scalar subset for ASCII interchange. Reject unsupported escapes.
JDUMPS  JSR POP
        LDA $2D00,X
        CMP #$01
        BNE JNONNUM
        INX
        JMP TOSTR
JNONNUM CMP #$02
        BNE JNULL
        LDA $2800,X
        BEQ JFALSE
        LDA #$00
        BEQ JTEXT
JFALSE  LDA #$05
        BNE JTEXT
JNULL   CMP #$03
        BNE JSTR
        LDA #$0B
JTEXT   PHA
        JSR ALLOC
        PLA
        STX JREG
        TAX
        LDY #$00
JLETTER LDA JWORDS,X
        BEQ JTXEND
        INY
        STA ($14),Y
        INX
        BNE JLETTER
JTXEND  LDX JREG
        JMP JDONE
JSTR    INX
        JSR JINIT
        LDA #$22
        JSR JADD
JENC    JSR JGET
        BCC JENCEND
        CMP #$22
        BEQ JESC
        CMP #$5C
        BEQ JESC
        CMP #$0D
        BNE JPRINT
        LDA #$6E
        BNE JESC
JPRINT  CMP #$20
        BCS JX13270
        JMP JERR
JX13270 NOP
        CMP #$7F
        BCC JX13277
        JMP JERR
JX13277 NOP
        JMP JEMIT
JESC    PHA
        LDA #$5C
        JSR JADD
        PLA
JEMIT   JSR JADD
        JMP JENC
JENCEND LDA #$22
        JSR JADD
JDONE   TYA
        LDY #$00
        STA ($14),Y
        JMP OBJUP
JERR    LDA #$0A
        JMP FAIL
JINIT   JSR ALLOC
        LDA $15
        STA JDST
        JSR OBJARG
        STA JSIZE
        LDY #$FF
        LDA ($14),Y
        BEQ JX13265
        JMP JERR
JX13265 NOP
        LDA $15
        STA $17
        LDA JDST
        STA $15
        INY
        STY JPOS
        RTS
JADD    CPY #$FE
        BCC JX13278
        JMP JERR
JX13278 NOP
        INY
        STA ($14),Y
        RTS
JGET    STY JOUT
        LDY JPOS
        CPY JSIZE
        BCS JEMPTY
        INY
        STY JPOS
        LDA ($16),Y
        LDY JOUT
        SEC
        RTS
JEMPTY  LDY JOUT
        CLC
        RTS
JLOADS  JSR JINIT
        JSR JGET
        BCS JX13271
        JMP JERR
JX13271 NOP
        CMP #$22
        BEQ JDEC
        CMP #$2D
        BEQ JINT
        CMP #$30
        BCS JX13272
        JMP JERR
JX13272 NOP
        CMP #$3A
        BCC JINT
        CMP #$74
        BEQ JTRUE
        CMP #$66
        BEQ JF
        CMP #$6E
        BEQ JX13266
        JMP JERR
JX13266 NOP
        LDA #$3C
        LDY #$0B
        BNE JTEST
JTRUE   LDA #$3A
        LDY #$00
        BEQ JTEST
JF      LDA #$3B
        LDY #$05
JTEST   PHA
        STY JWORD
JVERIFY LDY JPOS
        CPY JSIZE
        BEQ JFULL
        INY
        STY JPOS
        LDA ($16),Y
        INC JWORD
        LDY JWORD
        CMP JWORDS,Y
        BEQ JX13267
        JMP JERR
JX13267 NOP
        CMP #$00
        BNE JX13268
        JMP JERR
JX13268 NOP
        BNE JVERIFY
JFULL   LDY JWORD
        INY
        LDA JWORDS,Y
        BEQ JX13269
        JMP JERR
JX13269 NOP
        PLA
        JMP LOGVM
JINT    INX
        JMP TOINT
JDEC    JSR JGET
        BCS JX13273
        JMP JERR
JX13273 NOP
        CMP #$22
        BEQ JDECEND
        CMP #$20
        BCS JX13274
        JMP JERR
JX13274 NOP
        CMP #$5C
        BNE JWRITE
        JSR JGET
        BCS JX13275
        JMP JERR
JX13275 NOP
        CMP #$22
        BEQ JWRITE
        CMP #$5C
        BEQ JWRITE
        CMP #$6E
        BEQ JX13276
        JMP JERR
JX13276 NOP
        LDA #$0D
JWRITE  JSR JADD
        JMP JDEC
JDECEND JSR JGET
        BCC JX13279
        JMP JERR
JX13279 NOP
        JMP JDONE
JPOS DFB $00
JOUT DFB $00
JDST DFB $00
JREG DFB $00
JSIZE DFB $00
JWORD DFB $00
JWORDS DFB $74,$72,$75,$65,$00,$66,$61,$6C,$73,$65,$00,$6E,$75,$6C,$6C,$00
