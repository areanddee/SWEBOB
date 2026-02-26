#
# Makefile for timer library
#
# Installs libtimer.a to ../../lib/ (i.e. swbob/lib/)
# Run from: swbob/src/timer/
#   make clean && make
#

ARCH=$(shell uname -s)
LOCALPATH = ../../lib

ifeq ($(ARCH),Linux)
  FC       = gfortran
  AR       = ar ruv
  CC       = gcc
  FBASE    = -ffixed-line-length-132 -I.
  FOPT     = -O2 -fdefault-real-8
  CBASE    = -DLinux -DLWR_CASE_USCORE -P
  COPT     = 
endif

ifeq ($(ARCH),AIX)
   AR        = ar ruv
   FC        = xlf90
   CC        = cc
   FBASE     = -qfixed=132
   FOPT      = -O3 -qarch=pwr4 -qtune=pwr4 -qcache=auto -Q+Anal
   FPREC     =
   CBASE     = -DAIX
   COPT      = -O3 -qarch=pwr4 -qtune=pwr4 -qcache=auto -Q+Anal
endif

ifeq ($(ARCH),Darwin)
   AR        = ar ruvs
   FC        = gfortran
   CC        = gcc
   FBASE     = -ffixed-form -ffixed-line-length-132
   FOPT      = -O2
   FPREC     =
   CBASE     = -D$(ARCH)
   COPT      = -O2
endif

FFLAG  = $(FBASE) $(FPREC) $(FOPT)
CFLAG  = $(CBASE)          $(COPT) 

LIBTIMER = libtimer.a
HDRS = timer.h

FSOURCES= timer_clear.f timer_start.f timer_stop.f timer_time.f\
          timer_calls.f

CSOURCES= timer_clock.c 

FOBJECTS = $(patsubst %.f, %.o, $(FSOURCES))
COBJECTS = $(patsubst %.c, %.o, $(CSOURCES))

libtimer.a: $(FOBJECTS) $(COBJECTS)
	$(AR) $(LIBTIMER) $(FOBJECTS) $(COBJECTS)
	mkdir -p $(LOCALPATH)
	cp libtimer.a $(LOCALPATH)/libtimer.a

%.o: %.f
	$(FC) $(FFLAG) -c $*.f

%.o: %.c
	$(CC) $(CFLAG) -c $*.c

clean:
	rm -rf *.o libtimer.a

clobber:
	rm -rf *.o libtimer.a $(LOCALPATH)/libtimer.a
