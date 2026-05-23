function rho2r = OffsetMatrixFFT_2d(rho, ofxy)
% rho: Nx x Ny
% ofxy: [ofx, ofy]  (offset in each direction, in units of grid points)

% d  : [dx, dy]  (fraction of period in each direction)

[Nx,Ny] = size(rho);

d = ofxy./[Nx,Ny];

% frequency indices for each dimension (integer harmonics)
hx = 0:Nx-1;  
hx(hx > Nx/2) = hx(hx > Nx/2) - Nx;
ky = 0:Ny-1;  
ky(ky > Ny/2) = ky(ky > Ny/2) - Ny;


% make 2D grids (match rho dimensions)
[h,k] = ndgrid(hx, ky);

phase = exp(-2*pi*1i*(h*d(1) + k*d(2)));

rho2 = ifftn(fftn(rho) .* phase);
rho2i = imag(rho2);
rho2r  = real(rho2);

if max(rho2i,[],"all") >1e-6 %1e-8 %1e-12
    warning("max_rho2i=%e\n",max(rho2i,[],"all"))
end

end
