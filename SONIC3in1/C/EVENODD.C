/*									*/
/*		EVENODD.C version1.20					*/
/*									*/
/*		Quick-C version2.0 programed by MOOMISO. 1993.Dec.	*/
/*									*/
/*									*/

#include	<stdio.h>
#define		EVENODD_VER	"Ver 1.20 [1993/12/24]"

static unsigned char	buffer[4096],buf_even[2048],buf_odd[2048];

void help(int help_number)
{
	switch(help_number){
	case 0:
		printf("EvenOdd %s by ムーミソ\n",EVENODD_VER);
		printf("バイナリーファイルをｅｖｅｎとｏｄｄに分けます。\n");
		printf("同時にチェックサムを算出します。\n\n");
		printf("［漢字ＦＯＮＴ　コンバーター　Ｖｅｒ１．０］\n");
		break(0);
	case 1:
		exit(-1);
	}
}


void	set_filename(unsigned char *fname,unsigned char *ext)
{
char	*ptr1;

	ptr1=strrchr(fname,'.');

	if (ptr1==NULL) {
		strcat(fname,ext);
	} else {
		if (*(ptr1+1)!='\\') strcpy(ptr1,ext);
	}
	fname=strupr(fname);
}

void	main(int argc,char *argv[])
{

FILE	*fp1,*fp2,*fp3;
int	t,loop,rlen;
unsigned char	fname1[32],fname2[32];
unsigned int	chksum_even,chksum_odd,chksum_all;
unsigned int	save_flag,md_flag,md_save_flag;
unsigned char	*ptr;

	help(0);

	save_flag=1;
	md_flag=0;
	md_save_flag=0;

	for(loop=1;loop<argc;loop++) {

		ptr=argv[loop];
		strupr(ptr);

		if ( (*ptr=='-') || (*ptr=='/') ) {

			while(*ptr!=NULL) {
				ptr++;
				switch(*ptr) {
					case 'C':
					case 'c':
						save_flag=0;
						printf("分解したファイルのセーブは行ないません\n");
					break;
					case 'M':
					case 'm':
						md_flag=1;
						md_save_flag=0;
						printf("メガドライブ用のＩＤチェックサムを算出します\n");
					break;
					case 'W':
					case 'w':
						md_flag=1;
						md_save_flag=1;
						printf("メガドライブ用のＩＤチェックサムを書き込みます\n");
					break;

					case 'H':
					case 'h':
					case '?':
						printf("使い方：EVENODD [/スイッチ] [ファイル名]\n");
						printf("        /H ヘルプ表示\n");
						printf("        /C チェックサム計算と表示のみ\n");
						printf("        /M メガドライブ専用チェックサムの表示\n");
						printf("        /W メガドライブ専用チェックサムの書き込み\n");
						printf("使用例：evenodd /cm game.com\n");
						exit(0);
					break;
				}
			}



		} else {

			if ( (fp1=fopen(ptr,"rb"))==NULL) {
				printf("ばか。%sがないじゃない。もう！\n",argv[loop]);
				exit(0);
			} else {
				strcpy(fname1,argv[loop]);
				strcpy(fname2,argv[loop]);
				set_filename(fname1,".EVE");
				set_filename(fname2,".ODD");
				printf("バイナリーファイル%sを、%sと%sに分解します。\n",argv[loop],fname1,fname2);
			}

			if (save_flag!=0) {
				fp2=fopen(fname1,"wb");
				fp3=fopen(fname2,"wb");
			}

			chksum_even=0;
			chksum_odd=0;
			chksum_all=0;

			while( (rlen=fread(&buffer[0],sizeof(buffer[0]),4096,fp1))!=0 ) {
				for(t=0;t<=((rlen/2)-1);t++) {
					buf_even[t]=buffer[t*2];
					buf_odd[t]=buffer[t*2+1];
					chksum_even+=(unsigned int)buffer[t*2];
					chksum_odd+=(unsigned int)buffer[t*2+1];
					chksum_all+=(unsigned int)(buffer[t*2])+(unsigned int)(buffer[t*2+1]);
				}
				if (save_flag!=0) {
					fwrite(&buf_even[0],sizeof(buf_even[0]),rlen/2,fp2);
					fwrite(&buf_odd[0],sizeof(buf_odd[0]),rlen/2,fp3);
				}
			}
			printf("分解前　：%sのチェックサムは%4X\n",argv[loop],chksum_all);
			printf("ｅｖｅｎ：%sのチェックサムは%4X\n",fname1,chksum_even);
			printf("ｏｄｄ　：%sのチェックサムは%4Xでした。\n",fname2,chksum_odd);
			fcloseall();

			if (md_flag!=0) {
				printf("メガドライブ用のＩＤチェックサムを算出します\n");
				fp1=fopen(ptr,"rb");
				rlen=fread(&buffer[0],sizeof(buffer[0]),0x0200,fp1);
				chksum_all=0;
				while( (rlen=fread(&buffer[0],sizeof(buffer[0]),4096,fp1))!=0 ) {
					for(t=0;t<=((rlen/2)-1);t++) {
						chksum_all+=(unsigned int)(buffer[t*2]*256)+(unsigned int)(buffer[t*2+1]);
					}
				}
				fcloseall();
				printf("メガドライブ用のＩＤチェックサムは%4Xでした。\n",chksum_all);
				if (md_save_flag!=0) {
					printf("ＩＤエリアに書き込みます\n");
					fp1=fopen(ptr,"r+b");
					fseek(fp1,0x0000018EL,SEEK_SET);
					chksum_even=chksum_all & 0x00FF;
					chksum_odd=(chksum_all & 0xFF00) >> 8;
					fputc(chksum_odd,fp1);
					fputc(chksum_even,fp1);
					fcloseall();
				}
			}
		}
	}
}
