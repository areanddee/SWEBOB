      subroutine stats()
      implicit none

#include <dims.h>
#include <fields.h>
#include <physical.h>
#include <stats.h>
#include <modeltime.h>
#include <mpcluster.h>
#include <decomp.h>
#include <io.h>

c----------------------------------------
c     Local Declarations
c----------------------------------------

      REAL_TYPE tmp(plev)
      INT_TYPE  je,jeg,ie,k

c----------------------------------------
c     Executable Statements
c----------------------------------------

#if 0
      do k=1,plev
         l1num(k)=0
         l2num(k)=0
         linfnum(k)=0

         l1den(k)=0
         l2den(k)=0
         linfnum(k)=0

         phiave(k)=0
         phitave(k)=0
         phi0ave(k)=0
      end do


      do jeg=jebeg(rank),jeend(rank)
         je=jeg-jebeg(rank)+1
         do ie=1,ielem(jeg)
            call lnorms(phy(1,1,1,ie,je),
     $                  da(1,jeg),
     $                  lat(1,jeg),
     $                  lon(1,ie,je),
     $                  jeg)
         end do
      end do

      ! extract fields

      call psumreal(l1num,tmp,plev)
      call psumreal(l1den,tmp,plev)

      call psumreal(l2num,tmp,plev)
      call psumreal(l2den,tmp,plev)

      call pmaxreal(linfnum,tmp,plev)
      call pmaxreal(linfden,tmp,plev)

      call psumreal(phiave,tmp,plev)
      call psumreal(phitave,tmp,plev)
      call psumreal(phi0ave,tmp,plev)

      do k=1,plev

         l1(k)=l1num(k)/l1den(k)
         l2(k)=DSQRT(l2num(k))/DSQRT(l2den(k))
         linf(k)=linfnum(k)/linfden(k)         

         phimean(k)=(phiave(k)-phitave(k))/phi0ave(k)
         dphisq(k)=0
         dphitsq(k)=0
         dphi0sq(k)=0
      end do

      do jeg=jebeg(rank),jeend(rank)
         je=jeg-jebeg(rank)+1
         do ie=1,ielem(jeg)
            call moments(phy(1,1,1,ie,je),
     $                   da(1,jeg),
     $                   lat(1,jeg),
     $                   lon(1,ie,je))
         end do
      end do

      call psumreal(dphisq,tmp,plev)
      call psumreal(dphitsq,tmp,plev)
      call psumreal(dphi0sq,tmp,plev) 

      do k=1,plev
         phivar(k)=(dphisq(k)-dphitsq(k))/dphi0sq(k)
      end do

      if (ictime.eq.0)then
         write(*,*)
         write(*,*)'In stats: time_current/3600, l1(level 1)'
         write(*,*)'****************************************************'
      endif

      write(*,'(1X,f7.2,3(3X,E12.5))')time_current/3600,l1(1),l2(1),linf(1)
#endif

      end







