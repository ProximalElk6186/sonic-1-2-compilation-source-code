/*#define DEBUG*/
/*19891219*/
/*19891227-19900110	dmaki98.c*/
/*19900111	sap28.c*/
/*19900123	sc828.c*/
/*19900125	movedataによる高速化*/
/*19900125	sc828g.c*/
/*19900201	para,para2を追加*/
/*19900206	ver. 2.0 mask修正他*/
/*19900220	sc828gh.c	補正するか否かを選択、左右ループ*/
/*19900223	scc28gh.c*/
/*19900223	sc8c98.c*/
/*19900227	ver. 1.1 デフォルトをディザに*/
/*19900228	sc78c98.c*/
/*19900228	ver. 1.1 readall*/
/*19900327	sc78c98 -> scld		sc7の.rgb抽出、読み込み追加*/
/*19901024	ver. 1.2 ﾜｲﾙﾄﾞｶｰﾄﾞ対応、オプション指定法変更、/k,/u,/l,/a etc
		追加*/
/*19901101	ver. 1.2a	オプション指定を - だけに */
/*19901102	ver. 1.3	オプション指定の数値指定が妙だった。（省略時）
				誤差拡散のパラメータが処理に反映されてなかった。		*/
/*19901206	ver. 1.4	-s[n],-p[n]オプションを-d[n],-g[n]に統合*/
/*				-aをデフォルトに。USAGELINEをやめてusage()に*/
/*				-w,-f,-b 追加*/
/*19911126	ver. 1.5	sc5に対応 getoptionの所整理 */
/*				scld とだけ入力された時にグラフィック*/
/*				初期化＆usage表示をしていたのを止める*/
/*				-c,-k 追加*/
/*				ファイル名を複数指定できるようにする*/
/*19911130	ver. 1.6	sc6に対応*/

/*cl /W3 /AL /Ox scld.c /link /exepack*/

#include <fcntl.h>
#include <sys\types.h>
#include <sys\stat.h>
#include <graph.h>
#include <stdio.h>
#include <memory.h>
#include <dos.h>
#include <io.h>
#include <malloc.h>
#include	<stdlib.h>
#include	<string.h>
#include	<conio.h>

#define PROG_NAME		"SCLD"
#define VERSION			"1.6"
#define HOST			"For PC9801 & PC286. "
#define OWNER			"Sds044 (C)1990,1991"

#define DITHER		1
#define GOSA		2
#define PUT_RGB		3
#define ARI		1
#define NASHI		0
#define	UPPER	0
#define	MIDDLE	1
#define	LOWER	2
#define	ALL	3
#define	STANDARD	0
#define	WIDE		1
#define	FULL		2
#define	LOAD_BYTE		(word)0xf000
typedef unsigned short	word;

int	f_in;				/*ファイルポインタ for readall*/

FILE *f_rgb ;				/*ファイルポインタ*/

char huge *infile_p;	/* 90.02.05 by πｒ2 */
static unsigned int i,j,k,l;		/*ループ制御*/
static unsigned int line;		/*描画中のライン 0 - 399*/
/*static char fname_in[64];*/		/*入力ファイル名*/
static unsigned char buf256[256];		/*入力ファイル横１ライン分*/
static unsigned char dum[7];		/*入力ファイルヘッダ*/
static unsigned int error=0;		/*パレット設定エラーチェック*/
static char filter_r=0x1c;		/*00011100*/
static char filter_g=0xe0;		/*11100000*/
static char filter_b=0x03;		/*00000011*/
static char red[640],			/*98画面バッファ*/
	    green[640],			/*screen8の横方向*/
	    blue[640];

static unsigned char buf128[128];	/*sc5 入力ファイル横１ライン分*/

static unsigned char out_r[80],		/*出力バッファ*/
                     out_g[80],
                     out_b[80],
                     out_e[80];
static unsigned char filter[]={128,64,32,16,8,4,2,1};
static int b_seg=0xa800,r_seg=0xb000,g_seg=0xb800,e_seg=0xe000;
static int offset=0x0000;
static int ysyou,yamari;
static unsigned char gosa_r[640], 	/*誤差拡散用横１ライン分バッファ*/
                     gosa_g[640],
                     gosa_b[640];
static int amari,amari2;		/*誤差*/
static unsigned char mask=0x03;		/*00000011*/
static int line_2;
static int line_;
static int yoko;
static int para[2]={15,12};
static unsigned char hosei_b[2][4]={{0,5,10,15},{0,2,6,12}};
static unsigned char hosei_gr[2][8]={{0,2,4,6,8,10,12,14},{0,1,2,3,5,7,10,12}};

static int gamma=ARI;

static unsigned char r[256],g[256],b[256];
					/*yjk->rgb変換後のrgb情報横１ライン分*/
static unsigned char rw[320],gw[320],bw[320];
static unsigned char buf320[320];
static unsigned char hosei[2][16]={{0,	/* 0-> 0*/	/*補正しない*/
			            1,	/* 1-> 1*/
			            2,	/* 2-> 2*/
			            3,	/* 3-> 3*/
			            4,	/* 4-> 4*/
			            5,	/* 5-> 5*/
			            6,	/* 6-> 6*/
			            7,	/* 7-> 7*/
			            8,	/* 8-> 8*/
			            9,	/* 9-> 9*/
			           10,	/*10->10*/
			           11,	/*11->11*/
  			           12,	/*12->12*/
			           13,	/*13->13*/
			           14,	/*14->14*/
			           15},	/*15->15*/
				   {0,	/* 0-> 0*/	/*補正する*/
			            0,	/* 1-> 0*/
			            1,	/* 2-> 1*/
			            1,	/* 3-> 1*/
			            2,	/* 4-> 2*/
			            2,	/* 5-> 2*/
			            3,	/* 6-> 3*/
			            3,	/* 7-> 3*/
			            4,	/* 8-> 4*/
			            5,	/* 9-> 5*/
			            6,	/*10-> 6*/
			            7,	/*11-> 7*/
			            8,	/*12-> 8*/
			           10,	/*13->10*/
			           11,	/*14->11*/
			           12}};/*15->12*/

static int 	parameta=1;
static int 	sc_mode=0 ;

static int	loopshori=ARI;
static int	namae=NASHI;
static int	comment=ARI;


static int d_tbl[4][4]={{0,7,2,9},	/*ディザパターンテーブル*/
			{5,3,6,4},
			{2,8,1,7},
			{6,4,5,3}};
static int sikii=14;			/*敷居値*/
static char redd,greend,blued;


static char fname_sc8[64];		/*入力ファイル名*/
static char fname_scc[64];		/*入力ファイル名*/
static char fname_sc7[64];		/*入力ファイル名*/
static char fname_sc5[64];		/*入力ファイル名*/
static char fname_sc6[64];		/*入力ファイル名*/
static char fname_rgb[64];		/*入出力ファイル名*/

static int	shorisyu = DITHER ;
static int	shorisyu7 = 0 ;
static int	key_wait = NASHI ;
static int	hanni = ALL ;
static int	width = STANDARD ;
static int	kakutyo ;
static int	hidari=64,migi=576,haba=512;
static int	ao_plus=NASHI ;
static	unsigned char   mae=0xf0,	/*11110000*/
			ushiro=0x0f;	/*00001111*/
static unsigned char	sc7_rgb_flg = NASHI;
static unsigned char	sc5_rgb_flg = NASHI;
static unsigned char	sc6_rgb_flg = NASHI;
char huge	*buf_p;

