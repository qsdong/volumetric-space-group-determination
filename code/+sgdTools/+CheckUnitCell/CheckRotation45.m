function detectedFlag = CheckRotation45(myStruct)
% Check if the density has a 45 degree rotation
Nx = myStruct.Nx;
Ny = myStruct.Ny;
Nz = myStruct.Nz;
Nxyz = myStruct.Nxyz;
Lx = myStruct.Lx;
Ly = myStruct.Ly;
Lz = myStruct.Lz;
if ~isfield(myStruct,'numDensity')
    myStruct.numDensity = numel(myStruct.cont);
end

% Check if interpolation is needed
repNum = 2;
interpFlag = 0;
if sum(mod(Nxyz(Nxyz>1),repNum)) > 0
    interpFlag = 1; % Interpolation is needed if any dimension is not an integer multiple of repNum
    % Calculate the smallest integers greater than Nx, Ny, Nz that are divisible by repNum
    if Nx==1
        Nx1=1;
    else
        Nx1 = findNewN(Nx,repNum);
    end
    if Ny ==1
        Ny1=1;
    else
        Ny1 = findNewN(Ny,repNum);
    end
    if Nz==1
        Nz1=1;
    else
        Nz1 = findNewN(Nz,repNum);
    end
    % disp([Nx1,Ny1,Nz1])
    % Interpolate the density using the new grid points
    myStruct = sgdTools.InterpStruct(myStruct,[Nx1,Ny1,Nz1]);
    Nx = myStruct.Nx;
    Ny = myStruct.Ny;
    Nz = myStruct.Nz;
    Nxyz = myStruct.Nxyz;
end


if myStruct.Dim == 3
    matchFlag = zeros([3,myStruct.numDensity]);
    matchFlagHighConfidence = zeros([3,myStruct.numDensity]);
    
elseif myStruct.Dim == 2
    matchFlag = zeros([1,myStruct.numDensity]);
    matchFlagHighConfidence = zeros([1,myStruct.numDensity]);
else
    return;
end

for iDensity = 1:myStruct.numDensity
    ipha = fftn(myStruct.cont{iDensity,1});
    sumValue = sum(abs(ipha),"all");
    

    if myStruct.Dim == 3
        remainRatio = 100*ones([3,1]);
        if Nx>1 && abs(Ly-Lz)<1e-4
            iphas = abs(ipha); 
            iphas(:,1:2:Ny,1:2:Nz) = 0; % set the mask positions to 0
            iphas(:,2:2:Ny,2:2:Nz) = 0;
            remainRatio(1) = sum(iphas,"all")/sumValue;
        end
        if Ny>1 && abs(Lx-Lz)<1e-4
            iphas = abs(ipha);
            iphas(1:2:Nx,:,1:2:Nz) = 0; % set the mask positions to 0
            iphas(2:2:Nx,:,2:2:Nz) = 0;
            remainRatio(2) = sum(iphas,"all")/sumValue;
        end

        if Nz>1 && abs(Lx-Ly)<1e-4
            iphas = abs(ipha);
            iphas(1:2:Nx,1:2:Ny,:) = 0; % set the mask positions to 0
            iphas(2:2:Nx,2:2:Ny,:) = 0;
            remainRatio(3) = sum(iphas,"all")/sumValue;
        end
    else
        remainRatio = 100*ones([1,1]);
        if Nz == 1 && abs(Lx-Ly)<1e-4
            iphas = abs(ipha); 
            iphas(1:2:Nx,1:2:Ny) = 0; % set the mask positions to 0
            iphas(2:2:Nx,2:2:Ny) = 0;
            remainRatio = sum(iphas,"all")/sumValue;
        end
    end

    if interpFlag
        matchFlag(:,iDensity) = remainRatio < 1e-2;
        matchFlagHighConfidence(:,iDensity) = remainRatio < 1e-3;
        % fprintf("interp, "+fmt+"\n",remainRatio); % for test
    else
        matchFlag(:,iDensity) = remainRatio < 1e-4;
        matchFlagHighConfidence(:,iDensity) = remainRatio < 1e-6;
        % fprintf("bare, "+fmt+"\n",remainRatio); % for test
    end

end

detectedFlag = false;
matchFlag = all(matchFlag,2)';
matchFlagHighConfidence = all(matchFlagHighConfidence,2)';

if myStruct.Dim == 3
    direction = ["x","y","z"];
else
    direction = "z";
end
for i = 1:numel(matchFlag)
    if matchFlag(i)
        if matchFlagHighConfidence(i)
            fprintf(" 45 degree rotation detected around [%s] " + ...
                "direction, high confidence!\n\n",direction(i));
        else
            fprintf(" 45 degree rotation detected around [%s] " + ...
                "direction!\n\n",direction(i));
        end
        detectedFlag = true;
    end
end


    function N1 = findNewN(N,repNum)
        for idx = N:N*2
            if mod(idx,repNum)==0
                N1 = idx;
                break;
            end
        end
    end



end
