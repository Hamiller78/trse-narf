
 processor 6502
	org $801
StartBlock801:
	; Starting new memory block at $801
	.byte $b ; lo byte of next line
	.byte $8 ; hi byte of next line
	.byte $0a, $00 ; line 10 (lo, hi)
	.byte $9e, $20 ; SYS token and a space
	.byte   $32,$30,$36,$34
	.byte $00, $00, $00 ; end of program
	; Ending memory block at $801
EndBlock801:
	org $810
StartBlock810:
	; Starting new memory block at $810
Clock
	jmp block1
str_p1	= $02
str_p2	= $04
str_p3	= $08
str_cp	= $16
str_i	dc.b	0
str_j	dc.b	0
str_li	dc.b	0
str_ii	dc.b	0
str_jj	dc.b	0
str_b	dc.b	0
str_c	dc.b	0
str_num	dc.w	0
str_chars		dc.b	"0123456789ABCDEF"
	dc.b	0
str_lnum	dc.l	0
Screen_p1	= $0B
Screen_sp	= $0D
Screen_cp	= $10
Screen_p2	= $12
Screen_i	dc.b	0
Screen_j	dc.b	0
Screen_x	dc.b	0
Screen_y	dc.b	0
Screen_c	dc.b	0
Screen_i2	dc.w	0
Screen_i1	dc.w	0
Screen_tab40	dc.w $00, $28, $50, $78, $a0, $c8, $f0, $118
	dc.w $140, $168, $190, $1b8, $1e0, $208, $230, $258
	dc.w $280, $2a8, $2d0, $2f8, $320, $348, $370, $398
	dc.w $3c0
Screen_numStr	dc.b	 
	org Screen_numStr+16
Clock_clockFrames	dc.b	$00
Clock_clockHoursTens	dc.b	$01
Clock_clockHoursOnes	dc.b	$04
Clock_clockMinutesTens	dc.b	$05
Clock_clockMinutesOnes	dc.b	$03
Clock_clockSecondsTens	dc.b	$03
Clock_clockSecondsOnes	dc.b	$03
Clock_clockScreen	= $22
	; NodeProcedureDecl -1
	; ***********  Defining procedure : init16x8div
	;    Procedure type : Built-in function
	;    Requires initialization : no
initdiv16x8_divisor = $4C     ;$59 used for hi-byte
initdiv16x8_dividend = $4E	  ;$fc used for hi-byte
initdiv16x8_remainder = $50	  ;$fe used for hi-byte
initdiv16x8_result = $4E ;save memory by reusing divident to store the result
divide16x8
	lda #0	        ;preset remainder to 0
	sta initdiv16x8_remainder
	sta initdiv16x8_remainder+1
	ldx #16	        ;repeat for each bit: ...
divloop16:	asl initdiv16x8_dividend	;dividend lb & hb*2, msb -> Carry
	rol initdiv16x8_dividend+1
	rol initdiv16x8_remainder	;remainder lb & hb * 2 + msb from carry
	rol initdiv16x8_remainder+1
	lda initdiv16x8_remainder
	sec
	sbc initdiv16x8_divisor	;substract divisor to see if it fits in
	tay	        ;lb result -> Y, for we may need it later
	lda initdiv16x8_remainder+1
	sbc initdiv16x8_divisor+1
	bcc skip16	;if carry=0 then divisor didn't fit in yet
	sta initdiv16x8_remainder+1	;else save substraction result as new remainder,
	sty initdiv16x8_remainder
	inc initdiv16x8_result	;and INCrement result cause divisor fit in 1 times
skip16
	dex
	bne divloop16
	rts
end_procedure_init16x8div
	; NodeProcedureDecl -1
	; ***********  Defining procedure : init16x8mul
	;    Procedure type : Built-in function
	;    Requires initialization : no
mul16x8_num1Hi = $4C
mul16x8_num1 = $4E
mul16x8_num2 = $50
mul16x8_procedure
	lda #$00
	ldy #$00
	beq mul16x8_enterLoop
mul16x8_doAdd
	clc
	adc mul16x8_num1
	tax
	tya
	adc mul16x8_num1Hi
	tay
	txa
mul16x8_loop
	asl mul16x8_num1
	rol mul16x8_num1Hi
mul16x8_enterLoop
	lsr mul16x8_num2
	bcs mul16x8_doAdd
	bne mul16x8_loop
	rts
end_procedure_init16x8mul
	; NodeProcedureDecl -1
	; ***********  Defining procedure : init8x8div
	;    Procedure type : Built-in function
	;    Requires initialization : no
div8x8_c = $4C
div8x8_d = $4E
div8x8_e = $50
	; Normal 8x8 bin div
div8x8_procedure
	lda #$00
	ldx #$07
	clc
div8x8_loop1
	rol div8x8_d
	rol
	cmp div8x8_c
	bcc div8x8_loop2
	sbc div8x8_c
div8x8_loop2
	dex
	bpl div8x8_loop1
	rol div8x8_d
	lda div8x8_d
div8x8_def_end
	rts
end_procedure_init8x8div
	; NodeProcedureDecl -1
	; ***********  Defining procedure : initeightbitmul
	;    Procedure type : Built-in function
	;    Requires initialization : no
multiplier = $4C
multiplier_a = $4E
multiply_eightbit
	cpx #$00
	beq mul_end
	dex
	stx $4E
	lsr
	sta multiplier
	lda #$00
	ldx #$08
mul_loop
	bcc mul_skip
mul_mod
	adc multiplier_a
mul_skip
	ror
	ror multiplier
	dex
	bne mul_loop
	ldx multiplier
	rts
mul_end
	txa
	rts
initeightbitmul_multiply_eightbit2
	rts
end_procedure_initeightbitmul
	; NodeProcedureDecl -1
	; ***********  Defining procedure : initmoveto
	;    Procedure type : Built-in function
	;    Requires initialization : no
	jmp initmoveto_moveto3
screenmemory =  $fe
colormemory =  $fb
screen_x = $4C
screen_y = $4E
SetScreenPosition
	sta screenmemory+1
	lda #0
	sta screenmemory
	ldy screen_y
	beq sydone
syloop
	clc
	adc #40
	bcc sskip
	inc screenmemory+1
sskip
	dey
	bne syloop
sydone
	ldx screen_x
	beq sxdone
	clc
	adc screen_x
	bcc sxdone
	inc screenmemory+1
sxdone
	sta screenmemory
	rts
initmoveto_moveto3
	rts
end_procedure_initmoveto
	; NodeProcedureDecl -1
	; ***********  Defining procedure : initprintstring
	;    Procedure type : Built-in function
	;    Requires initialization : no
print_text = $4C
print_number_text: .dc "    ",0
printstring
	ldy #0
printstringloop
	lda (print_text),y
	cmp #0 ;keep
	beq printstring_done
	cmp #64
	bcc printstring_skip
	sec
	sbc #64
printstring_skip
	sta (screenmemory),y
	iny
	dex
	cpx #0
	beq printstring_done
	jmp printstringloop
