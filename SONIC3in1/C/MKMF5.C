/*									*/
/*		ＭＡＫＥＦＩＬＥを作っちゃうよツール			*/
/*		でもメガドライブだけだよ				*/
/*		「ＭＫＭＦ５．ＥＸＥ」	ＶＥＲ　１．００		*/
/*					１９９３年８月５日		*/
/*					ｙ．ｎｏｍｕｒａ		*/
/*									*/

/* 変更履歴								*/
/* %?	yy/mm/dd	comment						*/

/* include file */

#include	<stddef.h>
#include	<stdio.h>
#include	<string.h>
#include	<malloc.h>
#include	<io.h>

/* define */
#define		SRC_MAX		256
#define		CR		13
#define		LF		10
#define		CMD_MAX		16

#define		MAKEFILE	"MAKEFILE"
#define		COMMENT		'*'

#define		SHELLCMD	".SHELLCMD : echo echo/ del copy cd\n"
#define		crlf_out()	fputc('\n',output_fp)

/* 変数 */
int		proc_flag;			/* 処理フラグ		*/
int		srcfilenum;			/* ソースファイル数	*/
unsigned char	srcfname[SRC_MAX][64];		/* ソースファイル名	*/
unsigned char	targetfname[64];		/* ターゲットファイル名	*/
unsigned char	linkoption[64];			/* リンカオプション	*/

unsigned char	afterlink_cmd[CMD_MAX][64];	/* リンク後コマンド	*/
int		afterlinknum;			/* リンク後コマンド数*/

FILE		*input_fp;
FILE		*output_fp;
unsigned char	config_filename[256];
unsigned char	make_filename[256];

unsigned char	temp_path[256];			/* 環境変数TEMP		*/

/* program */

/* 使用法 */
void usage(void)
{

	printf("\tＭＡＫＥＦＩＬＥを作っちゃうよツール\n");
	printf("\tでもメガドライブだけだよ\n");
	printf("\t「ＭＫＭＦ５．ＥＸＥ」	ＶＥＲ　１．００\n\n");
	printf("使い方：\n");
	printf("\tMKMF5 定義ファイル名 [メークファイル名]\n");
	printf("\t定義ファイルに記述されたデータを元に、\n");
	printf("\tメークファイルを生成します。\n");
	printf("\tメークファイル名の入力が無い場合、\n");
	printf("\t「MAKEFILE」という名のファイルを生成します。\n");
	printf("\t定義ファイルの記述方法は、ドキュメントを参照して頂戴。\n");

}

/* 改行を削除する */
void del_crlf(unsigned char *buffer)
{

	if (*buffer == NULL) {
		return;
	}

	while (*buffer != NULL) {
		*buffer++;
	}

	*buffer--;
	if (*buffer == '\n') {
		*buffer = NULL;
	}

}

/* ソースファイル名取得 */
void srcfile_get(unsigned char *buffer)
{

	/* 入力終わり */
	if (*buffer == '\n') {
		proc_flag++;
		return;
	}

	strcpy(srcfname[srcfilenum],buffer);
	del_crlf(srcfname[srcfilenum]);
	srcfilenum++;

}

/* ターゲットファイル名取得 */
void targetfile_get(unsigned char *buffer)
{

	/* 入力終わり */
	if (*buffer == '\n') {
		proc_flag++;
		return;
	}

	strcpy(targetfname,buffer);
	del_crlf(targetfname);

}

/* リンカオプション取得 */
void linkoption_get(unsigned char *buffer)
{

	/* 入力終わり */
	if (*buffer == '\n') {
		proc_flag++;
		return;
	}

	strcpy(linkoption,buffer);
	del_crlf(linkoption);

}

/* リンク後実行コマンド取得 */
void afterlinkcmd_get(unsigned char *buffer)
{

	/* 入力終わり */
	if (*buffer == '\n') {
		proc_flag++;
		return;
	}

	strcpy(afterlink_cmd[afterlinknum],buffer);
	del_crlf(afterlink_cmd[afterlinknum]);
	afterlinknum++;

}

