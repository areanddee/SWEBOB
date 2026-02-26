      subroutine initio
      implicit none

#include <io.h>
#include <modeltime.h>
#include <mpcluster.h>
#include <dims.h>

      INT_TYPE  navu
      external  navu

      INT_TYPE  lenchr
      external  lenchr
      external  broadcastchar

      INT_TYPE  ierr        ! file io error flag
      character*80 msg      ! file io error message

      character*1 trunc
      character*80 stub
      character*5 tail,tail_lj
      character*80 proclogfile
      character*80 zavgfile

      ! scale I/O frequencies
      ! if rstfreq or zavgfreq are negative, 
      ! interpret ABS value as number of days
      
      if (rstfreq.lt.0) then
         rstfreq = -nspday*rstfreq
      end if

      if (zavgfreq.lt.0) then
         zavgfreq = -nspday*zavgfreq
      end if

      call broadcastint(rstfreq,1)
      call broadcastint(zavgfreq,1)
      call broadcastchar(caseid,len(caseid))

c -----------------------------------
c Code to initialize test case string
c ----------------------------------
      call tailstrip(caseid,tc)
      print *,tc(1:len(tc))

      stub="./proclog_"//caseid(1:lenchr(caseid))
      write(tail,1)rank
 1    format(i4)
      call ljust(tail,tail_lj)
      proclogfile=stub(1:lenchr(stub))//'.'//tail_lj(1:lenchr(tail_lj))
      open(unit=MPI_UNIT,
     $     file=proclogfile,
     $     form='formatted')
      write(MPI_UNIT,*) "Log File for Process",rank

      write(MPI_UNIT,9000)
 9000 format("")
      write(MPI_UNIT,9010)
 9010 format("------------io control data---------------")
      write(MPI_UNIT,9030)rstfreq
 9030 format(" restart tape write frequency       = ",i8)
      write(MPI_UNIT,9040)zavgfreq
 9040 format(" zoanl average write frequency       = ",i8)
      write(MPI_UNIT,9070)
 9070 format("-------------------------------------------")

c     Open files for zonal averages:

      stub=caseid(1:lenchr(caseid))//'.zavg'
      zavgfile=stub(1:lenchr(stub))

      open(unit=26,
     $     file=zavgfile(1:lenchr(zavgfile))//'.u',
     $     form="UNFORMATTED",
     $     status="UNKNOWN",
     $     iostat=ierr)

      open(unit=27,
     $     file=zavgfile(1:lenchr(zavgfile))//'.v',
     $     form="UNFORMATTED",
     $     status="UNKNOWN",
     $     iostat=ierr)

      open(unit=28,
     $     file=zavgfile(1:lenchr(zavgfile))//'.t',
     $     form="UNFORMATTED",
     $     status="UNKNOWN",
     $     iostat=ierr)

      end
