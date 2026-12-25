;=======================================================;
;	    HEGPCM.ASM  (Sound PCM 68K File)		;
;  			ORG. MDPCM.ASM			;
;		'HEDGEHOG'				;
;		 for Mega Drive (68K)			;
;			Ver  1.1 / 1990.7.3		;
;				      By  Y.Makino	;
;=======================================================;

	public	pcm_top
	public	pcm_end

;=======================================;
;	      INCLUDE FILE		;
;=======================================;
pcm_top	equ	$
;	include	pcm\HEGDR.hhh
	include	.\pcm\HEGDR.TBL
pcm_end	equ	$

