/*									*/
/*		容量合わせプログラム					*/
/*					１９９４年８月　鈴木　好洋	*/
/*									*/

#include	<stdio.h>

unsigned char	input_file[256],output_file[256];
FILE		*input_fp,*output_fp;

main(int argc , unsigned char *argv[])
{

unsigned int	c,i,length,fill_data;

	if(argc != 5){
		printf("＜＜＜　ＨＥＬＰ　1994/11/12 By S.KOUYOU＞＞＞\n\n");
		printf("ＣＯＭファイルを指定した大きさに揃えます\n");
		printf("これは単独で使用するものではなく、変換後ＬＩＮＫ．ＥＸＥで\n");
		printf("リンクしてください。\n\n");
		printf("[USING] 	LENGTH lenght fill_data input_file_name output_file_name\n");
		printf("[SAMPLE]	LENGTH 32768 255 SAMPLE.COM SAMPL.LNG\n\n");
		printf("※注意１※\n");
		printf("「input_file」の容量が「length」で指定した値より大きい場合\n");
		printf("変換されません。また容量０の場合ダミーデータを作成します。\n");
		printf("※注意２※\n");
		printf("「lenght fill_data」は、必ず十進数で入力してください。\n\n");
		printf("	１６進数	１０進数\n");
		printf("	4000	=	16384\n");
		printf("	8000	=	32768\n");
		printf("	C000	=	49152\n");
		exit(0);
	}

	length = atoi(argv[1]);
	fill_data = atoi(argv[2]);
	strcpy(input_file,argv[3]);
	strcpy(output_file,argv[4]);

	printf(" input file name : %s --> output file name : %s\n\n",input_file,output_file);

	if((input_fp = fopen(input_file,"rb")) == NULL){
		printf("Can not open file! input - %s\n\n",input_file);
		exit(-1);
	}

	if((output_fp = fopen(output_file,"wb")) == NULL){
		printf("Can not open file! output - %s\n\n",output_file);
		exit(-1);
	}

/* */

	while((c = getc(input_fp)) != EOF){
		putc(c,output_fp);
		length = length-1;
		if ( length == 0 ) {
			printf ("over flow!\n");
			exit(-1);
		}
	}

	fclose(input_fp);

	for(i = 0 ; i < length ; i++ ){
/*		putc(fill_data()0,output_fp);*/
		putc(0xff,output_fp);
	}

	fclose(output_fp);
}
