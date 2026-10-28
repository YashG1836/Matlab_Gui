function plotBer(snrDb, ber)
%PLOTBER  Bit error rate on a logarithmic y-axis.
    figure;
    semilogy(snrDb, ber, 'o-', 'LineWidth', 1.2);
    grid on;
    xlabel('SNR (dB)');
    ylabel('Bit error rate');
    title('BPSK bit error rate');
end
