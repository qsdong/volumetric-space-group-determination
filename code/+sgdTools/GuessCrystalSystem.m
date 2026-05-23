
function myStruct = GuessCrystalSystem(myStruct)
% Guess the crystal system based on the grid size and the lattice size
% Qingshu Dong at 2024.05

Nx = myStruct.Nx;
Ny = myStruct.Ny;
Nz = myStruct.Nz;
Lx = myStruct.Lx;
Ly = myStruct.Ly;
Lz = myStruct.Lz;
myEPS = 1e-2; % Error threshold for the percentage of the period


myStruct.Dim = 3; % Lattice dimension

if abs(Lx-Ly)<myEPS && abs(Lx-Lz)<myEPS && Nx==Ny && Nx==Nz
    myStruct.crystalSystem = 'Cubic';
elseif abs(Lx-Ly)<myEPS && Nx==Ny
    if Nz==1
        myStruct.crystalSystem = 'Square_2D';
        myStruct.Dim = 2;
    else
        myStruct.crystalSystem = 'Tetragonal';
    end
elseif abs(Lz-Ly)<myEPS && Nz==Ny
    if Nx==1
        myStruct.crystalSystem = 'Square_2D';
        myStruct.Dim = 2;
    else
        myStruct.crystalSystem = 'Tetragonal';
    end
    myStruct = sgdTools.PermuteStruct(myStruct,[3,2,1]); 
elseif abs(Lx*sqrt(3)-Ly)<myEPS
    if Nz==1
        myStruct.crystalSystem = 'Hexagonal90_2D';
        myStruct.Dim = 2;
    else
        myStruct.crystalSystem = 'Hexagonal90';
    end
elseif abs(Lz*sqrt(3)-Ly)<myEPS
    if Nx==1
        myStruct.crystalSystem = 'Hexagonal90_2D';
        myStruct.Dim = 2;
    else
        myStruct.crystalSystem = 'Hexagonal90';
    end
    myStruct = sgdTools.PermuteStruct(myStruct,[3,2,1]);
elseif abs(Lx-Ly*sqrt(3))<myEPS
    if Nz==1
        myStruct.crystalSystem = 'Hexagonal90_2D';
        myStruct.Dim = 2;
    else
        myStruct.crystalSystem = 'Hexagonal90';
    end
    myStruct = sgdTools.PermuteStruct(myStruct,[2,1,3]);
elseif Nx==1
    myStruct.Dim = 2;
    myStruct.crystalSystem = 'Rectangular_2D';
    myStruct = sgdTools.PermuteStruct(myStruct,[3,2,1]);
elseif Nz==1
    myStruct.crystalSystem = 'Rectangular_2D';
    myStruct.Dim = 2;
else
    myStruct.crystalSystem = 'Orthorhombic';

end


end