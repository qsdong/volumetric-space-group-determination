function passed_flag = ScreenBySystematicAbsence(irho, SymOpTable, screenCrystalSystem,threshold)

if isempty(threshold)
    threshold = 100.0;
end

[Nx,Ny,Nz] = size(irho);

if Nx<31 || Ny <31 ||Nz <31
    error("check rho size!")
end

% [hidx,kidx,lidx] = hkl_space(31,31,31);
% irho = fftn(rho);
% irho(1,1,1) = 0;


h = [0:15, -15:-1];

hidx = mod(-h, Nx) + 1;
kidx = mod(-h, Ny) + 1;
lidx = mod(-h, Nz) + 1;

irho_part = irho(hidx,kidx,lidx);

% a1 = abs(irho_part);
% a2 = max(a1,[],"all")

numRows = height(SymOpTable);

passed_flag = zeros(numRows,1);

for irow = 1:numRows

    CrystalSystem = SymOpTable.CrystalSystem(irow);
    if ~strcmp(CrystalSystem,screenCrystalSystem)
        continue;
    end

    AbsentMaskTable = SymOpTable.AbsentMask{irow}; % 1 means absent, 0 means reflecting


    for im = 1:height(AbsentMaskTable)

        AbsentMask = AbsentMaskTable.AbsentMask{im};

        irho_s1 = abs(AbsentMask.*irho_part);
        % irho_s2 =abs((~AbsentMask).*irho_part); % this is not needed
    
        max1 = max(irho_s1,[],"all");
        % max2 = max(irho_s2,[],"all");
        if max1 < threshold %10.0  %  Lattice offset can cause some leakage
            passed_flag(irow) = 1;
            break; % As long as one AbsentMask passes, it is considered passed
            % pass_row = [pass_row; irow,SpaceGroup,Setting];
        end

    end

end

    % % sub function
    % function [hidx,kidx,lidx] = hkl_space(Nx,Ny,Nz)
    %     % frequency indices for each dimension (integer harmonics)
    %     hx = 0:Nx-1;
    %     hx(hx > Nx/2) = hx(hx > Nx/2) - Nx;
    %     ky = 0:Ny-1;
    %     ky(ky > Ny/2) = ky(ky > Ny/2) - Ny;
    %     lz = 0:Nz-1;
    %     lz(lz > Nz/2) = lz(lz > Nz/2) - Nz;
    % 
    %     hidx = mod(-hx,Nx) +1;
    %     kidx = mod(-ky,Ny) +1;
    %     lidx = mod(-lz,Nz) +1;
    % end

end






