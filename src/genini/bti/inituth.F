#include <type.h>
      subroutine inituth(uini,vorini,thini)
      implicit none

cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
c      Include Files
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
#include <coord.h>
#include <dims.h>
#include <constants.h>
#include <planet.h>

      REAL_TYPE uini(plat)
      REAL_TYPE vorini(plat)
      REAL_TYPE thini(plat)
      REAL_TYPE thinimean

      REAL_TYPE sinlat(plat), rlat(plat), dmu(plat)
      INT_TYPE i,j,ins
      REAL_TYPE snlat,cslat,deglat

      REAL_TYPE dthdphi(plat)
      REAL_TYPE umax,ffd,phi0,phi1,enorm

      do j=1,plat/2
         rlat(j)=Pi/2.0d0-colatitude(j)
         rlat(plat+1-j)=-rlat(j)
         sinlat(j)=SIN(Pi/2.0d0-colatitude(j))
         sinlat(plat+1-j)=-sinlat(j)
      end do

c     uini is a barotropically unstable state (sech^2 jet at 45N)

      umax=80.d0
      ffd=pi/4.d0     !forty five degrees

c following jet is smooth and compact
#if 1
      phi0=pi/7.d0
      phi1=pi/2-phi0
      enorm=exp(-1.d0/(ffd-phi0)**2)

      do j=1,plat
         if( (rlat(j).gt.phi0).and.(rlat(j).lt.phi1) ) then
            uini(j)=umax * exp(-1.d0/(phi1-rlat(j))/(rlat(j)-phi0)) / enorm
         else
            uini(j)=0.d0
         endif
      enddo

c     vorini is the corresponding vorticity = -1/acosphi*d(cosphi*uini)/dphi
      do j=1,plat
         vorini(j) = uini(j)/radius * ( sinlat(j)/coslat(j)
     :           - (phi0+phi1-2*rlat(j))/(phi1-rlat(j))**2/(rlat(j)-phi0)**2 )
     :           + 2.0d0*Omega*sinlat(j)
      enddo
#endif

c     thini is the height in gradient wind balance with uini
c     (af+u*tanhphi)*u=dthini/dphi

      do j=1,plat
         snlat=sinlat(j)
         cslat=coslat(j)
         dthdphi(j) = - ( 2*omega*snlat*radius + uini(j)*snlat/cslat )*uini(j)
      enddo

c     integrate w.r.t phi

      thini(1)=0.d0
      do j=2,plat
         thini(j)=thini(j-1)+
     :           0.5d0*(dthdphi(j)+dthdphi(j-1))*(rlat(j)-rlat(j-1))
      enddo

c     Subtract mean thini from thini at each level
c     (mu goes from 1 to -1)

      do j=2,plat-2
         dmu(j)=0.5d0*(sinlat(j-1)-sinlat(j+1))
      enddo
      dmu(1)=0.5d0*(1.d0-sinlat(2))
      dmu(plat)=0.5d0*(sinlat(plat-1)-(-1.d0))
      thinimean=0.d0
      do j=1,plat
         thinimean=thinimean+thini(j)*dmu(j)*0.5d0
      enddo
      do j=1,plat
         thini(j)=thini(j)-thinimean
      enddo

!      write(*,*) ' -------------- vorini --------------- '
!      write(*,*) vorini

!      write(*,*) ' --------------  uini  --------------- '
!      write(*,*) uini

!      write(*,*) ' --------------  thini --------------- '
!      write(*,*) thini

      return
      end

