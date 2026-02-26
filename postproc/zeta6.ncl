; set path=(/fs/local/bin $path)
; setenv NCARG_ROOT /fs/local
load "$NCARG_LIB/ncarg/nclscripts/csm/gsn_code.ncl"
load "$NCARG_LIB/ncarg/nclscripts/csm/gsn_csm.ncl"
load "$NCARG_LIB/ncarg/nclscripts/csm/shea_util.ncl"

begin

  f = addfile("./zeta1200.1025x512.gs.nc","r")

  zeta = f->zeta(0,:,:)
  lat = f->lat
  lon = f->lon + 180

; Create some coordinate arrays

; zeta!0 = "lat"
; zeta!1 = "lon"
  zeta&lat = lat
  zeta&lon = lon
; zeta&lat@units = "degrees_north"
; zeta&lon@units = "degrees_east"

  zeta@units     = "m^2/s^2"
  zeta@long_name = "Vorticity"

  printVarSummary(zeta)

  wks = gsn_open_wks("x11","zeta")  ; open a workstation to draw graphics to.

;  wks = gsn_open_wks("eps","zeta_6days")  ; write a postscript file

; gsn_define_colormap(wks,"rainbow")

  cnres   = True

  cnres@mpOutlineOn          = False
  cnres@mpFillOn             = False
;  cnres@gsnMaximize          = True
  cnres@gsnPaperOrientation  = "portrait"
;  cnres@lbLabelStride        = 2
  cnres@mpShapeMode          = "FreeAspect"
  cnres@cnSmoothingOn        = True

  contour = gsn_csm_contour_map_ce(wks,zeta,cnres)

end
