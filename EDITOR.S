        JMP EDSTART
        JMP EDREDRAW
EDSTART JSR $FB2F
        LDA #$01
        STA ESLO
        STA VISUAL
        LDA #$00
        STA ESHI
        STA EDCOL
        STA RECORD
EDREDRAW JSR TEXT80
        JSR EDCLAMP
        LDX #$00
EDBANNER LDA EDMSG,X
        BEQ EDPAGE
        JSR CHAR
        INX
        BNE EDBANNER
EDPAGE  JSR FIRST
        LDA ESLO
        SEC
        SBC #$01
        AND #$F0
        STA ROW
        STA EDCNT
        LDA ESHI
        SBC #$00
        STA ROWH
        STA EDCNTH
EDSKIP  LDA EDCNT
        ORA EDCNTH
        BEQ EDSTARTPAGE
        JSR SKIPLINE
        LDA EDCNT
        BNE EDSDEC
        DEC EDCNTH
EDSDEC  DEC EDCNT
        JMP EDSKIP
EDSTARTPAGE LDA #$10
        STA EDCNT
EDROW   INC ROW
        BNE EDLABEL
        INC ROWH
EDLABEL LDA ROW
        CMP ESLO
        BNE EDOFF
        LDA ROWH
        CMP ESHI
        BNE EDOFF
        LDA #$3E
        BNE EDMARK
EDOFF   LDA #$20
EDMARK  JSR CHAR
        JSR ROWNUM
        LDA #$20
        JSR CHAR
        JSR ATEND
        BEQ EDEND
        LDY #$00
EDLETTER JSR ASRC
        BEQ EDEOL
        CPY EDCOL
        BCC EDINC
        TYA
        SEC
        SBC EDCOL
        CMP #$48
        BCS EDINC
        JSR ASRC
        JSR CHAR
EDINC   INY
        BNE EDLETTER
EDEOL   JSR ADVANCE
        JSR CR
        DEC EDCNT
        BNE EDROW
        JMP EDKEY
EDEND   LDA #$2B
        JSR CHAR
        JSR CR
EDKEY   JSR WKEY
        AND #$7F
        JSR UPPER
        CMP #$1B
        BNE LONGER1
        JMP EDQUIT
LONGER1 CMP #$43
        BNE EDC1
        JMP EDCOPY
EDC1    CMP #$56
        BNE EDC2
        JMP EDPASTE
EDC2    CMP #$46
        BNE EDC3
        JMP EDFIND
EDC3    CMP #$47
        BNE EDC4
        JMP EDAGAIN
EDC4    CMP #$54
        BNE EDC5
        JMP EDREPL
EDC5    CMP #$4C
        BNE EDC6
        JMP EDGOTO
EDC6    JSR EDEXTRA
        CMP #$52
        BNE LONGER2
        JMP EDRUN
LONGER2 NOP
        CMP #$0D
        BNE LONGER3
        JMP EDCHANGE
LONGER3 NOP
        CMP #$49
        BNE LONGER4
        JMP EDINSERT
LONGER4 NOP
        CMP #$44
        BNE LONGER5
        JMP EDDELETE
LONGER5 NOP
        CMP #$42
        BNE LONGER6
        JMP EDBREAK
LONGER6 NOP
        CMP #$0B
        BEQ EDUP
        CMP #$4B
        BEQ EDUP
        CMP #$0A
        BEQ EDDOWN
        CMP #$4A
        BEQ EDDOWN
        CMP #$4E
        BEQ EDNEXT
        CMP #$50
        BNE EDKEY
        LDA #$10
        BNE EDSUB
EDUP    LDA #$01
EDSUB   STA EDDIFF
        SEC
        LDA ESLO
        SBC EDDIFF
        STA ESLO
        LDA ESHI
        SBC #$00
        STA ESHI
        BCS LONGER7
        JMP EDSTART
LONGER7 NOP
        JMP EDREDRAW
EDNEXT  LDA #$10
        BNE EDADD
EDDOWN  LDA #$01
EDADD   CLC
        ADC ESLO
        STA ESLO
        BCC EDRETURN
        INC ESHI
