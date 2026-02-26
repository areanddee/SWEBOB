      subroutine zavg_diag()
      implicit none

#include <diag.h>
#include <decomp.h>
#include <fields.h>
#include <physical.h>
#include <mpcluster.h>
#include <fft.h>

      REAL_TYPE zon_node  (nlat2*2*plev*nzavg,jelemd)    ! nodal zonal averages
      INT_TYPE  je,jeg,ie
      REAL_TYPE rlonmax

c      write(*,*)"zavg_diag: phy(1,1,3,1,1)",phy(1,1,3,1,1)
      write(*,*)"zavg_diag: phy(1,1,3,1,1)"

#if 0
      ! zero out nodal zonal average arrays

      call zeroreal(zon_node  ,jelemd*nlat2*2*plev*nzavg)

      ! construct operators and zonally averaged

      do jeg=jebeg(rank),jeend(rank)
         je=jeg-jebeg(rank)+1
         do ie=1,ielem(jeg)
            call bldzavg(phy(1,1,1,ie,je),
     $                   zon_node(1,je),
     $                   cslat(1,jeg),
     $                   lonmax(je),
     $                   nzavg)
         end do
      end do

      ! scale zon_node by 1/lonmax

      do jeg=jebeg(rank),jeend(rank)
         je=jeg-jebeg(rank)+1
         rlonmax=1.0d0/lonmax(je)
         call scal(nlat2*2*plev*nzavg, rlonmax, zon_node(1,je), 1)
      end do

c      write(*,*)"After scal: zon_node(33,1)",zon_node(33,1)

      ! gather them together on the root node

      call zavg_pgather(zon_node, zon, plev*nzavg)

c      write(*,*)"zavg_diag: zon(1,1,3)",zon(1,1,3)
#endif
      end


