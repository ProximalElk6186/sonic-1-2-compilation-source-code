#include <stdio.h>

	char src_file[20],dst_file1[20],dst_file2[20];

main(argc, argv)
int argc;
char *argv[];
{
	FILE  *sfp, *dfp1, *dfp2;
	unsigned int  i;

	if (argc == 4) {
		strcpy(src_file, argv[1]);
		if (strchr(src_file, '.') == NULL)
			    strcat(src_file,".bin");
		sfp = fopen(src_file,"rb");

		strcpy(dst_file1, argv[2]);
		if (strchr(dst_file1, '.') == NULL)
			    strcat(dst_file1,".bin");
		dfp1 = fopen(dst_file1,"wb");

		strcpy(dst_file2, argv[3]);
		if (strchr(dst_file2, '.') == NULL)
			    strcat(dst_file2,".bin");
		dfp2 = fopen(dst_file2,"wb");

		for (i=0;i<0x200;i++)
			fgetc(sfp);
		for (i=0;i<0xa400;i++)
			fputc(fgetc(sfp),dfp1);
		for (i=0;i<0x240;i++)
			fputc(fgetc(sfp),dfp2);

		fclose(sfp);
		fclose(dfp1);
		fclose(dfp2);
		puts("Complete");
	}
}