printstring_done
	rts
end_procedure_initprintstring
	;*
; //
; //	Returns the length of a string. Note that
; //	this will only work for strings <256 bytes. 
; //
; 

	; NodeProcedureDecl -1
	; ***********  Defining procedure : str_strlen
	;    Procedure type : User-defined procedure
str_strlen_block4
str_strlen
	lda #$0
	; Calling storevariable on generic assign expression
	sta str_li
str_strlen_while5
str_strlen_loopstart9
	; Binary clause Simplified: NOTEQUALS
	clc
	; Load pointer array
	ldy str_li
	lda (str_p3),y
	; cmp #$00 ignored
	beq str_strlen_edblock8
str_strlen_ctb6: ;Main true block ;keep 
	; Test Inc dec D
	inc str_li
	jmp str_strlen_while5
str_strlen_edblock8
str_strlen_loopend10
	; Setting function return value
	lda str_li
	rts
end_procedure_str_strlen
	;*
; // Reverses a string
; // 
; // *
	; NodeProcedureDecl -1
	; ***********  Defining procedure : str_reverse
	;    Procedure type : User-defined procedure
str_reverse_block13
str_reverse
	lda str_p2
	ldx str_p2+1
	sta str_p3
	stx str_p3+1
	jsr str_strlen
	; Calling storevariable on generic assign expression
	sta str_c
	; 8 bit binop
	; Add/sub where right value is constant number
	sec
	sbc #$1
	 ; end add / sub var with constant
	; Calling storevariable on generic assign expression
	sta str_j
	lda #$0
	; Calling storevariable on generic assign expression
	sta str_i
str_reverse_while14
str_reverse_loopstart18
	; Binary clause Simplified: LESS
	lda str_i
	; Compare with pure num / var optimization
	cmp str_j;keep
	bcs str_reverse_edblock17
str_reverse_ctb15: ;Main true block ;keep 
	; Load pointer array
	ldy str_i
	lda (str_p2),y
	; Calling storevariable on generic assign expression
	sta str_b
	; Load pointer array
	ldy str_j
	lda (str_p2),y
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy str_i ; optimized, look out for bugs
	sta (str_p2),y
	lda str_b
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy str_j ; optimized, look out for bugs
	sta (str_p2),y
	; Test Inc dec D
	dec str_j
	; Test Inc dec D
	inc str_i
	jmp str_reverse_while14
str_reverse_edblock17
str_reverse_loopend19
	rts
end_procedure_str_reverse
	;*
; //	Converts a number to a string in base b
; //	example:
; //	<code>
; //itoa(1234, p1, 16); 
; // coverts "1234" to a hexadecimal string stored in p1
; //	</code>
; //
; 

	; NodeProcedureDecl -1
	; ***********  Defining procedure : str_itoa
	;    Procedure type : User-defined procedure
str_itoa_block22
str_itoa
	lda #$0
	; Calling storevariable on generic assign expression
	sta str_i
	; Binary clause INTEGER: EQUALS
	lda str_num+1   ; compare high bytes
	cmp #$00 ;keep
	bne str_itoa_edblock26
	lda str_num
	cmp #$00 ;keep
	bne str_itoa_edblock26
	jmp str_itoa_ctb24
str_itoa_ctb24: ;Main true block ;keep 
	lda #$30
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy #$0
	sta (str_p1),y
	
; // Simply 0
	lda #$0
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy #$1
	sta (str_p1),y
	rts
str_itoa_edblock26
str_itoa_while29
str_itoa_loopstart33
	; Binary clause INTEGER: NOTEQUALS
	lda str_num+1   ; compare high bytes
	cmp #$00 ;keep
	beq str_itoa_pass138
	jmp str_itoa_ctb30
str_itoa_pass138
	lda str_num
	cmp #$00 ;keep
	beq str_itoa_edblock32
	jmp str_itoa_ctb30
str_itoa_ctb30: ;Main true block ;keep 
	; Load Byte array
	; CAST type NADA
	; Modulo
	lda str_b
str_itoa_val_var40 = $54
	sta str_itoa_val_var40
	ldy str_num+1 ;keep
	lda str_num
	sec
str_itoa_modulo41
	sbc str_itoa_val_var40
	bcs str_itoa_modulo41
	adc str_itoa_val_var40
	tax
	lda str_chars,x 
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy str_i ; optimized, look out for bugs
	sta (str_p1),y
	; Test Inc dec D
	inc str_i
	; 16x8 div
	ldy str_num+1 ;keep
	lda str_num
	sta initdiv16x8_dividend
	sty initdiv16x8_dividend+1
	ldy #0
	lda str_b
	sta initdiv16x8_divisor
	sty initdiv16x8_divisor+1
	jsr divide16x8
	lda initdiv16x8_dividend
	ldy initdiv16x8_dividend+1
	; Calling storevariable on generic assign expression
	sta str_num
	sty str_num+1
	jmp str_itoa_while29
str_itoa_edblock32
str_itoa_loopend34
	lda #$0
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy str_i ; optimized, look out for bugs
	sta (str_p1),y
	
; // null-term string    
	lda str_p1
	ldx str_p1+1
	sta str_p2
	stx str_p2+1
	jsr str_reverse
	rts
end_procedure_str_itoa
	; NodeProcedureDecl -1
	; ***********  Defining procedure : str_itoh
	;    Procedure type : User-defined procedure
str_itoh_block42
str_itoh
	lda #$0
	; Calling storevariable on generic assign expression
	sta str_i
	; Binary clause INTEGER: EQUALS
	lda str_num+1   ; compare high bytes
	cmp #$00 ;keep
	bne str_itoh_edblock46
	lda str_num
	cmp #$00 ;keep
	bne str_itoh_edblock46
	jmp str_itoh_ctb44
str_itoh_ctb44: ;Main true block ;keep 
	lda #$30
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy #$0
	sta (str_p1),y
	
; // Simply 0
	lda #$0
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy #$1
	sta (str_p1),y
	rts
str_itoh_edblock46
str_itoh_while49
str_itoh_loopstart53
	; Binary clause INTEGER: NOTEQUALS
	lda str_num+1   ; compare high bytes
	cmp #$00 ;keep
	beq str_itoh_pass157
	jmp str_itoh_ctb50
str_itoh_pass157
	lda str_num
	cmp #$00 ;keep
	beq str_itoh_edblock52
	jmp str_itoh_ctb50
str_itoh_ctb50: ;Main true block ;keep 
	lda str_num
	; Calling storevariable on generic assign expression
	sta str_b
	; Load Byte array
	; CAST type NADA
	; 8 bit binop
	; Add/sub where right value is constant number
	and #$f
	 ; end add / sub var with constant
	tax
	lda str_chars,x 
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy str_i ; optimized, look out for bugs
	sta (str_p1),y
	; Test Inc dec D
	inc str_i
	ldy str_num+1 ;keep
	lda str_num
