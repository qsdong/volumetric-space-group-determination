function idxList = hkl2idx(hklList, Nx, Ny, Nz)

idxList = hklList*nan;

for ii=1:size(hklList,1)
    h0 = hklList(ii,1);
    k0 = hklList(ii,2);
    l0 = hklList(ii,3);

    idxX = mod(-h0, Nx);
    idxY = mod(-k0, Ny);
    idxZ = mod(-l0, Nz);
    % The negative sign is used because the forward FFT corresponds to F-->rho in crystallography, 
    % while the inverse FFT corresponds to rho-->F.

    % idxX = mod(h0, Nx);
    % idxY = mod(k0, Ny);
    % idxZ = mod(l0, Nz);


    idxList(ii,:) = [idxX+1 ,idxY+1, idxZ+1]; 
    % +1 is added because MATLAB indexing starts at 1, not 0.

end

end