void getscreen ( char *fname );
void vram_set(char far *v_ptr,int v_set_seg,int v_set_off);
void readall (  int fh );		/* 90.02.05 by πｒ2 */
void fread_tmp ( char *buf, int n );	/* 90.02.05 by πｒ2 */
void sc7ana(void);
void sc8cg(void);
void sc8cd(void);
void yjk2rgb(void);
void disp(void);
void usage(void);
void set_offset(void);
int main(int argc,char **argv);
void sc7_width(void);
void sc8_width(void);


int main(argc,argv)
int argc;
char **argv;

{
	char		*top_p,
			*tmp;
	struct find_t	fbuf;

	for(--argc,++argv ; argc>0 ; --argc,++argv){
		if(**argv=='-')
			switch(*++*argv){
				case 'c':
				case 'C':
					comment=NASHI;
					break;
				case 'n':
				case 'N':
					namae=ARI;
					break;
				case 'b':
				case 'B':
					ao_plus=ARI;
					break;
				case 'k':
				case 'K':
					key_wait=ARI;
					break;
				case 'u':
				case 'U':
					hanni=UPPER;
					break;
				case 'm':
				case 'M':
					hanni=MIDDLE;
					break;
				case 'l':
				case 'L':
					hanni=LOWER;
					break;
				case 'a':
				case 'A':
					hanni=ALL;
					break;
				case 'd':
				case 'D':
					shorisyu=DITHER;
					if(*++*argv)
						sikii=atoi(*argv);
					if(sikii>28)
						sikii=28;
					if(sikii<0)
						sikii=0;
					break;
				case 'g':
				case 'G':
					shorisyu=GOSA;
					if(*++*argv)
						parameta=atoi(*argv);
					if (parameta>3 || parameta<0)
						parameta=1;
					break;
				case 'r':
				case 'R':
					shorisyu7=PUT_RGB;
					break;
				case '?':
				case 'h':
				case 'H':
					usage();
					exit(-1);
					break;
				case 's':
				case 'S':
					width=STANDARD;
					break;
				case 'w':
				case 'W':
					width=WIDE;
					break;
				case 'f':
				case 'F':
					width=FULL;
					break;
				default:
					fprintf(stderr,"illegal option %c\n",**argv);
					exit(-1);
					break;
			}
		else
			break;
	}


	if (argc<1){
		fprintf(stderr,"scld -? or scld -h for help.\n");
		exit(-1);
	}

	if(_setvideomode(_98RESS16COLOR)==0){
		fprintf(stderr,"setvideomode error!\n");
		exit(-1);
	}
	if(_setvisualpage(0)<0){
		fprintf(stderr,"setvisualpage error!\n");
		exit(-1);
	}
	if(_setactivepage(0)<0){
		fprintf(stderr,"setactivepage error!\n");
		exit(-1);
	}

	switch(width){
		case STANDARD:	
				haba=512;
				hidari=64;
				migi=576;
				break;
		case WIDE:
				haba=576;
				hidari=32;
				migi=608;
				break;
		case FULL:
				haba=640;
				hidari=0;
				migi=640;
				break;
		default:
				break;
	}
	switch (parameta){
		case 0:
			gamma=NASHI;
			loopshori=ARI;
			break;
		case 1:
			gamma=ARI;
			loopshori=ARI;
			break;
		case 2:
			gamma=NASHI;
			loopshori=NASHI;
			break;
		case 3:
			gamma=ARI;
			loopshori=NASHI;
			break;
		default:
			break;
	}

	for( ; argc>0 ; --argc,++argv){
		strcpy(fname_scc,*argv);
		strcpy(fname_sc8,*argv);
		strcpy(fname_sc7,*argv);
		strcpy(fname_sc5,*argv);
		strcpy(fname_sc6,*argv);
		if(!strcmpi(fname_sc7+strlen(fname_sc7)-4,".sc7"))
			kakutyo=7;
		else if(!strcmpi(fname_sc8+strlen(fname_sc8)-4,".sc8"))
			kakutyo=8;
		else if(!strcmpi(fname_scc+strlen(fname_scc)-4,".scc"))
			kakutyo=12;
		else if(!strcmpi(fname_sc5+strlen(fname_sc5)-4,".sc5"))
			kakutyo=5;
		else if(!strcmpi(fname_sc6+strlen(fname_sc6)-4,".sc6"))
			kakutyo=6;
		else kakutyo=NASHI;
	
		/*スクリーン５*/
		do {
			if (top_p = strchr (fname_sc5,'/'))
				*top_p = '\\';
		} while (top_p);
		sc_mode=5;
		if(strcmpi(fname_sc5+strlen(fname_sc5)-4,".sc5"))
			strcat(fname_sc5,".sc5");
		if (top_p = strrchr (fname_sc5,'\\'))
			top_p++;
		else if (top_p = strrchr (fname_sc5,':'))
			top_p++;
		else
			top_p = fname_sc5;
		if (!_dos_findfirst (fname_sc5,0,&fbuf)) {
			do {
				tmp = fbuf.name;
				strcpy (top_p, tmp);
				getscreen (fname_sc5);
			} while (!_dos_findnext (&fbuf));
		}
		else if((kakutyo==NASHI || kakutyo==5) && comment==ARI)
			fprintf (stderr,"File not found : %s\n",fname_sc5);
	
		/*スクリーン６*/
		do {
			if (top_p = strchr (fname_sc6,'/'))
				*top_p = '\\';
		} while (top_p);
		sc_mode=6;
		if(strcmpi(fname_sc6+strlen(fname_sc6)-4,".sc6"))
			strcat(fname_sc6,".sc6");
		if (top_p = strrchr (fname_sc6,'\\'))
			top_p++;
		else if (top_p = strrchr (fname_sc6,':'))
			top_p++;
		else
			top_p = fname_sc6;
		if (!_dos_findfirst (fname_sc6,0,&fbuf)) {
			do {
				tmp = fbuf.name;
				strcpy (top_p, tmp);
				getscreen (fname_sc6);
			} while (!_dos_findnext (&fbuf));
		}
		else if( (kakutyo==NASHI || kakutyo==6)&&comment==ARI )
			fprintf (stderr,"File not found : %s\n",fname_sc6);
		/*スクリーン７*/
		do {
			if (top_p = strchr (fname_sc7,'/'))
				*top_p = '\\';
		} while (top_p);
		sc_mode=7;
		if(strcmpi(fname_sc7+strlen(fname_sc7)-4,".sc7"))
			strcat(fname_sc7,".sc7");
		if (top_p = strrchr (fname_sc7,'\\'))
			top_p++;
		else if (top_p = strrchr (fname_sc7,':'))
			top_p++;
		else
			top_p = fname_sc7;
		if (!_dos_findfirst (fname_sc7,0,&fbuf)) {
			do {
				tmp = fbuf.name;
				strcpy (top_p, tmp);
				getscreen (fname_sc7);
			} while (!_dos_findnext (&fbuf));
		}
		else if( (kakutyo==NASHI || kakutyo==7)&&comment==ARI )
			fprintf (stderr,"File not found : %s\n",fname_sc7);
		/*スクリーン８*/
		do {
			if (top_p = strchr (fname_sc8,'/'))
				*top_p = '\\';
		} while (top_p);
		sc_mode=8;
	
		if(strcmpi(fname_sc8+strlen(fname_sc8)-4,".sc8"))
			strcat(fname_sc8,".sc8");
		if (top_p = strrchr (fname_sc8,'\\'))
			top_p++;
		else if (top_p = strrchr (fname_sc8,':'))
			top_p++;
		else
			top_p = fname_sc8;
		if (!_dos_findfirst (fname_sc8,0,&fbuf)) {
			do {
				tmp = fbuf.name;
				strcpy (top_p, tmp);
				getscreen (fname_sc8);
			} while (!_dos_findnext (&fbuf));
		}
		else if( (kakutyo==NASHI || kakutyo == 8)&&comment==ARI )
			fprintf (stderr,"File not found : %s\n",fname_sc8);
	
		/*スクリーン１２*/
		do {
			if (top_p = strchr (fname_scc,'/'))
				*top_p = '\\';
		} while (top_p);
		sc_mode=12;
		if(strcmpi(fname_scc+strlen(fname_scc)-4,".scc"))
			strcat(fname_scc,".scc");
		if (top_p = strrchr (fname_scc,'\\'))
			top_p++;
		else if (top_p = strrchr (fname_scc,':'))
			top_p++;
		else
			top_p = fname_scc;
		if (!_dos_findfirst (fname_scc,0,&fbuf)) {
			do {
				tmp = fbuf.name;
				strcpy (top_p, tmp);
				getscreen (fname_scc);
			} while (!_dos_findnext (&fbuf));
		}
		else if( (kakutyo==NASHI || kakutyo ==12)&&comment==ARI )
			fprintf (stderr,"File not found : %s\n",fname_scc);
	
	}
	return 0;
}	/*main end*/