str_itoh_tempVarShift_var59 = $54
	sta str_itoh_tempVarShift_var59
	sty str_itoh_tempVarShift_var59+1
	; COUNT : 4
		lsr str_itoh_tempVarShift_var59+1 ;keep
	ror str_itoh_tempVarShift_var59+0 ;keep

		lsr str_itoh_tempVarShift_var59+1 ;keep
	ror str_itoh_tempVarShift_var59+0 ;keep

		lsr str_itoh_tempVarShift_var59+1 ;keep
	ror str_itoh_tempVarShift_var59+0 ;keep

		lsr str_itoh_tempVarShift_var59+1 ;keep
	ror str_itoh_tempVarShift_var59+0 ;keep

	lda str_itoh_tempVarShift_var59
	ldy str_itoh_tempVarShift_var59+1
	; Calling storevariable on generic assign expression
	sta str_num
	sty str_num+1
	jmp str_itoh_while49
str_itoh_edblock52
str_itoh_loopend54
	lda #$0
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy str_i ; optimized, look out for bugs
	sta (str_p1),y
	
; // null-term string    
	lda str_p1
	ldx str_p1+1
	sta str_p2
	stx str_p2+1
	jsr str_reverse
	rts
end_procedure_str_itoh
	
; // Simply 0
; // null-term string    *
; //	Converts a number to a string in base b
; //	example:
; //	<code>
; //itoa(1234, p1, 16); 
; // coverts "1234" to a hexadecimal string stored in p1
; //	</code>
; //
; 

	; NodeProcedureDecl -1
	; ***********  Defining procedure : str_ltoa
	;    Procedure type : User-defined procedure
str_ltoa_block60
str_ltoa
	lda #$0
	; Calling storevariable on generic assign expression
	sta str_i
	; Binary clause INTEGER: EQUALS
	lda str_num+1   ; compare high bytes
	cmp #$00 ;keep
	bne str_ltoa_edblock64
	lda str_num
	cmp #$00 ;keep
	bne str_ltoa_edblock64
	jmp str_ltoa_ctb62
str_ltoa_ctb62: ;Main true block ;keep 
	lda #$30
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy #$0
	sta (str_p1),y
	
; // Simply 0
	lda #$0
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy #$1
	sta (str_p1),y
	rts
str_ltoa_edblock64
str_ltoa_while67
str_ltoa_loopstart71
	; Binary clause INTEGER: NOTEQUALS
	lda str_num+1   ; compare high bytes
	cmp #$00 ;keep
	beq str_ltoa_pass176
	jmp str_ltoa_ctb68
str_ltoa_pass176
	lda str_num
	cmp #$00 ;keep
	beq str_ltoa_edblock70
	jmp str_ltoa_ctb68
str_ltoa_ctb68: ;Main true block ;keep 
	; Load Byte array
	; CAST type NADA
	; Modulo
	lda str_b
str_ltoa_val_var78 = $54
	sta str_ltoa_val_var78
	ldy str_num+1 ;keep
	lda str_num
	sec
str_ltoa_modulo79
	sbc str_ltoa_val_var78
	bcs str_ltoa_modulo79
	adc str_ltoa_val_var78
	tax
	lda str_chars,x 
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy str_i ; optimized, look out for bugs
	sta (str_p1),y
	; Test Inc dec D
	inc str_i
	; 16x8 div
	ldy str_num+1 ;keep
	lda str_num
	sta initdiv16x8_dividend
	sty initdiv16x8_dividend+1
	ldy #0
	lda str_b
	sta initdiv16x8_divisor
	sty initdiv16x8_divisor+1
	jsr divide16x8
	lda initdiv16x8_dividend
	ldy initdiv16x8_dividend+1
	; Calling storevariable on generic assign expression
	sta str_num
	sty str_num+1
	jmp str_ltoa_while67
str_ltoa_edblock70
str_ltoa_loopend72
	lda #$0
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy str_i ; optimized, look out for bugs
	sta (str_p1),y
	
; // null-term string    
	lda str_p1
	ldx str_p1+1
	sta str_p2
	stx str_p2+1
	jsr str_reverse
	rts
end_procedure_str_ltoa
	; NodeProcedureDecl -1
	; ***********  Defining procedure : str_ltoh
	;    Procedure type : User-defined procedure
str_ltoh_block80
str_ltoh
	lda str_p1
	ldx str_p1+1
	sta str_p3
	stx str_p3+1
	lda #$0
	; Calling storevariable on generic assign expression
	sta str_ii
str_ltoh_forloop81
	; Load Byte array
	; CAST type NADA
	; 8 bit binop
	; Add/sub where right value is constant number
	; Load pointer array
	ldy #$0
	lda (str_p2),y
	and #$f
	 ; end add / sub var with constant
	tax
	lda str_chars,x 
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	sta (str_p1),y
	lda str_p1
	clc
	adc #$01
	sta str_p1+0
	; Optimization : A := A op 8 bit - var and bvar are the same - perform inc
	bcc str_ltoh_WordAdd89
	inc str_p1+1
str_ltoh_WordAdd89
	; Load Byte array
	; CAST type NADA
	; 8 bit binop
	; Add/sub where right value is constant number
	; Load pointer array
	ldy #$0
	lda (str_p2),y
	lsr
	lsr
	lsr
	lsr
	and #$f
	 ; end add / sub var with constant
	tax
	lda str_chars,x 
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	sta (str_p1),y
	lda str_p1
	clc
	adc #$01
	sta str_p1+0
	; Optimization : A := A op 8 bit - var and bvar are the same - perform inc
	bcc str_ltoh_WordAdd90
	inc str_p1+1
str_ltoh_WordAdd90
	lda str_p2
	clc
	adc #$01
	sta str_p2+0
	; Optimization : A := A op 8 bit - var and bvar are the same - perform inc
	bcc str_ltoh_WordAdd91
	inc str_p2+1
str_ltoh_WordAdd91
str_ltoh_loopstart82
	; Compare is onpage
	; Test Inc dec D
	inc str_ii
	lda #$3
	cmp str_ii ;keep
	bne str_ltoh_forloop81
str_ltoh_loopdone92: ;keep
str_ltoh_loopend83
	lda #$0
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy #$0
	sta (str_p1),y
	
; // null-term string    
	lda str_p3
	ldx str_p3+1
	sta str_p2
	stx str_p2+1
	jsr str_reverse
	rts
end_procedure_str_ltoh
	; NodeProcedureDecl -1
	; ***********  Defining procedure : str_strcat
	;    Procedure type : User-defined procedure
str_strcat_block93
str_strcat
	lda str_p1
	ldx str_p1+1
	sta str_p3
	stx str_p3+1
	jsr str_strlen
	; Calling storevariable on generic assign expression
	sta str_i
	lda #$0
	; Calling storevariable on generic assign expression
	sta str_j
str_strcat_while94
str_strcat_loopstart98
	; Binary clause Simplified: NOTEQUALS
	clc
	; Load pointer array
	ldy str_j
	lda (str_p2),y
	; cmp #$00 ignored
	beq str_strcat_edblock97
