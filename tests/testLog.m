function out = testLog(action, varargin)
%TESTLOG  Keeps what each test observed, for the results table.
%   testLog('reset')                    forget everything recorded
%   testLog('add', id, observed, ok)    record one check
%   rows = testLog('rows')              all records: {id, observed, ok}
%   testLog('folder', f)                set the results folder
%   f = testLog('folder')               get it

    persistent rows folder
    if isempty(rows)
        rows = cell(0, 3);
    end
    out = [];
    switch action
        case 'reset'
            rows = cell(0, 3);
        case 'add'
            rows(end + 1, :) = varargin(1:3);
        case 'rows'
            out = rows;
        case 'folder'
            if ~isempty(varargin)
                folder = varargin{1};
            end
            out = folder;
    end
end
