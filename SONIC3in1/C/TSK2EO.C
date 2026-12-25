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
			printf("【ファイル切り分け屋】\n");
			printf("入力されたファイルをEVENとODDに切り分けます\n");
			printf("usage:\n");
			printf("	TSK2EO [filename]\n");
			printf("\n");
			break;
		/* エラーメッセージ */
		case	1:
			printf("残念ながらあなたの９８では使用できません\n");
			printf("\n");
			break;
		case	2:
			printf("おーっと、mouse.com を起動してくれたまえ\n");
			printf("\n");
			break;
		case	3:
			printf("ファイルが見つかりません\n");
			printf("\n");
			break;
		case	4:
			printf("大きすぎるみたい\n");
			printf("\n");
			break;
		default:
			printf("なんか知らんがエラーが出たでー\n");
			printf("\n");
			break;
		}
}

void load_save(unsigned char *tsk_file)
{

	int	even_one,odd_one;
	int	c;
	FILE	*even_fp,*odd_fp,*tsk_fp;	/* 書き出しファイルポインタ */

	/* ファイルのオープン */
	if ((tsk_fp = fopen(tsk_file,"rb")) == NULL) {
		usage(3);	/* ファイルが空なら返る */
		exit(0);
	}
	
	first_name = argv[1]

	if ((even_fp = fopen(first_name".eve","wb")) == NULL) {
		usage(5);
		exit(0);
		}
	if ((odd_fp = fopen(first_name".odd","wb")) == NULL) {
		usage(5);
		exit(0);
		}

	while ((even_one = fgetc(tsk_fp)) != EOF)
	{
		odd_one = fgetc(tsk_fp);
		fputc(even_one,even_fp);
		fputc(odd_one,odd_fp);
	}

	fclose(tsk_fp);
	fclose(even_fp);
	fclose(odd_fp);

}

/* メインプログラム */
void main(int argc,unsigned char *argv[])
{
	if (argc != 2) {
		usage(0);
		exit(0);
	}

	load_save(argv[1]);

}
