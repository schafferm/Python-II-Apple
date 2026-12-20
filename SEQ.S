        ORG $B400
; Sequence repetition and concatenation. Preserve source pages through ALLOC.
SEQREP  LDA $2CFE,X
        CMP #$01
        BEQ SQLINT
        LDA $2CFF,X
        CMP #$01
        BEQ SQRINT
SQBAD   JMP TYPEERR
SQLINT  DEX
        LDA $2D00,X
        DEX
        JMP SQREPC
SQRINT  DEX
        LDA $2CFF,X
        JSR SQTIMES
        DEX
        JMP SQSTART
SQREPC  JSR SQTIMES
SQSTART STA $19
        LDA #$00
        STA SQNEXT
        JMP SQRUN
SQTIMES PHA
        LDA $2900,X
        BMI SQNEG
        BNE SQBAD
        LDA $2800,X
        JMP SQNUM
SQNEG   LDA #$00
SQNUM   STA SQN
        PLA
        RTS
SQJOIN  INX
        JSR ALLOC
        DEX
        DEX
        LDA $2D01,X
        CMP #$30
        BCC SQBAD
        STA SQNEXT
        LDA #$01
        STA SQN
        LDA $2D00,X
        STA $19
SQRUN   JSR SQTAG
        STA SQKIND
        LDY #$FF
        STA ($14),Y
        LDA $15
        STA SQDEST
        LDA SQN
        BEQ SQDONE
SQPASS  JSR SQTAG
        CMP SQKIND
        BNE SQBAD
        LDA #$00
        STA SQI
        TAY
        LDA ($18),Y
        STA SEQLEN
SEQLOOP  LDA SQI
        CMP SEQLEN
        BEQ SQEND
        INC SQI
        LDA SQKIND
        BEQ SQSTR
        LDA $19
        STA $15
        JSR $1006
        LDA SQI
        STA $1017
        JSR $100C
        LDA SQDEST
        STA $15
        JSR $1006
        JSR $1009
        JMP SEQLOOP
SQSTR   LDY #$00
        LDA ($14),Y
        CMP #$FE
        BCS SQERR
        ADC #$01
        STA ($14),Y
        PHA
        LDY SQI
        LDA ($18),Y
        PLA
        TAY
        STY SQOFF
        LDY SQI
        LDA ($18),Y
        LDY SQOFF
        STA ($14),Y
        JMP SEQLOOP
SQEND   DEC SQN
        BNE SQPASS
        LDA SQNEXT
        BEQ SQDONE
        STA $19
        LDA #$00
        STA SQNEXT
        INC SQN
        JMP SQPASS
SQDONE  JMP OBJUP
SQERR   JMP TYPEERR
