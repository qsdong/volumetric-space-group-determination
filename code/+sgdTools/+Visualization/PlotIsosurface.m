function PlotIsosurface(myStruct)
% Qingshu Dong 2024.05

figure;
hold on;

Lxyz = myStruct.Lxyz/max(myStruct.Lxyz);

isRotate = 0;
viewAngle = [105,10];

sgdTools.Visualization.SetBox(Lxyz(1),Lxyz(2),Lxyz(3),isRotate,viewAngle)

Iso = 0.5;

sgdTools.Visualization.DrawIsoCap(myStruct.cont{1,1}, Lxyz, Iso, [1,0,0], 1, isRotate)
% sgd.Visualization.DrawIsoCap(myStruct.cont{2,1}, Lxyz, Iso, [0,1,0], 1, isRotate)
if numel(myStruct.cont) == 3 || numel(myStruct.cont) == 6
    sgdTools.Visualization.DrawIsoCap(myStruct.cont{3,1}, Lxyz, Iso, [0,0,1], 1, isRotate)
end

sgdTools.Visualization.SetLight()

end