str_strcat_ctb95: ;Main true block ;keep 
	; Load pointer array
	ldy str_j
	lda (str_p2),y
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy str_i ; optimized, look out for bugs
	sta (str_p1),y
	; Test Inc dec D
	inc str_j
	; Test Inc dec D
	inc str_i
	jmp str_strcat_while94
str_strcat_edblock97
str_strcat_loopend99
	lda #$0
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy str_i ; optimized, look out for bugs
	sta (str_p1),y
	rts
end_procedure_str_strcat
	; NodeProcedureDecl -1
	; ***********  Defining procedure : str_substr
	;    Procedure type : User-defined procedure
str_substr_block102
str_substr
	lda str_p2
	clc
	adc str_b
	sta str_p2+0
	; Optimization : A := A op 8 bit - var and bvar are the same - perform inc
	bcc str_substr_WordAdd103
	inc str_p2+1
str_substr_WordAdd103
	; memcpy
	ldy #0
str_substr_memcpy104
	lda (str_p2),y
	sta (str_p1),y
	iny
	cpy str_c
	bne str_substr_memcpy104
	lda #$0
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy str_c ; optimized, look out for bugs
	sta (str_p1),y
	rts
end_procedure_str_substr
	;*
; //
; //	Toggles raster interrupts on lines above than 256
; //
; 

	;*
; //
; //	Toggles raster interrupts on lines below 256
; //
; 

	;*
; //	Prints a single character to the screen
; 

	; NodeProcedureDecl -1
	; ***********  Defining procedure : Screen_PrintCStringColor
	;    Procedure type : User-defined procedure
Screen_PrintCStringColor_block105
Screen_PrintCStringColor
	; Generic 16 bit op
	ldy #0
	ldx #0 ; Fake 24 bit
	lda Screen_x
Screen_PrintCStringColor_rightvarInteger_var108 = $54
	sta Screen_PrintCStringColor_rightvarInteger_var108
	sty Screen_PrintCStringColor_rightvarInteger_var108+1
	; HandleVarBinopB16bit
	; RHS is pure, optimization
	; Load Integer array
	; CAST type INTEGER
	lda Screen_y
	asl
	tax
	lda Screen_tab40,x 
	ldy Screen_tab40+1,x 
	clc
	adc #$00
	; Testing for byte:  #$04
	; RHS is word, no optimization
	pha 
	tya 
	adc #$04
	tay 
	pla 
	; Low bit binop:
	clc
	adc Screen_PrintCStringColor_rightvarInteger_var108
Screen_PrintCStringColor_wordAdd106
	sta Screen_PrintCStringColor_rightvarInteger_var108
	; High-bit binop
	tya
	adc Screen_PrintCStringColor_rightvarInteger_var108+1
	tay
	lda Screen_PrintCStringColor_rightvarInteger_var108
	sta Screen_sp
	sty Screen_sp+1
	; Generic 16 bit op
	ldy #0
	ldx #0 ; Fake 24 bit
	lda Screen_x
Screen_PrintCStringColor_rightvarInteger_var112 = $54
	sta Screen_PrintCStringColor_rightvarInteger_var112
	sty Screen_PrintCStringColor_rightvarInteger_var112+1
	; HandleVarBinopB16bit
	; RHS is pure, optimization
	; Load Integer array
	; CAST type INTEGER
	lda Screen_y
	asl
	tax
	lda Screen_tab40,x 
	ldy Screen_tab40+1,x 
	clc
	adc #$00
	; Testing for byte:  #$d8
	; RHS is word, no optimization
	pha 
	tya 
	adc #$d8
	tay 
	pla 
	; Low bit binop:
	clc
	adc Screen_PrintCStringColor_rightvarInteger_var112
Screen_PrintCStringColor_wordAdd110
	sta Screen_PrintCStringColor_rightvarInteger_var112
	; High-bit binop
	tya
	adc Screen_PrintCStringColor_rightvarInteger_var112+1
	tay
	lda Screen_PrintCStringColor_rightvarInteger_var112
	sta Screen_cp
	sty Screen_cp+1
Screen_PrintCStringColor_while114
Screen_PrintCStringColor_loopstart118
	; Binary clause Simplified: NOTEQUALS
	clc
	; Load pointer array
	ldy #$0
	lda (Screen_p1),y
	; cmp #$00 ignored
	beq Screen_PrintCStringColor_edblock117
Screen_PrintCStringColor_ctb115: ;Main true block ;keep 
	; *** Inline procedure :Screen_PrintSingleChar
	; Load pointer array
	ldy #$0
	lda (Screen_p1),y
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	sta (Screen_sp),y
	lda Screen_c
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	sta (Screen_cp),y
	
; // Advance poniters
	lda Screen_sp
	clc
	adc #$01
	sta Screen_sp+0
	; Optimization : A := A op 8 bit - var and bvar are the same - perform inc
	bcc Screen_PrintCStringColor_WordAdd127
	inc Screen_sp+1
Screen_PrintCStringColor_WordAdd127
	lda Screen_cp
	clc
	adc #$01
	sta Screen_cp+0
	; Optimization : A := A op 8 bit - var and bvar are the same - perform inc
	bcc Screen_PrintCStringColor_WordAdd128
	inc Screen_cp+1
Screen_PrintCStringColor_WordAdd128
	lda Screen_p1
	clc
	adc #$01
	sta Screen_p1+0
	; Optimization : A := A op 8 bit - var and bvar are the same - perform inc
	bcc Screen_PrintCStringColor_WordAdd129
	inc Screen_p1+1
Screen_PrintCStringColor_WordAdd129
	; *** End of inline procedure :Screen_PrintSingleChar
	jmp Screen_PrintCStringColor_while114
Screen_PrintCStringColor_edblock117
Screen_PrintCStringColor_loopend119
	rts
end_procedure_Screen_PrintCStringColor
	; NodeProcedureDecl -1
	; ***********  Defining procedure : Screen_PrintStringColor
	;    Procedure type : User-defined procedure
Screen_PrintStringColor_block130
Screen_PrintStringColor
	; Generic 16 bit op
	ldy #0
	ldx #0 ; Fake 24 bit
	lda Screen_x
Screen_PrintStringColor_rightvarInteger_var133 = $54
	sta Screen_PrintStringColor_rightvarInteger_var133
	sty Screen_PrintStringColor_rightvarInteger_var133+1
	; Generic 16 bit op
	; Integer constant assigning
	; Load16bitvariable : #$400
	ldy #$04
	lda #$00
Screen_PrintStringColor_rightvarInteger_var136 = $56
	sta Screen_PrintStringColor_rightvarInteger_var136
	sty Screen_PrintStringColor_rightvarInteger_var136+1
	; Right is PURE NUMERIC : Is word =1
	; 16 bit mul or div
	; Mul 16x8 setup
	ldy #0   ; Force integer assignment, set y = 0 for values lower than 255
	lda #$28
	sta mul16x8_num1
	sty mul16x8_num1Hi
	; Load16bitvariable : Screen_y
	lda Screen_y
	sta mul16x8_num2
	jsr mul16x8_procedure
	; Low bit binop:
	clc
	adc Screen_PrintStringColor_rightvarInteger_var136
