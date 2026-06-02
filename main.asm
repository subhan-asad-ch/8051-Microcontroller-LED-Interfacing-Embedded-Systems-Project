org 0
main:
    mov a,p3
    anl a,#00000011b    ; only P3.0 & P3.1
    cjne a,#00b,check01
    ljmp Q1             ; MODE 0
check01:
    cjne a,#01b,check10
    ljmp Q2             ; MODE 1
check10:
    cjne a,#10b,check11
    ljmp Q3             ; MODE 2
check11:
    ljmp Q4             ; MODE 3Q1: 
Q1:
    call clearing_all ;resetting everything
	mov r0,#05h ; u = 5 
    mov r1,#0ah ; g = 10 ignoring negative because instead of h=ut-1/2gt^2 will do h=ut+1/2gt^2
    mov a,p1 ; input t
;ut calculations
    mov b,r0
    mul ab
    mov 22h,a ; ut low
    mov 21h,b ; ut high
;t^2 calculations
    mov a,p1
    mov b,a
    mul ab
    mov 23h,a ; low byte
    mov 24h,b ; high byte
;gxt^2 calculations
    mov a,23h ; low byte
    mov b,r1
    mul ab
    mov 25h,a ; low product byte low
    mov 26h,b ; low product byte high
    mov a,24h ; high byte of t^2
    mov b,r1
    mul ab
    add a,26h ; combine middle
    mov 27h,a
    mov 28h,b ; high byte
; divide by 2 
    mov a,28h
    rrc a
    mov 28h,a
    mov a,27h
    rrc a
    mov 27h,a
    mov a,25h
    rrc a
    mov 25h,a
; h = ut + 1/2gt^2 final calculations
    clr c
    mov a,22h
    add a,25h
    mov r7,a  ; low byte
    mov a,21h
    addc a,27h
    mov r6,a  ; high byte
    mov r5,28h ;overflow 
	; now r5 r6 r7 stores Height answer
	call display1
	ljmp main
Q2:
	call clearing_all
	mov 41h,p1 ;store radius
	mov 42h,#0ah ; store h
	mov 43h,#3h ; store pi
	mov a,42h;move h to a
	mov b,43h;move pi to b
	mul ab
	mov 44h,a ; store pi into h
	mov a,41h ; store r again
	mov b,a ; time to take square
	mul ab ; got square
	mov 46h,a ; low byte of square
	mov 45h,b; high byte of square
	mov b,44h ; store pih to b
	mul ab
	mov 48h,a; low byte product LB
	mov 47h,b;low byte produch HB
	mov b,45h
	mov a,44h
	mul ab
	mov 49h,b;high byte product HB
	mov 4ah,a;high byte product LB
	mov r2,48h ;low byte of volume
	;now repeating the same method done in mode 1
	mov a,47h
	mov b,4ah
	add a,b
	mov r1,a
	mov a,#00h
	mov b,49h
	addc a,b
	mov r0,a
    ; time to display the result	
	call display2
	ljmp main
Q3:
    call clearing_all ;clearing all registers
    ; checking whether entered input is not exceeding to 9 like we have 8 parts of this inputs
    mov a, p1 ;Input
    mov b, #30; Divide by 30 (255/30 = 8.5)
    div ab; a = quotient which is Count
process_data:
    mov r2, a; R2 have the LED Count
    ;Creating Brightness Duty Cycle lookup table
    mov dptr, #brightness_table
    mov a, r2
    movc a, @a+dptr; Get brightness value from table
    mov r6, a ; R6 = on_time
    ; Calculate OFF_TIME (255 - ON_TIME)
    cpl a ; Inverse of A is roughly (255 - A)
    mov r7, a ; r7 = off_time
    ;Generate port 0 pattern
    mov a, r2; Get Count
    mov r3, a; Loop Counter
    mov a, #00h; Start empty
    cjne r3, #00h, loop_p0
    jmp save_p0
loop_p0:
    setb c ; Shift in '1'
    rlc a               
    djnz r3, Loop_p0    
save_p0:
    mov r4, a; Save Port 0 Pattern in R4
    ;Generating port 2 pattern (Left -> Right / Mirrored) 
    mov a, r2 ; Get Count
    mov r3, a ; Loop Counter
    mov a, #00h; Start empty
    cjne r3, #00h, LOOP_P2
    sjmp save_p2
loop_p2:
    setb c ; Shift in '1'
    rrc a               
    djnz r3, Loop_p2    
save_p2:
    mov r5, a; Save Port 2 Pattern in R5
    ; pwm display loop (Approx 0.5 Seconds) 
    ; This loop repeats the ON/OFF cycle to make the leds visible
    mov r1, #22; Outer Loop Counter for total time
pwm_outer:
    mov r3, #90; Inner Loop Counter
pwm_cycle:
    ;on time
    mov a, r6
    jz skip_on; If brightness is 0, don't turn on
    mov p0, r4; Send Pattern to P0
    mov p2, r5; Send Pattern to P2
    mov r0, a ; Load delay counter from A (FIXED: No MOV R0,R6)
delay_on:
    djnz r0, delay_on   ; Wait for ON duration
