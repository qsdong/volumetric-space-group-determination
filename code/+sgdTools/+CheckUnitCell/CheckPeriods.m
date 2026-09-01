function detectedFlag = CheckPeriods(myStruct,repNum)
% [matchFlag,matchFlagHighConfidence] = 
Nx = myStruct.Nx;
Ny = myStruct.Ny;
Nz = myStruct.Nz;
Nxyz = myStruct.Nxyz;
if ~isfield(myStruct,'numDensity')
    myStruct.numDensity = numel(myStruct.cont);
end

% Check if interpolation is needed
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
    myStruct = sgdTools.InterpStruct(myStruct, [Nx1, Ny1, Nz1]);
    Nx = myStruct.Nx;
    Ny = myStruct.Ny;
    Nz = myStruct.Nz;
    Nxyz = myStruct.Nxyz;
end


matchFlag = zeros([length(Nxyz),myStruct.numDensity]);
matchFlagHighConfidence = zeros([length(Nxyz),myStruct.numDensity]);

for iDensity = 1:myStruct.numDensity
    ipha = fftn(myStruct.cont{iDensity,1});
    sumValue = sum(abs(ipha),"all");

    remainRatio = 100*ones([length(Nxyz),1]);
    if length(Nxyz) == 3
        % check x direction
        if Nx>1
            iphas = reshape(sum(abs(ipha),[2,3]),[Nx,1]);
            remainRatio(1) = match_repNum(iphas,repNum,sumValue);
        end
        % check y direction
        if Ny>1
            iphas = reshape(sum(abs(ipha),[1,3]),[Ny,1]);
            remainRatio(2) = match_repNum(iphas,repNum,sumValue);
        end
        % check z direction
        if Nz>1
            iphas = reshape(sum(abs(ipha),[1,2]),[Nz,1]);
            remainRatio(3) = match_repNum(iphas,repNum,sumValue);
        end
        fmt = "[%.2e,%.2e,%.2e]";
    elseif length(Nxyz) == 2
        % check x direction
        if Nx>1
            iphas = reshape(sum(abs(ipha),2),[Nx,1]);
            remainRatio(1) = match_repNum(iphas,repNum,sumValue);
        end
        % check y direction
        if Ny>1
            iphas = reshape(sum(abs(ipha),1),[Ny,1]);
            remainRatio(2) = match_repNum(iphas,repNum,sumValue);
        end
        fmt = "[%.2e,%.2e]";
    else
        % check x direction
        if Nx>1
            iphas = reshape(abs(ipha),[Nx,1]);
            remainRatio(1) = match_repNum(iphas,repNum,sumValue);
        end
        fmt = "[%.2e]";
    end

    

    if interpFlag
        matchFlag(:,iDensity) = remainRatio < 1e-2;
        matchFlagHighConfidence(:,iDensity) = remainRatio < 1e-3;
        % fprintf("interp, "+fmt+"\n",remainRatio); % for test
    else
        matchFlag(:,iDensity) = remainRatio < 1e-3; % -4
        matchFlagHighConfidence(:,iDensity) = remainRatio < 1e-5; % -6
        % fprintf("bare, "+fmt+"\n",remainRatio); % for test
    end
end

detectedFlag = false;
matchFlag = all(matchFlag,2)';
matchFlagHighConfidence = all(matchFlagHighConfidence,2)';


direction = ["x","y","z"];
for i = 1:numel(matchFlag)
    if matchFlag(i)
        if matchFlagHighConfidence(i)
            fprintf("%3d periods detected along [%s] " + ...
                "direction, high confidence!\n\n",repNum,direction(i));
        else
            fprintf("%3d periods detected along [%s] " + ...
                "direction!\n\n",repNum,direction(i));
        end
        detectedFlag = true;
    end
end



    function remainRatio = match_repNum(iphas,repNum,sumValue)
        mask = ones(size(iphas)); % generate a mask matrix
        mask(1:repNum:numel(iphas)) = 0; % set every i-th element to 0
        tmp = iphas.*mask;

        remainRatio = sum(tmp)/sumValue;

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