EDRETURN JMP EDREDRAW
EDCLAMP LDA ESLO
        ORA ESHI
        BNE EDCOMP
        INC ESLO
EDCOMP  LDA ESHI
        CMP COUNTH
        BCC EDVALID
        BEQ JX25322
        JMP EDLAST
JX25322 NOP
        LDA ESLO
        CMP COUNT
        BCC EDVALID
        BEQ EDVALID
EDLAST  LDA COUNT
        CLC
        ADC #$01
        STA ESLO
        LDA COUNTH
        ADC #$00
        STA ESHI
        SEC
        RTS
EDVALID CLC
        RTS
EDCHANGE JSR EDCLAMP
        BCS EDINSERT
        LDA #$01
        JMP EDOPER
EDDELETE JSR EDCLAMP
        BCC LONGER8
        JMP EDKEY
LONGER8 NOP
        LDX #$00
EDCONF  LDA CONFMSG,X
        BEQ EDPOLL
        JSR CHAR
        INX
        BNE EDCONF
EDPOLL  JSR WKEY
        AND #$7F
        JSR UPPER
        CMP #$59
        BEQ LONGER9
        JMP EDREDRAW
LONGER9 NOP
        LDA #$03
        JMP EDOPER
EDINSERT LDA #$02
EDOPER  STA EDITOP
        JSR EDNUM
        JMP LINEOP
EDNUM   LDA ESLO
        STA WHICH
        LDA ESHI
        STA WHIGH
        RTS
EDBREAK JSR EDNUM
        JMP SETBREAK
EDQUIT  JSR EDCLEAR
        JMP PROMPT
EDRUN   JSR EDCLEAR
        JMP CRUN
EDCLEAR LDA #$00
        STA VISUAL
        JMP TEXT80
ESLO    DFB $00
ESHI    DFB $00
EDCNT   DFB $00
EDCNTH  DFB $00
EDDIFF  DFB $00
EDMSG DFB $50,$59,$54,$48,$4F,$4E,$20,$5D,$5B,$20,$35,$2E,$30,$20,$20,$20,$48,$2F,$45,$20,$54,$4F,$50,$2F,$45,$4E,$44,$20,$20,$20,$4A,$2F,$4B,$20,$44,$4F,$57,$4E,$2F,$55,$50,$20,$20,$20,$4E,$2F,$50,$20,$50,$41,$47,$45,$20,$20,$20,$3C,$20,$3E,$20,$53,$43,$52,$4F,$4C,$4C,$20,$20,$20,$4C,$20,$47,$4F,$54,$4F,$0D,$52,$45,$54,$55,$52,$4E,$20,$45,$44,$49,$54,$20,$20,$20,$49,$20,$49,$4E,$53,$45,$52,$54,$20,$20,$20,$44,$20,$44,$45,$4C,$45,$54,$45,$20,$20,$20,$42,$20,$42,$52,$45,$41,$4B,$20,$20,$20,$52,$20,$52,$55,$4E,$20,$20,$20,$45,$53,$43,$20,$45,$58,$49,$54,$0D,$46,$20,$46,$49,$4E,$44,$20,$20,$20,$47,$20,$4E,$45,$58,$54,$20,$4D,$41,$54,$43,$48,$20,$20,$20,$54,$20,$52,$45,$50,$4C,$41,$43,$45,$20,$20,$20,$43,$20,$43,$4F,$50,$59,$20,$4C,$49,$4E,$45,$20,$20,$20,$56,$20,$50,$41,$53,$54,$45,$20,$42,$45,$46,$4F,$52,$45,$0D,$0D,$00
CONFMSG DFB $44,$45,$4C,$45,$54,$45,$20,$54,$48,$49,$53,$20,$4C,$49,$4E,$45,$3F,$20,$59,$2F,$4E,$20,$00

EDCOL   DFB $00
EDEXTRA CMP #$08
        BEQ EDLEFT
        CMP #$3C
        BEQ EDLEFT
        CMP #$15
        BEQ EDRIGHT
        CMP #$3E
        BEQ EDRIGHT
        CMP #$48
        BEQ EDHOME
        CMP #$45
        BEQ EDBOTTOM
        RTS
