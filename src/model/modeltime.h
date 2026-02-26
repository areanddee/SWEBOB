#ifndef MODELTIME_H_
#define MODELTIME_H_

#include <type.h>

      INT_TYPE  ntimestep        ! number of timesteps to integrate
      INT_TYPE  nspday           ! number of timesteps per day
      INT_TYPE  ictime           ! keeps track of the numer of steps

      REAL_TYPE time_current     ! the current  model time
      REAL_TYPE time_start       ! the starting model time for this run
      REAL_TYPE time_stop        ! the stopping model time for this run
      REAL_TYPE time_advance     ! the advance of model time for this run

      common /modeltime/time_current, time_start, time_stop, time_advance, 
     $                  ntimestep, nspday,ictime

#endif
