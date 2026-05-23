clear;
clc;

% this version considers different sequences

% Read last path
defaultType = {'*.bin';'*.txt';'*.*'};
myStruct = sgdTools.ReadFile.UiReadFile(fullfile(userpath,'lastPath/lastPath_sgd.mat'),defaultType);
if isempty(myStruct)
    return;
end
disp(myStruct.filename)

% myStruct.cont{1,1} = myStruct.cont{2,1};


myStruct.numDensity = 1;
myStruct.Dim = 3;
myStruct.errThreshold = 1e-2; % error threshold


% myStruct = sgdTools.PermuteStruct(myStruct,[-1,2,3]);


SymOpTable = sgd.Table.getSymOpsRt_hkl128flatten();


% ! Add an offset here for testing, which can be removed in actual use
% ofxyz0 = [0,0.03,0.05].*[myStruct.Nx,myStruct.Ny,myStruct.Nz];
% myStruct.cont{1,1} = sgd.Offset.OffsetMatrixFFT(myStruct.cont{1,1}, ofxyz0);


myStruct = sgdTools.GuessCrystalSystem(myStruct);
% myStruct.crystalSystem = "Hexagonal90";
if strcmp(myStruct.crystalSystem,'Hexagonal90')
    myStruct = sgdTools.CutHex(myStruct);
    myStruct.crystalSystem = 'Hexagonal'; %Trigonal
    disp("cut hex")
end




% myStruct.crystalSystem = "Cubic";
% myStruct.crystalSystem = "Hexagonal";
% myStruct.crystalSystem = "Trigonal";
% myStruct.crystalSystem = "Tetragonal";
% myStruct.crystalSystem = "Orthorhombic";
% myStruct.crystalSystem = "Monoclinic";


screenCrystalSystem = myStruct.crystalSystem;

rho = myStruct.cont{1,1};
irho = fftn(rho); % only used for symmtery screening, 


myStructOrigin = myStruct; % deepcopy


Nx = myStruct.Nx;
Ny = myStruct.Ny;
Nz = myStruct.Nz;


% Screening by systematic absence can be helpful to reduce the number of candidate space groups, 
% but it may also exclude the correct one if the threshold is set too low. 
% Therefore, it is important to choose an appropriate threshold value based on the expected noise level and the quality of the data. 
% In this case, we can set a relatively high threshold to avoid missing the correct space group, 
% while still filtering out some unlikely candidates.

I_thres = 1000.0; 
if strcmp(myStruct.crystalSystem,'Hexagonal') || strcmp(myStruct.crystalSystem,'Trigonal')
    passed_flag1 = sgd.Reflection.ScreenBySystematicAbsence(irho, SymOpTable, "Hexagonal",I_thres);
    passed_flag2 = sgd.Reflection.ScreenBySystematicAbsence(irho, SymOpTable, "Trigonal",I_thres);
    passed_flag = passed_flag1 | passed_flag2;
else
    passed_flag = sgd.Reflection.ScreenBySystematicAbsence(irho, SymOpTable, screenCrystalSystem,I_thres);
end

% for irow = height(SymOpTable):-1:1
%     Field = SymOpTable.Field{irow};
%     SpaceGroup = SymOpTable.SpaceGroup(irow);
%     CrystalSystem = SymOpTable.CrystalSystem(irow);
%     Setting = SymOpTable.Setting(irow);
% 
%     if passed_flag(irow) 
%         fprintf("%s,%d,%d\n",Field,SpaceGroup,Setting);
%     end
% end

for irow = height(SymOpTable):-1:1
    if ~passed_flag(irow) % Skip if systematic absence conditions are not satisfied
        continue;
    end

    SpaceGroup = SymOpTable.SpaceGroup(irow);
    CrystalSystem = SymOpTable.CrystalSystem(irow);
    Setting = SymOpTable.Setting(irow);
    NonZeroFlag = SymOpTable.NonZeroFlag(irow);
    NonZeroFlag = cell2mat(NonZeroFlag);
    hklFlattenFixed = SymOpTable.hklFlattenFixed{irow};
    sequenceList = SymOpTable.Sequence{irow};

    for iseq = 1:size(sequenceList,1)
        breakFlag = false;

        sequence = sequenceList(iseq,:);

        myStruct = sgdTools.PermuteStruct(myStructOrigin,sequence);
        irho = fftn(myStruct.cont{1,1});



        % lb = [-Nx/2; -Ny/2; -Nz/2];
        % ub = [ Nx/2;  Ny/2;  Nz/2];
        % 
        % lb = [-Nx/4; -Ny/4; -Nz/4];
        % ub = [ Nx/4;  Ny/4;  Nz/4];
        % % %
        % lb = [-Nx/8; -Ny/8; -Nz/8];
        % ub = [ Nx/8;  Ny/8;  Nz/8];
        % % 
        lb = [-Nx/16; -Ny/16; -Nz/16];
        ub = [ Nx/16;  Ny/16;  Nz/16];


        % Here we actually assume that there is only one density, so we only use the first one to search for the offset
        [ofxyz, J_best] = sgd.Offset.SearchOffset(irho, hklFlattenFixed, CrystalSystem, NonZeroFlag, lb, ub);
        % ofxyz=[0,0,0];
        % J_best = 0;
        ofxyz = ofxyz.*NonZeroFlag;

        if max(abs(ofxyz)) >8
            warning("Please check the offset")
        end

        if J_best >1e-2 %1e-5 % If the error is too large when searching for the offset, this sequence does not satisfy the space group, so skip it
            fprintf("irow=%d, %s, %d, %d, [%2d,%2d,%2d], [%8.4f, %8.4f, %8.4f], %e, skipped due to large offset residuals\n", ...
                irow,CrystalSystem,SpaceGroup,Setting, sequence,ofxyz, J_best);
            continue;
        end

        % Apply the reverse offset according to the found offset
        for iDensity = 1:numel(myStruct.cont)
            myStruct.cont{iDensity,1} = sgd.Offset.OffsetMatrixFFT(myStruct.cont{iDensity,1}, -ofxyz);
        end


        R_all = SymOpTable.R{irow};
        t_all = SymOpTable.t_int{irow}/SymOpTable.Q{irow};

        [passedFlag,maxDiff] = sgd.CheckSymmetryOperation(myStruct, R_all, t_all);

        

        if passedFlag
            fprintf("irow=%d, %s, %d, %d, [%2d,%2d,%2d], [%8.4f, %8.4f, %8.4f], %e, %e, pass\n", ...
                irow,CrystalSystem,SpaceGroup,Setting,sequence, ofxyz, J_best,maxDiff);
            breakFlag  = true;
            break;
        else
            fprintf("irow=%d, %s, %d, %d, [%2d,%2d,%2d], [%8.4f, %8.4f, %8.4f], %e, %e, failed ~~~~~\n", ...
                irow,CrystalSystem,SpaceGroup,Setting, sequence,ofxyz, J_best,maxDiff);
        end
    end

    if breakFlag
        break;
    end
end



% Visualizations
if myStruct.Dim==3
    if strcmp(myStruct.crystalSystem,'Hexagonal') || strcmp(myStruct.crystalSystem,'Hexagonal120')
        sgdTools.Visualization.PlotIsosurfaceHex(myStruct)
    else
        sgdTools.Visualization.PlotIsosurface(myStruct)
    end
elseif myStruct.Dim==2
    if strcmp(myStruct.crystalSystem,'Hexagonal_2D')
        sgdTools.Visualization.DrawImageAnyHex(myStruct);
    else
        sgdTools.Visualization.DrawImageAny(myStruct);
    end
else
    error("Dim error")
end