Screen_PrintStringColor_wordAdd134
	sta Screen_PrintStringColor_rightvarInteger_var136
	; High-bit binop
	tya
	adc Screen_PrintStringColor_rightvarInteger_var136+1
	tay
	lda Screen_PrintStringColor_rightvarInteger_var136
	; Low bit binop:
	clc
	adc Screen_PrintStringColor_rightvarInteger_var133
Screen_PrintStringColor_wordAdd131
	sta Screen_PrintStringColor_rightvarInteger_var133
	; High-bit binop
	tya
	adc Screen_PrintStringColor_rightvarInteger_var133+1
	tay
	lda Screen_PrintStringColor_rightvarInteger_var133
	sta Screen_sp
	sty Screen_sp+1
	; Generic 16 bit op
	ldy #0
	ldx #0 ; Fake 24 bit
	lda Screen_x
Screen_PrintStringColor_rightvarInteger_var139 = $54
	sta Screen_PrintStringColor_rightvarInteger_var139
	sty Screen_PrintStringColor_rightvarInteger_var139+1
	; Generic 16 bit op
	; Integer constant assigning
	; Load16bitvariable : #$d800
	ldy #$d8
	lda #$00
Screen_PrintStringColor_rightvarInteger_var142 = $56
	sta Screen_PrintStringColor_rightvarInteger_var142
	sty Screen_PrintStringColor_rightvarInteger_var142+1
	; Right is PURE NUMERIC : Is word =1
	; 16 bit mul or div
	; Mul 16x8 setup
	ldy #0   ; Force integer assignment, set y = 0 for values lower than 255
	lda #$28
	sta mul16x8_num1
	sty mul16x8_num1Hi
	; Load16bitvariable : Screen_y
	lda Screen_y
	sta mul16x8_num2
	jsr mul16x8_procedure
	; Low bit binop:
	clc
	adc Screen_PrintStringColor_rightvarInteger_var142
Screen_PrintStringColor_wordAdd140
	sta Screen_PrintStringColor_rightvarInteger_var142
	; High-bit binop
	tya
	adc Screen_PrintStringColor_rightvarInteger_var142+1
	tay
	lda Screen_PrintStringColor_rightvarInteger_var142
	; Low bit binop:
	clc
	adc Screen_PrintStringColor_rightvarInteger_var139
Screen_PrintStringColor_wordAdd137
	sta Screen_PrintStringColor_rightvarInteger_var139
	; High-bit binop
	tya
	adc Screen_PrintStringColor_rightvarInteger_var139+1
	tay
	lda Screen_PrintStringColor_rightvarInteger_var139
	sta Screen_cp
	sty Screen_cp+1
Screen_PrintStringColor_while143
Screen_PrintStringColor_loopstart147
	; Binary clause Simplified: NOTEQUALS
	clc
	; Load pointer array
	ldy #$0
	lda (Screen_p1),y
	; cmp #$00 ignored
	beq Screen_PrintStringColor_edblock146
Screen_PrintStringColor_ctb144: ;Main true block ;keep 
	; Load pointer array
	ldy #$0
	lda (Screen_p1),y
	; Calling storevariable on generic assign expression
	sta Screen_j
	; Binary clause Simplified: GREATEREQUAL
	; Compare with pure num / var optimization
	cmp #$41;keep
	bcc Screen_PrintStringColor_edblock165
Screen_PrintStringColor_localsuccess166: ;keep
	; ; logical AND, second requirement
	; Binary clause Simplified: LESS
	lda Screen_j
	; Compare with pure num / var optimization
	cmp #$60;keep
	bcs Screen_PrintStringColor_edblock165
Screen_PrintStringColor_ctb163: ;Main true block ;keep 
	; Optimizer: a = a +/- b
	; Load16bitvariable : Screen_j
	lda Screen_j
	sec
	sbc #$40
	sta Screen_j
Screen_PrintStringColor_edblock165
	; *** Inline procedure :Screen_PrintSingleChar
	lda Screen_j
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy #$0
	sta (Screen_sp),y
	lda Screen_c
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	sta (Screen_cp),y
	
; // Advance poniters
	lda Screen_sp
	clc
	adc #$01
	sta Screen_sp+0
	; Optimization : A := A op 8 bit - var and bvar are the same - perform inc
	bcc Screen_PrintStringColor_WordAdd169
	inc Screen_sp+1
Screen_PrintStringColor_WordAdd169
	lda Screen_cp
	clc
	adc #$01
	sta Screen_cp+0
	; Optimization : A := A op 8 bit - var and bvar are the same - perform inc
	bcc Screen_PrintStringColor_WordAdd170
	inc Screen_cp+1
Screen_PrintStringColor_WordAdd170
	lda Screen_p1
	clc
	adc #$01
	sta Screen_p1+0
	; Optimization : A := A op 8 bit - var and bvar are the same - perform inc
	bcc Screen_PrintStringColor_WordAdd171
	inc Screen_p1+1
Screen_PrintStringColor_WordAdd171
	; *** End of inline procedure :Screen_PrintSingleChar
	jmp Screen_PrintStringColor_while143
Screen_PrintStringColor_edblock146
Screen_PrintStringColor_loopend148
	rts
end_procedure_Screen_PrintStringColor
	; NodeProcedureDecl -1
	; ***********  Defining procedure : Screen_PrintString
	;    Procedure type : User-defined procedure
Screen_PrintString_block172
Screen_PrintString
	; Generic 16 bit op
	ldy #0
	ldx #0 ; Fake 24 bit
	lda Screen_x
Screen_PrintString_rightvarInteger_var175 = $54
	sta Screen_PrintString_rightvarInteger_var175
	sty Screen_PrintString_rightvarInteger_var175+1
	; HandleVarBinopB16bit
	; RHS is pure, optimization
	; Load Integer array
	; CAST type INTEGER
	lda Screen_y
	asl
	tax
	lda Screen_tab40,x 
	ldy Screen_tab40+1,x 
	clc
	adc Screen_p2
	; Testing for byte:  Screen_p2+1
	; RHS is word, no optimization
	pha 
	tya 
	adc Screen_p2+1
	tay 
	pla 
	; Low bit binop:
	clc
	adc Screen_PrintString_rightvarInteger_var175
Screen_PrintString_wordAdd173
	sta Screen_PrintString_rightvarInteger_var175
	; High-bit binop
	tya
	adc Screen_PrintString_rightvarInteger_var175+1
	tay
	lda Screen_PrintString_rightvarInteger_var175
	sta Screen_sp
	sty Screen_sp+1
		ldy #0
printstring_loop1:
		lda (Screen_p1),y
		beq printstring_endd
		
		sta (Screen_sp),y
		iny
		jmp printstring_loop1
printstring_endd:
		
	
	
Screen_PrintString_while177
Screen_PrintString_loopstart181
	; Binary clause Simplified: NOTEQUALS
	clc
	; Load pointer array
	ldy #$0
	lda (Screen_p1),y
	; cmp #$00 ignored
	beq Screen_PrintString_edblock180
