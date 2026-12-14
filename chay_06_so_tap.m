cau_hinh;

%% BER theo số tap của bộ cân bằng

B_led_tap = 3e6;
SNR_tap = 15;
tap_thu = [1 3 5 7 9 11 15 21];
BER_theo_tap = zeros(1,numel(tap_thu));

% Tạo tín hiệu sau LED
alpha = exp(-2*pi*B_led_tap*Ts);
rSach = zeros(1,N);
rSach(1) = a(1);

for k = 2:N
    rSach(k) = alpha*rSach(k-1) + (1-alpha)*a(k);
end

% Thêm cùng một dãy nhiễu cho mọi số tap
Pnhieu = P_ref / 10^(SNR_tap/10);
rng(2);
n = sqrt(Pnhieu)*randn(1,N);
r = rSach + n;

% Dùng cùng symbol huấn luyện và symbol kiểm tra cho mọi độ dài tap
% Với tối đa 21 tap, mỗi bên cần 10 mẫu nên lùi vị trí đầu và cuối
viTriHuanLuyen = 11:1990;
viTriKiemTra = 2011:N-10;
% Tính BER không cân bằng trên cùng các symbol kiểm tra
r_test_khong_eq = r(viTriKiemTra);
a_test_khong_eq = a(viTriKiemTra);

b_khong_eq_tap = zeros(size(r_test_khong_eq));

for i = 1:numel(r_test_khong_eq)
    [~, viTriMuc] = min(abs(r_test_khong_eq(i) - muc));
    b_khong_eq_tap(i) = muc(viTriMuc);
end

bitDung_khong_eq = zeros(numel(a_test_khong_eq),2);
bitThu_khong_eq = zeros(numel(b_khong_eq_tap),2);

for i = 1:numel(a_test_khong_eq)
    viTriPhat = (a_test_khong_eq(i)+1)/2;
    viTriThu = (b_khong_eq_tap(i)+1)/2;

    bitDung_khong_eq(i,:) = gray(viTriPhat,:);
    bitThu_khong_eq(i,:) = gray(viTriThu,:);
end

BER_khong_eq_tap = nnz(bitDung_khong_eq ~= bitThu_khong_eq) ...
    / numel(bitDung_khong_eq);

fprintf('Khong can bang, BER = %.6f\n', BER_khong_eq_tap);
for q = 1:numel(tap_thu)

    soTap_hienTai = tap_thu(q);
    nuaTap = floor(soTap_hienTai/2);

    % Tạo nhóm mẫu thu để huấn luyện
    X_train_tap = zeros(numel(viTriHuanLuyen),soTap_hienTai);
    d_train_tap = a(viTriHuanLuyen).';

    for i = 1:numel(viTriHuanLuyen)
        viTri = viTriHuanLuyen(i);
        X_train_tap(i,:) = r(viTri-nuaTap:viTri+nuaTap);
    end

    % Tạo nhóm mẫu thu để kiểm tra
    X_test_tap = zeros(numel(viTriKiemTra),soTap_hienTai);
    d_test_tap = a(viTriKiemTra).';

    for i = 1:numel(viTriKiemTra)
        viTri = viTriKiemTra(i);
        X_test_tap(i,:) = r(viTri-nuaTap:viTri+nuaTap);
    end

    % Tìm trọng số bộ cân bằng
    w_tap = (X_train_tap' * X_train_tap) \ ...
            (X_train_tap' * d_train_tap);

    % Ước lượng symbol
    y_tap = X_test_tap * w_tap;

    % Chọn mức 4-PAM gần mức ước lượng nhất
    b_tap = zeros(size(y_tap));

    for i = 1:numel(y_tap)
        [giaTriNho,viTriMuc] = min(abs(y_tap(i)-muc));
        b_tap(i) = muc(viTriMuc);
    end

    % Đổi symbol phát và thu thành bit Gray
    bitDung_tap = zeros(numel(d_test_tap),2);
    bitThu_tap = zeros(numel(b_tap),2);

    for i = 1:numel(d_test_tap)
        viTriPhat = (d_test_tap(i)+1)/2;
        viTriThu = (b_tap(i)+1)/2;

        bitDung_tap(i,:) = gray(viTriPhat,:);
        bitThu_tap(i,:) = gray(viTriThu,:);
    end

    % Tính BER
    BER_theo_tap(q) = nnz(bitDung_tap ~= bitThu_tap) ...
                      / numel(bitDung_tap);

    fprintf('So tap = %d, BER = %.6f\n', ...
        soTap_hienTai, BER_theo_tap(q));
end

% Vẽ BER theo số tap
BER_tap_ve = BER_theo_tap;
BER_tap_ve(BER_tap_ve == 0) = NaN;

figure;
semilogy(tap_thu, BER_tap_ve, '-o');
hold on;
yline(BER_khong_eq_tap, 'k--', 'DisplayName', 'Không cân bằng');
legend('Cân bằng', 'Không cân bằng', 'Location', 'best');
grid on;
xlabel('Số tap');
ylabel('BER bit');
title('BER theo số tap, LED 3 MHz, SNR = 15 dB');




