cau_hinh;

%% Baseline LED gần lý tưởng và LED 3 MHz

B_led_soSanh = [3e6 1e9];   % 3 MHz và 1 GHz
BER_baseline = zeros(2,numel(SNR_dB));

for h = 1:2

    B_led = B_led_soSanh(h);
    alpha = exp(-2*pi*B_led*Ts);

    % Tín hiệu sau LED
    rSach = zeros(1,N);
    rSach(1) = a(1);

    for k = 2:N
        rSach(k) = alpha*rSach(k-1) ...
            + (1-alpha)*a(k);
    end

    for q = 1:numel(SNR_dB)

        SNR_hienTai = SNR_dB(q);
        Pnhieu = P_ref / 10^(SNR_hienTai/10);

        % Dùng cùng dãy nhiễu cho hai trường hợp để dễ so sánh
        rng(2);
        n = sqrt(Pnhieu)*randn(1,N);
        r = rSach + n;

        % Bộ thu chọn mức 4-PAM theo các ngưỡng 2, 4, 6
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

        soBitLoi = nnz(phat ~= thu);
        BER_baseline(h,q) = soBitLoi/numel(phat);

        fprintf('LED = %.0f MHz, SNR = %2d dB, BER = %.6f\n', ...
            B_led/1e6,SNR_hienTai,BER_baseline(h,q));
    end
end

% BER bằng 0 không hiển thị được trên trục log
BER_baseline_ve = BER_baseline;
BER_baseline_ve(BER_baseline_ve == 0) = NaN;

figure;
semilogy(SNR_dB,BER_baseline_ve(1,:),'-o', ...
    'DisplayName','LED 3 MHz');
hold on;
semilogy(SNR_dB,BER_baseline_ve(2,:),'-s', ...
    'DisplayName','LED gần lý tưởng');

grid on;
xlabel('SNR (dB)');
ylabel('BER');
title('So sánh BER giữa LED giới hạn băng thông và baseline gần lý tưởng');
legend('Location','southwest');