void getscreen ( char *fname )
{
	int	fh;
	int rdmode;
#ifdef DEBUG
	fprintf(stderr,"getscreen in\n");
#endif


	rdmode = 0;		/* open mode =0:read	*/
	if ((fh = open (fname,rdmode)) == -1)
		fprintf (stderr,"File not open : %s\n",fname);
	else {
		if(namae==ARI)
			fprintf (stderr," %s\n",fname);
		set_offset();
		readall (fh);
		close (fh);
		disp ();
		hfree (buf_p);
		if(key_wait==ARI)
			getch();
	}
}


void readall ( int fh )
{
	char huge	*p;
	long		file_len;
	word		read_len,
				result;

	file_len = filelength (fh);
	if (sc_mode==7){
		if (file_len > 0xfaa6L)
			sc7_rgb_flg = ARI ;
		else
			sc7_rgb_flg = NASHI ;
	}
	if (sc_mode==5){
		if (file_len > 0x76a6L)
			sc5_rgb_flg = ARI ;
		else
			sc5_rgb_flg = NASHI ;
	}
	if (sc_mode==6){
		if (file_len > 0x76a6L)
			sc6_rgb_flg = ARI ;
		else
			sc6_rgb_flg = NASHI ;
	}
	if ((buf_p =  halloc (file_len,sizeof(char))) == (void *)NULL) {
		fprintf (stderr,"memory allocate failed.\n");
		exit (-1);
	}
#ifdef UTY
	if ((v_vram = calloc (V_VRAM,sizeof(char))) == NULL) {
		fprintf (stderr,"Memory allocate failed.\n");
		exit (-1);

	}
#endif
	p = buf_p;
	while (file_len >= 0L) {
		if (file_len >= LOAD_BYTE)
			read_len = LOAD_BYTE;
		else
			read_len = (word)file_len;
		if (_dos_read (fh,(void far *)p,read_len,&result) == -1) {
			fprintf (stderr,"File read failed.\n");
			exit (-1);
		}
		file_len -= LOAD_BYTE;
		p += LOAD_BYTE;
	}

}


void disp(void){
#ifdef DEBUG
	fprintf(stderr,"dsp in\n");
	fprintf(stderr,"shorisyu=%d,sc_mode=%d\n",shorisyu,sc_mode);
#endif
	switch(sc_mode){
		case 5:
		case 6:
		case 7:
			sc7ana();
			break;
		case 8:
			switch(shorisyu){
				case DITHER:
					sc8cd();
					break;
				case GOSA:
					sc8cg();
					break;
				default:
				break;
			}
			break;
		case 12:
			switch(shorisyu){
				case DITHER:
					sc8cd();
					break;
				case GOSA:
					sc8cg();
					break;
				default:
				break;
			}
			break;
		default:
			break;
	}
}

