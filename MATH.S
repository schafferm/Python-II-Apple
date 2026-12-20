        JMP FDIV
        JMP FDEC
        JMP FPOWER
        JMP FDISPATCH
        JMP FITEM
        JMP FPFLOAT
; convert a stack entry at X into the Applesoft FAC
FACGET  LDA #$00
        STA $A4
        LDA $2D00,X
        CMP #$01
        BNE FACREAL
        LDY $2800,X
        LDA $2900,X
        JMP $E2F2
FACREAL JSR ISFLOAT
        BEQ DIST52
        JMP TYPEERR
DIST52 NOP
        LDA #$00
        LDY $2D00,X
        JMP $EAF9
TAKEONE JSR POP
        STX FSTACK
        JSR FACGET
        LDX FSTACK
        RTS
TWOFAC  JSR RAWPAIR
        STX FRIGHT
        DEX
        STX FSTACK
        JSR FACGET
        LDX #$90
        LDY #$21
        JSR $EB2B
        LDX FRIGHT
        JSR FACGET
        LDA #$90
        LDY #$21
        RTS
FPFLOAT JSR TAKEONE
        JMP PUSHFAC
FPABS   JSR TAKEONE
        LSR $A2
        JMP PUSHFAC
FPSQRT  JSR TAKEONE
        BIT $A2
        BPL DIST53
        JMP TYPEERR
DIST53 NOP
        JSR $EE8D
        JMP PUSHFAC
FPSIN   JSR TAKEONE
        JSR $EFF1
        JMP PUSHFAC
FPCOS   JSR TAKEONE
        JSR $EFEA
        JMP PUSHFAC
FPROUND JSR TAKEONE
        LDA $A2
        AND #$80
        ORA #$00
        STA $2191
        LDA #$80
        STA $2190
        LDA #$00
        STA $2192
        STA $2193
        STA $2194
        LDA #$90
        LDY #$21
        JSR $E7BE
        JMP FINT
FPMAX   LDA #$01
        BNE FMINMAX
FPMIN   LDA #$FF
FMINMAX STA FOPER
        JSR TWOFAC
        JSR $EBB2
        CMP FOPER
        BNE DIST54
        JMP PUSHFAC
DIST54 NOP
        LDA #$90
        LDY #$21
        JSR $EAF9
        JMP PUSHFAC
FDIV    JSR TWOFAC
        LDX $9D
        BNE FDIVOK
        LDA #$07
        JMP FAIL
FDIVOK  JSR $EA66
        JMP PUSHFAC
FDISPATCH STA FOPER
        CMP #$07
        BNE DIST55
        JMP FPRINT
DIST55 NOP
        CMP #$14
        BNE DIST56
        JMP FPRINT
DIST56 NOP
        CMP #$15
        BNE DIST57
        JMP FCONVERT
DIST57 NOP
        JSR TWOFAC
        LDX FOPER
        CPX #$04
        BEQ FADD
        CPX #$05
        BEQ FSUB
        CPX #$06
        BEQ FMUL
        JSR $EBB2
        LDY FOPER
        CPY #$0C
        BEQ FEQ
        CMP #$01
        JMP FBOOL
FEQ     CMP #$00
FBOOL   BEQ FTRUE
        LDA #$00
        BEQ FANSWER
FTRUE   LDA #$01
FANSWER LDX FSTACK
        STA $2800,X
        LDA #$00
        STA $2900,X
        JMP UP
FADD    JSR $E7BE
        JMP PUSHFAC
FSUB    JSR $E7A7
        JMP PUSHFAC
FMUL    JSR $E97F
        JMP PUSHFAC
FDEC    STX FSTACK
        LDA #$00
        STA $9D
        STA $A4
        STA $A2
        STA $AC
        STA FFRACT
        STA FEXP
        STA FDOT
FCHAR   JSR FETCH
        CMP #$45
        BNE FNEXP
        JSR FETCH
        STA FEXP
        JMP FCHAR
FNEXP   CMP #$00
        CMP #$00
        BEQ FEND
        CMP #$2E
        BNE FDIG
        INC FDOT
        JMP FCHAR
