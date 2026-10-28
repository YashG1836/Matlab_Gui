function y = liveFailing(failNow, scale)
%LIVEFAILING  A live measurement that fails when failNow is true.
    if failNow
        error('testcase:live', 'Simulated measurement failure.');
    end
    y = scale * rand(1, 50);
end