/* マクロセット */
void macro_set(void)
{

	int		i;

	/* シェルコマンド */
	fprintf(output_fp,SHELLCMD);

	/* オブジェクトファイル */
	fprintf(output_fp,"OBJS\t=\t\\\n");
	for (i=0;i<srcfilenum;i++) {
		fprintf(output_fp,"\t\tobj\\%s.obj\\\n",srcfname[i]);
	}
	crlf_out();

}

/* リンクコマンドセット */
void lnk_command_set(void)
{

	int		i;

	/* 依存関係出力 */

	fprintf(output_fp,"tsk\\%s.com : $(OBJS)\n",targetfname);

	fprintf(output_fp,"\t@echo/\n");
	fprintf(output_fp,"\t@echo %s.COM をリンク中です\n",targetfname);

	/* リンクコマンド出力 */

	/* オブジェクトファイル */
	fprintf(output_fp,"\t@echo .\\obj\\%s>%slnk.tmp\n",srcfname[0],temp_path);
	fprintf(output_fp,"\t@echo _>>%slnk.tmp\n",temp_path);
	for (i=1;i<srcfilenum;i++) {
		fprintf(output_fp,"\t@echo .\\obj\\%s>>%slnk.tmp\n",srcfname[i],temp_path);
		fprintf(output_fp,"\t@echo _>>%slnk.tmp\n",temp_path);
	}
	/* ターゲットフィル */
	fprintf(output_fp,"\t@echo _>>%slnk.tmp\n",temp_path);
	fprintf(output_fp,"\t@echo .\\tsk\\%s.com>>%slnk.tmp\n",targetfname,temp_path);
	fprintf(output_fp,"\t@echo _>>%slnk.tmp\n",temp_path);
	fprintf(output_fp,"\t@echo SX>>%slnk.tmp\n",temp_path);
	fprintf(output_fp,"\t@echo/ >>%slnk.tmp\n",temp_path);
	fprintf(output_fp,"\t@echo A:>>%slnk.tmp\n",temp_path);
	/* リンク実行 */
	fprintf(output_fp,"\t@l68k %slnk.tmp\n",temp_path);
	fprintf(output_fp,"\t@del %slnk.tmp\n",temp_path);

	/* リンク後実行コマンドセット */
	for (i=0;i<afterlinknum;i++) {
		fprintf(output_fp,"\t@%s\n",afterlink_cmd[i]);
	}

	fprintf(output_fp,"\t@echo 終了しました\n");

	crlf_out();

}

void include_set_sub(unsigned char *buffer)
{

	unsigned char	*chk_ptr;
	unsigned char	*inc_fname;
	FILE		*inc_fp;
	int		i;

	if ((inc_fname = (unsigned char *)malloc(256)) == NULL) {
		printf("メモリが確保できませんでした\n");
		exit(-1);
	}

	chk_ptr = buffer;

	/* "INCLUDE"の分スキップ */
	chk_ptr+=7;

	/* スペース、タブのスキップ */
	while ((*chk_ptr == ' ') || (*chk_ptr == '\t')) {
		chk_ptr++;
	}

	/* もうデータがない？ */
	if (*chk_ptr == '\n') {
		free(inc_fname);
		return;
	}

	/* インクルードファイル名取得 */
	i = 0;
	while ((*chk_ptr != ' ') &&
	       (*chk_ptr != '\t') &&
	       (*chk_ptr != '\n')) {
		inc_fname[i++] = *chk_ptr++;
	}
	inc_fname[i] = '\0';

	/* ファイル存在チェック */
	if ((inc_fp = fopen(inc_fname,"r")) == NULL) {
		printf("ソース中のINCLUDEのファイル[%s]が見あたりません\n",inc_fname);
		free(inc_fname);
		return;
	}
	fclose(inc_fp);

	fprintf(output_fp,"\t\t%s \\\n",inc_fname);

	free(inc_fname);

}