FDIG    AND #$0F
        PHA
        JSR $EA39
        PLA
        JSR $ECD5
        LDA FDOT
        BEQ FCHAR
        INC FFRACT
        JMP FCHAR
FEND    LDA FFRACT
        BNE DIST58
        JMP FAPPLY
DIST58 NOP
        JSR $EA55
        DEC FFRACT
        JMP FEND
FCONVERT JSR TAKEONE
FINT    LDA $9D
        CMP #$90
        BCC DIST59
        JMP RANGE
DIST59 NOP
        LDA $A2
        STA FNEG
        LSR $A2
        JSR $EBF2
        LDX FSTACK
        LDA $A1
        STA $2800,X
        LDA $A0
        STA $2900,X
        BIT FNEG
        BMI DIST60
        JMP UP
DIST60 NOP
        SEC
        LDA #$00
        SBC $2800,X
        STA $2800,X
        LDA #$00
        SBC $2900,X
        STA $2900,X
        JMP UP
FPRINT  JSR TAKEONE
        LDA #$00
        STA $A4
        JSR $ED34
        JSR FFORMAT
        LDX FSTACK
        LDA FOPER
        CMP #$07
        BEQ PRINTFAC
        JSR ALLOC
PRINTFAC LDY #$00
        STY FCOUNT
        LDA $0100
        CMP #$20
        BNE FLETTER
        INY
FLETTER LDA $0100,Y
        BEQ FSTOP
        INC FCOUNT
        BIT FCOUNT
        PHA
        LDA FOPER
        CMP #$07
        BEQ FSCREEN
        STY FPOS
        LDY FCOUNT
        PLA
        STA ($14),Y
        LDY FPOS
        JMP FADV
FSCREEN PLA
        JSR CHAR
FADV    INY
        JMP FLETTER
FSTOP   LDA FOPER
        CMP #$07
        BNE DIST61
        JMP LINE
DIST61 NOP
        LDY #$00
        LDA FCOUNT
        STA ($14),Y
        JMP OBJUP
FPSQUARE LDA #$01
        STA FPOWERINT
        LDA #$02
        BNE FPOWERSET
FPCUBE  LDA #$01
        STA FPOWERINT
        LDA #$03
        BNE FPOWERSET
FPOWER  LDA $2CFF,X
        STA FPOWERINT
        JSR TAKEONE
        LDA $9D
        CMP #$89
        BCC DIST62
        JMP RANGE
DIST62 NOP
        BIT $A2
        BPL DIST63
        JMP RANGE
DIST63 NOP
        LDX #$90
        LDY #$21
        JSR $EB2B
        JSR $EBF2
        LDA $A1
        STA FCOUNT
        TAY
        LDA #$00
        JSR $E2F2
        LDA #$90
        LDY #$21
        JSR $EBB2
        CMP #$00
        BEQ DIST64
        JMP TYPEERR
DIST64 NOP
        LDX FSTACK
        LDA FCOUNT
FPOWERSET STA FCOUNT
        LDA $2CFF,X
        CMP #$01
        BEQ FPTAKE
        STA FPOWERINT
FPTAKE  NOP
        JSR TAKEONE
        LDX #$90
        LDY #$21
        JSR $EB2B
        LDA #$00
        LDY #$01
        JSR $E2F2
FPOWERLOOP LDA FCOUNT
        BEQ FPDONE
        LDA #$90
        LDY #$21
        JSR $E97F
        JSR BOUNDS
        DEC FCOUNT
        JMP FPOWERLOOP
FPDONE  LDA FPOWERINT
        CMP #$01
        BNE PUSHFAC
        LDA $9D
        CMP #$90
        BCS PUSHFAC
        JMP FINT
FPOWERINT DFB $00
BOUNDS  LDA $9D
        BEQ FOK
        CMP #$B1
        BCC DIST65
        JMP RANGE
DIST65 NOP
        CMP #$50
        BCS DIST66
        JMP RANGE
