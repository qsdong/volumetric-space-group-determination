function myStruct = ReadTextAny(filename)
% Read text file output by scft2022
% order: xyz
% header line: 1. Nx Ny Nz  2. Lx Ly Lz
% 3~end: density field
% i.e. AB system: phi_A, phi_B, omega_A, omega_B
% Support AB, ABC, ABCD...
% Qingshu Dong at 2022.10.15

myStruct.filename = filename;

fileID = fopen(filename,'r');
fgetl(fileID);% Nxyz
fgetl(fileID);% Lxyz
firstLine = split(strip(string(fgetl(fileID))));% check the number of columns
colNum = length(firstLine);
frewind(fileID); % set the file position indicator to the beginning of the file.
cont = textscan(fileID,'%f','EndOfLine','\r\n');
fclose(fileID);

myStruct.colNum = colNum;

Nxyz = cont{1,1}(1:3);
myStruct.Nx = Nxyz(1);
myStruct.Ny = Nxyz(2);
myStruct.Nz = Nxyz(3);
myStruct.NxNyNz = myStruct.Nx*myStruct.Ny*myStruct.Nz;
myStruct.Nxyz = Nxyz;

Lxyz = cont{1,1}(4:6);
myStruct.Lx = Lxyz(1);
myStruct.Ly = Lxyz(2);
myStruct.Lz = Lxyz(3);
myStruct.Lxyz = Lxyz;

A = reshape(cont{1,1}(7:end), [colNum,myStruct.NxNyNz])';

for idx = 1:colNum
    myStruct.cont{idx,1} = permute(reshape(A(:,idx),[myStruct.Nz,myStruct.Ny,myStruct.Nx]),[3,2,1]);
end

end