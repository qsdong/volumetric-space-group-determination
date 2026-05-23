
function [xtrans,ytrans] = TransformMatrix_2d(R,t,xgrid,ygrid)
% Transform the grid according to R and t
% R: 2*2 double
% t: 2*1 double



% Transform the grid
xtrans = R(1,1)*xgrid + R(1,2)*ygrid + t(1);
ytrans = R(2,1)*xgrid + R(2,2)*ygrid + t(2);


% Offset the grid according to the periodicity, if the grid points are out
% of the range [0,1)

xtrans = mod(xtrans,1);
ytrans = mod(ytrans,1);



end