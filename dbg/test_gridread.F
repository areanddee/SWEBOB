      program test_gridread
c
c     Minimal MPI test: read grid file on root, broadcast to all ranks.
c     Uses the same headers and broadcast wrappers as the model.
c
c     Build:
c       cd swbob/src/include
c       sed 's/XNPES/4/; s/XPLON/256/; s/XPLEV/1/' params.h.temp > params.h
c       cd ../../tests
c       make
c
c     Run:
c       mpirun -np 4 ./test_gridread
c
      implicit none
#include <type.h>
#include <dims.h>
#include <multinode.h>

      REAL_TYPE colatitude(plat/2)
      REAL_TYPE gausswt(plat/2)
      INT_TYPE  plonmax_local(jelemg)
      INT_TYPE  j, jj, jeg, ierr, iunit
      character*80 grdfile

      INT_TYPE nThreads

c     ---- Initialize MPI ----
      call initmp(P_NODE, rank, root, nThreads)

      if (rank.eq.root) then
         write(*,*) 'test_gridread: nproc=', P_NODE
         write(*,*) 'test_gridread: plon=', plon, ' plat=', plat
         write(*,*) 'test_gridread: plat/2=', plat/2
         write(*,*) 'test_gridread: jelemg=', jelemg
      end if

c     ---- Sync before grid read ----
#if defined(MPI)
      call MPI_Barrier(comm, ierr)
#endif

c     ---- Read grid on root ----
      grdfile = '../grids/GRID.T85'

      if (rank.eq.root) then
         write(*,*) 'Root: reading ', grdfile
         open(UNIT=10, FILE=grdfile, FORM='formatted',
     $        STATUS='old', IOSTAT=ierr)
         if (ierr.ne.0) then
            write(*,*) 'ERROR: cannot open ', grdfile
            call haltmp('cannot open grid file')
         end if
         do j = 1, plat/2
            read(10,100) jj, colatitude(j), gausswt(j)
 100        format(i4, 1x, e27.17, 1x, e27.17, 1x, i6)
         end do
         do jeg = 1, jelemg
            read(10,200) jj, plonmax_local(jeg)
 200        format(i4, 1x, i4)
         end do
         close(10)
         write(*,*) 'Root: read complete'
         write(*,*) '  colat(1)  =', colatitude(1)
         write(*,*) '  colat(N)  =', colatitude(plat/2)
         write(*,*) '  gausswt(1)=', gausswt(1)
      end if

c     ---- Broadcast (same calls as gridfile.F) ----
      if (rank.eq.root) write(*,*) 'Broadcasting colatitude...'
      call broadcastreal(colatitude, plat/2)

      if (rank.eq.root) write(*,*) 'Broadcasting gausswt...'
      call broadcastreal(gausswt, plat/2)

      if (rank.eq.root) write(*,*) 'Broadcasting plonmax...'
      call broadcastintarray(plonmax_local, jelemg)

c     ---- Verify on all ranks ----
#if defined(MPI)
      call MPI_Barrier(comm, ierr)
#endif

      write(*,*) 'Rank', rank, ': colat(1)=', colatitude(1),
     $     ' colat(N)=', colatitude(plat/2)

c     ---- Clean exit ----
      call haltmp('test_gridread complete')

      end
