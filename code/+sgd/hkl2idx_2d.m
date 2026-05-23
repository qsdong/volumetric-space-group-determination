function idxList = hkl2idx_2d(hklList, Nx, Ny)

idxList = hklList*nan;

for ii=1:size(hklList,1)
    h0 = hklList(ii,1);
    k0 = hklList(ii,2);


    idxX = mod(-h0, Nx);
    idxY = mod(-k0, Ny); 
    % The negative sign is used because the forward FFT corresponds to F-->rho in crystallography, 
    % while the inverse FFT corresponds to rho-->F. 

    % idxX = mod(h0, Nx);
    % idxY = mod(k0, Ny);


    idxList(ii,:) = [idxX+1 ,idxY+1];
    % +1 is added because MATLAB indexing starts at 1, not 0.

end

end
