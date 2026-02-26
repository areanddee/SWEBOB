      subroutine BroadcastChar(buf,len)
      implicit none

#include <multinode.h>

      character*(*) buf
      integer len

#if defined(MPI)
      integer ierr
      call MPI_Bcast(buf,
     $               len,
     $               char_t,
     $               root,
     $               comm,
     $               ierr)
#endif

      end



