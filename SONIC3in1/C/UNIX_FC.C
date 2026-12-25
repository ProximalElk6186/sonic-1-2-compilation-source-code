/* 分割　S,Koyama 		*/

#include <STDIO.H>

#define	NAMEMAX	8
		char	first_name[NAMEMAX];

/* 使用法 */
void usage(int err_no)
{
	switch(err_no)
		{
		case	0:
			printf("ＵＮＩＸの改行コードをＰＣ－９８の改行コードに変換\n\n");
			printf("                              1995/3/22 KOUYOU \n");
			printf("ＵＮＩＸ（その他）の改行コード 0AH/0DH\n");
			printf("ＰＣ－９８の改行コード         0D0AH\n");
			printf("usage:\n");
			printf("	UNIX [filename]\n\n");
			printf("	※拡張子は有り。\n\n");
			printf("\n\n");
			exit(0);

		/* エラーメッセージ */
		case	1:
			printf("ファイルが見つかりません！\n\n");
			exit(0);

		case	2:
			printf("ファイルを開けません！\n\n");
			exit(0);

		}
}

void load(unsigned char *file_name)
{

int	c0,c1;

	FILE	*input_fp;	/*読み込み用ファイルポインタ */

	if ((input_fp = fopen(file_name,"rb")) == NULL)
		usage(1);	/* ファイルが無い */

	c0=0x00;

	while((c1 = getc(input_fp)) != EOF){
	if (c0 != 0x00 ) {
		if (c0 == 0x0a || c0 == 0x0d ) {
			if ( c0 == 0x0d ) {
				if (c1 == 0x0a ) {
					putchar('\n');
					c1=0x00;
				} else {
					putchar('\n');
				}
			} else {
				putchar('\n');
			}

		} else {
			putchar(c0);
		}
	}
	c0=c1;
	}
	fclose(input_fp);
}

/* メインプログラム */
void main(int argc,unsigned char *argv[])
{
	if (argc != 2)
		usage(0);
	load(argv[1]);
}
