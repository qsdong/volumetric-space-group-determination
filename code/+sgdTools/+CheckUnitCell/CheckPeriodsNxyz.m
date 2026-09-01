function detectedFlag = CheckPeriodsNxyz(myStruct)
% [matchFlag,matchFlagHighConfidence] = 
% Check if the density has no changes along one direction

Nx = myStruct.Nx;
Ny = myStruct.Ny;
Nz = myStruct.Nz;
Nxyz = myStruct.Nxyz;

if ~isfield(myStruct,'numDensity')
    myStruct.numDensity = numel(myStruct.cont);
end

matchFlag = zeros([myStruct.Dim,myStruct.numDensity]);
matchFlagHighConfidence = zeros([myStruct.Dim,myStruct.numDensity]);



for iDensity = 1:myStruct.numDensity
    ipha = fftn(myStruct.cont{iDensity,1});

    if myStruct.Dim == 3
        % check x direction
        if Nx>1
            iphas = abs(ipha);
            iphas(1,:,:) = 0;
            sumValue(1) = sum(iphas,"all");
        end
        % check y direction
        if Ny>1
            iphas = abs(ipha);
            iphas(:,1,:) = 0;
            sumValue(2) = sum(iphas,"all");
        end
        % check z direction
        if Nz>1
            iphas = abs(ipha);
            iphas(:,:,1) = 0;
            sumValue(3) = sum(iphas,"all");
        end
        fmt = "[%.2e,%.2e,%.2e]";
    elseif myStruct.Dim == 2
        % check x direction
        if Nx>1
            iphas = abs(ipha);
            iphas(1,:) = 0;
            sumValue(1) = sum(iphas,"all");
        end
        % check y direction
        if Ny>1
            iphas = abs(ipha);
            iphas(:,1) = 0;
            sumValue(2) = sum(iphas,"all");
        end
        fmt = "[%.2e,%.2e]";
    else
        % check x direction
        if Nx>1
            iphas = abs(ipha);
            iphas(1) = 0;
            sumValue(1) = sum(iphas,"all");
        end
        fmt = "[%.2e]";
    end

    meanValue = sumValue/prod(Nxyz);

    matchFlag(:,iDensity) = meanValue < 1e-4;
    matchFlagHighConfidence(:,iDensity) = meanValue < 1e-6;

    % fprintf(fmt+"\n",meanValue); % for test

end

detectedFlag = false;
matchFlag = all(matchFlag,2)';
matchFlagHighConfidence = all(matchFlagHighConfidence,2)';

direction = ["x","y","z"];
for i = 1:numel(matchFlag)
    if matchFlag(i)
        if matchFlagHighConfidence(i)
            fprintf("%3d periods detected along [%s] " + ...
                "direction, high confidence!\n\n", ...
                Nxyz(i),direction(i));
        else
            fprintf("%3d periods detected along [%s] " + ...
                "direction!\n\n",Nxyz(i),direction(i));
        end
        detectedFlag = true;
    end
end


end