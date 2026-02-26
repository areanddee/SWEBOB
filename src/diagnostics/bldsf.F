      subroutine bldsf(phy,
     $     physf_node_z,physf_node_t,physf_node_u,
     $     cslat,snlat)

c     CALLED BY: sf_diag.F

      implicit none

#include <diag.h>            
#include <dims.h>            
#include <stptrs.h>          
#include <diagptrs.h>
#include <planet.h>

      real*8 physf_node_z(nlon,nlat2,0:1,plev)
      real*8 physf_node_t(nlon,nlat2,0:1,plev)
      real*8 physf_node_u(nlon,nlat2,0:1,plev)

      real*8 phy(nlon,nlat2,nphy,0:1,plev)
      real*8  cslat(nlat2),snlat(nlat2)
      real*8 u,v

      INT_TYPE i,j,k,ins

      do k=1,plev
         do ins=0,1
            do j=1,nlat2
               do i=1,nlon
                  
                  u    =phy(i,j,u_p    ,ins,k)/cslat(j)
                  physf_node_u(i,j,ins,k) = u

                  physf_node_z(i,j,0,k) = phy(i,j,vor_p,0,k)
     :                 -2.0d0*Omega*snlat(j)
                  physf_node_z(i,j,1,k) = phy(i,j,vor_p,1,k)
     :                 +2.0d0*Omega*snlat(j)

                  physf_node_t(i,j,ins,k) = phy(i,j,theta_p,ins,k)

               end do
            end do
         end do
      end do

      end 

















