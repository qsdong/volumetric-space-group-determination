function tmpMaxDiff = CompareFieldInterp(myStruct,R,t,xgrid,ygrid,zgrid)
% Compare field matrices before and after transformation
% Compare phi(T^{-1}(r)) with phi(r)

Nx = myStruct.Nx;
Ny = myStruct.Ny;
Nz = myStruct.Nz;

% inverse transform: r_src = R^{-1}(r - t)
Rinv = inv(R);

xsrc = Rinv(1,1)*(xgrid - t(1)) + Rinv(1,2)*(ygrid - t(2)) + Rinv(1,3)*(zgrid - t(3));
ysrc = Rinv(2,1)*(xgrid - t(1)) + Rinv(2,2)*(ygrid - t(2)) + Rinv(2,3)*(zgrid - t(3));
zsrc = Rinv(3,1)*(xgrid - t(1)) + Rinv(3,2)*(ygrid - t(2)) + Rinv(3,3)*(zgrid - t(3));

% periodic wrap to [0,1)
xsrc = mod(xsrc,1);
ysrc = mod(ysrc,1);
zsrc = mod(zsrc,1);

% convert to 1-based continuous index
xq = xsrc * Nx + 1;
yq = ysrc * Ny + 1;
zq = zsrc * Nz + 1;

% Convert query arrays to point list to avoid MESHGRID/NDGRID warning
qSize = size(xq);
qPts = [xq(:), yq(:), zq(:)];

tmpMaxDiff = -Inf;

for iDensity = 1:myStruct.numDensity
    pha = myStruct.cont{iDensity,1};

    % periodic extension
    phTmp = pha([1:Nx,1],[1:Ny,1],[1:Nz,1]);

    % griddedInterpolant uses ndgrid/grid-vector convention
    F = griddedInterpolant({1:Nx+1, 1:Ny+1, 1:Nz+1}, phTmp, 'spline', 'none');

    % query as scattered points, then reshape back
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