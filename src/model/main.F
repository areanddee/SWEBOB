      ! ===========================================================
      !
      ! BOB is a multilayer shallow water equation model which
      ! uses the spherical harmonic transform method. BOB
      ! is designed to run efficiently on a cluster of multiprocessors.
      !
      ! BOB's novel features include
      !
      !  * cache blocking
      !
      !  * compute on the fly Associated Legendre Polynomials to
      !    shrink BOB's memory footprint
      !
      !  * BOB is enabled for what we call the Multi-Thread Under
      !    Message Passing (MThuMP) programming model using
      !    industry standard Open-MP directives and MPI message
      !    passing calls.
      !
      !  * The spherical harmonic transforms are message-parallelized 
      !    using a standard load-balanced transpose of folded wave-numbers
      !    and latitude pairs.
      !  
      !  * BOB is reduced Gaussian grid enabled.
      ! 
      !  * BOB is semi-implicit enabled.
      !  
      !  * BOB stands for "Built on Beowulf"!
      ! 
      !  Questions or problems with BOB should be addressed to
      !  Rich Loft, loft@ncar.ucar.edu. We are interested in your 
      !  experiences and ideas,  but the user should be aware that BOB is 
      !  What You See Is What You Get (WYSIWYG) software.
      !  
      ! ===========================================================
      !
      !  Update: August 2002
      !  Current version maintained by Richard Scott at Columbia University
      !  Contact scott@appmath.columbia.edu
      !
      ! ===========================================================
      
       program main
       implicit none

#include <params.h>
#include <mpcluster.h>
#include <modeltime.h>
#include <timeint.h>
#include <timestep.h>
#include <spectral.h>
#include <fields.h>
#include <io.h>
c  #define MPI_UNIT       99
#include <timer.h>

      INT_TYPE  itime            ! time step index
      INT_TYPE  itime0           ! initial timestep index
                                 ! itime0=0 for initial run
                                 ! itime0=1 for restart run

      ! ===========================================================
      !  External Functions and Routines
      ! ===========================================================

      INT_TYPE  timeinit         ! -> main calls timeinit,
                                 ! an integer function that initializes
                                 ! timestepping info and returns itime0
      external  timeinit       

      external  initmp           ! -> main calls initmp,
                                 ! a subroutine that initializes the parallel
                                 ! region

      external  sht              ! -> main calls sht,
                                 ! sht performs one timestep of 
                                 ! the spherical harmonic transform

      external  output           ! -> main calls output,
                                 ! which outputs restart and diagnostic
                                 ! files at appropriate times 
 
      external  timeadvance      ! -> main calls timeadvance,
                                 ! timeadvance advances the model time

      external  haltmp           ! -> main calls haltmp,
                                 ! which terminates the parallel execution of
                                 ! the model.

      ! ===========================================================
      ! Start Multi-Process Parallel Region
      ! This *must* be the first thing we do.
      ! ===========================================================

      call initmp(P_NODE,rank,root,nThreads) 

      ! ===========================================================
      ! Initialize timers
      ! ===========================================================

      call initperf()

      ! ===========================================================
      ! Initialize the model
      ! ===========================================================
    
      call initmodel()
      call hyper

      ! ===========================================================
      ! Timestep loop: we compute 0,ntimestep+1 timestep
      ! for an initial run, and 1,ntimestep+1 for a restart.
      !
      ! Compute one more iteration than asked for
      ! so that the physical fields for t+ntimestep*timestep
      ! are computed.
      ! ===========================================================

      itime0=timeinit()

      call timer_start(5)
      do itime=itime0,ntimestep+1

c        Put in modeltime.h to keep track of time in subroutines    
         ictime=itime

         ! ===========================================================
         ! Perform one spherical harmonic transform cycle
         ! ===========================================================

         call sht()

         ! ===========================================================
         ! Do output of restart and diagnostic quantities at appropriate
         ! Intervals.
         ! ===========================================================

         call output(itime)

         ! ===========================================================
         ! Advance the model time, and adjust the time integration technique
         ! if applicable.
         ! ===========================================================

         call timeadvance()      

      end do ! itime=itime0,ntimestep+1
      call timer_stop(5)

      ! ===========================================================
      ! Print performance statistics
      ! ===========================================================

      call perfstats()

      ! ===========================================================
      ! End Multi-Processes Parallel region.
      ! This *must* be the last thing we do.
      ! ===========================================================

      call haltmp('end of BOB')

      end










