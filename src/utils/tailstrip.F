! =============================================================
! A routine useful in stripping tails from filenames, etc.
! =============================================================

      subroutine tailstrip(name,tail)
      implicit none
C------------------------------Arguments--------------------------------
C
C Input
C
      character*(*) name       ! Input character string
C
C Output
C
      character*(*) tail        ! Returned character string between first two dots found
C
C---------------------------Local variables-----------------------------
C
      integer i               ! Loop index
      integer istart, iend    ! start and end characters of 
C
C-----------------------------------------------------------------------
C
C Find first . character in string
C
      istart = 1
      do i = 1,len( name )
        if (name(i:i).eq.'.') then
           istart = i+1
           go to 10
       end if
      end do
 10   continue

C
C Find second . character in string
C

      iend = istart
      do i=istart,len(name)
        if (name(i:i).eq.'.') then
           iend = i-1
           go to 20
        endif
      end do
      if (iend .eq. istart) iend = len(name)
 20   continue

      tail(1:(iend-istart+1))=name(istart:iend)

      return
      end
