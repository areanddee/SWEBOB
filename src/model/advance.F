#include <type.h>
      subroutine advance(nltsc,
     $                   sc,
     $                   scm1,
     $                   eps,
     $                   m)
      implicit none

!--------------------------------------------------------------------
!      Include Files
!--------------------------------------------------------------------
#include <dims.h>
#include <planet.h>
#include <nltptrs.h>
#include <stptrs.h>
#include <timestep.h>
#include <timeint.h>
#include <phibar.h>
#include <modeltime.h>
#include <hyper.h>

      INT_TYPE  m
      REAL_TYPE nltsc(0:1,nnlt,m:nn+1,plev)
      REAL_TYPE sc(0:1,nsp,m:nn,plev)
      REAL_TYPE scm1(0:1,nsp,m:nn,plev)
      REAL_TYPE eps(m:nn+1)

      INT_TYPE ic  ! re/im index
      INT_TYPE n   ! legendre order number
      INT_TYPE k   ! level index
      INT_TYPE l   ! state variable index

      REAL_TYPE thterm(0:1)
      REAL_TYPE vorterm(0:1)
      REAL_TYPE divterm(0:1)

      REAL_TYPE scp1(0:1,nsp,0:nn)

      REAL_TYPE w
      REAL_TYPE dt
      REAL_TYPE flap, ud8tmp, td8tmp, ud8cor, td8cor
      REAL_TYPE Sinv
      REAL_TYPE Sm, sqrt2

c----------------------------------------
c     Executable Statements
c----------------------------------------

      sqrt2=SQRT(2.0d0)
      dt=dt2/2.d0
      w = m

      do k=1,plev

         do n=m,nn

            flap        =  (n*(n+1))/(Radius*Radius)
            ud8tmp      =  ud8fac(n)
            td8tmp      =  td8fac(n)
            td8cor      =  1.D0/( 1.D0+dt2*td8tmp )
            ud8cor      =  1.D0/( 1.D0+dt2*ud8tmp )
            Sinv        =  1.0d0 / ( 1.0d0 + ud8cor*td8cor*flap*PhiBar*dt*dt )
            Sm          =  ( 1.0d0 - ud8cor*td8cor*flap*PhiBar*dt*dt )

            if (n.eq.m) then
               thterm(0)  =  w*nltsc(1,c_p,n,k)-n*eps(n+1)*nltsc(0,d_p,n+1,k) - td8tmp*scm1(0,theta_p,n,k)
               thterm(1)  = -w*nltsc(0,c_p,n,k)-n*eps(n+1)*nltsc(1,d_p,n+1,k) - td8tmp*scm1(1,theta_p,n,k)

               divterm(0) = -w*nltsc(1,b_p,n,k)-n*eps(n+1)*nltsc(0,a_p,n+1,k) + flap*nltsc(0,e_p,n,k) - ud8tmp*scm1(0,div_p,n,k)
               divterm(1) =  w*nltsc(0,b_p,n,k)-n*eps(n+1)*nltsc(1,a_p,n+1,k) + flap*nltsc(1,e_p,n,k) - ud8tmp*scm1(1,div_p,n,k)

               vorterm(0) =  w*nltsc(1,a_p,n,k)-n*eps(n+1)*nltsc(0,b_p,n+1,k) - ud8tmp*scm1(0,vor_p,n,k)
               vorterm(1) = -w*nltsc(0,a_p,n,k)-n*eps(n+1)*nltsc(1,b_p,n+1,k) - ud8tmp*scm1(1,vor_p,n,k)

            else
               thterm(0)  =  w*nltsc(1,c_p,n,k)-n*eps(n+1)*nltsc(0,d_p,n+1,k) +
     $                                        (n+1)*eps(n)*nltsc(0,d_p,n-1,k) - td8tmp*scm1(0,theta_p,n,k)
               thterm(1)  = -w*nltsc(0,c_p,n,k)-n*eps(n+1)*nltsc(1,d_p,n+1,k) +
     $                                        (n+1)*eps(n)*nltsc(1,d_p,n-1,k) - td8tmp*scm1(1,theta_p,n,k)

               divterm(0) = -w*nltsc(1,b_p,n,k)-n*eps(n+1)*nltsc(0,a_p,n+1,k) +
     $                                        (n+1)*eps(n)*nltsc(0,a_p,n-1,k) + flap*nltsc(0,e_p,n,k) - ud8tmp*scm1(0,div_p,n,k)
               divterm(1) =  w*nltsc(0,b_p,n,k)-n*eps(n+1)*nltsc(1,a_p,n+1,k) +
     $                                        (n+1)*eps(n)*nltsc(1,a_p,n-1,k) + flap*nltsc(1,e_p,n,k) - ud8tmp*scm1(1,div_p,n,k)

               vorterm(0) =  w*nltsc(1,a_p,n,k)-n*eps(n+1)*nltsc(0,b_p,n+1,k) +
     $                                        (n+1)*eps(n)*nltsc(0,b_p,n-1,k) - ud8tmp*scm1(0,vor_p,n,k)
               vorterm(1) = -w*nltsc(0,a_p,n,k)-n*eps(n+1)*nltsc(1,b_p,n+1,k) +
     $                                        (n+1)*eps(n)*nltsc(1,b_p,n-1,k) - ud8tmp*scm1(1,vor_p,n,k)

            end if

            scp1(0,vor_p,n)=scm1(0,vor_p,n,k)+dt2*ud8cor*vorterm(0)
            scp1(1,vor_p,n)=scm1(1,vor_p,n,k)+dt2*ud8cor*vorterm(1)

            scp1(0,div_p,n)=Sinv*(Sm*scm1(0,div_p,n,k)
     $           +dt2*ud8cor*(divterm(0) + flap*(td8cor*dt*thterm(0) + scm1(0,theta_p,n,k) )))
            scp1(1,div_p,n)=Sinv*(Sm*scm1(1,div_p,n,k)
     $           +dt2*ud8cor*(divterm(1) + flap*(td8cor*dt*thterm(1) + scm1(1,theta_p,n,k) )))

            scp1(0,theta_p,n)=Sinv*(Sm*scm1(0,theta_p,n,k)
     $           +dt2*td8cor*(thterm(0) - PhiBar*(ud8cor*dt*divterm(0) + scm1(0,div_p,n,k) )))
            scp1(1,theta_p,n)=Sinv*(Sm*scm1(1,theta_p,n,k)
     $           +dt2*td8cor*(thterm(1) - PhiBar*(ud8cor*dt*divterm(1) + scm1(1,div_p,n,k) )))

         end do ! Loop in n

         ! Time Filter

         do n=m,nn
#if 1
            if (ictime.ne.0) then  
               do l=1,nsp
                  do ic=0,1
                     scm1(ic,l,n,k)=(1.0d0-2.d0*tfc)*sc(ic,l,n,k) + 
     &                    tfc*(scm1(ic,l,n,k) + scp1(ic,l,n))
                  end do
               end do
            end if
#endif

            sc(0,vor_p,n,k)=scp1(0,vor_p,n)
            sc(1,vor_p,n,k)=scp1(1,vor_p,n)

            sc(0,div_p,n,k)=scp1(0,div_p,n)
            sc(1,div_p,n,k)=scp1(1,div_p,n)

            sc(0,theta_p,n,k)=scp1(0,theta_p,n)
            sc(1,theta_p,n,k)=scp1(1,theta_p,n)

         end do

         ! compute u and v from absvor and div

         call blduv(sc(0,1,m,k),
     $              nltsc(0,1,m,k),
     $              eps,
     $              m)

      end do     ! end loop over levels

      end