Screen_PrintString_ctb178: ;Main true block ;keep 
	; Load pointer array
	ldy #$0
	lda (Screen_p1),y
	; Calling storevariable on generic assign expression
	sta Screen_j
	; Binary clause Simplified: GREATEREQUAL
	; Compare with pure num / var optimization
	cmp #$41;keep
	bcc Screen_PrintString_edblock197
Screen_PrintString_localsuccess198: ;keep
	; ; logical AND, second requirement
	; Binary clause Simplified: LESS
	lda Screen_j
	; Compare with pure num / var optimization
	cmp #$60;keep
	bcs Screen_PrintString_edblock197
Screen_PrintString_ctb195: ;Main true block ;keep 
	; Optimizer: a = a +/- b
	; Load16bitvariable : Screen_j
	lda Screen_j
	sec
	sbc #$40
	sta Screen_j
Screen_PrintString_edblock197
	lda Screen_j
	; Calling storevariable on generic assign expression
	; Storing to a pointer
	ldy #$0
	sta (Screen_sp),y
	lda Screen_sp
	clc
	adc #$01
	sta Screen_sp+0
	; Optimization : A := A op 8 bit - var and bvar are the same - perform inc
	bcc Screen_PrintString_WordAdd200
	inc Screen_sp+1
Screen_PrintString_WordAdd200
	lda Screen_p1
	clc
	adc #$01
	sta Screen_p1+0
	; Optimization : A := A op 8 bit - var and bvar are the same - perform inc
	bcc Screen_PrintString_WordAdd201
	inc Screen_p1+1
Screen_PrintString_WordAdd201
	jmp Screen_PrintString_while177
Screen_PrintString_edblock180
Screen_PrintString_loopend182
	rts
end_procedure_Screen_PrintString
	; NodeProcedureDecl -1
	; ***********  Defining procedure : Screen_WaitForRaster
	;    Procedure type : User-defined procedure
Screen_WaitForRaster_block202
Screen_WaitForRaster
	
wait_for_raster:    
	ldx Screen_i2
 	cpx $d012
    bne *-3 
	lda Screen_i2+1
	clc
	ror
	ror
	
	sta Screen_c ; temp var
	
	lda $d011
	and #%10000000
	cmp Screen_c
	
	bne wait_for_raster
	
	rts
end_procedure_Screen_WaitForRaster
	;*
; //
; //	Clears 40*25 = 1000 bytes at position i2 with value i
; //
; 

	; NodeProcedureDecl -1
	; ***********  Defining procedure : Screen_Clear_override_2
	;    Procedure type : User-defined procedure
Screen_Clear_override_2_block203
Screen_Clear_override_2
	lda Screen_i
	ldy #0
Screen_Clear_override_2_fill204
	sta (Screen_p1),y
	iny
	cpy #$fa
	bne Screen_Clear_override_2_fill204
	lda Screen_p1
	clc
	adc #$fa
	sta Screen_p1+0
	; Optimization : A := A op 8 bit - var and bvar are the same - perform inc
	bcc Screen_Clear_override_2_WordAdd205
	inc Screen_p1+1
Screen_Clear_override_2_WordAdd205
	lda Screen_i
	ldy #0
Screen_Clear_override_2_fill206
	sta (Screen_p1),y
	iny
	cpy #$fa
	bne Screen_Clear_override_2_fill206
	lda Screen_p1
	clc
	adc #$fa
	sta Screen_p1+0
	; Optimization : A := A op 8 bit - var and bvar are the same - perform inc
	bcc Screen_Clear_override_2_WordAdd207
	inc Screen_p1+1
Screen_Clear_override_2_WordAdd207
	lda Screen_i
	ldy #0
Screen_Clear_override_2_fill208
	sta (Screen_p1),y
	iny
	cpy #$fa
	bne Screen_Clear_override_2_fill208
	lda Screen_p1
	clc
	adc #$fa
	sta Screen_p1+0
	; Optimization : A := A op 8 bit - var and bvar are the same - perform inc
	bcc Screen_Clear_override_2_WordAdd209
	inc Screen_p1+1
Screen_Clear_override_2_WordAdd209
	lda Screen_i
	ldy #0
Screen_Clear_override_2_fill210
	sta (Screen_p1),y
	iny
	cpy #$fa
	bne Screen_Clear_override_2_fill210
	rts
end_procedure_Screen_Clear_override_2
	;*
; //
; //	Waits for a vertical blank (when the raster is reset to the top of the screen)
; //
; 

	
; //
; //	Scrolls i pixels horizontally (between 0-7)
; //
; //
	; NodeProcedureDecl -1
	; ***********  Defining procedure : Screen_Scrollx
	;    Procedure type : User-defined procedure
Screen_Scrollx_block211
Screen_Scrollx
	lda Screen_i
	sta $58
	lda $d016  
	and #$F8
	ora $58
	sta $d016
	
	
	rts
end_procedure_Screen_Scrollx
	;*
; //	Hides column 0 and 39
; //
; 

	;*
; //	Shows column 0 and 39
; //
; 

	; NodeProcedureDecl -1
	; ***********  Defining procedure : Screen_CopyFull_override_1
	;    Procedure type : User-defined procedure
Screen_CopyFull_override_1_block212
Screen_CopyFull_override_1
	lda #$0
	; Calling storevariable on generic assign expression
	sta Screen_i
Screen_CopyFull_override_1_forloop213
	; memcpy
	ldy #0
Screen_CopyFull_override_1_memcpy221
	lda (Screen_p1),y
	sta (Screen_p2),y
	iny
	cpy #$fa
	bne Screen_CopyFull_override_1_memcpy221
	lda Screen_p1
	clc
	adc #$fa
	sta Screen_p1+0
	; Optimization : A := A op 8 bit - var and bvar are the same - perform inc
	bcc Screen_CopyFull_override_1_WordAdd222
	inc Screen_p1+1
Screen_CopyFull_override_1_WordAdd222
	lda Screen_p2
	clc
	adc #$fa
	sta Screen_p2+0
	; Optimization : A := A op 8 bit - var and bvar are the same - perform inc
	bcc Screen_CopyFull_override_1_WordAdd223
	inc Screen_p2+1
Screen_CopyFull_override_1_WordAdd223
Screen_CopyFull_override_1_loopstart214
	; Compare is onpage
	; Test Inc dec D
	inc Screen_i
	lda #$4
	cmp Screen_i ;keep
	bne Screen_CopyFull_override_1_forloop213
Screen_CopyFull_override_1_loopdone224: ;keep
Screen_CopyFull_override_1_loopend215
	rts
end_procedure_Screen_CopyFull_override_1
	;*
; //
; //	Sets multicolor mode
; //
; 

	;*
; //
; //	Sets hires mode
; //
; 

	;*
; //
; //	Sets bitmap mode
; //
; 

	;*
; //	Sets vic bank 0-4
; //	<code>
; //Screen::SetBank(vic_bank1);
; //	</code>
; //
; 

	;*
