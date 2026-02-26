#ifndef COORD_H_
#define COORD_H_

#include <dims.h>

      INT_TYPE  plonmax(jelemg)       ! spacing between longitudes

      REAL_TYPE colatitude(plat/2)    ! colatitudes 
      REAL_TYPE gausswt(plat/2)       ! gaussian weights 

      REAL_TYPE coslat(plat)          ! cosine of latitudes

      common /coord/ plonmax,colatitude,gausswt,coslat

#endif
