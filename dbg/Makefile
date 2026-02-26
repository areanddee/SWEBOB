# Makefile for test_gridread
#
# Usage:
#   cd swbob/dbg
#   make NPES=4 PLON=256
#   mpirun -np 4 ./test_gridread
#
# params.h is generated HERE, not in src/include.

TOP = ../src

# Test configuration (override on command line)
NPES = 4
PLON = 256
PLEV = 1

# Local include dir comes FIRST to shadow src/include/params.h
INCPATH = -I. -I$(TOP)/include -I$(TOP)/putils

FC = mpif77
CC = mpicc
FFLAGS = -ffixed-line-length-132 -O2 -cpp -DMPI -fallow-argument-mismatch $(INCPATH)
CFLAGS = -O2 -I.

VPATH = $(TOP)/putils

PUTILS_OBJ = initmp.o BroadcastReal.o BroadcastInt.o BroadcastIntArray.o \
             haltmp.o error_dup.o synch.o

TIMERLIB = ../lib/libtimer.a

test_gridread: params.h test_gridread.o $(PUTILS_OBJ)
	$(FC) -o $@ $(filter %.o,$^) $(TIMERLIB)

params.h:
	@echo "Generating params.h (NPES=$(NPES), PLON=$(PLON), PLEV=$(PLEV))"
	@echo '#ifndef PARAMS_H_'           >  $@
	@echo '#define PARAMS_H_'           >> $@
	@echo '#define P_NODE $(NPES)'      >> $@
	@echo '#define M_NODE $(NPES)'      >> $@
	@echo '#define PLON   $(PLON)'      >> $@
	@echo '#define PLEV   $(PLEV)'      >> $@
	@echo '#define MAX_NUM_LONS 1'      >> $@
	@echo '#endif'                      >> $@

.SUFFIXES:
.SUFFIXES: .F .c .o

.F.o:
	$(FC) -c $(FFLAGS) $<

.c.o:
	$(CC) -c $(CFLAGS) $<

clean:
	rm -f *.o test_gridread params.h
