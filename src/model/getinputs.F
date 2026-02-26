      subroutine getinputs()
      implicit none

#include <modelctl.h>
#include <io.h>
#include <mpcluster.h>

      namelist /modelnl/ ctitle,        ! model run title
     $                   caseid,        ! case id 
     $                   nspday,        ! number of steps per day
     $                   ntimestep,     ! number of timesteps to take
     $                   inifile,       ! initial file name
     $                   rstfreq,       ! restart file frequency
     $                   zavgfreq       ! zonal average sampling frequency

      if (rank.eq.root) then
         read (5,modelnl)
      end if

      ! scale/initialize planet data

      call initio()

      call initplanet()

      call initmodelctl()

      end 
