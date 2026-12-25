/*									*/
/*		バイナリーファイルを「ＤＣ．Ｂ」ソースへ		*/
/*					１９９５年６月　鈴木　好洋	*/
/*									*/

#include	<stdio.h>

unsigned char	input_file[256],output_file[256];
FILE		*input_fp,*output_fp;

main(int argc , unsigned char *argv[])
{

unsigned int	d,c[16],i,j;

	if(argc != 2){
		printf("＜＜＜　ＨＥＬＰ　1995/ 6/ 8 By S.KOUYOU＞＞＞\n\n");
		printf("バイナリーをＤＣ．Ｂのファイルに変換します。\n\n");
		printf("[USING] 	BIN_DC BIN_FILES_NAME \n\n");
		exit(0);
	}

	strcpy(input_file,argv[1]);

/*	printf(" input file name : %s --> output file name : %s\n\n",input_file,output_file);*/
	printf(";--- COMVERT START [ comvert file name : %s ] ---\n",input_file);

	if((input_fp = fopen(input_file,"rb")) == NULL){
		printf("Can not open file! input - %s\n\n",input_file);
		exit(-1);
	}

	for ( i=0 ; i<16 ; i=i+1)
		c[i]=0;

	 while ( d != EOF ){
		for ( i=0 ; i<16 ; i=i+1){
			d = getc(input_fp);
			if ( d == EOF )
				break;
			c[i]=d;
		}

		if ( i != 0 )
		if ( d != EOF ){
			printf("\tDEFB\t");
			for ( i=0 ; i<16-1 ; i=i+1)
				printf("$%02X,",c[i]);
			printf("$%02X\n",c[15]);
		} else {
			printf("\tDEFB\t");
			for ( j=0 ; j<i-1 ; j=j+1)
				printf("$%02X,",c[j]);
			printf("$%02X\n",c[i-1]);
		}
	}
	fclose(input_fp);
	printf(";--- COMVERT END ---\n\n");
}
