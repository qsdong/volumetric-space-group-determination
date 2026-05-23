function [symOpsRtQ] = getSymOpsRt_hkl128flatten()

    % Load the cached symmetry operations for RTQ_hkl128flatten from a .mat file.
    
    persistent cachedData
    
    if isempty(cachedData)
        % Get the directory of the current .m file
        [currentDir, ~, ~] = fileparts(mfilename('fullpath'));
        
        % Construct the full file path
        filename = 'SymOperationsRTQ_hkl128flatten.mat';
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