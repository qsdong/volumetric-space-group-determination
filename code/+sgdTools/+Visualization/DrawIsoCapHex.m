function DrawIsoCapHex(ph,Lxyz,Iso,Color,alpha,isRotate)
% Draw isosurface and isocaps
% ph: 3D matrix
% Lxyz: [Lx,Ly,Lz]
% Iso: isovalue
% Color: color
% alpha: transparency
% isRotate: exchange x and z if isRotate == 1
% Qingshu Dong 2024.05

[Nx,Ny,Nz] = size(ph);
[X1,Y1,Z] = meshgrid(linspace(0,Lxyz(1),Nx+1),linspace(0,Lxyz(2),Ny+1),linspace(0,Lxyz(3),Nz+1));

% Y = Y*sqrt(3)/2;
% xdiff = linspace(0,Lxyz(1),Nx+1)/2;
% X = X - xdiff';

tMat = [1,-1/2;0,sqrt(3)/2];
X = tMat(1,1)*X1+tMat(1,2)*Y1;
Y = tMat(2,1)*X1+tMat(2,2)*Y1;




% isRotate = 0; % exchange x and z if isRotate == 1
ps=isosurface(X,Y,Z,ph([1:Nx,1],[1:Ny,1],[1:Nz,1]),Iso);
ps2=isocaps(X,Y,Z,ph([1:Nx,1],[1:Ny,1],[1:Nz,1]),Iso,'enclose','above');

if isRotate % exchange x and z if isRotate == 1
    if ~isempty(ps.vertices)
        tmp = ps.vertices(:,3);
        ps.vertices(:,3) =ps.vertices(:,1);
        ps.vertices(:,1) = tmp;
    end
    if ~isempty(ps2.vertices)
        tmp = ps2.vertices(:,3);
        ps2.vertices(:,3) =ps2.vertices(:,1);
        ps2.vertices(:,1) = tmp;
    end
end

pa=patch(ps,'FaceColor',Color,'EdgeColor','none','FaceAlpha',alpha);
pa2=patch(ps2,'FaceColor',Color,'EdgeColor','none','FaceAlpha',alpha);
% isonormals(ph,pa);
% isonormals(ph,pa2);
end