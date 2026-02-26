#include <type.h>
      subroutine hyper

c compute hyperdiffusion factors: ud8fac, td8fac
c and put these in hyper.h for use in advance

      implicit none

#include <dims.h>           
#include <io.h>
#include <hyper.h>

c-----------------------------------------------------------------
c     Local declarations
c-----------------------------------------------------------------
      INT_TYPE n,nnp1
      REAL_TYPE QHDAMP,hdtmp
c------------------------------------------------------
c      Executable statements
c------------------------------------------------------

      ! BUILT IMPLICIT CORRECTION FACTORS !

#ifdef DEL8
      hdtmp=hdvar/(DBLE(nn*(nn+1))**4)
      print*, "hyperdiffusion = DEL8"
#endif
#ifdef DEL6
      hdtmp=hdvar/(DBLE(nn*(nn+1))**3)
      print*, "hyperdiffusion = DEL6"
#endif
#ifdef DEL4
      hdtmp=hdvar/(DBLE(nn*(nn+1))**2)
      print*, "hyperdiffusion = DEL4"
#endif
#ifdef DEL2
      hdtmp=hdvar/(DBLE(nn*(nn+1))**1)
      print*, "hyperdiffusion = DEL2"
#endif
#ifdef FIXNU
      hdtmp=hdfix
      print*, "fixed hyperdiffusion coefficient, nu"
#endif
      QHDAMP=hdtmp

      do n=0,nn
         nnp1=n*(n+1)

!     Diffusion arrays:
#ifdef DEL8
         td8fac(n)=QHDAMP*DBLE(nnp1)**4
         ud8fac(n)=QHDAMP*DBLE(nnp1-2)**4
#endif
#ifdef DEL6
         td8fac(n)=QHDAMP*DBLE(nnp1)**3
         ud8fac(n)=QHDAMP*DBLE(nnp1-2)**3
#endif
#ifdef DEL4
         td8fac(n)=QHDAMP*DBLE(nnp1)**2
         ud8fac(n)=QHDAMP*DBLE(nnp1-2)**2
#endif
#ifdef DEL2
         td8fac(n)=QHDAMP*DBLE(nnp1)**1
         ud8fac(n)=QHDAMP*DBLE(nnp1-2)**1
#endif

      end do                    !end loop on n

      return
      end