void sc7ana(void){
	long 		pal[16];
	unsigned int	yoko_2;
	unsigned char	rgb_r[16],rgb_g[16],rgb_b[16];
	unsigned char   buf1,buf2[2];
	unsigned char	rgb_out[48];
	unsigned char	buf128_2[128];
	int		chk1;

	int		line_4;
	int		sc5read=ARI;
	int		sc5_i;
	unsigned char	bufdbl;
	int		sc6_i;
	unsigned char	mask_c0=0xc0,	/*11000000*/
			mask_30=0x30,	/*00110000*/
			mask_0c=0x0c,	/*00001100*/
			mask_03=0x03;	/*00000011*/
	int		sc6read=ARI;


#ifdef DEBUG
	fprintf(stderr,"sc7ana in\n");
#endif

	if(_setvideomode(_98RESS16COLOR)==0){
		fprintf(stderr,"１６色モードが設定できません！\n");
		return;
	}
	if(_setvisualpage(0)<0){
		fprintf(stderr,"setvisualpage error!(16)\n");
		return;
	}
	if(_setactivepage(0)<0){
		fprintf(stderr,"setactivepage error!(16)\n");
		return;
	}

	fread_tmp (dum,7);		/* 90.02.05 by πｒ2 */
	if(hanni==MIDDLE){
		if(sc_mode==7)
			for(i=0;i<6;i++)
				fread_tmp(buf256,256);
		else if(sc_mode==5 || sc_mode==6)
			for(i=0;i<3;i++)
				fread_tmp(buf256,256);
	}
	else if(hanni==LOWER){
		if(sc_mode==7)
			for(i=0;i<12;i++)
				fread_tmp(buf256,256);
		else if(sc_mode==5 || sc_mode==6)
			for(i=0;i<6;i++)
				fread_tmp(buf256,256);
	}
#ifdef	DEBUG
fprintf(stderr,"hanni=%d\n",hanni);
#endif
	for(line=0;line<400;line++){
		line_2=line%2;
		line_4=line%4;
		i=line%100;
		if(	( (hanni!=ALL) && line_2==0 ) ||
			( (hanni==ALL) &&
			(	(i==0) ||
				(i>=1 && i<=17 && line_2!=0) ||
				(i>=18 && i<=34 && line_2==0) ||
				(i>=35 && i<=51 && line_2!=0) ||
				(i>=52 && i<=68 && line_2==0) ||
				(i>=69 && i<=85 && line_2!=0) ||
				(i>=86 && i<=98 && line_2==0)	) )	){
#ifdef	DEBUG
fprintf(stderr,"line=%d",line);
#endif
			if(sc_mode==7)
				fread_tmp(buf256,256);
			else if(sc_mode==6){
				if(sc6read==ARI){
					sc6read=NASHI;
					fread_tmp(buf256,256);
					for(sc6_i=0 ; sc6_i<128;sc6_i++){
						buf128[sc6_i] =	buf256[sc6_i+128];
						buf128_2[sc6_i]=buf256[sc6_i];						}
					for(sc6_i=0 ; sc6_i<128;sc6_i++){
						buf256[sc6_i*2]=buf128_2[sc6_i];
						buf256[sc6_i*2+1]=buf128_2[sc6_i];					}
				}
				else if(sc6read==NASHI){
					sc6read=ARI;
					for(sc6_i=0 ; sc6_i<128;sc6_i++){
						buf256[sc6_i*2]=buf128[sc6_i];
						buf256[sc6_i*2+1]=buf128[sc6_i];					}
				}
				for(sc6_i=0;sc6_i<256;sc6_i+=2){
					bufdbl=buf256[sc6_i];
					buf256[sc6_i]=((bufdbl & mask_c0)>>2)
						 +((bufdbl & mask_30)>>4);
					buf256[sc6_i+1]=((bufdbl & mask_0c)<<2) 						+(bufdbl & mask_03);
				}
			}

			else if(sc_mode==5){
				if(sc5read==ARI){
					sc5read=NASHI;
					fread_tmp(buf256,256);
					for(sc5_i=0 ; sc5_i<128;sc5_i++){
						buf128[sc5_i]=buf256[sc5_i+128];
						buf128_2[sc5_i]=buf256[sc5_i];						}
					for(sc5_i=0 ; sc5_i<128;sc5_i++){
						buf256[sc5_i*2]=buf128_2[sc5_i];
						buf256[sc5_i*2+1]=buf128_2[sc5_i];					}
				}
				else if(sc5read==NASHI){
					sc5read=ARI;
					for(sc5_i=0 ; sc5_i<128;sc5_i++){
						buf256[sc5_i*2]=buf128[sc5_i];
						buf256[sc5_i*2+1]=buf128[sc5_i];					}
				}
				for(sc5_i=0;sc5_i<256;sc5_i+=2){
					bufdbl=buf256[sc5_i];
					buf256[sc5_i]=((bufdbl & mae)>>4) +(bufdbl & mae);
					buf256[sc5_i+1]=((bufdbl & ushiro)<<4) +(bufdbl & ushiro);
				}
			}
			if(width==STANDARD)
				for(chk1=0;chk1<256;chk1++)
					buf320[chk1]=buf256[chk1];
			else
				sc7_width();
			memset(out_r,0x00,80);
			memset(out_g,0x00,80);
			memset(out_b,0x00,80);
			memset(out_e,0x00,80);
			for(yoko=hidari;yoko<migi;yoko+=2){
				yoko_2=(yoko-hidari)/2;
				ysyou=yoko/8;
				yamari=yoko%8;
				if( buf320[yoko_2]&filter[0] )
					out_e[ysyou]+=filter[yamari];
				if( buf320[yoko_2]&filter[4] )
					out_e[ysyou]+=filter[yamari+1];
				if( buf320[yoko_2]&filter[1] )
					out_g[ysyou]+=filter[yamari];
				if( buf320[yoko_2]&filter[5] )
					out_g[ysyou]+=filter[yamari+1];
				if( buf320[yoko_2]&filter[2] )
					out_r[ysyou]+=filter[yamari];
				if( buf320[yoko_2]&filter[6] )
					out_r[ysyou]+=filter[yamari+1];
				if( buf320[yoko_2]&filter[3] )
					out_b[ysyou]+=filter[yamari];
				if( buf320[yoko_2]&filter[7] )
					out_b[ysyou]+=filter[yamari+1];
			}
		}
		vram_set((char far *)out_r,r_seg,offset);
		vram_set((char far *)out_g,g_seg,offset);
		vram_set((char far *)out_b,b_seg,offset);
		vram_set((char far *)out_e,e_seg,offset);
		offset+=80;
	}
	for(i=0;i<64;i++)
		fname_rgb[i]=0;
	i=0;
	if(sc_mode==7){
		do{
			fname_rgb[i]=fname_sc7[i];
			i++;
		}while(fname_sc7[i]!=0x2e);	/*0x2e . */
	}
	else if(sc_mode==5){
		do{
			fname_rgb[i]=fname_sc5[i];
			i++;
		}while(fname_sc5[i]!=0x2e);	/*0x2e . */
	}
	else if(sc_mode==6){
		do{
			fname_rgb[i]=fname_sc6[i];
			i++;
		}while(fname_sc6[i]!=0x2e);	/*0x2e . */
	}
	strcat(fname_rgb,".rgb");

	if(sc7_rgb_flg == NASHI && sc_mode==7){
		if ((f_rgb=fopen(fname_rgb,"rb"))==NULL){
			fprintf(stderr,"[%s]パレット情報がありません！。\n",fname_sc7) ;
			return ;
		}
		else {
			fread(rgb_out,1,48,f_rgb) ;
			for(i=0;i<16;i++){
				rgb_r[i]=rgb_out[i*3] ;
				rgb_g[i]=rgb_out[i*3+1] ;
				rgb_b[i]=rgb_out[i*3+2] ;
				pal[i]=rgb_b[i]*0x10000L+rgb_g[i]*0x100L+rgb_r[i];
				_remappalette(i,pal[i]);
			}
			fclose(f_rgb);
		}
		return ;
	}
	else if(sc7_rgb_flg == ARI && sc_mode==7){
		if(hanni==MIDDLE)
			for(i=0;i<6;i++)
				fread_tmp(buf256,256);
		else if(hanni==UPPER)
			for(i=0;i<12;i++)
				fread_tmp(buf256,256);
		for(i=0;i<9856;i++)
			fread_tmp(buf1,1);
		for(i=0;i<16;i++){
			fread_tmp(buf2,2);
			rgb_r[i]=((buf2[0]&mae)>>3);
			rgb_b[i]=((buf2[0]&ushiro)<<1);
			rgb_g[i]=((buf2[1]&ushiro)<<1);
			pal[i]=rgb_b[i]*0x10000L+rgb_g[i]*0x100L+rgb_r[i];
			_remappalette(i,pal[i]);
		}
		if(shorisyu7 == PUT_RGB){
			for(i=0;i<16;i++){
				rgb_out[i*3]  =rgb_r[i] ;
				rgb_out[i*3+1]=rgb_g[i] ;
				rgb_out[i*3+2]=rgb_b[i] ;
			}
			if ((f_rgb=fopen(fname_rgb,"wb"))==NULL){
				fprintf(stderr,"Can not write [%s]\n",fname_rgb) ;
				return ;
			}
			else{
				fwrite(rgb_out,48,1,f_rgb);
				fclose(f_rgb);
			}
		}
	}

	else if(sc5_rgb_flg == NASHI && sc_mode==5){
		if ((f_rgb=fopen(fname_rgb,"rb"))==NULL){
			fprintf(stderr,"[%s]パレット情報がありません！。\n",fname_sc5) ;
			return ;
		}
		else {
			fread(rgb_out,1,48,f_rgb) ;
			for(i=0;i<16;i++){
				rgb_r[i]=rgb_out[i*3] ;
				rgb_g[i]=rgb_out[i*3+1] ;
				rgb_b[i]=rgb_out[i*3+2] ;
				pal[i]=rgb_b[i]*0x10000L+rgb_g[i]*0x100L+rgb_r[i];
				_remappalette(i,pal[i]);
			}
			fclose(f_rgb);
		}
		return ;
	}
	else if(sc5_rgb_flg == ARI && sc_mode==5){
		if(hanni==MIDDLE)
			for(i=0;i<3;i++)
				fread_tmp(buf256,256);
		else if(hanni==UPPER)
			for(i=0;i<6;i++)
				fread_tmp(buf256,256);
		for(i=0;i<3200;i++)
			fread_tmp(buf1,1);
		for(i=0;i<16;i++){
			fread_tmp(buf2,2);
			rgb_r[i]=((buf2[0]&mae)>>3);
			rgb_b[i]=((buf2[0]&ushiro)<<1);
			rgb_g[i]=((buf2[1]&ushiro)<<1);
			pal[i]=rgb_b[i]*0x10000L+rgb_g[i]*0x100L+rgb_r[i];
			_remappalette(i,pal[i]);
		}
		if(shorisyu7 == PUT_RGB){
			for(i=0;i<16;i++){
				rgb_out[i*3]  =rgb_r[i] ;
				rgb_out[i*3+1]=rgb_g[i] ;
				rgb_out[i*3+2]=rgb_b[i] ;
			}
			if ((f_rgb=fopen(fname_rgb,"wb"))==NULL){
				fprintf(stderr,"Can not write [%s]\n",fname_rgb) ;
				return ;
			}
			else{
				fwrite(rgb_out,48,1,f_rgb);
				fclose(f_rgb);
			}
		}
	}

	else if(sc6_rgb_flg == NASHI && sc_mode==6){
		if ((f_rgb=fopen(fname_rgb,"rb"))==NULL){
			fprintf(stderr,"[%s]パレット情報がありません！。\n",fname_sc6) ;
			return ;
		}
		else {
			fread(rgb_out,1,48,f_rgb) ;
			for(i=0;i<16;i++){
				rgb_r[i]=rgb_out[i*3] ;
				rgb_g[i]=rgb_out[i*3+1] ;
				rgb_b[i]=rgb_out[i*3+2] ;
				pal[i]=rgb_b[i]*0x10000L+rgb_g[i]*0x100L+rgb_r[i];
				_remappalette(i,pal[i]);
			}
			fclose(f_rgb);
		}
		return ;
	}
	else if(sc6_rgb_flg == ARI && sc_mode==6){
		if(hanni==MIDDLE)
			for(i=0;i<3;i++)
				fread_tmp(buf256,256);
		else if(hanni==UPPER)
			for(i=0;i<6;i++)
				fread_tmp(buf256,256);
		for(i=0;i<3200;i++)
			fread_tmp(buf1,1);
		for(i=0;i<4;i++){
			fread_tmp(buf2,2);
			rgb_r[i]=((buf2[0]&mae)>>3);
			rgb_b[i]=((buf2[0]&ushiro)<<1);
			rgb_g[i]=((buf2[1]&ushiro)<<1);
			pal[i]=rgb_b[i]*0x10000L+rgb_g[i]*0x100L+rgb_r[i];
			_remappalette(i,pal[i]);
		}
		for(i=4;i<16;i++){
			rgb_r[i]=0;
			rgb_b[i]=0;
			rgb_g[i]=0;
			pal[i]=rgb_b[i]*0x10000L+rgb_g[i]*0x100L+rgb_r[i];
			_remappalette(i,pal[i]);
		}
		if(shorisyu7 == PUT_RGB){
			for(i=0;i<16;i++){
				rgb_out[i*3]  =rgb_r[i] ;
				rgb_out[i*3+1]=rgb_g[i] ;
				rgb_out[i*3+2]=rgb_b[i] ;
			}
			if ((f_rgb=fopen(fname_rgb,"wb"))==NULL){
				fprintf(stderr,"Can not write [%s]\n",fname_rgb) ;
				return ;
			}
			else{
				fwrite(rgb_out,48,1,f_rgb);
				fclose(f_rgb);
			}
		}
	}

}

