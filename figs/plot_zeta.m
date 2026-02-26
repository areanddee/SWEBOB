clear all


diff='2'

ne=3;

res={'85' '170' '341'};
nlon=[256 512 1024];
nlat=nlon/2;

cinc = 2;
camp = 15;
pcp = [cinc/2:cinc:camp];
pcn = [-camp:cinc:-cinc/2];

clf

for ie = 1:ne
  ie
  dir=cat(2,'test1.bti.T',char(res(ie)));
  file=cat(2,'../jobs/',dir,'/',dir,'.z.0040');  % 6 dumps/day
  fid=fopen(file,'r');
  clear z zp lats lons
  [z,count]=fread(fid,'single');
  fclose(fid);
  z2=reshape(z(2:count-1),nlon(ie),nlat(ie));
  
  gridfile=cat(2,'../grids/GRID.T',char(res(ie)));
  [a, lat, x] =textread(gridfile,' %u %f %f ');
  lats=[lat(nlat(ie)/2:-1:1);-lat(1:nlat(ie)/2)]*180/pi;
  lats=reshape(lats,1,nlat(ie));

  lons=[1:nlon(ie)]/nlon(ie)*360;

start=round(nlon(ie)/2);
start=round(nlon(ie)/2);
%  zp = cat(1,z2(nlon(ie),:),z2);
  zs = cat(1,z2(start:nlon(ie),:),z2(1:start,:));
  lonss = [lons(start:nlon(ie)),lons(1:start)];

  subplot(5,1,ie)
  set(gca,'Fontsize',10);
%  [c,h] = contourf([0,lons],lats,zp'*1e5,pcs,'k-');
%  caxis([-camp camp]);
  [c,h] = contour([0,lons],lats,zs'*1e5,pcp,'k-'); hold on
  for p = 1:length(h)
    set(h(p),'LineWidth',0.5);
  end
  [c,h] = contour([0,lons],lats,zs'*1e5,pcn,'k--'); hold off
  for p = 1:length(h)
    set(h(p),'LineWidth',0.5);
  end

%  set(gca,'Layer','top');
  axis([0 360 20 70])
  set(gca,'XTick',[0:60:360]);
  set(gca,'XTickLabel',[180,240,300,0,60,120,180]);
  ylabel('latitude');
  if ie==3 xlabel('longitude');
  else end

  title1=cat(2,'\zeta  -  \nabla^',diff,' diffusion  -  T',char(res(ie)));
  title(title1,'FontSize',12, 'HorizontalAlignment','Center','Position',[180 71]);
%  colorbar

end

set(gcf,'PaperOrientation','Portrait');
set(gcf,'PaperPosition',[1,0,6,11]); 

filename=cat(2,'zeta-del',diff,'.eps')
saveas(gcf,filename,'eps')

