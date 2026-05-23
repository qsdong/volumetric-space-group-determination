function [xDstIdx,yDstIdx,needInterp] = Position2Idx_2d(xtrans,ytrans)
% Convert the position to index
% Qingshu Dong at 2024.05

[Nx,Ny] = size(xtrans);

% Convert the position to index, where the data are float numbers
xDstIdxFloat = xtrans*Nx;
yDstIdxFloat = ytrans*Ny;


% Convert the float numbers to integers
xDstIdx = round(xDstIdxFloat);
yDstIdx = round(yDstIdxFloat);


% Check if interpolation is needed
diffx = max(abs(xDstIdxFloat - xDstIdx),[],"all");
diffy = max(abs(yDstIdxFloat - yDstIdx),[],"all");

maxdiff = max([diffx,diffy]);


needInterp = 0;

if maxdiff > 0.01 %0.1*maxdxyz
    needInterp = 1;
    xDstIdx = xDstIdxFloat;
    yDstIdx = yDstIdxFloat;

end

end

