;-----------------------------------------
;	シーケンス制御コマンド設定
;-----------------------------------------
	
 extern	cmd_drive_end,		cmd_section_end
 extern	cmd_memory_write,	cmd_call_routine
 extern	cmd_jmp_to,		cmd_jz_to,	cmd_jnz_to,	cmd_on_goto
 extern	cmd_load_data,		cmd_do_vdpcom,	cmd_load_data2
 extern	cmd_set_palette,	cmd_fade_in,	cmd_fade_in2
 extern	cmd_sound_request,	cmd_bgm_request
 extern	cmd_sound_out,		cmd_sound_clear
 extern	cmd_sampling_go
 extern	cmd_set_screen
 extern	cmd_wait_int,		cmd_wait_fade
 extern	cmd_load_cmm
	
drive_end	macro
	dc.w	cmd_drive_end
	endm
	
section_end	macro
	dc.w	cmd_section_end
	endm
	
set_palette	macro	_0,_1		; bank,	data number
	dc.w	cmd_set_palette
	dc.b	_1,_0			; data number, bank
	endm
	
fade_in		macro	_0,_1,_2
	dc.w	cmd_fade_in
	dc.b	_1,_0,_2,0		; data number, bank, wait
	endm

fade_in2	macro	_0,_1,_3,_2
	dc.w	cmd_fade_in2
	dc.b	_1,_0,_2,_3		; data number, bank, wait
	endm

fade_out	macro	_0,_1
	dc.w	cmd_fade_in
	dc.b	0,_0,_1,0		; wait, bank
	endm
	
load_data	macro	_0,_1
	dc.w	cmd_load_data
	dc.w	_1
	dc.l	_0
	endm
	
load_data2	macro	_0,_1
	dc.w	cmd_load_data2
	dc.w	_1
	dc.l	_0
	endm
	
do_vdpcom	macro	_0
	dc.w	cmd_do_vdpcom
	dc.w	_0
	endm
	
memory_write	macro	_0,_1
	dc.w	cmd_memory_write
	dc.l	_0
	dc.w	_1
	endm
	
call_routine	macro	_0
	dc.w	cmd_call_routine
	dc.l	_0
	endm
	
jmp_to	macro	_0
	dc.w	cmd_jmp_to
	dc.l	_0
	endm
	
jz_to	macro	_0
	dc.w	cmd_jz_to
	dc.l	_0
	endm
	
jnz_to	macro	_0
	dc.w	cmd_jnz_to
	dc.l	_0
	endm
	
on_goto	macro	_0
	dc.w	cmd_on_goto,	_0
	endm
	
sound_request	macro	_0
	dc.w	cmd_sound_request
	dc.w	_0
	endm
	
sampling_go	macro	_0
	dc.w	cmd_sampling_go
	dc.w	_0
	endm
	
bgm_request	macro	_0
	dc.w	cmd_bgm_request
	dc.w	_0
	endm
	
sound_out	macro
	dc.w	cmd_sound_out
	endm
	
sound_clear	macro
	dc.w	cmd_sound_clear
	endm
	
set_screen	macro	_0
	dc.w	cmd_set_screen
	dc.w	_0
	endm
	
wait_int	macro	_0
	dc.w	cmd_wait_int
	dc.w	_0
	endm
	
wait_fade	macro
	dc.w	cmd_wait_fade
	endm
	
load_cmm	macro	_0,_1
	dc.w	cmd_load_cmm
	dc.w	_1
	dc.l	_0
	endm
	
;-------------------------------------------------------------------- ;
