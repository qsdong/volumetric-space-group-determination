
function [xtrans,ytrans] = Hex2Cartesian(xgrid,ygrid)
% Cut out a unit cell from the rectangular grid, where the angle between a1 and a2 is 120 degrees
% Qingshu Dong at 2024.05

% Transform the grid
tmat = [1-cos(pi/3),cos(pi/3);-sin(pi/3),sin(pi/3)];
xtrans = tmat(1,1)*xgrid + tmat(1,2)*ygrid;
ytrans = tmat(2,1)*xgrid + tmat(2,2)*ygrid;

% Offset the grid
xtrans = xtrans + 1/2;
ytrans = ytrans + sqrt(3)/2;

end