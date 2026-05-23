function rho2r = OffsetMatrixFFT(rho, ofxyz)
% rho: Nx x Ny x Nz
% ofxyz: [ofx, ofy, ofz]  (offset in each direction, in units of grid points)

% d  : [dx, dy, dz]  (fraction of period in each direction)

[Nx,Ny,Nz] = size(rho);

d = ofxyz./[Nx,Ny,Nz];

% frequency indices for each dimension (integer harmonics)
hx = 0:Nx-1;  
hx(hx > Nx/2) = hx(hx > Nx/2) - Nx;
ky = 0:Ny-1;  
ky(ky > Ny/2) = ky(ky > Ny/2) - Ny;
lz = 0:Nz-1;  
lz(lz > Nz/2) = lz(lz > Nz/2) - Nz;

% make 3D grids (match rho dimensions)
[h,k,l] = ndgrid(hx, ky, lz);

phase = exp(-2*pi*1i*(h*d(1) + k*d(2) + l*d(3)));

rho2 = ifftn(fftn(rho) .* phase);
rho2i = imag(rho2);
rho2r  = real(rho2);

% if max(rho2i,[],"all") >1e-6 %1e-8 %1e-12
%     warning("max_rho2i=%e\n",max(rho2i,[],"all"))
% end

end
