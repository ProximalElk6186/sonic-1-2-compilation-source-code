PROJ	=MKMF5
DEBUG	=0
CC	=qcl
CFLAGS_G	=
CFLAGS_D	=/Od /Zi /Zr
CFLAGS_R	=/O /DNDEBUG
CFLAGS	=$(CFLAGS_G) $(CFLAGS_D)
LFLAGS_G	=/NOI
LFLAGS_D	=/CO
LFLAGS_R	=
LFLAGS	=$(LFLAGS_G) $(LFLAGS_D)
RUNFLAGS	=
OBJS_EXT = 	
LIBS_EXT = 	

all:	$(PROJ).exe

mkmf5.obj:	mkmf5.c

$(PROJ).exe:	mkmf5.obj $(OBJS_EXT)
	echo >NUL @<<$(PROJ).crf
mkmf5.obj +
$(OBJS_EXT)
$(PROJ).exe

$(LIBS_EXT);
<<
	link $(LFLAGS) @$(PROJ).crf

run: $(PROJ).exe
	$(PROJ) $(RUNFLAGS)

