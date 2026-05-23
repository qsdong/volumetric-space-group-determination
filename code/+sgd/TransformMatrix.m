
function [xtrans,ytrans,ztrans] = TransformMatrix(R,t,xgrid,ygrid,zgrid)
% Transform the grid according to R and t
% R: 3*3 double
% t: 3*1 double
% Qingshu Dong at 2024.05
% Revised at 2026.02.04

% [Nx,Ny,Nz] = size(xgrid);

% dx,dy,dz are the grid spacing
% dx = 1/Nx;
% dy = 1/Ny;
% dz = 1/Nz;

% Transform the grid
xtrans = R(1,1)*xgrid + R(1,2)*ygrid + R(1,3)*zgrid + t(1);
ytrans = R(2,1)*xgrid + R(2,2)*ygrid + R(2,3)*zgrid + t(2);
ztrans = R(3,1)*xgrid + R(3,2)*ygrid + R(3,3)*zgrid + t(3);

% Offset the grid according to the periodicity, if the grid points are out
% of the range [0,1)

xtrans = mod(xtrans,1);
ytrans = mod(ytrans,1);
ztrans = mod(ztrans,1);

% 20260315 trying comment the subsequent 3 lines
% xtrans(xtrans>1-dx) = xtrans(xtrans>1-dx) -1;
% ytrans(ytrans>1-dy) = ytrans(ytrans>1-dy) -1;
% ztrans(ztrans>1-dz) = ztrans(ztrans>1-dz) -1;

end