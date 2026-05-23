function myStruct = UiReadFile(matName,defaultType)
% Read a file by the user and return the data structure
% Qingshu Dong at 2024.05


% Create a folder to store the last path
if ~isfolder(fullfile(userpath,'lastPath'))
    mkdir(fullfile(userpath,'lastPath'));
end

% Load the last path
try
    load(matName);
catch
    defaultPath = pwd; % Start from the current folder
end
if defaultPath == 0
    defaultPath = pwd;
end
dirtmp =  defaultPath;


% Choose a file by the user
if ~isempty(defaultType)
    [filename,filepath] = uigetfile(defaultType,'Choose a density file (xyz order)',defaultPath);
else
    [filename,filepath] = uigetfile({'*.bin';'*.txt';'*.*'},'Choose a density file (xyz order)',defaultPath);
end
defaultPath = filepath;
if filename==0 % user canceled
    disp('user canceled')
    myStruct = [];
    return; % exit the function
end

save(matName,'defaultPath')



% disp(fullfile(filepath,filename));

%  Get the file extension
[~,~,ext] = fileparts(filename);

% Read the file
if strcmp(ext,'.bin')
    myStruct = sgdTools.ReadFile.ReadBinAny(fullfile(filepath,filename)); % binary file
elseif strcmp(ext,'.txt') || strcmp(ext,'.dat')
    myStruct = sgdTools.ReadFile.ReadTextAny(fullfile(filepath,filename)); % text file
else
    error('unknown file type: %s',ext);
end


end