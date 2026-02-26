      subroutine sfout(phyg_z,phyg_t,phyg_u,icountp)
      implicit none

#include <io.h>                
#include <dims.h>              
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
c     Local declarations
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc

      INT_TYPE  navu
      external  navu

      INT_TYPE  lenchr
      external  lenchr

      character*60 stub_z,sffile_z
      character*60 stub_t,sffile_t
      character*60 stub_u,sffile_u
      character*4  tail,tail_lj
      INT_TYPE  ounit,ierr,icountp
      real*8 phyg_z (plon,plat,plev)    
      real*8 phyg_t (plon,plat,plev)    
      real*8 phyg_u (plon,plat,plev)    
      real*4 phyg_z4 (plon,plat,plev)    
      real*4 phyg_t4 (plon,plat,plev)    
      real*4 phyg_u4 (plon,plat,plev)    

      INT_TYPE  i,j,k

ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
c     Executable statements
ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc

      ! Build file name caseid.x.iexp

      stub_z=caseid(1:lenchr(caseid))//'.z.'
      stub_t=caseid(1:lenchr(caseid))//'.t.'
      stub_u=caseid(1:lenchr(caseid))//'.u.'
      write(tail,1)icountp
 1    format(i4)
      call ljust0(tail,tail_lj)
      sffile_z=stub_z(1:lenchr(stub_z))//tail_lj(1:lenchr(tail_lj))
      sffile_t=stub_t(1:lenchr(stub_t))//tail_lj(1:lenchr(tail_lj))
      sffile_u=stub_u(1:lenchr(stub_u))//tail_lj(1:lenchr(tail_lj))

      do k=1,plev
         do j=1,plat
            do i=1,plon
               phyg_z4(i,j,k)=real(phyg_z(i,j,k))
               phyg_t4(i,j,k)=real(phyg_t(i,j,k))
               phyg_u4(i,j,k)=real(phyg_u(i,j,k))
            enddo
         enddo
      enddo

      ounit=navu()
      open(unit=ounit,
     $     file=sffile_z,
     $     form="UNFORMATTED",
     $     status="UNKNOWN",
     $     iostat=ierr)
c      call writereal(phyg_z,plon*plat*plev,ounit)
      call writespreal(phyg_z4,plon*plat*plev,ounit)
      close(ounit)

      ounit=navu()
      open(unit=ounit,
     $     file=sffile_t,
     $     form="UNFORMATTED",
     $     status="UNKNOWN",
     $     iostat=ierr)
c      call writereal(phyg_t,plon*plat*plev,ounit)
      call writespreal(phyg_t4,plon*plat*plev,ounit)
      close(ounit)

      ounit=navu()
      open(unit=ounit,
     $     file=sffile_u,
     $     form="UNFORMATTED",
     $     status="UNKNOWN",
     $     iostat=ierr)
c      call writereal(phyg_u,plon*plat*plev,ounit)
      call writespreal(phyg_u4,plon*plat*plev,ounit)
      close(ounit)

      end