void	sc7_width(void)
{
	static unsigned char	buf512[512],buf640[640];
	int	chk1,chk2,chk3;

	for(chk1=0,chk2=0;chk1<512;chk1+=2,chk2++){
		buf512[chk1]=buf256[chk2]/16;
		buf512[chk1+1]=buf256[chk2]%16;
	}
	switch(width){
		case WIDE:
			for(chk1=0,chk3=0;chk1<576;chk1+=9,chk3+=8){
				for(chk2=0;chk2<8;chk2++)
					buf640[chk1+chk2]=buf512[chk3+chk2];
				buf640[chk1+8]=buf640[chk1+7];
			}
			break;
		case FULL:
			for(chk1=0,chk3=0;chk1<640;chk1+=5,chk3+=4){
				for(chk2=0;chk2<4;chk2++)
					buf640[chk1+chk2]=buf512[chk3+chk2];
				buf640[chk1+4]=buf640[chk1+3];
			}
			break;
		default:
			break;
	}
	for(chk1=0,chk2=0;chk1<640;chk1+=2,chk2++)
		buf320[chk2]=buf640[chk1]*16+buf640[chk1+1];
}

void sc8cd(void)
{
	if(_setvideomode(_98RESS16COLOR)==0){
		fprintf(stderr,"setvideomode error!\n");
		exit(-1);
	}
	if(_setvisualpage(0)<0){
		fprintf(stderr,"setvisualpage error!(16)\n");
		return;
	}
	if(_setactivepage(0)<0){
		fprintf(stderr,"setactivepage error!(16)\n");
		return;
	}
	if(_remappalette(0,0x000000L)==-1)	/*黒*/
		error=1;
	if(_remappalette(1,0x0f0000L)==-1)	/*青*/
		error=1;
	if(_remappalette(2,0x00000fL)==-1)	/*赤*/
		error=1;
	if(_remappalette(3,0x0f000fL)==-1)	/*マゼンダ*/
		error=1;
	if(_remappalette(4,0x000f00L)==-1)	/*緑*/
		error=1;
	if(_remappalette(5,0x0f0f00L)==-1)	/*シアン*/
		error=1;
	if(_remappalette(6,0x000f0fL)==-1)	/*黄*/
		error=1;
	if(_remappalette(7,0x0f0f0fL)==-1)	/*白*/
		error=1;
	if(_remappalette(8,0x000000L)==-1)	/*黒*/
		error=1;
	if(_remappalette(9,0x0f0000L)==-1)	/*青*/
		error=1;
	if(_remappalette(10,0x00000fL)==-1)	/*赤*/
		error=1;
	if(_remappalette(11,0x0f000fL)==-1)	/*マゼンダ*/
		error=1;
	if(_remappalette(12,0x000f00L)==-1)	/*緑*/
		error=1;
	if(_remappalette(13,0x0f0f00L)==-1)	/*シアン*/
		error=1;
	if(_remappalette(14,0x000f0fL)==-1)	/*黄*/
		error=1;
	if(_remappalette(15,0x0f0f0fL)==-1)	/*白*/
		error=1;
	if(error==1){
		fprintf(stderr,"remappalette error!\n");
		exit(-1);
	}

#ifdef DEBUG
	fprintf(stderr,"sc8cd in\n");
#endif
	fread_tmp (dum,7);		/* 90.02.05 by πｒ2 */
	if(hanni==MIDDLE)
		for(i=0;i<6;i++)
			fread_tmp(buf256,256);
	else if(hanni==LOWER)
		for(i=0;i<12;i++)
			fread_tmp(buf256,256);

	for(line=0;line<400;line++){
		memset(out_r,0x00,80);
		memset(out_g,0x00,80);
		memset(out_b,0x00,80);
		i=line%4;
		line_2=line%2;
		k=line%100;
		if(	( (hanni!=ALL) && line_2==0 ) ||
			( (hanni==ALL) &&
			(	(k==0) ||
				(k>=1 && k<=17 && line_2!=0) ||
				(k>=18 && k<=34 && line_2==0) ||
				(k>=35 && k<=51 && line_2!=0) ||
				(k>=52 && k<=68 && line_2==0) ||
				(k>=69 && k<=85 && line_2!=0) ||
				(k>=86 && k<=98 && line_2==0)	) )	)
			fread_tmp(buf256,256);
		if(sc_mode == 12 )
			yjk2rgb();
		else	/*sc_mode==8*/
			sc8_width();
		for(j=hidari;j<migi;j++){
			k=(j-hidari)%4;
			l=(j-hidari)/2;
			ysyou=j/8;
			yamari=j%8;
			if(sc_mode == 12){
				redd=(rw[l]>>1)+d_tbl[i][k];
				greend=(gw[l]>>1)+d_tbl[i][k];
				blued=(bw[l]>>1)+d_tbl[i][k];
			}
			else{
/*赤*/				redd=((buf320[l]&filter_r)>>1)+d_tbl[i][k];
/*緑*/				greend=((buf320[l]&filter_g)>>4)+d_tbl[i][k];
/*青*/				blued=(buf320[l]&filter_b)*4+d_tbl[i][k];
			}
			if(redd>=sikii)
				out_r[ysyou]+=filter[yamari];
			if(greend>=sikii)
				out_g[ysyou]+=filter[yamari];
			if(ao_plus==ARI)
				blued++;
			if(blued>=sikii)
				out_b[ysyou]+=filter[yamari];
		}
		vram_set((char far *)out_r,r_seg,offset);
		vram_set((char far *)out_g,g_seg,offset);
		vram_set((char far *)out_b,b_seg,offset);
		offset+=80;
	}
}

