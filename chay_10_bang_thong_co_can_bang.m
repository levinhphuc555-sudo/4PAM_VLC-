cau_hinh;

%% BER theo B_led/Rs, trước và sau cân bằng 5 tap

tiLe_eq = [0.15 0.25 0.3 0.5 0.75 1 1.5];
SNR_band_eq = 15;
soTap_band_eq = 5;
soMauHuanLuyen_band_eq = 2000;

BER_truoc_band_eq = zeros(size(tiLe_eq));
BER_sau_band_eq = zeros(size(tiLe_eq));

fprintf('\n--- BER theo B_led/Rs, SNR = 15 dB ---\n');

for h = 1:numel(tiLe_eq)

    B_led_hienTai = tiLe_eq(h)*Rs;
    alpha_hienTai = exp(-2*pi*B_led_hienTai*Ts);

    % Tính tín hiệu sau LED
    rSach_band = zeros(1,N);
    rSach_band(1) = a(1);

    for k = 2:N
        rSach_band(k) = alpha_hienTai*rSach_band(k-1) ...
                      + (1-alpha_hienTai)*a(k);
    end

    % Thêm nhiễu
    Pnhieu_band = P_ref/10^(SNR_band_eq/10);
    rng(2);
    n_band = sqrt(Pnhieu_band)*randn(1,N);
    r_band = rSach_band + n_band;

    % Tạo các nhóm 5 mẫu thu
    soMau_band = N-soTap_band_eq+1;
X_band = zeros(soMau_band,soTap_band_eq);   
d_band = zeros(soMau_band,1);

    for k = 1:soMau_band
        X_band(k,:) = r_band(k:k+soTap_band_eq-1);
        d_band(k) = a(k+floor(soTap_band_eq/2));
    end

    % Chia tập huấn luyện và kiểm tra
    soDongHuanLuyen_band = ...
        soMauHuanLuyen_band_eq-soTap_band_eq+1;

    X_train_band = X_band(1:soDongHuanLuyen_band,:);
    d_train_band = d_band(1:soDongHuanLuyen_band);

    viTriDauTest_band = soDongHuanLuyen_band+soTap_band_eq;
    X_test_band = X_band(viTriDauTest_band:end,:);
    d_test_band = d_band(viTriDauTest_band:end);

    % Quyết định trực tiếp từ mẫu giữa, không cân bằng
    r_test_band = X_test_band(:,floor(soTap_band_eq/2)+1);
    b_truoc_band = zeros(size(r_test_band));

    for k = 1:numel(r_test_band)
        if r_test_band(k) < 2
            b_truoc_band(k) = 1;
        elseif r_test_band(k) < 4
            b_truoc_band(k) = 3;
        elseif r_test_band(k) < 6
            b_truoc_band(k) = 5;
        else
            b_truoc_band(k) = 7;
        end
    end

    % Huấn luyện và áp dụng bộ cân bằng
    w_band = (X_train_band' * X_train_band) \ ...
             (X_train_band' * d_train_band);

    y_band = X_test_band*w_band;
    b_sau_band = zeros(size(y_band));

    for k = 1:numel(y_band)
        [giaTriNho,viTriMuc] = min(abs(y_band(k)-muc));
        b_sau_band(k) = muc(viTriMuc);
    end

    % Đổi mức phát và mức thu thành bit Gray
    bitDung_band = gray((d_test_band+1)/2,:);
    bitTruoc_band = gray((b_truoc_band+1)/2,:);
    bitSau_band = gray((b_sau_band+1)/2,:);

    % Tính BER
    BER_truoc_band_eq(h) = ...
        nnz(bitDung_band ~= bitTruoc_band)/numel(bitDung_band);

    BER_sau_band_eq(h) = ...
        nnz(bitDung_band ~= bitSau_band)/numel(bitDung_band);

    fprintf(['B_led/Rs = %.2f, B_led = %.1f MHz, ' ...
             'BER truoc = %.6f, BER sau = %.6f\n'], ...
        tiLe_eq(h),B_led_hienTai/1e6, ...
        BER_truoc_band_eq(h),BER_sau_band_eq(h));
end

% Vẽ BER trước và sau cân bằng
BER_truoc_band_ve = BER_truoc_band_eq;
BER_sau_band_ve = BER_sau_band_eq;

BER_truoc_band_ve(BER_truoc_band_ve == 0) = NaN;
BER_sau_band_ve(BER_sau_band_ve == 0) = NaN;

figure;
semilogy(tiLe_eq,BER_truoc_band_ve,'-o', ...
    'DisplayName','Không cân bằng');
hold on;
semilogy(tiLe_eq,BER_sau_band_ve,'-s', ...
    'DisplayName','Cân bằng 5 tap');

grid on;
xlabel('B_{LED}/R_s');
ylabel('BER');
title('BER theo B_{LED}/R_s, SNR = 15 dB');
legend('Location','best');
