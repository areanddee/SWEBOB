       subroutine output(itime)
       implicit none

#include <type.h>
#include <io.h>

       INT_TYPE itime

#if 0
       call restart(itime)
#endif

       call diag(itime)

       ! print out norm stats for the standard
       ! shallow water test cases.
       ! Note: the test case name for shallow water, abbreviated by sw
       ! is assumed embedded in the caseid...

       if ( tc(1:2) == "sw") then
          call stats()
       end if

       end 