void sc8_width(void)
{
	int chk1,chk2,chk3;

	switch(width){
		case WIDE:
			for(chk1=0,chk3=0;chk1<288;chk1+=9,chk3+=8){
				for(chk2=0;chk2<8;chk2++)
					buf320[chk1+chk2]=buf256[chk3+chk2];
				buf320[chk1+8]=buf320[chk1+7];
			}
			break;
		case FULL:
			for(chk1=0,chk3=0;chk1<320;chk1+=5,chk3+=4){
				for(chk2=0;chk2<4;chk2++)
					buf320[chk1+chk2]=buf256[chk3+chk2];
				buf320[chk1+4]=buf320[chk1+3];
			}
			break;
		case STANDARD:
			for(chk1=0;chk1<256;chk1++)
				buf320[chk1]=buf256[chk1];
			break;
		default:
			break;
	}
}


void sc8cg(void)
{
	if(_setvideomode(_98RESS16COLOR)==0){
		fprintf(stderr,"setvideomode error!\n");
		exit(-1);
	}
	if(_setvisualpage(0)<0){
		fprintf(stderr,"setvisualpage error!(16)\n");
		return;
	}
	if(_setactivepage(0)<0){
		fprintf(stderr,"setactivepage error!(16)\n");
		return;
	}
	if(_remappalette(0,0x000000L)==-1)	/*黒*/
		error=1;
	if(_remappalette(1,0x0f0000L)==-1)	/*青*/
		error=1;
	if(_remappalette(2,0x00000fL)==-1)	/*赤*/
		error=1;
	if(_remappalette(3,0x0f000fL)==-1)	/*マゼンダ*/
		error=1;
	if(_remappalette(4,0x000f00L)==-1)	/*緑*/
		error=1;
	if(_remappalette(5,0x0f0f00L)==-1)	/*シアン*/
		error=1;
	if(_remappalette(6,0x000f0fL)==-1)	/*黄*/
		error=1;
	if(_remappalette(7,0x0f0f0fL)==-1)	/*白*/
		error=1;
	if(_remappalette(8,0x000000L)==-1)	/*黒*/
		error=1;
	if(_remappalette(9,0x0f0000L)==-1)	/*青*/
		error=1;
	if(_remappalette(10,0x00000fL)==-1)	/*赤*/
		error=1;
	if(_remappalette(11,0x0f000fL)==-1)	/*マゼンダ*/
		error=1;
	if(_remappalette(12,0x000f00L)==-1)	/*緑*/
		error=1;
	if(_remappalette(13,0x0f0f00L)==-1)	/*シアン*/
		error=1;
	if(_remappalette(14,0x000f0fL)==-1)	/*黄*/
		error=1;
	if(_remappalette(15,0x0f0f0fL)==-1)	/*白*/
		error=1;
	if(error==1){
		fprintf(stderr,"remappalette error!\n");
		exit(-1);
	}

/*	set_pal8();*/
	fread_tmp(dum,7);
	if(hanni==MIDDLE)
		for(i=0;i<6;i++)
			fread_tmp(buf256,256);
	else if(hanni==LOWER)
		for(i=0;i<12;i++)
			fread_tmp(buf256,256);
	memset(gosa_r,0x00,640);
	memset(gosa_g,0x00,640);
	memset(gosa_b,0x00,640);

	for(line=0;line<400;line++){
		memset(out_r,0x00,80);
		memset(out_g,0x00,80);
		memset(out_b,0x00,80);
		line_2=line%2;
		k=line%100;
		if(	( (hanni!=ALL) && line_2==0 ) ||
			( (hanni==ALL) &&
			(	(k==0) ||
				(k>=1 && k<=17 && line_2!=0) ||
				(k>=18 && k<=34 && line_2==0) ||
				(k>=35 && k<=51 && line_2!=0) ||
				(k>=52 && k<=68 && line_2==0) ||
				(k>=69 && k<=85 && line_2!=0) ||
				(k>=86 && k<=98 && line_2==0)	) )	)
			fread_tmp(buf256,256);
		if(sc_mode == 12)
			yjk2rgb();
		else	/*sc_mode==8*/
			sc8_width();
		for(yoko=0;yoko<haba;yoko++){
			l=yoko/2;
			if(sc_mode == 12){
				red[yoko]=hosei[gamma][ rw[l]>>1 ]+gosa_r[yoko];
				green[yoko]=hosei[gamma][ gw[l]>>1]+gosa_g[yoko];
				blue[yoko]=hosei[gamma][ bw[l]>>1]+gosa_b[yoko];
			}
			else{
				red[yoko]=hosei_gr[gamma][(buf320[l]&filter_r)>>2]+gosa_r[yoko];
				green[yoko]=hosei_gr[gamma][(buf320[l]&filter_g)>>5]+gosa_g[yoko];
				blue[yoko]=hosei_b[gamma][(buf320[l]&filter_b)]+gosa_b[yoko];
			}
			gosa_r[yoko]=0;
			gosa_g[yoko]=0;
			gosa_b[yoko]=0;
		}
		for(j=hidari;j<migi;j++){
			yoko=j-hidari;
			ysyou=j/8;
			yamari=j%8;
			if(line==0 && yoko==0){
				red[0]+=8;
				green[0]+=8;
				blue[0]+=8;
			}
/*赤*/
			if(red[yoko]>para[gamma]){
				amari=red[yoko]-para[gamma];
				if(amari>para[gamma])
					amari-=para[gamma];
				out_r[ysyou]+=filter[yamari];
			}
			else
				amari=red[yoko];
			amari2=amari&mask;
			amari=amari>>2;
			if(yoko<(haba-1))
				red[yoko+1]+=amari;
			if(yoko<(haba-2))
				red[yoko+2]+=amari2;
			gosa_r[yoko]+=amari;
			if(yoko<(haba-1))
				gosa_r[yoko+1]+=amari;
			else if(loopshori==ARI)		/*yoko==haba-1*/
				gosa_r[0]+=amari;
			if(yoko>0)
				gosa_r[yoko-1]+=amari;
			else if(loopshori==ARI)			/*yoko==0*/
				gosa_r[(haba-1)]+=amari;
/*緑*/
			if(green[yoko]>para[gamma]){
				amari=green[yoko]-para[gamma];
				if(amari>para[gamma])
					amari-=para[gamma];
				out_g[ysyou]+=filter[yamari];
			}
			else
				amari=green[yoko];
			amari2=amari&mask;
			amari=amari>>2;
			if(yoko<(haba-1))
				green[yoko+1]+=amari;
			if(yoko<(haba-2))
				green[yoko+2]+=amari2;
			gosa_g[yoko]+=amari;
			if(yoko<(haba-1))
				gosa_g[yoko+1]+=amari;
			else if(loopshori==ARI)		/*yoko==haba-1*/
				gosa_g[0]+=amari;
			if(yoko>0)
				gosa_g[yoko-1]+=amari;
			else if(loopshori==ARI)			/*yoko==0*/
				gosa_g[(haba-1)]+=amari;
/*青*/
			if(blue[yoko]>para[gamma]){
				amari=blue[yoko]-para[gamma];
				if(amari>para[gamma])
					amari-=para[gamma];
				out_b[ysyou]+=filter[yamari];
			}
			else
				amari=blue[yoko];
			amari2=amari&mask;
			amari=amari>>2;
			if(yoko<(haba-1))
				blue[yoko+1]+=amari;
			if(yoko<(haba-2))
				blue[yoko+2]+=amari2;
			gosa_b[yoko]+=amari;
			if(yoko<(haba-1))
				gosa_b[yoko+1]+=amari;
			else if(loopshori==ARI)		/*yoko==haba-1*/
				gosa_b[0]+=amari;
			if(yoko>0)
				gosa_b[yoko-1]+=amari;
			else if(loopshori==ARI)			/*yoko==0*/
				gosa_b[(haba-1)]+=amari;
		}
		vram_set((char far *)out_r,r_seg,offset);
		vram_set((char far *)out_g,g_seg,offset);
		vram_set((char far *)out_b,b_seg,offset);
		offset+=80;
	}
}

