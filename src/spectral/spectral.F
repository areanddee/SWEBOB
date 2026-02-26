      subroutine spectral(afcx,sfcx)
      implicit none

#include <alp.h>
#include <mderiv.h>
#include <spectral.h>
#include <gaussian.h>
#include <scptrs.h>
#include <decomp.h>
#include <mpcluster.h>
c     Added by leo for output of sc
#include <io.h>
#include <modeltime.h>
#include <dims.h>
#include <timestep.h>
#include <timeint.h>
#include <physical.h>

c----------------------------------------
c     Local Declarations
c----------------------------------------

      REAL_TYPE afcx(0:1,nlat2*nanal*2*plev,mm2d,0:1,jelemd,0:P_NODE-1) ! fourier coefficients of non linear terms
      REAL_TYPE sfcx(0:1,nlat2*nsyn*2*plev,mm2d,0:1,jelemd,0:P_NODE-1) ! fourier coefficients of non linear terms

      INT_TYPE  m          ! the fourier wave number
      INT_TYPE  mch        ! there are two chunks of m for load balancing. mch is the chunk pointer
      INT_TYPE  mloc       ! wave numbers chunk based index
      INT_TYPE  nlt_p      ! points to the working position in the NLT spectral coefficients
                           ! based on the current working value of m
      INT_TYPE  sc_p       ! points to the working position in the state variable spectral coefficients,
                           ! based on the current working value of m

      INT_TYPE  ioe        ! odd even pointer
      INT_TYPE  ipe        ! indexes the process number
      INT_TYPE  ix         ! points to the working buffer of the ALP being computed on the fly
      
      INT_TYPE  je         ! local latitude tile index
      INT_TYPE  jeg        ! global latitude tile index
#if 1
      INT_TYPE  k, recnum
      ! Used to output forurier coeffs to file 44
      INT_TYPE fld_p,level
#endif

c----------------------------------------
c     Executable Statements
c----------------------------------------

      call zeroreal(nltsc,2*(plev*nnlt)*nvsc)
      call zeroreal(sfcx,sbuflen*P_NODE)

c      write(*,*)'---------------------------'
c      write(*,*)'Begin loop in m in spectral'
c      write(*,*)'---------------------------'

      do mch=0,mchmax(rank)
         do ioe=0,1

            mloc=ioe+1
            ix=0          ! P memory pointer for compute on fly

            do jeg=1,jelemg
               call loadalp(Pseed(1,0,jeg,ioe,mch),P(1,0,ix,jeg),mbeg(mch,rank)+ioe)
            end do

            do m=mbeg(mch,rank)+ioe,mend(mch,rank),2

               nlt_p=1+2*plev*nnlt*vscptr(m)
               sc_p =1+2*plev*nsp*scptr(m)

               do ipe=0,P_NODE-1
                  do jeg=jebeg(ipe),jeend(ipe)
                     je=jeg-jebeg(ipe)+1

                     if (m.ge.mbeg(mch,rank)+2) then
                         call genalp(P(1,0,0,jeg),
     $                               genp(1,1+vscptr(m)),
     $                               ix,
     $                               m)
                     end if

                     call analysis(afcx(0,1,mloc,mch,je,ipe),
     $                             nltsc(nlt_p),
     $                             P(1,0,ix,jeg),
     $                             gw(1,1,jeg),
     $                             m)
                  end do
               end do


      ! compute rhs of eqns of motion and advance state variables
      ! one timestep, returns u and v coefficients in nltsc

               call advance(nltsc(nlt_p),
     $                      sc(sc_p),
     $                      scm1(sc_p),
     $                      eps(1+vscptr(m)),
     $                      m)

               do ipe=0,P_NODE-1
                  do jeg=jebeg(ipe),jeend(ipe)
                     je=jeg-jebeg(ipe)+1
                     
                     ! go to fourier space: sfcx
                     call synthesis(nltsc(nlt_p),
     $                              sc(sc_p),
     $                              sfcx(0,1,mloc,mch,je,ipe),
     $                              P(1,0,ix,jeg),
     $                              m)
                  end do
               end do

               mloc=mloc+2
               ix=1-ix

            end do ! End loop on m
         end do ! End loop on ioe
      end do ! End loop on mch

c      write(*,*)'End loop in m in spectral'
c      write(*,*)'-------------------------'

#if 0
      ! Output fourier coefs to file 44 to compare with what is outputed 
      ! at begining of fourier

      ! fld_p: 1=vor,2=div,3=theta/phi,4=U,5=V
      fld_p=5
      level=1
c      write(MPI_UNIT,*)"START OF FOURIER:"
      write(44,*)"End of spectral:"
      do jeg=jebeg(rank),jeend(rank)
         je=jeg-jebeg(rank)+1
         call sfcdebug(sfcx,lat(1,jeg),je,fld_p,level)
      end do
      !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
#endif
#if 0

c level
      k=1
#if 0
      write(MPI_UNIT,*)"-----------------------------------------------------------------------------"
      write(MPI_UNIT,*)"SCM1(ie SC used for implicit) end of spectral.F, after ",ictime+1," steps"
      write(MPI_UNIT,*)"-----------------------------------------------------------------------------"
      write(MPI_UNIT,*)"  m   n    Vor SC/sqt2        Div SC/sqt2         Phi SC/sqt2"
      write(MPI_UNIT,*)"-----------------------------------------------------------------------------"
      write(MPI_UNIT,*)"k=",k
 
      do mch=0,mchmax(rank)
         do m=mbeg(mch,rank),mend(mch,rank)
            if (m.eq.0)then
            sc_p=1+2*nsp*plev*scptr(m)
            call scdebug(scm1(sc_p),m,1,k)
            endif
         end do
      end do
#endif
      write(MPI_UNIT,*)"DTEFF (multiplies the tendency)",dt2
      write(MPI_UNIT,*)"-----------------------------------------------------------------------------"
      write(MPI_UNIT,*)"SC (SCP1=SCM1+RHS)end of spectral.F, after ",ictime+1," steps"
      write(MPI_UNIT,*)"-----------------------------------------------------------------------------"
      write(MPI_UNIT,*)"  m   n    Vor SC/sqt2        Div SC/sqt2         Phi SC/sqt2"
      write(MPI_UNIT,*)"-----------------------------------------------------------------------------"
      write(MPI_UNIT,*)"k=",k
 
      do mch=0,mchmax(rank)
         do m=mbeg(mch,rank),mend(mch,rank)
            if (m.eq.0)then
            sc_p=1+2*nsp*plev*scptr(m)
            call scdebug(sc(sc_p),m,1,k)
            endif
         end do
      end do
      write(MPI_UNIT,*)"-----------------------------------------------------------------------------"
#endif

      end
