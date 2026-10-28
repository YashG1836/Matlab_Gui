function [snrDb, ber] = berCurves(maxSnr)
%BERCURVES  Theoretical BPSK bit error rate up to maxSnr dB.
    snrDb = 0:0.5:maxSnr;
    ber = 0.5 * erfc(sqrt(10.^(snrDb / 10)));
end
