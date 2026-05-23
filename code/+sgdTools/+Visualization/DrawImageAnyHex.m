function DrawImageAnyHex(myStruct)
% Qingshu Dong 2024.05

figure;
hold on;

transposeFlag = true;
if myStruct.Nz == 1
    myStruct.Nz = myStruct.Nx;
    myStruct.Nx = 1;
    myStruct.Nxyz = myStruct.Nxyz([3,2,1]);
    myStruct.Lxyz = myStruct.Lxyz([3,2,1]);
    transposeFlag = false;
end
Nx = myStruct.Nx;
Ny = myStruct.Ny;
Nz = myStruct.Nz;


if ~isnan(myStruct.Lx)
    if isfield(myStruct,'colNum')
        componentCount = myStruct.colNum/2;
    else
        componentCount = length(myStruct.cont);
    end
    Lxyz = myStruct.Lxyz/max(myStruct.Lxyz);


[xgrid,ygrid] = sgdTools.GenHexGrid(Lxyz(3),Lxyz(2),myStruct.Nz,myStruct.Ny);

    if componentCount == 2 || componentCount == 1
        ph = squeeze(myStruct.cont{1,1}); 
        if transposeFlag
            ph = ph';
        end
        % imagesc('XData',linspace(0,Lxyz(2),myStruct.Ny),'YData',linspace(0,Lxyz(3),myStruct.Nz),'CData',ph);
        surf(xgrid,ygrid,zeros(size(xgrid)),ph([1:Nz,1],[1:Ny,1],:),'EdgeColor','none');
        view([0,90])
        n = 100;
        fillmat = zeros(1,n);
        mapa=[linspace(0,1,n);linspace(1,0,n);fillmat]'; % green to red
        colormap(mapa)
        % colorbar
        set(gca,'CLim',[0,1]);
    elseif componentCount == 3
        ph(:,:,1) =  squeeze(myStruct.cont{1,1});
        ph(:,:,2) =  squeeze(myStruct.cont{2,1});
        ph(:,:,3) =  squeeze(myStruct.cont{3,1});
        if transposeFlag
            ph=permute(ph,[2 1 3]);  
        end

        surf(xgrid,ygrid,zeros(size(xgrid)),ph([1:Nz,1],[1:Ny,1],:),'EdgeColor','none');%,'FaceAlpha',0.5
        view([0,90])
    else
        error('Error componentCount !');
    end
    axis equal;
    axis tight;
    axis off;
end

end
