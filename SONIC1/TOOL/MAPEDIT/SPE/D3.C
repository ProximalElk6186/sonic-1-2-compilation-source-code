#include <stdio.h>
#include <string.h>

/*---- ファイルが開けないときのエラーメッセージ ---*/
void er_check(fpq,n)
FILE *fpq;
char n[20];
{
	if (fpq==NULL) {
		printf("%sファイルがオープンできません\n",n);
		fcloseall();
		exit(1);
	}
}

/*---- データの編集 ----*/
void d_edit(f0,f1,f2,f3,f4)
FILE *f0,*f1,*f2,*f3,*f4;
{
int i,j;
unsigned char a;
	for (i=0;i<=15;i++) {			/* 16 words */
		/* READ 16 words */
		for (j=0;j<=31;j++) {
			a=fgetc(f0);
			if ( (j%2) != 0 ) fputc(a,f4);
		}
		for (j=0;j<=31;j++) {
			a=fgetc(f1);
			if ( (j%2) != 0 ) fputc(a,f4);
		}
		for (j=0;j<=31;j++) {
			a=fgetc(f2);
			if ( (j%2) != 0 ) fputc(a,f4);
		}
		for (j=0;j<=31;j++) {
			a=fgetc(f3);
			if ( (j%2) != 0 ) fputc(a,f4);
		}
	}
}

/*========= main ================*/
main(argc, argv)
int argc;
char *argv[];
{
	FILE *fp0,*fp1,*fp2,*fp3,*fp4;
	char filename[20];
	int i,j,k;
	unsigned char a;

/*/////////////// バイナリーデータ編集ツール //////////////*/
/*											1991.4.2. 和田　明士	     */
	if (argc == 3) {
		/*ファイルオープン*/
		strcpy(filename, argv[1]);
		if (strchr(filename, '.') == NULL)
			strcat(filename,".bin");
		fp0 = fopen(filename,"rb");
		fp1 = fopen(filename,"rb");
		fp2 = fopen(filename,"rb");
		fp3 = fopen(filename,"rb");
		er_check(fp1,filename);
		
		strcpy(filename, argv[2]);
		if (strchr(filename, '.') == NULL)
			strcat(filename,".bin");
		fp4 = fopen(filename,"wb");
		er_check(fp2,filename);
		
		/*-------------------*/
		
		/* 200H 空読み */
		for ( i=0;i<=0x1ff;i++ ) a=fgetc(fp0);
		/* 400H 空読み */
		for ( i=0;i<=0x3ff;i++ ) a=fgetc(fp1);
		/* 600H 空読み */
		for ( i=0;i<=0x5ff;i++ ) a=fgetc(fp2);
		/* 800H 空読み */
		for ( i=0;i<=0x7ff;i++ ) a=fgetc(fp3);
		
		
		for ( k=0;k<=3;k++) {
			/* 編集 ?200-?400H */
			d_edit(fp0,fp1,fp2,fp3,fp4);
			
			/* e00H 空読み */
			for ( i=0;i<=0xdff;i++) {
				a=fgetc(fp0);
				a=fgetc(fp1);
				a=fgetc(fp2);
				a=fgetc(fp3);
			}
			
		}
		
		fclose(fp4);
		fclose(fp3);
		fclose(fp2);
		fclose(fp1);
		fclose(fp0);
	}
	else printf("パラメータが違います\n");
}
