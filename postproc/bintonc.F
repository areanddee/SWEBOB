! =========================================================
!     converts a 2-D BOB binary file to a 2-D netcdf file
! =========================================================

      program bintonc
      ! =========================================
      use typeSizes
      ! =========================================
      use netcdf
      ! =========================================
      implicit none
#include <dims.h>
#include <constants.h>
#include <io.h>                

      INT_TYPE iunit
      INT_TYPE i,j,k
      INT_TYPE jj
      INT_TYPE iframe
      INT_TYPE ierr

      ! netCDF related variables
      INT_TYPE ncFileID
      INT_TYPE latDimID, lonDimID, levDimID
      INT_TYPE intVarID, latVarID, lonVarID, levVarID
      real*4   fillVal

      REAL_TYPE dx
      REAL_TYPE gausswt(plat)
      REAL_TYPE colatitude(plat)

      real*4  lon(plon)
      real*4  lat(plat)
      real*4  deglon(plon)
      real*4  deglat(plat)
      real*4  fld3d(plon,plat,plev)


      INT_TYPE startframe
      INT_TYPE endframe

      character*80  fldname
      character*80  stub, grdfile, tail, tail_lj
      character*80  filestub, filename
      character*80  ncfilename
      character*4   filetail,str,str_lj
      character*1   trunc

      INT_TYPE  navu
      external  navu

      INT_TYPE  lenchr
      external  lenchr

      ! ================================
      ! get a dedicated unit number
      ! ================================

      iunit=navu()

      ! ================================
      ! initialize start and end frame 
      ! numbers and file stub.
      ! ================================

      startframe = 1
      endframe   = 10*24
      filestub   = "../jobs/test1.bti.T85/test1.bti.T85.z"
      fldname    = "zeta"

      ! ================================
      ! initialize lon and latitude:
      !
      ! build the grid file name,
      ! read in latitude...
      ! compute longitude
      ! ================================

      stub="../grids/GRID"
      trunc="T"
      write(tail,1)mm
 1    format(i4)
      call ljust(tail,tail_lj)
      grdfile=stub(1:lenchr(stub))//'.'//trunc//tail_lj(1:lenchr(tail_lj))

      print *,grdfile

      open(UNIT   = iunit,
     $     FILE   = grdfile,
     $     FORM   = 'formatted',
     $     STATUS = 'old',
     $     IOSTAT = ierr)

      if (ierr.eq.0) then
         do j=1,plat/2
            read(iunit,10)jj,colatitude(j),gausswt(j)
 10         format(i4,1x,e27.17,1x,e27.17,1x,i6)
         end do

         close(iunit)
      else
         print *,"error reading gridfile"
         stop
      end if


      ! =============================================
      ! Lat and long are assumed degrees north/east
      ! =============================================

      dx=(2.0d0*Pi)/plon  ! compute longitude spacing
      do i=1,plon
         lon(i)=(i-1)*dx ! compute nodal longitudes in rad
         deglon(i) = lon(i)/degrad - 180.0
      end do

      do j=1,plat/2
         lat(j)=(Pi/2.0d0) - colatitude(j)
         deglat(j) = lat(j)/degrad
         deglat(plat-j+1) = -deglat(j)
      end do

      do i=1,plon
         print *,deglon(i)
      end do

      do j=1,plat
         print *,deglat(j)
      end do

      ! ================================
      ! Loop over files to process...
      ! ================================

      do iframe=startframe,endframe

         ! ================================
         ! build file name from stub...
         ! ================================

         write(str,2)iframe
 2       format(i4)
         call ljust(str,str_lj)
         if (iframe .lt. 10) then
            filetail='000'//str_lj(1:1)
         else if ( (iframe .lt. 100) .and. (iframe .ge. 10)) then
            filetail='00'//str_lj(1:2)
         else if ( (iframe .lt. 1000) .and. (iframe .ge. 100)) then
            filetail='0'//str_lj(1:3)
         else if ( (iframe .lt. 10000) .and. (iframe .ge. 1000)) then
            filetail=str(1:4)
         else
            print *,"frame number too large (> 10000)"
            stop
         end if

         filename=filestub(1:lenchr(filestub))//'.'//filetail
         print *,"opening file ",filename(1:lenchr(filename))

         open(unit=iunit,
     $        file=filename,
     $        form="UNFORMATTED",
     $        status="UNKNOWN",
     $        iostat=ierr)

         ! ================================
         ! read in the file...
         ! ================================

         do k=1,plev
            call readspreal(fld3d(1,1,k),plon*plat,iunit)
         end do

         close(iunit)
         print *,"...done "
         print *

         ! ================================
         ! write out a netCDF file...
         ! ================================

         ! Create the netCDF file

         ncfilename = filename(1:lenchr(filename))//".nc"

         call check(nf90_create(path = ncfilename, cmode = nf90_clobber, ncid = ncFileID))

         ! Define the dimensions

         call check(nf90_def_dim(ncid = ncFileID, name = "lat", len = plat, dimid = latDimID))
         call check(nf90_def_dim(ncid = ncFileID, name = "lon", len = plon, dimid = lonDimID))
         call check(nf90_def_dim(ncid = ncFileID, name = "lev", len = plev, dimid = levDimID))

         ! Create variables and attributes

         ! is nf90_float a value?  RDL

         call check(nf90_def_var(ncid = ncFileID, name = TRIM(ADJUSTL(fldname)), xtype = nf90_float, 
     $              dimids = (/ lonDimID, latDimID, levDimID /), varID = intVarID) )

         ! Use a 4-byte float constant, to match variable type

         fillVal = -9999.0
         call check(nf90_put_att(ncFileID, intVarID,  "_FillValue", fillVal ) )
         call check(nf90_def_var(ncFileID, "lat", nf90_float, dimids = latDimID, varID = latVarID) )
         call check(nf90_put_att(ncFileID, latVarID, "long_name", "latitude"))
         call check(nf90_put_att(ncFileID, latVarID, "units", "degrees_north"))

         call check(nf90_def_var(ncFileID, "lon", nf90_float, lonDimID, lonVarID) )
         call check(nf90_put_att(ncFileID, lonVarID, "long_name", "longitude"))
         call check(nf90_put_att(ncFileID, lonVarID, "units",     "degrees_east"))

         ! Global attributes
         call check(nf90_put_att(ncFileID, nf90_global, "history", "created by bintonc util"))
  
         ! Leave define mode
         call check(nf90_enddef(ncfileID))

         ! Write the dimension variables

         call check(nf90_put_var(ncFileID, latVarId, deglat) )
         call check(nf90_put_var(ncFileID, lonVarId, deglon) )

         do k=1,plev
           do j=1,plat
              call check(nf90_put_var(ncFileID, intVarID, values = fld3d(:,j,k),
     $                   start = (/ 1, j, k /), count = (/ plon, 1, 1 /)) )
           end do
        end do

        ! Close netCDF file

        call check(nf90_close(ncFileID))

      end do

      stop
      end

      subroutine check(status)
      use typeSizes
      use netcdf

      INT_TYPE status
    
      if(status /= nf90_noerr) then 
        print *, trim(nf90_strerror(status))
      end if

      end 
