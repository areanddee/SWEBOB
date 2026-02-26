###
### GNU makefile for binary to netcdf conversion tool
###

ARCH=$(shell uname -s)
TOP=../src
RUNDIR=.
TOOL=bintonc

VPATH=$(TOP)/postproc:$(TOP)/include:$(TOP)/model:$(TOP)/utils
INCPATH=-I$(TOP)/postproc -I$(TOP)/include -I$(TOP)/utils -I$(TOP)/model 

#########################################
# Tested/supported architectures 
# (22 February 2003, Rich Loft)
#
# 1) Linux/Portland Group compilers + MPI
# 2) IBM AIX/xlf90 compilers        + MPI
# 3) OSX (Darwin)/Absoft compilers  
#########################################

ifeq ($(ARCH),Linux)
   LOCALPATH = $(HOME)/lib/$(ARCH)
   FC        = f77
   CC        = mpicc
   CPPFLAGS  = $(INCPATH) 
   FBASE     = $(ENVFBASE) -Mextend -DMPI
   FOPT      = -O2 -Munroll=c:8,n:8 -Mdalign 
   FFLAGS    = $(FBASE) $(FOPT)
   CBASE     = -DF77_UNDERSCORE
   COPT      = 
   CFLAGS    = $(CBASE) $(COPT)
   LDFLAGS   = $(FOPT)  
   NETCDF    = 
   NETCDFLIB = -L$(NETCDF) -lnetcdf
   LOCALLIB  = -L$(LOCALPATH) -ltimer
   LIBS      = $(LOCALLIB) 
endif

ifeq ($(ARCH),AIX)
   FC        = xlf90_r
   CC        = cc_r
   CPPFLAGS  = $(INCPATH)
   FBASE     = -qfixed=132 -WF,DMPI
   FOPT      = -O3 -qarch=pwr4 -qtune=pwr4 -qcache=auto
   FFLAGS    = $(FBASE) $(FOPT)
   CBASE     = 
   COPT      = -O3 -qarch=pwr4 -qtune=pwr4 -qcache=auto
   CFLAGS    = $(CBASE) $(COPT) 
   LDFLAGS   = $(FOPT)
   NETCDF    = 
   NETCDFLIB = -L$(NETCDF) -lnetcdf
   LOCALLIB  = $(NETCDFLIB)
   LIBS      = $(LOCALLIB) 
endif

ifeq ($(ARCH),Darwin)
   NETCDFLIB = /Users/loft/lib/netcdf
   NETCDFINC = /Users/loft/include
   FC        = gfortran
   CC        = gcc
   CPPFLAGS  = $(INCPATH) -I$(NETCDFINC) -p $(NETCDFLIB)/modules
   FBASE     = -ffixed-form -ffixed-line-length-132
   FOPT      = -O2
   FFLAGS    = $(FBASE) $(FOPT) 
   CBASE     =  
   COPT      = -O2
   CFLAGS    = $(CBASE) $(COPT) 
   LDFLAGS   = $(FOPT)
   LOCALLIB  = -L$(NETCDFLIB) -lnetcdf
   LIBS      = $(LOCALLIB) 
endif

#########################################
# Untested architectures, which may have 
# worked at one time. 
# 1) IRIX
# 2) HP/UX
# 3) SunOS
#########################################

ifeq ($(ARCH),IRIX64)
   LOCALPATH = $(HOME)/lib/$(ARCH)
   FC        = f90
   CC        = cc
   CPPFLAGS  = $(INCPATH)
   FBASE     = -extend_source -cpp
   FOPT      = -O3 -64 -mips4 -static
   FFLAGS    = $(FBASE) $(FOPT)
   CBASE     = -DF77_UNDERSCORE 
   COPT      = -O3 -64 -mips4 -static
   CFLAGS    = $(CBASE) $(COPT) 
   LDFLAGS   = $(FOPT)
   MPILIB    = -L$(LOCALPATH) -ltimer
   LOCALLIB  = -lmpi
   LIBS      = $(LOCALLIB) $(MPILIB)
endif

ifeq ($(ARCH),HP-UX)
   LOCALPATH = $(HOME)/lib/$(ARCH)
   FC        = fort77
   CC        = /opt/ansic/bin/cc
   CPPFLAGS  = $(INCPATH) -I/opt/mpi/include 
   FBASE     = +Oinfo +es
   FOPT      = +O2 +Onofltacc +DS2.0a +DA2.0N +Odataprefetch +U77 
   FFLAGS    = $(FBASE) $(FOPT)
   CBASE     =  
   COPT      = -O
   LDFLAGS   = $(FOPT)
   LOCALLIB  = -L$(LOCALPATH) -ltimer
   MPILIB    = -L/opt/mpi/lib/pa1.1 -lmpi /lib/libail.sl -lcnx_syscall 
   LIBS      = $(MPILIB) $(LOCALLIB)
endif

ifeq ($(ARCH),SunOS)
  LOCALPATH = $(HOME)/lib/$(ARCH)
  FC       = mpf77
  CC       = mpcc
  CPPFLAGS  = $(INCPATH) -I/opt/SUNWhpc/HPC3.1/include
  FBASE    = -$(ENVFBASE) -e -dalign
  FPREC    = 
  FOPT     = -fast -xarch=v8
  FFLAGS   = $(FBASE) $(FOPT)
  CBASE    = -I/opt/SUNWhpc/HPC3.1/include
  COPT     = -xO2 -xarch=v8
  CFLAGS   = $(CBASE) $(COPT)
  LDFLAGS  = $(FOPT)
  LOCALLIB = -L$(LOCALPATH) -ltimer
  MPILIB   = -lmpi
  LIBS     = $(MPILIB) $(LOCALLIB)
endif

UTILS_OBJ=fldio.o lenchr.o ljust.o navu.o copyreal.o zeroreal.o boundint.o \
equalint.o equalreal.o ave.o axpy.o scal.o 

UTILS_INC=

TOOL_OBJ=bintonc.o 

TOOL_INC=coord.h dims.h io.h constants.h

TOTAL_OBJ=$(TOOL_OBJ) $(UTILS_OBJ)

default: $(RUNDIR)/$(TOOL)

$(UTILS_OBJ): $(UTILS_INC)


.SUFFIXES:
.SUFFIXES: .F .o .c

$(RUNDIR)/$(TOOL): $(TOTAL_OBJ)
	$(FC) -o $@ $(TOTAL_OBJ) $(LDFLAGS) $(LIBS)

.F.o:
	$(FC) -c $(CPPFLAGS) $(FFLAGS) $<

.c.o:
	$(CC) -c $(CPPFLAGS) $(CFLAGS) $<

clean:
	rm -f *.o $(RUNDIR)/$(TOOL)
