
function myStruct = InterpStruct(myStruct,targetNxyz)

Nx = myStruct.Nx;
Ny = myStruct.Ny;
Nz = myStruct.Nz;
Lx = myStruct.Lx;
Ly = myStruct.Ly;
Lz = myStruct.Lz;

Nx1 = targetNxyz(1);
Ny1 = targetNxyz(2);
Nz1 = targetNxyz(3);

for iDensity = 1:numel(myStruct.cont)
    myStruct.cont{iDensity,1} = myStruct.cont{iDensity,1}([1:Nx,1],[1:Ny,1],[1:Nz,1]);
end

lsx=linspace(0,Lx,Nx+1);
lsy=linspace(0,Ly,Ny+1);
lsz=linspace(0,Lz,Nz+1);
lsx1=linspace(0,Lx-Lx/Nx1,Nx1);
lsy1=linspace(0,Ly-Ly/Ny1,Ny1);
lsz1=linspace(0,Lz-Lz/Nz1,Nz1);

[X,Y,Z] = meshgrid(lsy,lsx,lsz);
[Xq,Yq,Zq] = meshgrid(lsy1,lsx1,lsz1);

for iDensity = 1:numel(myStruct.cont)
    myStruct.cont{iDensity,1} = interp3(X,Y,Z,myStruct.cont{iDensity,1},Xq,Yq,Zq,'spline');
end


myStruct.Nx = Nx1;
myStruct.Ny = Ny1;
myStruct.Nz = Nz1;
myStruct.NxNyNz = Nx1*Ny1*Nz1;
myStruct.Nxyz = [Nx1,Ny1,Nz1];

end