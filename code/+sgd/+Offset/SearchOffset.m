function  [lam_best, J_best] = SearchOffset(irho,hklFlattenFixed, CrystalSystem, NonZeroFlag,lb,ub)

% If NonZeroFlag(i)=0, the offset along the corresponding lattice direction 
% is not observable from Fourier phase information and 
% does not affect space-group identification, 
% since global translations along this direction leave all symmetry relations invariant.

if isempty(hklFlattenFixed)
    lam_best = [0,0,0];
    J_best = 0;
    return
end

% [Nx, Ny, Nz] = size(rho);
% irho = fftn(rho);

[Nx, Ny, Nz] = size(irho);

maxValue = 0.01*max(abs(irho(:)));

hkl = hklFlattenFixed.hkl;
theta_deg = hklFlattenFixed.theta_deg;
% theta_deg==-1 is already removed in the Table

thetaFixed = theta_deg*pi/180;

idxList = sgd.hkl2idx(hkl, Nx, Ny, Nz);

F = zeros(size(idxList,1),1);
for hi = 1:size(idxList,1)
    F(hi) = irho(idxList(hi,1),idxList(hi,2),idxList(hi,3));
end
f_hkl = abs(F);
ag = angle(F); % returns values in the range (-pi, pi]

remain_flag = f_hkl> min(100,maxValue);
if sum(remain_flag) <10
    remain_flag = f_hkl> min(10,maxValue);
end
if sum(remain_flag) <10
    remain_flag = f_hkl> min(1,maxValue);
end
if sum(remain_flag) <10
    remain_flag = f_hkl> 1e-2;
end
if sum(remain_flag) <10
    remain_flag = f_hkl> 0;
    % warning("using all hkl");
end
hkl = hkl(remain_flag,:);

% F = F(remain_flag);
f_hkl = f_hkl(remain_flag);
ag = ag(remain_flag);
thetaFixed = thetaFixed(remain_flag);

ag = ag-thetaFixed; % This is the "ag" that we want to make close to 0 or pi by adjusting the offset lambda.

% we want to find a lambda=[lam1,lam2,lam3], ag0=hkl_groups.*lambda;
% such that in min(abs(ag+ag0-[-pi,0,pi]),[],2), each element is close to 0
% where hkl_groups is an N*3 array


H = double(hkl);
ag = ag(:);
A = 2*pi * [H(:,1)/Nx, H(:,2)/Ny, H(:,3)/Nz];

% w = ones(size(ag));
w = f_hkl.^2;

if isempty(lb)
    % lb = [-Nx/2; -Ny/2; -Nz/2];
    % ub = [ Nx/2;  Ny/2;  Nz/2];

    % lb = [-Nx/4; -Ny/4; -Nz/4];
    % ub = [ Nx/4;  Ny/4;  Nz/4];

    lb = [-Nx/8; -Ny/8; -Nz/8];
    ub = [ Nx/8;  Ny/8;  Nz/8];
end

% search with a coarse grid, to find a good initial guess for fmincon
step = 1;
% gridx = lb(1):step:ub(1);
% gridy = lb(2):step:ub(2);
% gridz = lb(3):step:ub(3);

gridx = lb(1)+1:step:ub(1)-1;
gridy = lb(2)+1:step:ub(2)-1;
gridz = lb(3)+1:step:ub(3)-1;

bestJ = inf; lam0 = [0;0;0];
for x = gridx
    for y = gridy
        for z = gridz
            lam = [x;y;z];
            J = sum(w .* (sin(ag - A*lam)).^2);
            if J < bestJ
                bestJ = J;
                lam0 = lam;
            end
        end
    end
end

% ---------- fmincon ----------
obj = @(lam) obj_sin2(lam, H, ag, Nx,Ny,Nz, w);
opts = optimoptions('fmincon','Algorithm','sqp', ...
    'Display','off', ...
    'MaxFunctionEvaluations',5e5, ...
    'FiniteDifferenceType','central'); % 'StepTolerance', 1e-8,...
% ,'Display','iter'

% J0 = obj_sin2([0,0,0], H, ag, Nx,Ny,Nz, w)

lam_best = fmincon(obj, lam0, [],[],[],[], lb, ub, [], opts);
lam_best = reshape(lam_best,1,[]);

% w_last = ones(size(ag));
w_last = w;


J_best = obj_sin2(lam_best, H, ag, Nx,Ny,Nz, w_last);
J_best = J_best/numel(ag); 



% This step is optional
[lam_moved, J_moved, success_flag] = move_lambda(lam_best, H, ag, w_last,Nx,Ny,Nz, J_best, CrystalSystem, NonZeroFlag);

if success_flag
    lam_best = lam_moved;
    J_best = J_moved;
end


% disp(lam_best)

% J measures the weighted mean squared deviation of the phase residuals 
% from the symmetry-allowed values (0 or π), 
% after compensating for a global translational offset.
% Theoretically as long as J_best is sufficiently small, it can be considered that a suitable offset has been found.


end


function J = obj_sin2(lam, H, ag, Nx,Ny,Nz, w)
    A = 2*pi * [H(:,1)/Nx, H(:,2)/Ny, H(:,3)/Nz];
    phi = ag(:) - A*lam(:);
    J = sum( w .* (sin(phi).^2) );
end


function [lam_moved, J_moved, success_flag] = move_lambda(lam, H, ag, w_last,Nx,Ny,Nz, J_best, CrystalSystem, NonZeroFlag)

success_flag = true;
lam_moved = lam;

% w = ones(size(ag));
Nxyz = [Nx,Ny,Nz];


for i = 1:3

    if ~NonZeroFlag(i)
        continue;
    end

    NN = Nxyz(i)/4;

    if strcmp(CrystalSystem,"Trigonal") || strcmp(CrystalSystem,"Hexagonal")
        NNList = [-2*NN-NN*5/3, -NN*4/3, -NN,-NN*2/3,-NN/3, 0, NN/3, NN*2/3,NN, NN*4/3, NN*5/3, 2*NN]';
    else
        NNList = [-2*NN, -NN, 0, NN, 2*NN]';
    end

    JtryList = zeros(numel(NNList),1);
    lamList_i = zeros(numel(NNList),1);
    for tryidx = 1:numel(NNList)
        lam_try = lam;
        lam_try(i) = lam_try(i) +NNList(tryidx);
        lamList_i(tryidx) = lam_try(i);
        JtryList(tryidx) = obj_sin2(lam_try, H, ag, Nx,Ny,Nz, w_last)/numel(ag);
    end

    result = [abs(lamList_i), lamList_i, JtryList, abs(JtryList-J_best)];
    % abs(lamList_i) is only used for sorting; abs(JtryList-J_best) is used to determine that the error has not changed significantly
    result = sortrows(result,[1,4,3,2]);

    for ir=1:size(result,1)
        if result(ir,4) <1e-10
            lam_moved(i) = result(ir,2);
            break;
        end
    end

end

% Finally, calculate the error again
J_moved = obj_sin2(lam_moved, H, ag, Nx,Ny,Nz, w_last)/numel(ag);


if abs(J_moved -J_best)>1e-10
    % Move failed, roll back
    fprintf("roll back\n")
    success_flag = false;
    lam_moved = lam;
    J_moved = J_best;
end


end