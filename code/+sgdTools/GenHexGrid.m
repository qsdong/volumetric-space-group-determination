function [xtrans,ytrans] = GenHexGrid(Lx,Ly,Nx,Ny)
% Generate a grid, where the angle between a1 and a2 is 120 degrees
% Qingshu Dong at 2024.05

% Generate a rectangular grid. Note that the grid is in an extended form
[xgrid,ygrid] = meshgrid(linspace(0,Lx,Nx+1),linspace(0,Ly,Ny+1));

% ygrid = ygrid*sqrt(3)/2;
% xdiff = linspace(0,Lx,Nx+1)/2;
% xgrid = xgrid - xdiff';

% Transform the grid, where the angle between a1 and a2 is 120 degrees
tMat = [1,-1/2;0,sqrt(3)/2];
xtrans = tMat(1,1)*xgrid+tMat(1,2)*ygrid;
ytrans = tMat(2,1)*xgrid+tMat(2,2)*ygrid;

end
