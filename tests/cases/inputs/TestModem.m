classdef TestModem
%TESTMODEM  A small custom class used as a fixed input (value class).
%   m = TestModem(16) makes a 16-point QAM modem.

    properties
        Order = 4
    end

    methods
        function obj = TestModem(order)
            if nargin > 0
                obj.Order = order;
            end
        end

        function p = points(obj)
            % Constellation points, square QAM.
            m = sqrt(obj.Order);
            levels = -(m - 1):2:(m - 1);
            [i, q] = meshgrid(levels, levels);
            p = i(:) + 1i * q(:);
        end
    end
end