/* インクルードファイルの依存情報セット */
void include_set(unsigned char *buffer)
{

	FILE		*read_fp;
	unsigned char	*chk_ptr;
	unsigned char	*filename,*read_buffer;

	if ((filename = (unsigned char *)malloc(256)) == NULL) {
		printf("メモリが確保できませんでした\n");
		exit(-1);
	}
	if ((read_buffer = (unsigned char *)malloc(1024)) == NULL) {
		printf("メモリが確保できませんでした\n");
		exit(-1);
	}

	/* ソースファイルオープン */
	strcpy(filename,buffer);
	strcat(filename,".ASM");
	if ((read_fp = fopen(filename,"r")) == NULL) {
		printf("ソースファイル[%s]が有りません\n",filename);
		printf("定義ファイルを確認して再度実行して下さい\n");
		free(filename);
		free(read_buffer);
		return;
	}

	printf("ソースファイル[%s]をチェック中．．．\n",filename);

	while ((fgets(read_buffer,500,read_fp)) != NULL) {

		/* 行頭のスペース及びタブのスキップ */
		chk_ptr = read_buffer;
		while ((*chk_ptr == ' ') || (*chk_ptr == '\t')) {
			chk_ptr++;
		}
		/* 行頭がコメントで無い場合 */
		if ((*chk_ptr != '*') && (*chk_ptr != ';')) {

		/* INCLUDE の記述を検索 */
		if ((chk_ptr = strstr(read_buffer,"INCLUDE")) != NULL) {
			include_set_sub(chk_ptr);
		}
		else if ((chk_ptr = strstr(read_buffer,"include")) != NULL) {
			include_set_sub(chk_ptr);
		}

	}

	}

	/* ソースファイルクローズ */
	fclose(read_fp);

	free(filename);
	free(read_buffer);

}

/* アセンブルコマンドセット */
void asm_command_set(void)
{

	int		i;

	for (i=0;i<srcfilenum;i++) {

		fprintf(output_fp,"obj\\%s.obj : %s.asm \\\n",srcfname[i],srcfname[i]);
		include_set(srcfname[i]);
		crlf_out();
		fprintf(output_fp,"\t@echo/\n");
		fprintf(output_fp,"\t@echo $(*F).ASM をアセンブル中です\n");
		fprintf(output_fp,"\t@x68k $(*F) %s$(*F) -ed\n",temp_path);
		fprintf(output_fp,"\t@copy %s$(*F).obj obj\\$(*F).obj>nul\n",temp_path);
		fprintf(output_fp,"\t@del %s$(*F).obj>nul\n",temp_path);
		fprintf(output_fp,"\t@del %s$(*F).lst>nul\n",temp_path);
		fprintf(output_fp,"\t@echo 終了しました\n");
		crlf_out();

	}

}

/* テンポラリパス取得 */
void temp_name_set(unsigned char * envp[])
{

	unsigned char	*ptr;
	int		i,j;

	i = 0;
	/* 環境文字列変数のある限りループ */
	while(envp[i] != NULL) {

		/* "TEMP"を検索 */
		if (strnicmp("TEMP",envp[i],4) == 0) {

			ptr = envp[i];

			/* ”＝”を検索 	*/
			while (*ptr++ != '=');

			/* ”　”をスキップ	*/
			while (*ptr++ == ' ');
			ptr--;
			strcpy(temp_path,ptr);
			j = strlen(temp_path);
			/* パスの最後に”￥”が無い場合 */
			if (temp_path[j-1] != '\\') {
				temp_path[j] = '\\';
				temp_path[j+1] = '\0';
			}
			return;
		}
		i++;
	}
}

