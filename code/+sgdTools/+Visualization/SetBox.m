function SetBox(lx,ly,lz,isRotate,viewAngle)
% Draw the box of the unit cell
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
LW= 2;
cColor = 'k';
plot3([0,lx],[0,0],[0,0],'Color',cColor,'LineWidth',LW);
plot3([0,0],[0,ly],[0,0],'Color',cColor,'LineWidth',LW);
plot3([0,lx],[ly,ly],[0,0],'Color',cColor,'LineWidth',LW);
plot3([lx,lx],[ly,0],[0,0],'Color',cColor,'LineWidth',LW);
plot3([0,0],[0,0],[0,lz],'Color',cColor,'LineWidth',LW);
plot3([lx,lx],[0,0],[0,lz],'Color',cColor,'LineWidth',LW);
plot3([lx,lx],[ly,ly],[0,lz],'Color',cColor,'LineWidth',LW);
plot3([0,0],[ly,ly],[0,lz],'Color',cColor,'LineWidth',LW);
plot3([0,lx],[0,0],[lz,lz],'Color',cColor,'LineWidth',LW);
plot3([lx,lx],[0,ly],[lz,lz],'Color',cColor,'LineWidth',LW);
plot3([lx,0],[ly,ly],[lz,lz],'Color',cColor,'LineWidth',LW);
plot3([0,0],[ly,0],[lz,lz],'Color',cColor,'LineWidth',LW);
end
