cau_hinh;

%% BER theo SNR, chưa dùng bộ cân bằng

for h = 1:2

    B_led = B_led_thu(h);
    alpha = exp(-2*pi*B_led*Ts);

    rSach = zeros(1,N);
    rSach(1) = a(1);

    for k = 2:N
        rSach(k) = alpha*rSach(k-1) + (1-alpha)*a(k);
    end

    for q = 1:numel(SNR_dB)

        SNR_hienTai = SNR_dB(q);
        Pnhieu = P_ref / 10^(SNR_hienTai/10);

        rng(2);
        n = sqrt(Pnhieu)*randn(1,N);
        r = rSach + n;

        % Bộ thu chọn mức 4-PAM gần mẫu nhận được nhất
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

        % Đổi các mức thu thành bit Gray
        thu = zeros(N,2);

        for k = 1:N
            j = (b(k)+1)/2;
            thu(k,:) = gray(j,:);
        end

        sobitloi = nnz(phat ~= thu);
        tongbit = numel(phat);
        BER_tatCa(h,q) = sobitloi/tongbit;

        fprintf('B_led = %d MHz, SNR = %2d dB, bit loi = %d, BER = %.6f\n', ...
            B_led/1e6, SNR_hienTai, sobitloi, BER_tatCa(h,q));
    end
end

% Để vẽ trên trục logarit, thay BER bằng 0 thành NaN
BER_ve = BER_tatCa;
BER_ve(BER_ve == 0) = NaN;

figure;
semilogy(SNR_dB, BER_ve(1,:), '-o', ...
    'DisplayName','LED 3 MHz');
hold on;
semilogy(SNR_dB, BER_ve(2,:), '-s', ...
    'DisplayName','LED 5 MHz');

grid on;
xlabel('SNR (dB)');
ylabel('BER');
title('BER theo SNR, chưa dùng bộ cân bằng');
legend('Location','southwest');


