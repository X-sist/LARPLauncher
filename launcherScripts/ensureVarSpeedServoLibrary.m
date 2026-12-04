function ensureVarSpeedServoLibrary()
    % R2026a-compatible installation; does not require R2026b downloadLibrary.
    libraryFolder = fullfile(arduinoio.CLIRoot, 'user', 'libraries', 'VarSpeedServoRA4M1');
    if isfile(fullfile(libraryFolder, 'VarSpeedServoRA4M1.h')) && ...
            isfile(fullfile(libraryFolder, 'VarSpeedServoRA4M1.cpp'))
        return;
    end
    stagingFolder = tempname;
    mkdir(stagingFolder);
    removeStaging = onCleanup(@() rmdir(stagingFolder, 's'));
    archive = fullfile(stagingFolder, 'library.zip');
    url = 'https://github.com/KaledSouky/VarSpeedServoRA4M1/archive/refs/heads/main.zip';
    fprintf('Downloading VarSpeedServoRA4M1 from its author...\n');
    websave(archive, url, weboptions('Timeout', 60));
    unzip(archive, stagingFolder);
    sourceFolder = fullfile(stagingFolder, 'VarSpeedServoRA4M1-main');
    if ~isfile(fullfile(sourceFolder, 'VarSpeedServoRA4M1.h')) || ...
            ~isfile(fullfile(sourceFolder, 'VarSpeedServoRA4M1.cpp'))
        error('VariableServo:Download', 'The download did not contain the expected library files.');
    end
    if ~isfolder(libraryFolder)
        mkdir(libraryFolder);
    end
    copyfile(fullfile(sourceFolder, '*'), libraryFolder);
    fprintf('Installed library in %s\n', libraryFolder);
end