EDLEFT  LDA EDCOL
        BEQ EDDONE
        SEC
        SBC #$40
        JMP EDCSET
EDRIGHT LDA EDCOL
        CMP #$40
        BCS EDDONE
        CLC
        ADC #$40
EDCSET  STA EDCOL
        JMP EDDONE
EDHOME  PLA
        PLA
        JMP EDSTART
EDBOTTOM  LDA COUNT
        STA ESLO
        LDA COUNTH
        STA ESHI
EDDONE  PLA
        PLA
        JMP EDREDRAW
EDFMSG DFB $46,$49,$4E,$44,$3A,$20,$00
EDRMSG DFB $52,$45,$50,$4C,$41,$43,$45,$3A,$20,$00
EDWMSG DFB $57,$49,$54,$48,$3A,$20,$00
EDLMSG DFB $4C,$49,$4E,$45,$3A,$20,$00
EDNMSG DFB $4E,$4F,$20,$4D,$41,$54,$43,$48,$00
EDBMSG DFB $54,$4F,$4F,$20,$4C,$4F,$4E,$47,$00
EDYMSG DFB $4C,$49,$4E,$45,$20,$43,$4F,$50,$49,$45,$44,$00
EDZMSG DFB $43,$4F,$50,$59,$20,$41,$20,$4C,$49,$4E,$45,$20,$46,$49,$52,$53,$54,$00
EDCLIP DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
EDNEED DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
; The clipboard and last query live in the editor overlay.
EDLOC   JSR FIRST
        LDA #$01
        STA ROW
        LDA #$00
        STA ROWH
EDSEEK  LDA ROW
        CMP ESLO
        BNE EDWALK
        LDA ROWH
        CMP ESHI
        BEQ EDPOS
EDWALK  JSR ATEND
        BEQ EDPOS
        JSR EDADV
        JMP EDSEEK
EDPOS   JMP ATEND
EDADV   JSR SKIPLINE
        INC ROW
        BNE EDRET
        INC ROWH
EDRET   RTS
EDCOPY  JSR EDLOC
        BNE EDCGO
        JMP EDKEY
EDCGO   LDY #$00
EDCP    JSR ASRC
        STA EDCLIP,Y
        BEQ EDCOK
        INY
        BPL EDCP
EDCOK   LDX #$00
EDCMSG  LDA EDYMSG,X
        BEQ EDWAIT
        JSR CHAR
        INX
        BNE EDCMSG
EDWAIT  JMP EDKEY
EDPASTE LDA EDCLIP
        BNE EDHAVE
        LDX #$00
EDNONE  LDA EDZMSG,X
        BEQ EDWAIT
        JSR CHAR
        INX
        BNE EDNONE
EDHAVE  JSR EDLOC
        LDX #$00
EDVP    LDA EDCLIP,X
        STA $2000,X
        BEQ EDINS
        INX
        BPL EDVP
EDINS   LDA #$02
        STA EDITOP
        JMP SPLICE
EDGOTO  LDX #$00
EDGPR   LDA EDLMSG,X
        BEQ EDGETN
        JSR CHAR
        INX
        BNE EDGPR
EDGETN  JSR EDINPUT
        LDA #$00
        STA ROW
        STA ROWH
        TAX
EDGNUM  LDA $2000,X
        BEQ EDGEND
        SEC
        SBC #$30
        CMP #$0A
        BCS EDABORT
        STA EDDIG
        LDA ROWH
        CMP #$19
        BCS EDABORT
        LDY #$0A
        LDA #$00
        STA EDTEMP
        STA EDTMPH
EDTEN   CLC
        LDA EDTEMP
        ADC ROW
        STA EDTEMP
        LDA EDTMPH
        ADC ROWH
        STA EDTMPH
        DEY
        BNE EDTEN
        CLC
        LDA EDTEMP
        ADC EDDIG
        STA ROW
        LDA EDTMPH
        ADC #$00
        STA ROWH
        INX
        BNE EDGNUM
