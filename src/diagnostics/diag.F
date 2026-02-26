      subroutine diag(itime)
      implicit none

#include <io.h>
#include <mpcluster.h>
cc#include <diag.h>

      INT_TYPE itime,icount
      common /diagctr/icount

c      INT_TYPE izavg
c      common /diagctr/ izavg
c      REAL_TYPE eddyke
c      external eddyke
c      REAL_TYPE eke

ccccccccccccccccccccccccccccccccccccccccccccccc

c TODO: add call to zavg_diag to build the zonal averages.
c       have this replace initdiag below

c ALSO: add output of lat-lon fields at each timestep.


      if (itime.eq.0) then

         icount=0
         print *,itime,icount
         call sf_diag(icount)   ! output IC
         print *,itime,icount
         print *,"================"
      else

         if (mod(itime,zavgfreq).eq.0) then
            icount=icount+1
            print *,itime,icount
            call sf_diag(icount)
            print *,itime,icount
            print *,"================"
            

#if 0
c            ! Accumulate time average fields
c    
c            if (rank.eq.root) then
c               call diagaccum(navg)
c            end if
            if (mod(itime,zavglen).eq.0) then
               if (rank.eq.root) then
                  call diagout
                  call initdiag(izavg)
               end if
            end if
#endif


         end if

      end if

      end 
