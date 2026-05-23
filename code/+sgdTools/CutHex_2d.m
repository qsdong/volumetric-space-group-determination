
function myStruct = CutHex_2d(myStruct)
% Cut out a unit cell from the rectangular grid
% Qingshu Dong at 2024.05

Nx = myStruct.Nx;
Ny = myStruct.Ny;
Nz = myStruct.Nz;
[xgrid,ygrid] = meshgrid(linspace(0,1-1/Nx,Nx),linspace(0,1-1/Nx,Nx));
[xtrans,ytrans] = sgdTools.Hex2Cartesian(xgrid,ygrid); % Transform the grid to Cartesian coordinates

% Offset the grid
xtrans(xtrans>1-1/Nx-eps) = xtrans(xtrans>1-1/Nx-eps)-1;
xtrans(xtrans<0) = xtrans(xtrans<0)+1;
ytrans(ytrans>sqrt(3)-sqrt(3)/Ny-eps) = ytrans(ytrans>sqrt(3)-sqrt(3)/Ny-eps)-sqrt(3);
ytrans(ytrans<0) = ytrans(ytrans<0)+sqrt(3);

% Extend the grid
[X,Y] = meshgrid(linspace(0,1,Nx+1), linspace(0,sqrt(3),Ny+1));

% Interpolate the density field
for iDensity = 1:myStruct.numDensity
    phTmp = myStruct.cont{iDensity,1}([1:Nx,1],[1:Ny,1]);
    phTmp = permute(phTmp,[2,1]);
    myStruct.cont{iDensity,1} = interp2(X,Y,phTmp,xtrans,ytrans,'spline');
end

% Recalculate the grid size after cutting
myStruct.Ny = myStruct.Nx;
myStruct.Nxyz = [myStruct.Nx, myStruct.Ny, myStruct.Nz];
myStruct.NxNyNz = myStruct.Nx * myStruct.Ny *myStruct.Nz;
myStruct.Ly = myStruct.Lx;
myStruct.Lxyz = [myStruct.Lx, myStruct.Ly, myStruct.Lz];

end