void vram_set(v_ptr,v_set_seg,v_set_off)
char far *v_ptr;
int v_set_seg,v_set_off;
{
	movedata(FP_SEG(v_ptr),FP_OFF(v_ptr),v_set_seg,v_set_off,80);
}

void yjk2rgb(void)
{
	int loop,loop2,loop3;
	unsigned char filter_h=0xf8;		/*11111000*/
	unsigned char filter_l=0x07;		/*00000111*/
	unsigned char filter_s=0x1f;		/*00011111*/
	unsigned char filter_v=0x03;		/*00000011*/
	unsigned char y1,y2,y3,y4,kl,kh,jl,jh;
	unsigned char k,j;
	unsigned char km_flg=0,jm_flg=0;

	for(loop=0;loop<256;loop+=4){
		y1=(buf256[loop  ]&filter_h)>>3;
		y2=(buf256[loop+1]&filter_h)>>3;
		y3=(buf256[loop+2]&filter_h)>>3;
		y4=(buf256[loop+3]&filter_h)>>3;
		kl=buf256[loop  ]&filter_l;
		kh=buf256[loop+1]&filter_l;
		jl=buf256[loop+2]&filter_l;
		jh=buf256[loop+3]&filter_l;

		if(kh<4)
			k=kl+kh*8;
		else{
			k=32-(kl+kh*8-31);
			km_flg=1;
		}
		if(jh<4)
			j=jl+jh*8;
		else{
			j=32-(jl+jh*8-31);
			jm_flg=1;
		}

		if(jm_flg==0)
			r[loop]=y1+j;
		else if(y1>=j)
			r[loop]=y1-j;
		else
			r[loop]=0;
		if(jm_flg==0)
			r[loop+1]=y2+j;
		else if(y2>=j)
			r[loop+1]=y2-j;
		else
			r[loop+1]=0;
		if(jm_flg==0)
			r[loop+2]=y3+j;
		else if(y3>=j)
			r[loop+2]=y3-j;
		else
			r[loop+2]=0;
		if(jm_flg==0)
			r[loop+3]=y4+j;
		else if(y4>=j)
			r[loop+3]=y4-j;
		else
			r[loop+3]=0;

		if(km_flg==0)
			g[loop]=y1+k;
		else if(y1>=k)
			g[loop]=y1-k;
		else
			g[loop]=0;
		if(km_flg==0)
			g[loop+1]=y2+k;
		else if(y2>=k)
			g[loop+1]=y2-k;
		else
			g[loop+1]=0;
		if(km_flg==0)
			g[loop+2]=y3+k;
		else if(y3>=k)
			g[loop+2]=y3-k;
		else
			g[loop+2]=0;
		if(km_flg==0)
			g[loop+3]=y4+k;
		else if(y4>=k)
			g[loop+3]=y4-k;
		else
			g[loop+3]=0;

		if(jm_flg==1 && km_flg==1)		/*j<0,k<0*/
			b[loop]=5*y1/4+j/2+k/4;
		else if(jm_flg==1 && km_flg==0){	/*j<0,k>0*/
			if((5*y1/4+j/2)>=(k/4))
				b[loop]=5*y1/4+j/2-k/4;
			else
				b[loop]=0;
		}
		else if(jm_flg==0 && km_flg==1){	/*j>0,k<0*/
			if((5*y1/4+k/4)>=(j/2))
				b[loop]=5*y1/4+k/4-j/2;
			else
				b[loop]=0;
		}
		else{					/*j>0,k>0*/
			if((5*y1/4)>=(j/2+k/4))
				b[loop]=5*y1/4-j/2-k/4;
			else
				b[loop]=0;
		}
		if(jm_flg==1 && km_flg==1)		/*j<0,k<0*/
			b[loop+1]=5*y2/4+j/2+k/4;
		else if(jm_flg==1 && km_flg==0){	/*j<0,k>0*/
			if((5*y2/4+j/2)>=(k/4))
				b[loop+1]=5*y2/4+j/2-k/4;
			else
				b[loop+1]=0;
		}
		else if(jm_flg==0 && km_flg==1){	/*j>0,k<0*/
			if((5*y2/4+k/4)>=(j/2))
				b[loop+1]=5*y2/4+k/4-j/2;
			else
				b[loop+1]=0;
		}
		else{					/*j>0,k>0*/
			if((5*y2/4)>=(j/2+k/4))
				b[loop+1]=5*y2/4-j/2-k/4;
			else
				b[loop+1]=0;
		}
		if(jm_flg==1 && km_flg==1)		/*j<0,k<0*/
			b[loop+2]=5*y3/4+j/2+k/4;
		else if(jm_flg==1 && km_flg==0){	/*j<0,k>0*/
			if((5*y3/4+j/2)>=(k/4))
				b[loop+2]=5*y3/4+j/2-k/4;
			else
				b[loop+2]=0;
		}
		else if(jm_flg==0 && km_flg==1){	/*j>0,k<0*/
			if((5*y3/4+k/4)>=(j/2))
				b[loop+2]=5*y3/4+k/4-j/2;
			else
				b[loop+2]=0;
		}
		else{					/*j>0,k>0*/
			if((5*y3/4)>=(j/2+k/4))
				b[loop+2]=5*y3/4-j/2-k/4;
			else
				b[loop+2]=0;
		}
		if(jm_flg==1 && km_flg==1)		/*j<0,k<0*/
			b[loop+3]=5*y4/4+j/2+k/4;
		else if(jm_flg==1 && km_flg==0){	/*j<0,k>0*/
			if((5*y4/4+j/2)>=(k/4))
				b[loop+3]=5*y4/4+j/2-k/4;
			else
				b[loop+3]=0;
		}
		else if(jm_flg==0 && km_flg==1){	/*j>0,k<0*/
			if((5*y4/4+k/4)>=(j/2))
				b[loop+3]=5*y4/4+k/4-j/2;
			else
				b[loop+3]=0;
		}
		else{					/*j>0,k>0*/
			if((5*y4/4)>=(j/2+k/4))
				b[loop+3]=5*y4/4-j/2-k/4;
			else
				b[loop+3]=0;
		}

		km_flg=0;
		jm_flg=0;

		for(loop2=0;loop2<4;loop2++){
			if(r[loop+loop2]>31)
				r[loop+loop2]-=32;
			if(g[loop+loop2]>31)
				g[loop+loop2]-=32;
			if(b[loop+loop2]>31)
				b[loop+loop2]-=32;
		}
	}

	switch(width){
		case WIDE:
			for(loop=0,loop3=0;loop<288;loop+=9,loop3+=8){
				for(loop2=0;loop2<8;loop2++){
					rw[loop+loop2]=r[loop3+loop2];
					gw[loop+loop2]=g[loop3+loop2];
					bw[loop+loop2]=b[loop3+loop2];
				}
				rw[loop+8]=rw[loop+7];
				gw[loop+8]=gw[loop+7];
				bw[loop+8]=bw[loop+7];
			}
			break;
		case FULL:
			for(loop=0,loop3=0;loop<320;loop+=5,loop3+=4){
				for(loop2=0;loop2<4;loop2++){
					rw[loop+loop2]=r[loop3+loop2];
					gw[loop+loop2]=g[loop3+loop2];
					bw[loop+loop2]=b[loop3+loop2];
				}
				rw[loop+4]=rw[loop+3];
				gw[loop+4]=gw[loop+3];
				bw[loop+4]=bw[loop+3];
			}
			break;
		case STANDARD:
			for(loop=0;loop<256;loop++){
				rw[loop]=r[loop];
				gw[loop]=g[loop];
				bw[loop]=b[loop];
			}
			break;
		default:
			break;
	}

}

