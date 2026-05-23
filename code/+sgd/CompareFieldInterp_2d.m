function tmpMaxDiff = CompareFieldInterp_2d(myStruct,R,t,xgrid,ygrid)
% Compare field matrices before and after transformation
% Compare phi(T^{-1}(r)) with phi(r)

% Qingshu Dong at 2024.05
% revised at 2026.03.16

Nx = myStruct.Nx;
Ny = myStruct.Ny;

% inverse transform: r_src = R^{-1}(r - t)
Rinv = inv(R);

xsrc = Rinv(1,1)*(xgrid - t(1)) + Rinv(1,2)*(ygrid - t(2));
ysrc = Rinv(2,1)*(xgrid - t(1)) + Rinv(2,2)*(ygrid - t(2));

% periodic wrap to [0,1)
xsrc = mod(xsrc,1);
ysrc = mod(ysrc,1);

% convert to 1-based continuous index
xq = xsrc * Nx + 1;
yq = ysrc * Ny + 1;

% Convert query arrays to point list to avoid MESHGRID/NDGRID warning
qSize = size(xq);
qPts = [xq(:), yq(:)];

tmpMaxDiff = -Inf;

for iDensity = 1:myStruct.numDensity
    pha = myStruct.cont{iDensity,1};

    % periodic extension
    phTmp = pha([1:Nx,1],[1:Ny,1]);

    % Use griddedInterpolant with ndgrid-style grid vectors
    F = griddedInterpolant({1:Nx+1, 1:Ny+1}, phTmp, 'spline', 'none');

    % Query as point list, then reshape back
    phaTrans = reshape(F(qPts), qSize);

    if any(isnan(phaTrans),"all")
        error("nan!")
    end

    tmpDiff = max(abs(phaTrans - pha),[],"all");

    if tmpMaxDiff < tmpDiff
        tmpMaxDiff = tmpDiff;
    end
end

end