; //
; //	Sets the location of the screen data (text mode) or color data (bitmap mode). Must be an offset
; //	of $400, ie $0, $400, $800, $c00, $1000, $1400 etc
; //<code>
; //Screen::SetScreenLocation($4000);
; //</code>
; //
; 

	; NodeProcedureDecl -1
	; ***********  Defining procedure : Screen_SetScreenLocation
	;    Procedure type : User-defined procedure
Screen_SetScreenLocation_block225
Screen_SetScreenLocation
	; 8 bit binop
	; Add/sub where right value is constant number
	; Right is PURE NUMERIC : Is word =0
	; 8 bit mul of power 2
	lda Screen_i1+1
	lsr
	lsr
	and #$f
	 ; end add / sub var with constant
	asl
	asl
	asl
	asl
	; Calling storevariable on generic assign expression
	sta Screen_i
	; Assigning memory location
	; 8 bit binop
	; Add/sub where right value is constant number
	; 8 bit binop
	; Add/sub where right value is constant number
	lda $d018
	and #$f
	 ; end add / sub var with constant
	ora Screen_i
	 ; end add / sub var with constant
	; Calling storevariable on generic assign expression
	sta $d018
	rts
end_procedure_Screen_SetScreenLocation
	;*
; //
; //	Sets the location of the character set (text mode) or bitmap data (bitmap mode). Must be an offset
; //	of $800, ie $0, $800, $1000, $1800, $2000, $2800 etc. Bitmap data can only be stored at $0 and $2000 on each bank.
; //	
; //<code>
; //Screen::SetCharsetLocation($1000); 
; // point to ROM
; //</code>
; //
; 

	; NodeProcedureDecl -1
	; ***********  Defining procedure : Screen_SetCharsetLocation
	;    Procedure type : User-defined procedure
Screen_SetCharsetLocation_block226
Screen_SetCharsetLocation
	; 8 bit binop
	; Add/sub where right value is constant number
	lda Screen_i1+1
	lsr
	lsr
	lsr
	and #$f
	 ; end add / sub var with constant
	asl
	; Calling storevariable on generic assign expression
	sta Screen_i
	; Assigning memory location
	; 8 bit binop
	; Add/sub where right value is constant number
	; 8 bit binop
	; Add/sub where right value is constant number
	lda $d018
	and #$f0
	 ; end add / sub var with constant
	ora Screen_i
	 ; end add / sub var with constant
	; Calling storevariable on generic assign expression
	sta $d018
	rts
end_procedure_Screen_SetCharsetLocation
	;*
; //
; //	Copies image data from p1 to bank i
; //
; 

	; NodeProcedureDecl -1
	; ***********  Defining procedure : Screen_CopyImageColorData
	;    Procedure type : User-defined procedure
Screen_CopyImageColorData_block227
Screen_CopyImageColorData
	lda #$00
	ldx #$04
	sta Screen_cp
	stx Screen_cp+1
	lda Screen_i
	asl
	asl
	asl
	asl
	asl
	asl
	; Calling storevariable on generic assign expression
	sta Screen_i
		clc
		lda Screen_cp+1
		adc	Screen_i
		sta Screen_cp+1
	
	; Assigning memory location
	; Load pointer array
	ldy #$0
	lda (Screen_sp),y
	; Calling storevariable on generic assign expression
	sta $d020
	; Assigning memory location
	; Load pointer array
	ldy #$1
	lda (Screen_sp),y
	; Calling storevariable on generic assign expression
	sta $d021
	; INTEGER optimization: a=b+c 
	lda Screen_sp
	clc
	adc #$02
	sta Screen_p1+0
	lda Screen_sp+1
	adc #$00
	sta Screen_p1+1
	lda Screen_cp
	ldx Screen_cp+1
	sta Screen_p2
	stx Screen_p2+1
	jsr Screen_CopyFull_override_1
	; INTEGER optimization: a=b+c 
	lda Screen_sp
	clc
	adc #$ea
	sta Screen_p1+0
	lda Screen_sp+1
	adc #$03
	sta Screen_p1+1
	lda #$00
	ldx #$d8
	sta Screen_p2
	stx Screen_p2+1
	jsr Screen_CopyFull_override_1
	rts
end_procedure_Screen_CopyImageColorData
	; NodeProcedureDecl -1
	; ***********  Defining procedure : Screen_PrintNumber
	;    Procedure type : User-defined procedure
Screen_PrintNumber_block230
Screen_PrintNumber
	ldy Screen_i1+1 ;keep
	lda Screen_i1
	; Calling storevariable on generic assign expression
	sta str_num
	sty str_num+1
	lda #<Screen_numStr
	ldx #>Screen_numStr
	sta str_p1
	stx str_p1+1
	lda Screen_c
	; Calling storevariable on generic assign expression
	sta str_b
	jsr str_itoa
	lda #<Screen_numStr
	ldx #>Screen_numStr
	sta Screen_p1
	stx Screen_p1+1
	lda Screen_cp
	ldx Screen_cp+1
	sta Screen_p2
	stx Screen_p2+1
	jsr Screen_PrintString
	rts
end_procedure_Screen_PrintNumber
	; NodeProcedureDecl -1
	; ***********  Defining procedure : Screen_CopyCharsetFromRom
	;    Procedure type : User-defined procedure
Screen_CopyCharsetFromRom_block231
Screen_CopyCharsetFromRom
 sei
	; Peek
	lda $1 + $0;keep
	; Calling storevariable on generic assign expression
	sta Screen_i
	; Poke
	; Optimization: shift is zero
	lda #$33
	sta $1
	jsr Screen_CopyFull_override_1
	lda Screen_p1
	clc
	adc #$e8
	sta Screen_p1+0
	lda Screen_p1+1
	adc #$03
	sta Screen_p1+1
	lda Screen_p2
	clc
	adc #$e8
	sta Screen_p2+0
	lda Screen_p2+1
	adc #$03
	sta Screen_p2+1
	jsr Screen_CopyFull_override_1
	; Poke
	; Optimization: shift is zero
	lda Screen_i
	sta $1
	rts
end_procedure_Screen_CopyCharsetFromRom
	;*
; //
; //	Waits p1 raster lines
; //
; 

	; NodeProcedureDecl -1
	; ***********  Defining procedure : Screen_WaitNoLines_override_1
	;    Procedure type : User-defined procedure
Screen_WaitNoLines_override_1_block234
Screen_WaitNoLines_override_1
	lda Screen_i
	clc 
	adc $d012
	cmp $d012
	bne *-3
	
	rts
end_procedure_Screen_WaitNoLines_override_1
	
; // Starting time: 14:53:33
; // PAL; use 60 for NTSC
; // Digits use screen codes $30-$39; colons remain unchanged.
	; NodeProcedureDecl -1
	; ***********  Defining procedure : Clock_DrawClock
	;    Procedure type : User-defined procedure
