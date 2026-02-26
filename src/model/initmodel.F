      subroutine initmodel()
      implicit none

#include <coord.h>
#include <io.h>
#include <planet.h>

      REAL_TYPE Alpha_coord

      call getinputs()
      call gridfile()
      
      if (tc(1:5) .eq. "swtc1") then
         Alpha_coord = Alpha
      else
         Alpha_coord = 0.0D0
      end if

      call initsht(colatitude,
     $             gausswt,
     $             plonmax,
     $             Alpha_coord,
     $             Radius, 
     $             Omega)

      call initfile()

      end
