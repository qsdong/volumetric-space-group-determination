function SetBoxHex(lx,ly,lz,isRotate,viewAngle)
% Draw the box of the unit cell for hexagonal lattice
% lx,ly,lz: the length of the box
% isRotate: exchange x and z if isRotate == 1
% viewAngle: view angle
% Qingshu Dong 2024.05

daspect([1,1,1])
view(viewAngle);
axis tight;
set(gca,'XTick','','YTick','','ZTick','');
box off;
axis off;
if isRotate
    tmp=lx;
    lx=lz;
    lz=tmp;
end
ly2 = ly*sqrt(3)/2;
LW= 2;
cColor = 'k';
p000 = [0,0,0];
p100 = [lx,0,0];
p010 = [-lx/2,ly2,0];
p110 = [lx/2,ly2,0];

p001 = [0,0,lz];
p101 = [lx,0,lz];
p011 = [-lx/2,ly2,lz];
p111 = [lx/2,ly2,lz];

lines = [
    p000,p100;
    p000,p010;
    p100,p110;
    p010,p110;

    p001,p101;
    p001,p011;
    p101,p111;
    p011,p111;

    p000,p001;
    p100,p101;
    p010,p011;
    p110,p111;
];

for i= 1:size(lines,1)
    plot3(lines(i,[1,4]),lines(i,[2,5]),lines(i,[3,6]),'Color',cColor,'LineWidth',LW);
end


end