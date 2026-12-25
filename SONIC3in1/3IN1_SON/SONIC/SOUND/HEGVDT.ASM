;=======================================================;
;	    HEGVDT.ASM  (Sound Voice Data 68K File)	;
;  			ORG. MDVDT.ASM			;
;		'HEDGEHOG'				;
;		 for Mega Drive (68K)			;
;			Ver  1.1 / 1990.7.3		;
;				      By  Y.Makino	;
;=======================================================;

	public	pcm_vdt_top
	public	pcm_vdt_end
	public	vdt_size

	include HEGEQ.LIB

	org	voice_top

;=======================================;
;	      INCLUDE FILE		;
;=======================================;
pcm_vdt_top	equ	$
;	include	pcm\HEGVT.HHH
	include	pcm\SEGA16K.HEX
pcm_vdt_end	equ	$
vdt_size	equ	pcm_vdt_end-pcm_vdt_top
