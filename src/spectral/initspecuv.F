      subroutine initspecuv(Alpha_coord,Radius,Omega)
      implicit none

c------------------------------------------------------------------
c      initialize coriolis factors in spectral space
c      see equation B.18 in NCAR Technical Note TN-343+STR
c      entitled "Description of a Global Shallow Water Model Based
c      on the Spectral Transform Method" by James J. Hack
c      and Ruediger Jakob (Feb 1992).
c-----------------------------------------------------------------

#include <dims.h>
#include <specuv.h>

      REAL_TYPE Alpha_coord
      REAL_TYPE Radius
      REAL_TYPE Omega
      INT_TYPE n

c-----------------------------------------------------------------
c     Executable statements
c-----------------------------------------------------------------

      fcor(0) =  SQRT(8.0d0/3.0d0)*Omega*COS(Alpha_coord)
      fcor(1) = -SQRT(4.0d0/3.0d0)*Omega*SIN(Alpha_coord)

      annp1(0)=0
      do n=1,nn+1
         annp1(n)=Radius/(n*(n+1))
      end do

      end 
