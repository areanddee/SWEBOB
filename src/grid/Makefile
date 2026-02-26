#
# Makefile to generate BOB's grid
#
ARCH=$(shell uname -s)
TOP=../src
BLDIR=.
EXE = gridx
VPATH=$(TOP)/grid:$(TOP)/include:$(TOP)/utils
GRIDPATH=-I$(TOP)/include 

#########################################
# Tested/supported architectures 
# (22 February 2003, Rich Loft)
#
# 1) Linux/Portland Group compilers
# 2) IBM AIX/xlf90 compilers
# 3) OSX (Darwin)/Absoft compilers
#########################################

ifeq ($(ARCH),Linux)
   FC        = gfortran
   CC        = gcc
   CPPFLAGS  = $(GRIDPATH) 
   FBASE     = -ffixed-line-length-132
   FOPT      = 
   FFLAGS    = $(FBASE) $(FOPT)
   CBASE     = 
   COPT      = 
   CFLAGS    = $(CBASE) $(COPT)
   LDFLAGS   = $(FOPT)  
   LOCALLIB  = 
   LIBS      = $(LOCALLIB)
endif

ifeq ($(ARCH),AIX)
   FC        = xlf90
   CC        = xlc
   CPPFLAGS  = $(GRIDPATH)
   FBASE     = -qfixed=132
   FOPT      = -O3 -qarch=pwr4 -qtune=pwr4 -qcache=auto -Q+Anal
   FFLAGS    = $(FBASE) $(FOPT)
   CBASE     =  
   COPT      = -O3 -qarch=pwr4 -qtune=pwr4 -qcache=auto -Q+Anal
   CFLAGS    = $(CBASE) $(COPT) 
   LDFLAGS   = $(FOPT)
   LOCALLIB  = 
   LIBS      = $(LOCALLIB)
endif

ifeq ($(ARCH),Darwin)
   FC        = gfortran
   CC        = gcc
   CPPFLAGS  = $(GRIDPATH)
   FBASE     = -ffixed-form -ffixed-line-length-132
   FOPT      = -O2
   FFLAGS    = $(FBASE) $(FOPT)
   CBASE     =  
   COPT      = -O2
   CFLAGS    = $(CBASE) $(COPT) 
   LDFLAGS   = $(FOPT)
   LOCALLIB  = 
   LIBS      = $(LOCALLIB) 
endif

GLOBAL_INC=dims.h type.h constants.h params.h mpcluster.h 

MODEL_OBJ=GenGrid.o Pgaqd.o

UTILS_OBJ=fldio.o lenchr.o ljust.o navu.o copyreal.o zeroreal.o boundint.o \
equalint.o equalreal.o ave.o axpy.o scal.o

GRID_OBJ=$(MODEL_OBJ) $(UTILS_OBJ)

default: $(BLDIR)/$(EXE)

$(GRID_OBJ): $(GLOBAL_INC)
$(UTILS_OBJ): $(UTILS_INC)

.SUFFIXES:
.SUFFIXES: .F .o .c

$(BLDIR)/$(EXE): $(GRID_OBJ)
	$(FC) -o $@ $(GRID_OBJ) $(LDFLAGS) $(LIBS)

.F.o:
	$(FC) -c $(CPPFLAGS) $(FFLAGS) $<

.c.o:
	$(CC) -c $(CPPFLAGS) $(CFLAGS) $<

clean:
	-rm -f *~ $(O_DIR)*.o $(BLDIR)/$(EXE)

clobber:
	-rm -f *~ $(O_DIR)*



