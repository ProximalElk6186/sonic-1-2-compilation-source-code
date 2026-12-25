/*	DREN.C version1.00α
	SEGA DigitizerⅢ's character RENamer
	Quick-C version2.0 programed by T.Ohkubo. (C) SIMS Jan.1993
*/

#include	<stdio.h>

#define		TEMPFILE	"temp$$$.$$$"

void	make_listfile(char *file_name);
void	change_name(char *file_name);
void	help_disp();
void	list_up(char *file_name);

unsigned char	header[0x100];
unsigned char	ptn_info[0x10/2];
unsigned char	directory[0x10];

void	main(int argc,char *argv[])
{
int 		count=1,mode=0;
unsigned int	patterns,loop;
char		*ptr;

	FILE			*ff,*fg;

	printf("DREN.EXE version 1.00α by T.OhKUBO. SIMS 1993\n\n");
	ptr=argv[1];
	switch(*ptr) {
		case '-':
		case '/':
			*ptr++;
			switch(*ptr) {
				case 'f':
				case 'F':
					count++;
					mode=1;		/*make listfile*/
					break;
				case 'c':
				case 'C':
					count++;
					mode=2;		/*change name*/
					break;
				default:
					mode=-1;	/*option error*/
					help_disp();
					break;
			}
			break;
		case NULL:
			mode=-1;	/*no option or filename*/
			help_disp();
			break;
	}

	if (argv[count] == NULL) printf("ファイル名を指定してください。\n");

	while(argv[count] != NULL) {

		switch(mode) {
			case 0:
				list_up(argv[count]);
				break;
			case 1:
				make_listfile(argv[count]);
				break;
			case 2:
				change_name(argv[count]);
				break;
			default:
				exit(0);
		}
	count++;
	}
}


/* サブルーチン */


/* リストアップ */
void	list_up(char *file_name)
{
	FILE	*fp;
	unsigned int	patterns,loop;
	int i;

	if ( (fp=fopen(file_name,"rb")) != NULL) {

		fread(&header[0],sizeof(header[0]),0x0100,fp);

		if ((header[2]!=0x01) || (header[3]!=0x00)) {
			printf("%sはDIGITIZERⅢのファイルではありません。\n",file_name);
		} else {
			printf("ファイル %s に",file_name);
			patterns=header[6]*256+header[7];
			printf("登録されているパターン数は %4d 個です。\n",patterns);

			for(loop=1;loop<=patterns;loop++) {
				fread(&ptn_info[0],sizeof(ptn_info[0]),0x10,fp);
				for(i=0;i<=15;i++) directory[i]=0x20;
				fread(&directory[0],sizeof(directory[0]),0x10,fp);

				printf("%4d : %s\n",loop,directory);

				fseek(fp,(long)(ptn_info[2]*256+ptn_info[3]-32),SEEK_CUR);
				fseek(fp,(long)2*(ptn_info[8]*256+ptn_info[9])*(ptn_info[10]*256+ptn_info[11]),SEEK_CUR);
			}
		}

	} else 	printf("DIGITIZERⅢファイル %s がアクセスできません。\n",file_name);

	fclose(fp);
}

/* リストファイルの作成 */

void	make_listfile(char *file_name)
{
	FILE	*fp,*fx;
	unsigned int	patterns,loop;
	char	f_name[12+1],*period;
	int i;

	if ( (fp=fopen(file_name,"rb")) != NULL) {

		strcpy(f_name,file_name);
		if ( (strchr(f_name,'.')) !=NULL){
			strcpy(strchr(f_name,'.'),".PNL");

		} else {
			strcat(f_name,".PNL");
		}

		if ( (fx=fopen(f_name,"w")) != NULL) {
			printf("パターンリストファイル %s を作成します。\n",f_name);

			fread(&header[0],sizeof(header[0]),0x0100,fp);

			if ((header[2]!=0x01) || (header[3]!=0x00)) {
				printf("%sはDIGITIZERⅢのファイルではありません。\n",file_name);
			} else {
				fprintf(fx,"%s\n",file_name);
				patterns=header[6]*256+header[7];
				fprintf(fx,"%4d\n",patterns);

				for(loop=1;loop<=patterns;loop++) {
					fread(&ptn_info[0],sizeof(ptn_info[0]),0x10,fp);
					for(i=0;i<=15;i++) directory[i]=0x20;
					fread(&directory[0],sizeof(directory[0]),0x10,fp);

					fprintf(fx,"%s\n",directory);

					fseek(fp,(long)(ptn_info[2]*256+ptn_info[3]-32),SEEK_CUR);
					fseek(fp,(long)2*(ptn_info[8]*256+ptn_info[9])*(ptn_info[10]*256+ptn_info[11]),SEEK_CUR);
				}
			}
		} else printf("ファイルが書き込めません。\n");

	} else 	printf("DIGITIZERⅢファイル %s がアクセスできません。\n",file_name);

	fcloseall();
}

