! =============================================
! Initialize for shallow water test case 1
! of Williamson, Drake et al. 
! Advection of the Cosine Bell
! =============================================

      subroutine initscg(ounit)
      implicit none

#include <dims.h>
#include <stptrs.h>
#include <scptrs.h>
#include <coord.h>
#include <decomp.h>
#include <physical.h>
#include <mpcluster.h>
#include <planet.h>
#include <io.h>

      REAL_TYPE phi(nlon,nlat2,0:1,plev,ielemd,jelemd)
      REAL_TYPE vor(nlon,nlat2,0:1,plev,ielemd,jelemd)
      REAL_TYPE div(nlon,nlat2,0:1,plev,ielemd,jelemd)

      REAL_TYPE uini(plat,plev),vorini(plat,plev),thini(plat,plev)

      REAL_TYPE vorsc(0:1,nsc*plev)  
      REAL_TYPE divsc(0:1,nsc*plev)  
      REAL_TYPE phisc(0:1,nsc*plev)  

      REAL_TYPE scg(0:1,nscg)
      REAL_TYPE fld_file,level_file,sqrt2

      INT_TYPE  k,ie,je,jeg
      INT_TYPE  i,j,jptr,ins
      INT_TYPE  sc_p,mch,m,n
      INT_TYPE  itime
      INT_TYPE  ounit               ! file output unit number

c-------------------------------------------------------------
c     Executable Statements
c-------------------------------------------------------------

      initphi(
      sqrt2=SQRT(2.0D0)
c
c     define uini and calculate vorini by diff wrt phi,
c     calculate dthetadphi from uini_z and integrate wrt phi -> thini,
c     convert vorini to ABSOLUTE vorticity:

      call inituth(uini,vorini,thini)
c
c     distribute vorini and thini among nodes and tiles
      do k=1,plev
         jptr=jbeg(rank)
         do jeg=jebeg(rank),jeend(rank) ! loop over elements
            je=jeg-jebeg(rank)+1
               do ie=1,ielem(jeg)
                  call initphi(phi(1,1,0,ie,je),
     $                         0.0D0,
     $                         coslat(jptr),
     $                         sinlat(jptr),
     $                         lon(1))

                  call initvordiv(vor(1,1,0,ie,je),
     $                            div(1,1,0,ie,je),
     $                            coslat(jptr),
     $                            sinlat(jptr),
     $                            lon(1))
                  enddo
               enddo
               jptr=jptr+1
            end do
         end do
      end do
 
      call physical_to_spectral(vor,vorsc,plev)
      call physical_to_spectral(div,divsc,plev)
      call physical_to_spectral(phi,phisc,plev)

c     cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc

      ! transform phy to sc

      do itime=0,1                  ! store two identical timelevels

         fld_file=vor_p             ! vorticity field
         do k=1,plev
            call sc_pgather(vorsc,scg,plev,k)
            level_file=k
            if (rank.eq.root) then
               write(ounit)level_file,fld_file   
               call writereal(scg,2*nscg,ounit)
            end if
         enddo

         fld_file=div_p             ! div field
         do k=1,plev
            call sc_pgather(divsc,scg,plev,k)
            level_file=k
            if (rank.eq.root) then
               write(ounit)level_file,fld_file     
               call writereal(scg,2*nscg,ounit)
            end if
         enddo

         fld_file=theta_p           ! theta/phi field
         do k=1,plev
            call sc_pgather(phisc,scg,plev,k)
            level_file=k
            if (rank.eq.root) then
               write(ounit)level_file,fld_file     
               call writereal(scg,2*nscg,ounit)
            end if
         enddo

      end do
      
      end






