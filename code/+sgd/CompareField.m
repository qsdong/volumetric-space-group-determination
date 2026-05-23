
function tmpMaxDiff = CompareField(myStruct,xDstIdx,yDstIdx,zDstIdx)
% Compare field matrices before and after transformation
% Qingshu Dong at 2024.05
% vectorized at 2026.03.16

Nx = myStruct.Nx;
Ny = myStruct.Ny;
Nz = myStruct.Nz;


% Convert 0-based indices to MATLAB 1-based indices, with periodic wrap
xDstIdx = mod(xDstIdx, Nx) + 1;
yDstIdx = mod(yDstIdx, Ny) + 1;
zDstIdx = mod(zDstIdx, Nz) + 1;


% Optional safety check:
% For symmetry operations on-grid, destination indices should form a permutation
dstLin = sub2ind([Nx,Ny,Nz], xDstIdx, yDstIdx, zDstIdx);

if numel(unique(dstLin)) ~= numel(dstLin)
    error("xDstIdx/yDstIdx/zDstIdx are not one-to-one; duplicated destination indices found.");
end

tmpMaxDiff = -Inf;
% tmpMaxDiff records the maximum difference before and after transformation

for iDensity = 1:myStruct.numDensity
    pha = myStruct.cont{iDensity,1};

    % Forward mapping: source -> destination
    phaTrans = nan(Nx,Ny,Nz,'like',pha);
    phaTrans(dstLin) = pha(:);

    if any(isnan(phaTrans),"all")
        error("nan in phaTrans")
    end

    tmpDiff = max(abs(phaTrans - pha),[],"all");

    if tmpMaxDiff < tmpDiff
        tmpMaxDiff = tmpDiff;
    end
end

end
