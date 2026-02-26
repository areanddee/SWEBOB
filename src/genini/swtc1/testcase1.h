#ifndef _TESTCASE1_
#define _TESTCASE1_
#include <type.h>
#include <constant.h>
#include <planet.h>

c ===============================================
c    Shallow Water Test Case 1 
c    Parameters for Advection of the Cosine Bell 
c ===============================================

      REAL_TYPE  h0     ! height of cosine bell in meters
      REAL_TYPE  PhiBar ! mean geopotential height h0*Gravity
      REAL_TYPE  rr     ! radius of cosine bell
      REAL_TYPE  latc0  ! Initial latitude of cosine bell center
      REAL_TYPE  lonc0  ! Initial longitude of cosine bell center
      REAL_TYPE  u0     ! advecting wind velocity


      parameter(h0 = 1000.0D0)
      parameter(PhiBar = h0*Gravity)
      parameter(rr = 1.0/3.0)
      parameter(latc0 = 0.0D0)
      parameter(lonc0 = 1.5D0*PI)
      parameter(u0    = 2.0D0*PI*Radius/(12.0*SecPerDay)) 

#endif
