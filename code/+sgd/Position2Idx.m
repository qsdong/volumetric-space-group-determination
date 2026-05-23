function [xDstIdx,yDstIdx,zDstIdx,needInterp] = Position2Idx(xtrans,ytrans,ztrans)
% Convert the position to index
% Qingshu Dong at 2024.05

[Nx,Ny,Nz] = size(xtrans);

% Convert the position to index, where the data are float numbers
xDstIdxFloat = xtrans*Nx;
yDstIdxFloat = ytrans*Ny;
zDstIdxFloat = ztrans*Nz;

% Convert the float numbers to integers
xDstIdx = round(xDstIdxFloat);
yDstIdx = round(yDstIdxFloat);
zDstIdx = round(zDstIdxFloat);

% Check if interpolation is needed
diffx = max(abs(xDstIdxFloat - xDstIdx),[],"all");
diffy = max(abs(yDstIdxFloat - yDstIdx),[],"all");
diffz = max(abs(zDstIdxFloat - zDstIdx),[],"all");

maxdiff = max([diffx,diffy,diffz]);
% maxdxyz = max([1/Nx,1/Ny,1/Nz]);

needInterp = 0;

if maxdiff > 0.01 %0.1*maxdxyz
    needInterp = 1;
    xDstIdx = xDstIdxFloat;
    yDstIdx = yDstIdxFloat;
    zDstIdx = zDstIdxFloat;
end

end

