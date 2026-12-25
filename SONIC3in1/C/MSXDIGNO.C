#include	<stdio.h>


main()
{

unsigned	int	i,j;

	for ( i=0 ; i<0x100 ; i++ ){
		printf("MSX:%04X",i);
		j=0;
/*RED*/
		if((i & 0xE0) > 0)
			j=(((i & 0xE0)+0x20)*0x10-0x100)/0X100;
/*GREEN*/
		if((i & 0x1C) > 0)
			j=j+((i & 0x1C)+0x04)*0x8-0x10;
/*BULE*/
		if((i & 0x03) > 0)
			j=j+(((i & 0x3)+1)*4-1)*0X100;

		printf(" >> DIG:%04X\n",j);
	}

}