EDGEND  LDA #$00
        STA EDAT
        JMP EDSELECT
EDABORT LDX TOP
        TXS
        JMP EDREDRAW
EDINPUT LDX #$00
EDINKEY JSR WKEY
        AND #$7F
        CMP #$1B
        BEQ EDABORT
        CMP #$0D
        BEQ EDACCEPT
        CMP #$08
        BEQ EDBACK
        CMP #$7F
        BEQ EDBACK
        CMP #$20
        BCC EDINKEY
        CPX #$7F
        BCS EDINKEY
        STA $2000,X
        JSR CHAR
        INX
        BNE EDINKEY
EDBACK  CPX #$00
        BEQ EDINKEY
        DEX
        LDA #$08
        JSR CHAR
        LDA #$20
        JSR CHAR
        LDA #$08
        JSR CHAR
        JMP EDINKEY
EDACCEPT LDA #$00
        STA $2000,X
        JMP CR
EDFIND  LDA #$00
        STA EDRFLAG
        TAX
EDFPR   LDA EDFMSG,X
        BEQ EDASK
        JSR CHAR
        INX
        BNE EDFPR
EDREPL  LDA #$01
        STA EDRFLAG
        LDX #$00
EDRPR   LDA EDRMSG,X
        BEQ EDASK
        JSR CHAR
        INX
        BNE EDRPR
EDASK   JSR EDINPUT
        CPX #$00
        BEQ EDABORT
EDCPQ   LDA $2000,X
        STA EDNEED,X
        DEX
        BPL EDCPQ
        JSR EDLOC
        JMP EDLOOK
EDAGAIN LDA #$00
        STA EDRFLAG
        LDA EDNEED
        BEQ EDFIND
        JSR EDLOC
        BEQ EDMISS
EDMORE  JSR EDADV
EDLOOK  JSR ATEND
        BEQ EDMISS
        LDA #$00
        STA EDAT
EDSCAN  LDY EDAT
        LDX #$00
EDCHECK LDA EDNEED,X
        BEQ EDMATCH
        JSR ASRC
        BEQ EDEOS
        CMP EDNEED,X
        BNE EDADV1
        INX
        INY
        BNE EDCHECK
EDADV1  INC EDAT
        JMP EDSCAN
EDEOS   LDA EDRFLAG
        BEQ EDMORE
EDMISS  LDX #$00
EDMPR   LDA EDNMSG,X
        BEQ EDMRET
        JSR CHAR
        INX
        BNE EDMPR
EDMRET  JMP EDKEY
EDMATCH STY EDSTOP
        LDA EDRFLAG
        BNE EDWITH
EDSELECT LDA ROW
        STA ESLO
        LDA ROWH
        STA ESHI
        LDA EDAT
        AND #$40
        STA EDCOL
        JMP EDREDRAW
EDWITH  LDX #$00
EDWPR   LDA EDWMSG,X
        BEQ EDNEW
        JSR CHAR
        INX
        BNE EDWPR
EDNEW   JSR EDINPUT
        TXA
        CLC
        ADC EDAT
        BMI EDLONG
        TAY
        STY EDAFTER
EDSHIFT CPX #$00
        BEQ EDPRE
        DEX
        DEY
        LDA $2000,X
        STA $2000,Y
        JMP EDSHIFT
EDPRE   LDY #$00
EDPFX   CPY EDAT
        BEQ EDSUFF
        JSR ASRC
        STA $2000,Y
        INY
        BNE EDPFX
EDSUFF  LDY EDSTOP
        LDX EDAFTER
EDREST  JSR ASRC
        STA $2000,X
        BEQ EDWRITE
        INY
        INX
        BPL EDREST
EDLONG  LDX #$00
EDLPR   LDA EDBMSG,X
        BEQ EDMRET
        JSR CHAR
        INX
        BNE EDLPR
EDWRITE LDA #$01
        STA EDITOP
        JMP SPLICE
EDRFLAG DFB $00
EDAT    DFB $00
EDSTOP  DFB $00
EDAFTER DFB $00
EDTEMP  DFB $00
EDTMPH  DFB $00
EDDIG   DFB $00
