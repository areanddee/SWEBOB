#ifndef PLANET_H_
#define PLANET_H_

#ifndef EARTH
#define EARTH
#endif

#include <type.h>
#include <constants.h>

      REAL_TYPE Radius
      REAL_TYPE Gravity
      REAL_TYPE LengthOfDay

      REAL_TYPE SecPerDay
      REAL_TYPE Omega 
      REAL_TYPE Alpha  ! angle of wind advection rel. to equator (defined not zero in some testcases)

      parameter(Radius      = 6.37122D6,             ! radius of earth (m)
     $          Gravity     = 9.80616D0,               ! earth surface gravity (m/s^2)
     $          LengthOfDay = 24.0D0 )  !  2.0*Pi/(.262512))      ! earth day (hrs)

      parameter(Alpha = 0.0D0)
ccc      parameter(Alpha = PI/4.0D0)

      parameter(SecPerDay=3600.0d0*LengthOfDay,
     $          Omega=7.292D-5)
c     $          Omega=(2.0d0*Pi)/SecPerDay)

 
#endif
