cau_hinh;

%% BER theo tỉ lệ B_led/Rs, giữ SNR cố định

SNR_bandwidth = 15;
tiLe = [0.15 0.25 0.3 0.5 0.75 1 1.5];
BER_bandwidth = zeros(1,numel(tiLe));

Pnhieu = P_ref / 10^(SNR_bandwidth/10);

for h = 1:numel(tiLe)

    B_led = tiLe(h)*Rs;
    alpha = exp(-2*pi*B_led*Ts);

    rSach = zeros(1,N);
    rSach(1) = a(1);

    for k = 2:N
        rSach(k) = alpha*rSach(k-1) + (1-alpha)*a(k);
    end

    rng(2);
    n = sqrt(Pnhieu)*randn(1,N);
    r = rSach + n;

    % Bộ thu chọn mức 4-PAM
    b = zeros(1,N);

    for k = 1:N
        if r(k) < 2
            b(k) = 1;
        elseif r(k) < 4
            b(k) = 3;
        elseif r(k) < 6
            b(k) = 5;
        else
            b(k) = 7;
        end
    end

    % Đổi mức thu thành bit Gray
    thu = zeros(N,2);

    for k = 1:N
        j = (b(k)+1)/2;
        thu(k,:) = gray(j,:);
    end

    sobitloi = nnz(phat ~= thu);
    BER_bandwidth(h) = sobitloi/numel(phat);

    fprintf('B_led/Rs = %.2f, B_led = %.1f MHz, SNR = %d dB, BER = %.6f\n', ...
        tiLe(h), B_led/1e6, SNR_bandwidth, BER_bandwidth(h));
end

BER_ve_bandwidth = BER_bandwidth;
BER_ve_bandwidth(BER_ve_bandwidth == 0) = NaN;

figure;
semilogy(tiLe, BER_ve_bandwidth, '-o');
grid on;
xlabel('B_{LED}/R_s');
ylabel('BER');
title('BER theo băng thông LED, SNR = 15 dB');