skip_on:
    ;OFF PHASE
    mov a, r7 ; Get OFF_TIME
    jz skip_off ; If brightness is Max, don't turn off 
    mov p0, #00h; Turn LEDs OFF
    mov p2, #00h 
    mov r0, a; Load delay counter from A
delay_off:
    djnz r0, delay_off; Wait for OFF duration
skip_off:
    ;LOOP CONTROL
    djnz r3, pwm_cycle  ; Repeat PWM cycle
    djnz r1, pwm_outer  ; Repeat Outer Loop
	call delay_halfs   
	ljmp main      ; Go back and read inputs again
brightness_table:
    db 0       ; 0 LEDs: 0%  (Off)
    db 50      ; 1 LED:  20% (Dim)
    db 80      ; 2 LEDs: 30%
    db 110     ; 3 LEDs: 40%
    db 140     ; 4 LEDs: 55%
    db 170     ; 5 LEDs: 65%
    db 200     ; 6 LEDs: 80%
    db 230     ; 7 LEDs: 90%
    db 255     ; 8 LEDs: 100% (Full Brightness)
Q4:
	call clearing_all
	mov a,p1 ; store p1 in a
	jz zerocond
	cjne a, #01h,mainp
	call delay_2s
	ljmp main
mainP:
	mov r4,p1 ;storing p1 in r4
	mov r1,#02H ;taking 2 in r1
	clr c
division:
    mov a,r4 ;p1 in a
    mov b,r1 ;divisor in b
    div ab
    mov r2,a ;store quotient
    mov a,b ;checking remainder
	jnz inc_div
	mov a,r4
	mov b,r1
	cjne a,b,composite;compare if dividend and divisor are same 
	jmp prime	    
inc_div:
	inc r1
	jmp division
prime:
	cjne r4,#7fh,next_lp
	ljmp normal_p
composite:
	mov a,r1
	mov b,r4
	cjne r4,#7fh,next_lc
	ljmp normal_c
normal_c:
	call compositeloops
	call delay_2s
	ljmp main
normal_p:
	call primeloops
	call delay_2s
	ljmp main
primeloops:
    mov r5,#00000001B
	mov r6,#10000000B
	mov r7,#08d
	mov a,r5
	mov b,r6
for_back:
	mov p0,a
	mov p2,b
	RL a
	mov 50h,a
	mov a,b
	RR a
	mov b,a
	mov a,50h
	call delay_2s
	djnz r7, for_back
	RET
compositeloops:
    mov r6,#00000001B
	mov r5,#10000000B
	mov r7,#8
	mov a,r6
	mov b,r5
back_for:
	mov p0,b
	mov p2,a
	RL a
	mov 51h,a     
    mov a,b
    RR a
	mov b,a
	mov a,51h
	call delay_2s
	djnz r7, back_for	
	RET
zerocond:
    call delay_2s
	ljmp main
next_lp:
	jc normal_p
	call primeloop
	ljmp main
next_lc:
	jc normal_c
	call compositeloop
	ljmp main
primeloop:
    mov r5,#00000001B
	mov r6,#10000000B
	mov r7,#08d
	mov a,r5
	mov b,r6
for_backs:
	mov p0,a
	mov p2,b
	RL a
	mov 50h,a
	mov a,b
	RR a
	mov b,a
	mov a,50h
	call delay_halfs
	djnz r7, for_backs
	RET
compositeloop:
    mov r6,#00000001B
	mov r5,#10000000B
	mov r7,#8
	mov a,r6
	mov b,r5
back_fors:
	mov p0,b
	mov p2,a
	RL a
	mov 51h,a     
    mov a,b
    RR a
	mov b,a
	mov a,51h
	call delay_halfs
    djnz r7, back_fors	
	RET
clearing_all:
	CLR a
	mov b,#00h
	mov r0,#00h
	mov r1,#00h
	mov r2,#00h
	mov r3,#00h
	mov r4,#00h
	mov r5,#00h
	mov r6,#00h
	mov r7,#00h
	CLR c
	mov p2, #00h
	clr p3.2
	clr p3.3
	clr p3.4
	clr p3.5
	clr p3.6
	clr p3.7
	mov p0,#00h
	RET
display1:
	mov p2,r6
	mov p0,r7
	mov a,r5
	jnz port3
	call delay_2s
	ret
port3:
	setb p3.2
    call delay_2s
	ljmp main
delay_2s:
	mov r2, #20
out1:
    mov r1, #250
mid1:
    mov r0, #250
in1:
    djnz r0, in1
    djnz r1, mid1
    DJNZ R2, out1
    RET
display2:
    mov a,r0
    jnz porting
    mov p0,r1
    mov p2,r2
    call delay_1_5s
    ret
porting:
	mov p0,r1
	mov p2,r2
	setb p3.3
    call delay_1_5s
	ljmp main
delay_1_5s:
    mov r2, #15      
out2:
    mov r1, #250      
mid2:
    mov r0, #250
in2:
    djnz r0, in2
    djnz r1, mid2
    djnz r2, out2
    RET
delay_halfs:         
    mov r2, #5        
out3:
    mov r1, #250       
mid3:
    mov r0, #250   
in3:
    djnz r0,in3
    djnz r1, mid3
    djnz r2, out3
    RET
END
