function isRot45 = CheckRotation45_2D(ph)
% check if the density has a 45 rotation
% only for 2D square structures with Nx==Ny, Nz==1, Lx==Ly


[Nx,Ny,Nz] = size(ph);

if Nx==Ny && Nz==1
    ipha = fftn(ph,[Nx,Ny]); %fft
    
    ipha = abs(ipha); 
    ipha(1:2:Nx,1:2:Ny) = 0; % set the odd terms to zero
    ipha(2:2:Nx,2:2:Ny) = 0;
    
    isRot45 = 0;
    if sum(ipha,'all') <eps
        isRot45 = 1;
    end
    
    % sum(ipha,'all')
else
    error('Nx~=Ny or Nz~=1!')
end

end