DIST66 NOP
FOK     RTS
PUSHFAC JSR BOUNDS
        LDA #$00
        STA $16
        LDX FSTACK
        JSR ALLOC
        LDY #$FF
        LDA #$02
        STA ($14),Y
        LDY $15
        LDX #$00
        JSR $EB2B
        LDX FSTACK
        JMP OBJUP
FCOUNT  DFB $00
FSTACK  DFB $00
FRIGHT  DFB $00
FOPER   DFB $00
FFRACT  DFB $00
FDOT    DFB $00
FNEG    DFB $00
FPOS    DFB $00
; Signed word inputs for discrete functions.
FPWORD  JSR POP
        LDA $2D00,X
        CMP #$01
        BNE FPWERR
        LDA $2900,X
        BMI FPWERR
        LDA $2800,X
        RTS
FPWERR  JMP TYPEERR
FPISQRT JSR FPWORD
        LDA #$01
        STA ODDLO
        LDA #$00
        STA ODDHI
        TAY
ISQMORE SEC
        LDA $2800,X
        SBC ODDLO
        STA $2800,X
        LDA $2900,X
        SBC ODDHI
        BCC ISQDONE
        STA $2900,X
        INY
        INC ODDLO
        INC ODDLO
        BNE ISQMORE
        INC ODDHI
        JMP ISQMORE
ISQDONE TYA
ISQRET  STA $2800,X
        LDA #$00
        STA $2900,X
        JMP UP
ODDLO DFB $00
ODDHI DFB $00
FPGCD   JSR PAIR
        LDA $28FF,X
        ORA $2900,X
        BMI FPWERR
GCDLOOP LDA $2800,X
        ORA $2900,X
        BEQ GCDRET
        LDA $27FF,X
        ORA $28FF,X
        BEQ GCDCOPY
        SEC
        LDA $27FF,X
        SBC $2800,X
        TAY
        LDA $28FF,X
        SBC $2900,X
        BCC GCDLESS
        STA $28FF,X
        TYA
        STA $27FF,X
        JMP GCDLOOP
GCDLESS SEC
        LDA $2800,X
        SBC $27FF,X
        STA $2800,X
        LDA $2900,X
        SBC $28FF,X
        STA $2900,X
        JMP GCDLOOP
GCDCOPY LDA $2800,X
        STA $27FF,X
        LDA $2900,X
        STA $28FF,X
GCDRET  JMP NEXT
; Applesoft suppresses leading zero and integral fractions.
FFORMAT LDX #$00
FFSCAN  LDA $0100,X
        BEQ FFWHOLE
        CMP #$45
        BEQ FFEXP
        CMP #$2E
        BEQ FFPOINT
        INX
        BNE FFSCAN
FFWHOLE LDA #$2E
        STA $0100,X
        LDA #$30
        STA $0101,X
        LDA #$00
        STA $0102,X
FFDONE  RTS
FFEXP   LDA #$65
        STA $0100,X
        RTS
FFPOINT CPX #$00
        BEQ FFMOVE
        CPX #$01
        BNE FFDONE
        LDA $0100
        CMP #$2D
        BNE FFDONE
FFMOVE  STX FFAT
FFEND   INX
        LDA $0100,X
        BNE FFEND
FFSHIFT LDA $0100,X
        STA $0101,X
        CPX FFAT
        BEQ FFZERO
        DEX
        JMP FFSHIFT
FFZERO  LDA #$30
        STA $0100,X
        RTS
FFAT    DFB $00
FITEM   STX FSTACK
        JSR FACGET
        LDA #$00
        STA $A4
        JSR $ED34
        JSR FFORMAT
        LDX FSTACK
        LDY #$00
FILP    LDA $0100,Y
        BEQ FIRET
        CMP #$20
        BEQ FISKIP
        JSR CHAR
FISKIP  INY
        BNE FILP
FIRET   RTS
FAPPLY  LDA FEXP
        BMI FNEGEXP
        BEQ FEXDONE
        JSR $EA39
        DEC FEXP
        JMP FAPPLY
FNEGEXP AND #$7F
        BEQ FEXDONE
        JSR $EA55
        DEC FEXP
        JMP FAPPLY
FEXDONE JMP PUSHFAC
FEXP    DFB $00
