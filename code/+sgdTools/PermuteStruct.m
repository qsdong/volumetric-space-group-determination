function myStruct = PermuteStruct(myStruct,sequence)
% Permute the structure according to the sequence
% Qingshu Dong at 2024.05
% revised at 2026.03.15, support mirror

if all([1,2,3]==sequence)
    return;
end


Nxyz = [myStruct.Nx,myStruct.Ny,myStruct.Nz];
Lxyz = [myStruct.Lx,myStruct.Ly,myStruct.Lz];
Nxyz = Nxyz(abs(sequence));
Lxyz = Lxyz(abs(sequence));
myStruct.Nx = Nxyz(1);
myStruct.Ny = Nxyz(2);
myStruct.Nz = Nxyz(3);

myStruct.Lx = Lxyz(1);
myStruct.Ly = Lxyz(2);
myStruct.Lz = Lxyz(3);

myStruct.Lxyz = Lxyz;
myStruct.Nxyz = Nxyz;

if sequence(1) <0
    idxX = [1,myStruct.Nx:-1:2];
else
    idxX = 1:myStruct.Nx;
end
if sequence(2) <0
    idxY = [1,myStruct.Ny:-1:2];
else
    idxY = 1:myStruct.Ny;
end
if sequence(3) <0
    idxZ = [1,myStruct.Nz:-1:2];
else
    idxZ = 1:myStruct.Nz;
end



for i = 1:numel(myStruct.cont)
    tmp_matrix = permute(myStruct.cont{i,1}, abs(sequence));
    myStruct.cont{i,1} = tmp_matrix(idxX,idxY,idxZ);
end


end
