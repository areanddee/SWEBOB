      subroutine bldzavg(phy,
     $                   zon_node,
     $                   cslat,
     $                   nzavg)
      implicit none

#include <dims.h>
#include <stptrs.h>
#include <diagptrs.h>

      INT_TYPE  nzavg
      REAL_TYPE phy(nlon,nlat2,nphy,0:1,plev)
      REAL_TYPE zon_node(nlat2,0:1,plev,nzavg)
      REAL_TYPE cslat(nlat2)

      REAL_TYPE u,v,theta

      INT_TYPE i,j,k,ins

      do k=1,plev
         do ins=0,1
            do j=1,nlat2
               do i=1,nlon
                  u    =phy(i,j,u_p    ,ins,k)/cslat(j)
                  v    =phy(i,j,v_p    ,ins,k)/cslat(j)
                  theta=phy(i,j,theta_p,ins,k)
                   
                  zon_node(j,ins,k,uzon_p)   = zon_node(j,ins,k,uzon_p)   + u
                  zon_node(j,ins,k,vzon_p)   = zon_node(j,ins,k,vzon_p)   + v
                  zon_node(j,ins,k,ptzon_p)  = zon_node(j,ins,k,ptzon_p)  + theta
                  zon_node(j,ins,k,kezon_p)  = zon_node(j,ins,k,kezon_p)  + 0.50d0*(u**2 + v**2)
                  zon_node(j,ins,k,ptflux_p) = zon_node(j,ins,k,ptflux_p) + v*theta
                  zon_node(j,ins,k,amflux_p) = zon_node(j,ins,k,amflux_p) + u*v*cslat(j)

               end do
            end do
         end do
      end do


      end 

















