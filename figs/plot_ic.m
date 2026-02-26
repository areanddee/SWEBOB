clear all


diff='2'

res='341';
nlon=1024;
nlat=nlon/2;

clf

  dir=cat(2,'test1.bti.T',res);

  file=cat(2,'../jobs/',dir,'/',dir,'.z.0000');
  fid=fopen(file,'r');
  [z,count]=fread(fid,'single');
  fclose(fid);
  z2=reshape(z(2:count-1),nlon,nlat);
  z1=z2(nlon/2,:);
  
  file=cat(2,'../jobs/',dir,'/',dir,'.u.0000');
  fid=fopen(file,'r');
  [u,count]=fread(fid,'single');
  fclose(fid);
  u2=reshape(u(2:count-1),nlon,nlat);
  u1=u2(nlon/2,:);
  
  file=cat(2,'../jobs/',dir,'/',dir,'.t.0000');
  fid=fopen(file,'r');
  [t,count]=fread(fid,'single');
  fclose(fid);
  t2=reshape(t(2:count-1),nlon,nlat);
  t1=t2(nlon/2,:);
  
  gridfile=cat(2,'../grids/GRID.T',res);
  [a, lat, x] =textread(gridfile,' %u %f %f ');
  lats=[lat(nlat/2:-1:1);-lat(1:nlat/2)]*180/pi;
  lats=reshape(lats,1,nlat);

  subplot(4,3,4)
  set(gca,'Fontsize',10)
  plot(z1*1e5,lats,'k-');

%  set(gca,'Layer','top');
  axis([-15 15 0 90])
  set(gca,'XTick',[-15:5:15]);
  ylabel('latitude');
  xlabel('\zeta \times 10^{5} s^{-1}');

  subplot(4,3,5)
  set(gca,'Fontsize',10)
  plot(u1,lats,'k-');

%  set(gca,'Layer','top');
  axis([-10 90 0 90])
  set(gca,'XTick',[0:20:80]);
  ylabel('');
  xlabel('u ms^{-1}');

  subplot(4,3,6)
  set(gca,'Fontsize',10)
  plot(t1*1e-3,lats,'k-');

%  set(gca,'Layer','top');
  axis([-11 3 0 90])
  set(gca,'XTick',[-9:3:3]);
  ylabel('');
  xlabel('\Phi\prime \times 10^{-3} m^{2}s^{-2}');

set(gcf,'PaperOrientation','Portrait');
set(gcf,'PaperPosition',[0,0,8.5,11]); 

filename=cat(2,'ic-del',diff,'.eps')
saveas(gcf,filename,'eps')

