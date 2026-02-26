#include <type.h>
      subroutine initvordiv(vor,
     $                      div,
     $                      coslat,
     $                      sinlat,
     $                      lon)
      implicit none

!--------------------------------------------------------------------
!      Include Files
!--------------------------------------------------------------------
#include <dims.h>
!--------------------------------------------------------------------
#include <constants.h>
!--------------------------------------------------------------------
#include <testcase1.h>
!--------------------------------------------------------------------

      REAL_TYPE vor(nlon,nlat2,0:1)
      REAL_TYPE div(nlon,nlat2,0:1)

      REAL_TYPE coslat(nlat2)
      REAL_TYPE sinlat(nlat2)
      REAL_TYPE lon(nlon)

      INT_TYPE i,j,ins
      REAL_TYPE snlat,cslat

C     Compute Initial div and abs-vorticity
      do ins=0,1
         do j=1,nlat2
            cslat=coslat(j)
            if (ins.eq.0) then
               snlat=sinlat(j)
            else
               snlat=-sinlat(j)
            end if
            do i=1,nlon
               vor(i,j,ins)  = 2.0d0*((u0/Radius)+Omega)*snlat
               div(i,j,ins)  = 0.0d0
            end do
         end do
      end do

      end


        