/* パターンネームチェンジ */

void	change_name(char *file_name)
{
	FILE	*fp,*fx,*fi;
	int	pats,i;
	unsigned int	patterns,loop;
	char	f_name[12+1],value[4+1],*period;

	if ( (fx=fopen(file_name,"r")) != NULL) {
		fscanf(fx,"%s\n",f_name);

		if ( (fp=fopen(f_name,"rb")) != NULL) {

			if ( (fi=fopen(TEMPFILE,"wb")) != NULL ) {

			fscanf(fx,"%s\n",value);
			pats=atoi(value);

			fread(&header[0],sizeof(header[0]),0x0100,fp);
			fwrite(&header[0],sizeof(header[0]),0x0100,fi);

			if ((header[2]!=0x01) || (header[3]!=0x00)) {
				printf("%sはDIGITIZERⅢのファイルではありません。\n",file_name);
			} else {
				printf("%s\n",f_name);
				patterns=header[6]*256+header[7];

				if ((unsigned)pats != patterns) {
					printf("%s と %sのパターン数が違います！\n",f_name,file_name);
				} else { 
					printf("%4dパターンの名前を書き換えます。\n",patterns);

					for(loop=1;loop<=patterns;loop++) {
						fread(&ptn_info[0],sizeof(ptn_info[0]),0x10,fp);
						fwrite(&ptn_info[0],sizeof(ptn_info[0]),0x10,fi);
						for(i=0;i<=15;i++) directory[i]=0x20;
						fread(&directory[0],sizeof(directory[0]),0x10,fp);
						printf("%4d : %s ->",loop,directory);
						for(i=0;i<=15;i++) directory[i]=0x20;
						fscanf(fx,"%s",directory);
						for(i=0;i<=15;i++) {
							if (directory[i]==0) directory[i]=0x20;
						}
						fwrite(&directory[0],sizeof(directory[0]),0x10,fi);
						printf(" %s\n",directory);
						for(i=1;i<=(long)(ptn_info[2]*256+ptn_info[3]-32);i++) fputc(fgetc(fp),fi);
						for(i=1;i<=(long)2*(ptn_info[8]*256+ptn_info[9])*(ptn_info[10]*256+ptn_info[11]);i++) fputc(fgetc(fp),fi);
					}
				}
			}

			} else printf("テンポラリファイルが作れません。\n");

		} else printf("DIGITIZERⅢファイル %s がアクセスできません。\n",f_name);

	} else 	printf("パターン名リストファイル %s がアクセスできません。\n",file_name);

	fcloseall();
	remove(f_name);
	rename(TEMPFILE,f_name);

}


void	help_disp()
{
		printf("使用法：\n");
		printf("ＤＩＧＩＴＩＺＥＲⅢのデータから\n");
		printf("DREN DIG3file [DIG3file ...]\n");
		printf("     ...パターン名をリストアップします。\n");
		printf("DREN -F DIG3file [DIG3file ...]\n");
		printf("     ...パターン名リストファイル(*.PNL)を生成します。\n");
		printf("DREN -C LISTfile [LISTfile ...]\n");
		printf("     ...パターン名リストファイル(*.PNL)に従ってパターン名を書き換えます。\n");
		printf("DREN -H\n");
		printf("     ...ヘルプ表示をします。\n");
		printf("\n例：\n");
		printf("dren WALK_F1.DS\n");
		printf("dren -f BG_A.DF BG_B.DF PLAYER.DS\n");
		printf("dren -c BG_A.PNL BG_B.PNL PLAYER.PNL\n");
		printf("\n注意：拡張子は省略できません。\n");

}
