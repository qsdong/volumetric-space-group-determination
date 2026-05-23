function myStruct = ReadBinAny(filename)
% Read text file output by scft2022
% order: xyz
% header line: 1. Nx Ny Nz  2. Lx Ly Lz
% Support AB, ABC, ABCD...
% Qingshu Dong at 2022.10.13
% 2022.10.15 add Lxyz

myStruct.filename = filename;

fileID = fopen(filename,'r');
Nxyz = fread(fileID,3,'int');
myStruct.Nx = Nxyz(1);
myStruct.Ny = Nxyz(2);
myStruct.Nz = Nxyz(3);
myStruct.NxNyNz = myStruct.Nx*myStruct.Ny*myStruct.Nz;
myStruct.Nxyz = Nxyz;

if ~ (min(Nxyz)>=1 && max(Nxyz) <= 4096 && Nxyz(1)*Nxyz(2)*Nxyz(3) < 1024^3)
    fclose(fileID);
    disp(Nxyz)
    error("error read %s\n",filename)
end

Lxyz = fread(fileID,3,'double');
myStruct.Lx = Lxyz(1);
myStruct.Ly = Lxyz(2);
myStruct.Lz = Lxyz(3);
myStruct.Lxyz = Lxyz;
idx = 1;
while ~feof(fileID)
    tmp = fread(fileID,myStruct.NxNyNz,'double');
    if size(tmp,1) == myStruct.NxNyNz
        myStruct.cont{idx,1} = permute(reshape(tmp,[myStruct.Nz,myStruct.Ny,myStruct.Nx]),[3,2,1]);
        idx = idx+1;
    elseif size(tmp,1) == 0
        break;
    else
        fclose(fileID);
        error("Please chek input file.")
    end
end
fclose(fileID);
end