cau_hinh;

%% BER theo Rs với B_led = 3 MHz và 5 MHz

Rs_thu = [5e6 10e6 15e6 20e6 40e6];
B_led_Rs = [3e6 5e6];
SNR_Rs = 15;
soTap_Rs = 5;
soMauHuanLuyen_Rs = 2000;

% Mỗi hàng ứng với một băng thông LED
% Mỗi cột ứng với một tốc độ symbol
BER_truoc_Rs = zeros(numel(B_led_Rs),numel(Rs_thu));
BER_sau_Rs = zeros(numel(B_led_Rs),numel(Rs_thu));

fprintf('\n--- BER theo Rs tai SNR = 15 dB ---\n');

for h = 1:numel(B_led_Rs)

    B_led = B_led_Rs(h);

    for q = 1:numel(Rs_thu)

        Rs_hienTai = Rs_thu(q);
        Ts_hienTai = 1/Rs_hienTai;
        alpha_Rs = exp(-2*pi*B_led*Ts_hienTai);

        % Tín hiệu sau LED
        rSach_Rs = zeros(1,N);
        rSach_Rs(1) = a(1);

        for k = 2:N
            rSach_Rs(k) = alpha_Rs*rSach_Rs(k-1) ...
                        + (1-alpha_Rs)*a(k);
        end

        % Thêm nhiễu ở SNR 15 dB
        % SNR_Rs = 15 dB được định nghĩa tại Rs = 10 MHz (biến Rs ở đầu file).
        % Rs tăng thì băng thông nhiễu tăng, nên công suất nhiễu tăng theo Rs.
        Pnhieu_Rs = P_ref/10^(SNR_Rs/10) * (Rs_hienTai/Rs);
        rng(2);
        n_Rs = sqrt(Pnhieu_Rs)*randn(1,N);
        r_Rs = rSach_Rs + n_Rs;

        % Tạo nhóm 5 mẫu thu liên tiếp
        soMau_Rs = N-soTap_Rs+1;
        X_Rs = zeros(soMau_Rs,soTap_Rs);
        d_Rs = zeros(soMau_Rs,1);

        for k = 1:soMau_Rs
            X_Rs(k,:) = r_Rs(k:k+soTap_Rs-1);
            d_Rs(k) = a(k+floor(soTap_Rs/2));
        end

        % Chia tập huấn luyện và kiểm tra
        soDongHuanLuyen_Rs = soMauHuanLuyen_Rs-soTap_Rs+1;

        X_train_Rs = X_Rs(1:soDongHuanLuyen_Rs,:);
        d_train_Rs = d_Rs(1:soDongHuanLuyen_Rs);

        viTriDauTest_Rs = soDongHuanLuyen_Rs+soTap_Rs;
        X_test_Rs = X_Rs(viTriDauTest_Rs:end,:);
        d_test_Rs = d_Rs(viTriDauTest_Rs:end);

        % Thu không cân bằng, quyết định từ mẫu giữa
        r_test_Rs = X_test_Rs(:,floor(soTap_Rs/2)+1);
        b_truoc_Rs = zeros(size(r_test_Rs));

        for k = 1:numel(r_test_Rs)
            if r_test_Rs(k) < 2
                b_truoc_Rs(k) = 1;
            elseif r_test_Rs(k) < 4
                b_truoc_Rs(k) = 3;
            elseif r_test_Rs(k) < 6
                b_truoc_Rs(k) = 5;
            else
                b_truoc_Rs(k) = 7;
            end
        end

        % Tính trọng số bộ cân bằng 5 tap
        w_Rs = (X_train_Rs' * X_train_Rs) \ ...
               (X_train_Rs' * d_train_Rs);

        y_Rs = X_test_Rs*w_Rs;

        % Quyết định mức 4-PAM sau cân bằng
        b_sau_Rs = zeros(size(y_Rs));

        for k = 1:numel(y_Rs)
            [giaTriNho,viTriMuc] = min(abs(y_Rs(k)-muc));
            b_sau_Rs(k) = muc(viTriMuc);
        end

        % Đổi mức phát và mức thu thành bit Gray
        bitDung_Rs = gray((d_test_Rs+1)/2,:);
        bitTruoc_Rs = gray((b_truoc_Rs+1)/2,:);
        bitSau_Rs = gray((b_sau_Rs+1)/2,:);

        % Tính BER
        BER_truoc_Rs(h,q) = ...
            nnz(bitDung_Rs ~= bitTruoc_Rs)/numel(bitDung_Rs);

        BER_sau_Rs(h,q) = ...
            nnz(bitDung_Rs ~= bitSau_Rs)/numel(bitDung_Rs);

        fprintf(['B_led = %.0f MHz, Rs = %.0f MHz, B_led/Rs = %.3f, ' ...
                 'BER truoc = %.6f, BER sau = %.6f\n'], ...
            B_led/1e6,Rs_hienTai/1e6,B_led/Rs_hienTai, ...
            BER_truoc_Rs(h,q),BER_sau_Rs(h,q));
    end
end

% Vẽ BER theo Rs
BER_truoc_Rs_ve = BER_truoc_Rs;
BER_sau_Rs_ve = BER_sau_Rs;

BER_truoc_Rs_ve(BER_truoc_Rs_ve == 0) = NaN;
BER_sau_Rs_ve(BER_sau_Rs_ve == 0) = NaN;

figure;

subplot(1,2,1);
semilogy(Rs_thu/1e6,BER_truoc_Rs_ve(1,:),'-o', ...
    'DisplayName','LED 3 MHz');
hold on;
semilogy(Rs_thu/1e6,BER_truoc_Rs_ve(2,:),'-s', ...
    'DisplayName','LED 5 MHz');
grid on;
xlabel('Tốc độ symbol R_s (MHz)');
ylabel('BER');
title('Không cân bằng');
legend('Location','best');

subplot(1,2,2);
semilogy(Rs_thu/1e6,BER_sau_Rs_ve(1,:),'-o', ...
    'DisplayName','LED 3 MHz');
hold on;
semilogy(Rs_thu/1e6,BER_sau_Rs_ve(2,:),'-s', ...
    'DisplayName','LED 5 MHz');
grid on;
xlabel('Tốc độ symbol R_s (MHz)');
ylabel('BER');
title('Có cân bằng 5 tap');
legend('Location','best');

