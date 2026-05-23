
function [passedFlag,max_maxDiff] = CheckSymmetryOperation_2d(myStruct, R_all, t_all)
% Check each operation

Nx = myStruct.Nx;
Ny = myStruct.Ny;

% 
% % Create a rectangular grid
% % The data range is [0, 1-dx], corresponding to the sampling points of FFT.
[xgrid,ygrid] = ndgrid(linspace(0,1-1/Nx,Nx),linspace(0,1-1/Ny,Ny));
% % meshgrid or ndgrid ??

maxDiff = zeros(size(R_all,3),1); % Record the maximum difference after each operation

for operationIdx = 1:size(R_all,3)
    R = R_all(:,:,operationIdx);
    t = t_all(:,operationIdx);
    if all(R==eye(2),"all") && all(t==0,"all")
        maxDiff(operationIdx,1) =0;
        % fprintf("skipped identical transformation\n");
        continue;
    end

    [xtrans,ytrans] = sgd.TransformMatrix_2d(R,t,xgrid,ygrid); % Transform the grid

    [xDstIdx,yDstIdx,needInterp] = sgd.Position2Idx_2d(xtrans,ytrans); % Convert the position to index

    if needInterp % If the converted indices is not on the grid points, interpolation is needed
        fprintf("needInterp\n")

        maxDiff(operationIdx,1) = sgd.CompareFieldInterp_2d(myStruct,R,t,xgrid,ygrid);
    else  % If the converted indices is on the grid points, no interpolation is needed
        maxDiff(operationIdx,1) = sgd.CompareField_2d(myStruct,xDstIdx,yDstIdx);
    end

end


passedFlag = false;
max_maxDiff = max(maxDiff);
if max_maxDiff < myStruct.errThreshold
    passedFlag = true; % 1 means passed, 0 means failed
end


end