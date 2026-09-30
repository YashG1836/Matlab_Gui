function plot_noisy_data(est, gt)

figure;
scatter(real(est),imag(est),100,'b','filled','o');
hold on;
scatter(real(gt),imag(gt),300,'r','*');

xlabel('I-channel')
ylabel('Q-channel')
title('Constellation Diagram')
legend('Estimated', 'Ground Truth');
grid on;
axis equal;
hold off;
box on;

end