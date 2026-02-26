      subroutine sf_diag(icountp)
      implicit none

#include <fields.h>          
#include <physical.h>        
#include <decomp.h>          
#include <mpcluster.h>       

      real*8 physf_node_z(nlon*nlat2*2*plev,ielemd,jelemd)    
      real*8 physf_node_t(nlon*nlat2*2*plev,ielemd,jelemd)    
      real*8 physf_node_u(nlon*nlat2*2*plev,ielemd,jelemd)    
      real*8 phyg_z(plon,plat,plev)
      real*8 phyg_t(plon,plat,plev)
      real*8 phyg_u(plon,plat,plev)
      INT_TYPE  je,jeg,ie,icountp,j

ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
c     Executable statements
ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc

      do jeg=jebeg(rank),jeend(rank)
         je=jeg-jebeg(rank)+1
         do ie=1,ielem(jeg)
            call bldsf(phy(1,1,1,ie,je),
     $           physf_node_z(1,ie,je),
     $           physf_node_t(1,ie,je),
     $           physf_node_u(1,ie,je),
     $                   cslat(1,jeg),
     $                   snlat(1,jeg))

         end do
      end do

      ! gather them together on the root node:

      call sf_pgather(physf_node_z, phyg_z, plev)
      call sf_pgather(physf_node_t, phyg_t, plev)
      call sf_pgather(physf_node_u, phyg_u, plev)

      if(rank.eq.root)then
         call sfout(phyg_z,phyg_t,phyg_u,icountp)
      end if

      end


