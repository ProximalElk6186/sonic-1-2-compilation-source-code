/*									*/
/*		エラー検出ユーティリティ				*/
/*		「ＦＥＲＲ．ＥＸＥ」　Ｖｅｒ　０．０１			*/
/*					１９９３年６月２１日		*/
/*					ｙ．ｎｏｍｕｒａ		*/
/*									*/

/* 変更履歴								*/
/*		93/06/21	基本システム完成			*/

/* include file */

#include	<stddef.h>
#include	<stdio.h>
#include	<string.h>

/* define */
#define		CHECK_STR	"No Fatal error(s)"

/* 使用法 */
void usage(void)
{

	printf("エラー検出ユーティリティ\n");
	printf("「ＦＥＲＲ．ＥＸＥ」 Ｖｅｒ　０．０１\n");
	printf("使用法：\n");
	printf("\tFERR filename\n");
	printf("\tfilename 中に \"No Fatal error(s)\" があるかどうかをチェックします\n");
	printf("\tあった場合 ERRORLEVEL に０、無かった場合 １をセットします\n");

}

/* メインプログラム */
void main(int argc,unsigned char *argv[])
{

	FILE		*input_fp;
	unsigned char	buffer[512];
	int		flag;

	/* 入力無し */
	if (argc != 2) {
		usage();
		exit(0);
	}

	/* オプション */
	if ((*argv[1] == '-') || (*argv[1] == '/')) {
		usage();
		exit(0);
	}

	if ((input_fp = fopen(argv[1],"r")) == NULL) {
		printf("ファイル %s がオープンできません\n",argv[1]);
		exit(1);
	}

	/* ファイルエンドまでループ */
	flag = 1;
	while ((fgets(buffer,256,input_fp)) != NULL) {

		printf("%s",buffer);
		if (strstr(buffer,CHECK_STR) != NULL) {
			flag = 0;
		}
	}

	fclose(input_fp);

	exit(flag);

}