Clock_DrawClock
	; Optimizer: a = a +/- b
	; Load16bitvariable : Clock_clockHoursTens
	lda Clock_clockHoursTens
	clc
	adc #$30
	; Storing to a pointer
	ldy #$0
	sta (Clock_clockScreen),y
	; Optimizer: a = a +/- b
	; Load16bitvariable : Clock_clockHoursOnes
	lda Clock_clockHoursOnes
	clc
	adc #$30
	; Storing to a pointer
	ldy #$1
	sta (Clock_clockScreen),y
	; Optimizer: a = a +/- b
	; Load16bitvariable : Clock_clockMinutesTens
	lda Clock_clockMinutesTens
	clc
	adc #$30
	; Storing to a pointer
	ldy #$3
	sta (Clock_clockScreen),y
	; Optimizer: a = a +/- b
	; Load16bitvariable : Clock_clockMinutesOnes
	lda Clock_clockMinutesOnes
	clc
	adc #$30
	; Storing to a pointer
	ldy #$4
	sta (Clock_clockScreen),y
	; Optimizer: a = a +/- b
	; Load16bitvariable : Clock_clockSecondsTens
	lda Clock_clockSecondsTens
	clc
	adc #$30
	; Storing to a pointer
	ldy #$6
	sta (Clock_clockScreen),y
	; Optimizer: a = a +/- b
	; Load16bitvariable : Clock_clockSecondsOnes
	lda Clock_clockSecondsOnes
	clc
	adc #$30
	; Storing to a pointer
	ldy #$7
	sta (Clock_clockScreen),y
	rts
end_procedure_Clock_DrawClock
	
; // Advance one second, carrying each digit when it reaches its limit.
	; NodeProcedureDecl -1
	; ***********  Defining procedure : Clock_AdvanceClock
	;    Procedure type : User-defined procedure
Clock_AdvanceClock
	; Test Inc dec D
	inc Clock_clockSecondsOnes
	; Binary clause Simplified: NOTEQUALS
	lda Clock_clockSecondsOnes
	; Compare with pure num / var optimization
	cmp #$a;keep
	beq Clock_AdvanceClock_edblock240
Clock_AdvanceClock_ctb238: ;Main true block ;keep 
	rts
Clock_AdvanceClock_edblock240
	lda #$0
	; Calling storevariable on generic assign expression
	sta Clock_clockSecondsOnes
	; Test Inc dec D
	inc Clock_clockSecondsTens
	; Binary clause Simplified: NOTEQUALS
	lda Clock_clockSecondsTens
	; Compare with pure num / var optimization
	cmp #$6;keep
	beq Clock_AdvanceClock_edblock246
Clock_AdvanceClock_ctb244: ;Main true block ;keep 
	rts
Clock_AdvanceClock_edblock246
	lda #$0
	; Calling storevariable on generic assign expression
	sta Clock_clockSecondsTens
	; Test Inc dec D
	inc Clock_clockMinutesOnes
	; Binary clause Simplified: NOTEQUALS
	lda Clock_clockMinutesOnes
	; Compare with pure num / var optimization
	cmp #$a;keep
	beq Clock_AdvanceClock_edblock252
Clock_AdvanceClock_ctb250: ;Main true block ;keep 
	rts
Clock_AdvanceClock_edblock252
	lda #$0
	; Calling storevariable on generic assign expression
	sta Clock_clockMinutesOnes
	; Test Inc dec D
	inc Clock_clockMinutesTens
	; Binary clause Simplified: NOTEQUALS
	lda Clock_clockMinutesTens
	; Compare with pure num / var optimization
	cmp #$6;keep
	beq Clock_AdvanceClock_edblock258
Clock_AdvanceClock_ctb256: ;Main true block ;keep 
	rts
Clock_AdvanceClock_edblock258
	lda #$0
	; Calling storevariable on generic assign expression
	sta Clock_clockMinutesTens
	; Test Inc dec D
	inc Clock_clockHoursOnes
	; Binary clause Simplified: EQUALS
	lda Clock_clockHoursTens
	; Compare with pure num / var optimization
	cmp #$2;keep
	bne Clock_AdvanceClock_edblock264
Clock_AdvanceClock_localsuccess266: ;keep
	; ; logical AND, second requirement
	; Binary clause Simplified: EQUALS
	lda Clock_clockHoursOnes
	; Compare with pure num / var optimization
	cmp #$4;keep
	bne Clock_AdvanceClock_edblock264
Clock_AdvanceClock_ctb262: ;Main true block ;keep 
	lda #$0
	; Calling storevariable on generic assign expression
	sta Clock_clockHoursTens
	; Calling storevariable on generic assign expression
	sta Clock_clockHoursOnes
	rts
Clock_AdvanceClock_edblock264
	; Binary clause Simplified: NOTEQUALS
	lda Clock_clockHoursOnes
	; Compare with pure num / var optimization
	cmp #$a;keep
	beq Clock_AdvanceClock_edblock271
Clock_AdvanceClock_ctb269: ;Main true block ;keep 
	rts
Clock_AdvanceClock_edblock271
	lda #$0
	; Calling storevariable on generic assign expression
	sta Clock_clockHoursOnes
	; Test Inc dec D
	inc Clock_clockHoursTens
	rts
end_procedure_Clock_AdvanceClock
	
; // Count one frame per Top interrupt.
	; NodeProcedureDecl -1
	; ***********  Defining procedure : Clock_UpdateClock
	;    Procedure type : User-defined procedure
Clock_UpdateClock
	; Test Inc dec D
	inc Clock_clockFrames
	; Binary clause Simplified: NOTEQUALS
	lda Clock_clockFrames
	; Compare with pure num / var optimization
	cmp #$32;keep
	beq Clock_UpdateClock_edblock278
Clock_UpdateClock_ctb276: ;Main true block ;keep 
	rts
Clock_UpdateClock_edblock278
	lda #$0
	; Calling storevariable on generic assign expression
	sta Clock_clockFrames
	jsr Clock_AdvanceClock
	jsr Clock_DrawClock
	rts
end_procedure_Clock_UpdateClock
	; NodeProcedureDecl -1
	; ***********  Defining procedure : Clock_Init
	;    Procedure type : User-defined procedure
Clock_Init
	
; // Keep the clock inside the enlarged side borders.
	lda #$1f
	ldx #$04
	sta Clock_clockScreen
	stx Clock_clockScreen+1
	; Assigning a string : Screen_p1
	;has array index
	lda #<Clock_Init_stringassignstr283
	ldy #>Clock_Init_stringassignstr283
	sta Screen_p1
	sty Screen_p1+1
	lda #$1f
	; Calling storevariable on generic assign expression
	sta Screen_x
	lda #$0
	; Calling storevariable on generic assign expression
	sta Screen_y
	lda #$00
	sta Screen_p2
	stx Screen_p2+1
	jsr Screen_PrintString
	jsr Clock_DrawClock
	rts
end_procedure_Clock_Init
block1
main_block_begin_
main_block_end_
	; End of program
	; Ending memory block at $810
Clock_Init_stringassignstr283		dc.b	"00:00:00"
	dc.b	0
EndBlock810:

