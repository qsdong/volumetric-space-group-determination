function [symOpsRtQ] = getSymOpsRt2d_hkl1024flatten()
    % Load the cached symmetry operations for RTQ2d_hkl1024flatten from a .mat file.
    
    persistent cachedData
    
    if isempty(cachedData)
        % Get the directory of the current .m file
        [currentDir, ~, ~] = fileparts(mfilename('fullpath'));
        
        % Construct the full file path
        filename = 'SymOperationsRTQ2d_hkl1024flatten.mat';
        fullpath = fullfile(currentDir, filename);
        
        % Check if the file exists
        if ~exist(fullpath, 'file')
            error('file: "%s" not found in: "%s"', filename, currentDir);
        end
        
        % Load the data
        cache = load(fullpath);
        cachedData = cache.SymOpTable;
    end
    
    symOpsRtQ = cachedData;
end