#ifdef ORIGINAL
/* ファイルの一気読み */
/* fread より read の方が６倍早いの:-) */
/*ver. 2.0 90.02.15*/
#define	LOAD_BYTE	(unsigned)0xf000

void readall ( int fh )
{
	char huge	*p;
	long		file_len;
	unsigned	read_len;

	file_len = filelength (fh);

	if (file_len > 0xfaa6L)
		sc7_rgb_flg = ARI ;
	else
		sc7_rgb_flg = NASHI ;

	if ((infile_p = halloc (file_len,sizeof (char))) == NULL) {
		fprintf (stderr,"メモリーの確保に失敗しました．\n");
		exit (-1);

	}
	p = infile_p;
	while (file_len >= 0L) {
		if (file_len >= LOAD_BYTE)
			read_len = LOAD_BYTE;
		else
			read_len = (unsigned)file_len;
		if (read (fh,p,read_len) == -1) {
			fprintf (stderr,"読み込みに失敗しました．\n");
			exit (-1);
		}
		file_len -= LOAD_BYTE;
		p += LOAD_BYTE;
	}
}
#endif


void fread_tmp ( char *buf, int n )		/* 90.02.05 by πｒ2 */
{
	int	i;

	for (i = 0;i < n;i++)
		*buf++ = *buf_p++;
}


void set_offset(void)
{
	offset=0x0000;
}

void	usage(void)
{
	fprintf(stderr,"MSX2,2+ ｽｸﾘｰﾝ5,6,7,8,12データローダ [%s] Ver.%s by %s\n",PROG_NAME,VERSION,OWNER);
	fprintf(stderr,"%s\n",HOST);
	fprintf(stderr,"USAGE :  SCLD [option(s)] FILENAME (FILENAME ..)\n");
 	fprintf(stderr,"FILENAMEの拡張子（ｽｸﾘｰﾝ5->.SC5, 6->.SC6, 7->.SC7, 8->.SC8, 12->.SCC）は省略可。\n");
	fprintf(stderr,"FILENAMEは複数指定できます。ワイルドカードが使えます。\n");
	fprintf(stderr,"            option について\n\n");
	fprintf(stderr,"-A	(default)入力ファイルの  1 - 212 ライン（全て）を描画する。\n");
	fprintf(stderr,"-U	入力ファイルの  1 - 200 ラインを描画する。\n");
	fprintf(stderr,"-M	入力ファイルの  7 - 206 ラインを描画する。\n");
	fprintf(stderr,"-L	入力ファイルの 13 - 212 ラインを描画する。\n");
	fprintf(stderr,"-S	(default)入力ファイルを横512ドットで描画する。\n");
	fprintf(stderr,"-W	入力ファイルを横576ドットで描画する。\n");
	fprintf(stderr,"-F	入力ファイルを横640ドットで描画する。\n");
	fprintf(stderr,"-D[n]	(default)sc8,sccの８色変換をディザで行う。n は敷居値\n");
	fprintf(stderr,"-G[n]	sc8,sccの８色変換を誤差拡散で行う。nは誤差拡散のパラメータ\n");
	fprintf(stderr,"-K	複数ファイルを描画する際、１枚毎にkey入力待ちする。\n");
	fprintf(stderr,"-B	sc8をディザで描画の際に青を強化する。\n");
	fprintf(stderr,"-R	sc5,6,7からパレット情報ファイルを作成する。\n");
	fprintf(stderr,"-N	描画ファイル名を表\示。\n");
	fprintf(stderr,"-C	ファイルが無い場合のメッセージ表\示をしない。\n");
	fprintf(stderr,"-H,-?	ヘルプ表\示（この画面）。\n");
	fprintf(stderr,"\n");
	fprintf(stderr,"[more]");
	getch();
	fprintf(stderr,"\n\x1b[1A");
	
	fprintf(stderr,"         \n");
	fprintf(stderr,"	敷居値について\n");
	fprintf(stderr,"0<=n<=28,default=14. n が大きくなるほど画面は暗く、小さいと明るくなります。\n");
	fprintf(stderr,"	誤差拡散パラメータについて\n");
	fprintf(stderr,"     n  	左右ループ処理	コントラスト補正\n");
	fprintf(stderr,"　　０			する		しない\n");
	fprintf(stderr,"　　１(default)		する		　する\n");
	fprintf(stderr,"　　２		　　　しない		しない\n");
	fprintf(stderr,"　　３		　　　しない		　する\n");
	fprintf(stderr,"\n");

}