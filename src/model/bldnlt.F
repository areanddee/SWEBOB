      subroutine bldnlt(phy,
     $                  nlt,
     $                  lat,
     $                  lon)
      implicit none

#include <type.h>
#include <dims.h>
#include <stptrs.h>
#include <nltptrs.h>

      REAL_TYPE phy(nlon,nlat2,nphy,0:1,plev)
      REAL_TYPE nlt(nlon,nlat2,nnlt,0:1,plev)
      REAL_TYPE lat(nlat2)
      REAL_TYPE lon(nlon)

      INT_TYPE i,j,k,ins
      REAL_TYPE cslat(nlat2)

c----------------------------------------
c     Executable Statements
c---------------------------------------- 

      do j=1,nlat2
         cslat(j)=COS(lat(j))
      end do

      do k=1,plev
         do ins=0,1
            do j=1,nlat2
               do i=1,nlon
                  nlt(i,j,a_p,ins,k)=phy(i,j,u_p,ins,k)*phy(i,j,vor_p,ins,k)

                  nlt(i,j,b_p,ins,k)=phy(i,j,v_p,ins,k)*phy(i,j,vor_p,ins,k)

                  nlt(i,j,c_p,ins,k)=phy(i,j,u_p,ins,k)*phy(i,j,phi_p,ins,k)

                  nlt(i,j,d_p,ins,k)=phy(i,j,v_p,ins,k)*phy(i,j,phi_p,ins,k)

                  nlt(i,j,e_p,ins,k)=(phy(i,j,u_p,ins,k)*phy(i,j,u_p,ins,k)+
     $                                phy(i,j,v_p,ins,k)*phy(i,j,v_p,ins,k))
     $                                /(2.0d0*cslat(j)*cslat(j))

                  nlt(i,j,f_p,ins,k)=0.0d0
               end do
            end do
         end do
      end do

      end 

















