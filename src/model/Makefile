###
### GNU makefile for BOB
###

ARCH=$(shell uname -s)
LOCALPATH = $(TOP)/../lib
TOP=../src
RUNDIR=.
MODEL=bobx

VPATH=$(TOP)/include:$(TOP)/model:$(TOP)/putils:$(TOP)/rfft:$(TOP)/spectral:$(TOP)/utils:$(TOP)/diagnostics
BOBPATH=-I$(TOP)/include -I$(TOP)/model -I$(TOP)/putils -I$(TOP)/rfft -I$(TOP)/spectral -I$(TOP)/diagnostics

#########################################
# Tested/supported architectures 
# (22 February 2003, Rich Loft)
#
# 1) Linux/Portland Group compilers + MPI (optional, call make _MPI=1)
# 2) IBM AIX/xlf90 compilers        + MPI (optional, call make _MPI=1)
# 3) OSX (Darwin)/Absoft compilers  
#########################################

ifeq ($(ARCH),Linux)
   ifeq ($(_MPI),1)
      FC        = mpif77
      CC        = mpicc
   else
      FC        = gfortran
      CC        = gcc
   endif
   CPPFLAGS  = $(BOBPATH) 
   # gfortran flags (translated from Portland Group):
   # -Mextend        → -ffixed-line-length-132
   # -Munroll        → (removed, gfortran auto-unrolls)
   # -Mdalign        → (removed, not needed)
   # -r8             → -fdefault-real-8
   FBASE     = -D$(DELORDER) -D$(NU) -ffixed-line-length-132 -cpp
   FOPT      = -O2 -fdefault-real-8 -fallow-argument-mismatch
   FFLAGS    = $(FBASE) $(FOPT)
   CBASE     = 
   COPT      = -O2
   CFLAGS    = $(CBASE) $(COPT)
   LDFLAGS   = $(FOPT)  
   # OpenMPI libraries (mpif77 wrapper usually handles this automatically)
   MPILIB    = 
   LOCALLIB  = -L$(LOCALPATH) -ltimer
   LIBS      = $(LOCALLIB) $(MPILIB) 
   ifeq ($(_MPI),1)
      FFLAGS += -DMPI
   endif
endif

ifeq ($(ARCH),AIX)
   FC        = mpxlf90_r
   CC        = mpcc_r
   CPPFLAGS  = $(BOBPATH)
   FBASE     = -WF,-D$(DELORDER) -WF,-D$(NU) -qfixed=132 
   FOPT      = -O3 -qarch=auto -qtune=auto -qcache=auto
   FFLAGS    = $(FBASE) $(FOPT)
   CBASE     = 
   COPT      = -O4 -qarch=auto -qtune=auto -qcache=auto
   CFLAGS    = $(CBASE) $(COPT) 
   LDFLAGS   = $(FOPT)
   MPILIB    = 
   LOCALLIB  = -L$(LOCALPATH) -ltimer
   LIBS      = $(LOCALLIB) $(MPILIB)

   ifeq ($(_MPI),1)
      FFLAGS += -WF,-DMPI
   endif

endif

ifeq ($(ARCH),Darwin)
   FC        = gfortran
   CC        = gcc
   CPPFLAGS  = $(BOBPATH)
   FBASE     = -D$(DELORDER) -D$(NU) -ffixed-form -ffixed-line-length-132
   FOPT      = -O2
   FFLAGS    = $(FBASE) $(FOPT) 
   CBASE     =  
   COPT      = 
   CFLAGS    = $(CBASE) $(COPT) 
   LDFLAGS   = $(FOPT)
   LOCALLIB  = -L$(LOCALPATH) -ltimer
   LIBS      = $(LOCALLIB) 
   SDKROOT   = $(shell xcrun --show-sdk-path)
   ifneq ($(SDKROOT),)
      CPPFLAGS += -isysroot $(SDKROOT)
      CFLAGS += -isysroot $(SDKROOT)
      LDFLAGS += -isysroot $(SDKROOT)
   endif
endif

GLOBAL_INC=dims.h nltptrs.h type.h constants.h fields.h\
params.h stptrs.h mpcluster.h scptrs.h diag.h diagptrs.h timer.h

MODEL_OBJ=main.o initmodel.o getinputs.o initplanet.o\
initmodelctl.o initio.o gridfile.o initfile.o checkheader.o \
bldnlt.o advance.o timeadvance.o output.o restart.o timeinit.o \
perfstats.o initperf.o hyper.o

MODEL_INC=coord.h io.h modelctl.h modeltime.h phibar.h planet.h timeint.h\
timestep.h diag.h hyper.h 

PUTILS_OBJ=BroadcastInt.o BroadcastIntArray.o BroadcastChar.o BroadcastReal.o gsum.o haltmp.o initmp.o recvreal.o \
sendreal.o transpb.o transpf.o ceil2.o error_dup.o pair.o synch.o psumreal.o \
pmaxreal.o recvspreal.o sendspreal.o

PUTILS_INC=multinode.h

RFFT_OBJ=radb2.o radb3.o radb4.o radb5.o radbg.o radf2.o radf3.o radf4.o radf5.o \
radfg.o rfftb.o rfftb1.o rfftf.o rfftf1.o rffti.o rffti1.o

SPECTRAL_OBJ=analysis.o blduv.o blduv3d.o decomp.o dnlfk.o dnlft.o fourier.o \
genalp.o initalpseed.o initcoord.o initgenalp.o initmderiv.o initscptrs.o initsht.o \
initspecuv.o jdecomp.o loadalp.o mdecomp.o spectral.o spectral_to_fourier.o symb.o \
symf.o synthesis.o testalp.o testrfft.o initsc.o unpacksc.o startsht.o sht.o \
sc_pgather.o sc_xfer_layer.o

SPECTRAL_INC=physical.h alp.h decomp.h fft.h gaussian.h mderiv.h specuv.h \
spectral.h

UTILS_OBJ=fldio.o lenchr.o ljust.o ljust0.o tailstrip.o navu.o copyreal.o zeroreal.o boundint.o \
equalint.o equalreal.o ave.o axpy.o scal.o log2.o

DIAG_OBJ=diag.o sf_diag.o bldsf.o sf_pgather.o sf_unpack.o sfout.o\
stats.o
### commented til we fix sw test cases: lnorms.o moments.o

BOB_OBJ=$(MODEL_OBJ) $(PUTILS_OBJ) $(RFFT_OBJ) $(SPECTRAL_OBJ) $(UTILS_OBJ) $(DIAG_OBJ)

default: $(RUNDIR)/$(MODEL)

$(BOB_OBJ): $(GLOBAL_INC)
$(MODEL_OBJ_$(CODE)): $(MODEL_INC_$(CODE))
$(PUTILS_OBJ): $(PUTILS_INC)
$(SPECTRAL_OBJ_$(CODE)): $(SPECTRAL_INC_$(CODE))
$(UTILS_OBJ): $(UTILS_INC)

.SUFFIXES:
.SUFFIXES: .F .o .c

$(RUNDIR)/$(MODEL): $(BOB_OBJ)
	$(FC) -o $@ $(BOB_OBJ) $(LDFLAGS) $(LIBS)

.F.o:
	$(FC) -c $(CPPFLAGS) $(FFLAGS) $<

.c.o:
	$(CC) -c $(CPPFLAGS) $(CFLAGS) $<

clean:
	rm -f *.o $(RUNDIR)/$(MODEL)



