#include <type.h>
c--------------------------------------------------------------------
c
c     Initialize cosine bell centered at latc, lonc
c 
c--------------------------------------------------------------------

      subroutine initphi(phi,
     $                   time_current,
     $                   coslat,
     $                   sinlat,
     $                   lon)
      implicit none

c--------------------------------------------------------------------
c      Include Files
c--------------------------------------------------------------------
#include <dims.h>
c--------------------------------------------------------------------
#include <testcase1.h>
c--------------------------------------------------------------------

      REAL_TYPE phi(nlon,nlat2,0:1)
      REAL_TYPE time_current
      REAL_TYPE coslat(nlat2),sinlat(nlat2)
      REAL_TYPE lon(nlon)

      INT_TYPE i,j,ins
      REAL_TYPE cslat,snlat
      REAL_TYPE lamdot,lonc
      REAL_TYPE snlatc,cslatc
      REAL_TYPE snlonc,cslonc
      REAL_TYPE A,h,r

c -------------------------------------------------------     
c     Compute the expected lat,lon of the cosine bell:
c     solid body rotations by Z axis and by X axis ..
c -------------------------------------------------------     

      lamdot = u0/Radius
      lonc   = MODULO(lamdot*time_current,2.0D0*DD_PI)
      snlatc = SIN(lonc)*SIN(alpha)
      cslatc = SQRT(1.0D0 - snlatc*snlatc)

      cslonc = (COS(lonc)*COS(lonc0) - SIN(lon)*SIN(lonc0)*COS(alpha))/cslatc
      snlonc = (COS(lonc)*SIN(lonc0) + SIN(lon)*COS(lonc0)*SIN(alpha))/cslatc

      latc = ASIN(SIN(lonc)*SIN(Alpha))
      lonc = ATAN2(snlonc,cslonc)

      if (lonc < 0.0D0) lonc = lonc + 2.0D0*PI

c -----------------------------------------------
c     Build Geopotential ...
c -----------------------------------------------

      do ins=0,1
         do j=1,nlat2

            cslat=coslat(j)
            if (ins.eq.0) then
               snlat=sinlat(j)
            else
               snlat=-sinlat(j)
            end if

            do i=1,nlon
               A = SIN(latc)*snlat + COS(latc)*cslat*COS(lon(i) - lonc)   
               r = ACOS(A)
               if (r.lt.rr) then
                  h = (h0/2.0d0)*(1.0D0 + COS(DD_PI*r/rr)) 
               else
                  h = 0.0D0
               end if
               phi(i,j,ins)=(Gravity*h) - PhiBar
            end do

         end do
      end do

      end
