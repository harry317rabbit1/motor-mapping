function smoke_test()
% No recordings, file dialogs, workspace resets or data writes.
root = fileparts(mfilename('fullpath'));
saved = path;
restore = onCleanup(@() path(saved));
addpath(fullfile(root, 'maps', 'grading'));
addpath(fullfile(root, 'emg', 'legacy'));
test_features();
assert(isequal(process_data([-1 0 1 42]), [0 0 1 5]));
assert(isequal(process_data(30:-1:11), repelem(5:-1:2, 5)));
files = dir(fullfile(root, '**', '*.m'));
for i = 1:numel(files)
    src = fullfile(files(i).folder, files(i).name);
    tree = mtree(src, '-file');
    errors = mtfind(tree, 'Kind', 'ERR');
    if ~isempty(indices(errors))
        error('Parse failure: %s', files(i).name);
    end
end
fprintf('PASS: EMG, grading checks and %d MATLAB syntax trees.\n', numel(files));
end