/* パラメータ取得 */
void parameter_get(int argc,unsigned char *argv[])
{

	/* no param */
	if ((argc < 2) || (argc > 3)){
		usage();
		exit(0);
	}

	/* 定義ファイル名取得 */
	strcpy(config_filename,argv[1]);
	if (argc == 3) {
		strcpy(make_filename,argv[2]);
	}
	else {
		strcpy(make_filename,MAKEFILE);
	}

	/* 定義ファイルの存在チェック */
	if (access(config_filename,00) != 0) {
		printf("定義ファイル[%s]が有りません\n",config_filename);
		exit(-1);
	}

}

/* 各種バッファの初期化 */
void buffer_init(void)
{

	int		i;

	/* バッファのクリア */
	proc_flag = 0;
	srcfilenum = 0;
	afterlinknum = 0;

	for (i=0;i<SRC_MAX;i++) {
		srcfname[i][0] = '\0';
	}
	targetfname[0] = NULL;
	linkoption[0] = NULL;
	for (i=0;i<CMD_MAX;i++) {
		afterlink_cmd[i][0] = '\0';
	}
	temp_path[0] = '\0';

}

/* 入出力ファイルオープン */
void file_open(void)
{

	/* 定義ファイルオープン */
	if ((input_fp = fopen(config_filename,"r")) == NULL) {
		printf("ファイル[%s]がオープンできません\n",config_filename);
		exit(-1);
	}

	/* メークファイルオープン */
	if ((output_fp = fopen(make_filename,"w")) == NULL) {
		printf("ファイル[%s]がオープンできません\n",make_filename);
		exit(-1);
	}

}

/* 入出力ファイルのクローズ */
void file_close(void)
{
		fclose(input_fp);
		fclose(output_fp);
}

/* 定義ファイル読み込み */
void configfile_read(void)
{

	unsigned char	buffer[256];

	printf("定義ファイル[%s]解析中．．．\n",config_filename);

	while ((fgets(buffer,256,input_fp)) != NULL) {

		if (*buffer != COMMENT) {

			switch (proc_flag) {
				case 0:
					/* ソースファイル */
					srcfile_get(buffer);
					break;
				case 1:
					/* ターゲットファイル */
					targetfile_get(buffer);
					break;
				case 2:
					/* リンカオプション取得 */
/*					linkoption_get(buffer);
/*					break;
/*				case 3:*/
					/* リンク後実行コマンド取得 */
					afterlinkcmd_get(buffer);
					break;
				default:
					break;
			}
		}
	}

}

/* 入力データチェック */
void configdata_check(void)
{

	/* 入力データチェック */
	if (srcfilenum == 0) {
		printf("ソースファイルの記述が有りません！！\n");
		printf("定義ファイル[%s]の内容を確認して下さい\n",config_filename);
		file_close();
		fclose(input_fp);
		fclose(output_fp);
		exit(-1);
	}
	if (targetfname[0] == NULL) {
		printf("ターゲットファイルの記述が有りません！！\n");
		printf("定義ファイル[%s]の内容を確認して下さい\n",config_filename);
		file_close();
		fclose(input_fp);
		fclose(output_fp);
		exit(-1);
	}
/*	if (linkoption[0] == NULL) {
/*		printf("リンカオプションの記述が有りません！！\n");
/*		printf("定義ファイル[%s]の内容を確認して下さい\n",config_filename);
/*		file_close();
/*		fclose(input_fp);
/*		fclose(output_fp);
/*		exit(-1);
/*	}*/

}

/* メイン */
void main(int argc,unsigned char *argv[],unsigned char *envp[])
{

	unsigned char	buffer[256];
	int		i;

	buffer_init();
	parameter_get(argc,argv);
	temp_name_set(envp);
	file_open();

	configfile_read();
	configdata_check();

	printf("メークファイル[%s]生成中．．．\n",make_filename);

	macro_set();
	lnk_command_set();
	asm_command_set();

	file_close();
	printf("終了しました\n");

}

