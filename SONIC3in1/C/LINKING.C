#include	<stdio.h>
#include	<stddef.h>
#include	<string.h>

void usage(void)
{

	printf("linking  -- file link program --\n");
	printf("			1992/08/05\n");
	printf("	USAGE\n");
	printf("	linking configuration file name\n");

}

void del_crlf(unsigned char *buffer)
{

	while(*buffer != 10) {
		buffer++;
	}

	*buffer = 0;

}

int main( int argc, unsigned char *argv[])
{

	unsigned char	cnf_fname[256],read_fname[256],write_fname[256];
	FILE	*cnf_fp,*read_fp,*write_fp;
	int	c;

	if (argc != 2) {
		usage();		/* パラメーター入力がない場合 */
		exit(0);
	}

	if ( ( *argv[1] == '/') | ( *argv[1] == '-') ) {
		usage();
		exit(0);
	}

	/* 定義ファイルのオープン */
	strcpy(cnf_fname,argv[1]);
	if ((cnf_fp = fopen(cnf_fname,"ra")) == NULL) {
		printf("configuration file open error : %s\n",cnf_fname);
		exit(-1);
	}

	/* 書き込みファイルのオープン */
	fgets(write_fname,256,cnf_fp);
	del_crlf(write_fname);
	if ((write_fp = fopen(write_fname,"wb")) == NULL) {
		printf("write file open error : %s\n",write_fname);
		exit(-1);
	}

	printf("open output file ... %s\n", write_fname);

	while(fgets(read_fname,256,cnf_fp) != NULL) {
		del_crlf(read_fname);

		if ((read_fp = fopen(read_fname,"rb")) == NULL) {
			printf("read file open error : %s\n",read_fname);
			exit(-1);
		}

		printf("open input file ... %s\n", read_fname);

		while ((c = getc(read_fp)) != EOF) {
			putc(c,write_fp);
		}

		fclose(read_fp);

	}

	fcloseall();

}
