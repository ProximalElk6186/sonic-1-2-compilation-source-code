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

/*========= main ================*/
main(argc, argv)
int argc;
char *argv[];
{
	FILE *fp0,*fp1,*fp2;
	char filename[20];
	unsigned char a;
	int i,j;

/*/////////////// バイナリーデータ編集ツール //////////////*/
/*											1991.4.2. 和田　明士	     */
	if (argc == 3) {
		/*ファイルオープン*/
		strcpy(filename, argv[1]);
		if (strchr(filename, '.') == NULL)
			strcat(filename,".bin");
		fp0 = fopen(filename,"rb");
		fp1=fopen(filename,"rb");
		er_check(fp1,filename);
		
		strcpy(filename, argv[2]);
		if (strchr(filename, '.') == NULL)
			strcat(filename,".bin");
		fp2 = fopen(filename,"wb");
		er_check(fp2,filename);
		
		/*-------------------*/
		
		/* 200H 空読み */
		for ( i=0;i<=0x1ff;i++) a=fgetc(fp0);
		/* 400H 空読み */
		for ( i=0;i<=0x3ff;i++) a=fgetc(fp1);
		/* 編集 */
		for (i=0;i<=15;i++) {			/* 16 words */
			/* READ 16 words */
			for (j=0;j<=31;j++) {
				a=fgetc(fp0);
				fputc(a,fp2);
			}
			for (j=0;j<=31;j++) {
				a=fgetc(fp1);
				fputc(a,fp2);
			}
		}
	
		/* e00H 空読み */
		for ( i=0;i<=0xdff;i++) {
			a=fgetc(fp0);
			a=fgetc(fp1);
		}
		/* 編集 */
		for (i=0;i<=15;i++) {			/* 16 words */
			/* READ 16 words */
			for (j=0;j<=31;j++) {
				a=fgetc(fp0);
				fputc(a,fp2);
			}
			for (j=0;j<=31;j++) {
				a=fgetc(fp1);
				fputc(a,fp2);
			}
		}
		
		fclose(fp2);
		fclose(fp1);
		fclose(fp0);
	}
	else printf("パラメータが違います\n");
}
