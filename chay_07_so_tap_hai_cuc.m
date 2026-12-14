cau_hinh;

%% BER theo số tap của bộ cân bằng, LED hai cực nối tiếp
% LED một cực chỉ cần 3 tap nên đường BER phẳng sớm.
% Thêm một cực nữa (LED + mạch thu) để thấy khi nào tăng tap còn có ích.

B_led_tap2 = 2e6;        % Băng thông mỗi cực
SNR_tap2 = 22;
tap_thu2 = [1 3 5 7 9 11 15 21];
BER_theo_tap2 = zeros(1,numel(tap_thu2));

% Cực thứ nhất
alpha = exp(-2*pi*B_led_tap2*Ts);
rSach = zeros(1,N);
rSach(1) = a(1);

for k = 2:N
    rSach(k) = alpha*rSach(k-1) + (1-alpha)*a(k);
end

% Cực thứ hai nhận tín hiệu ra của cực thứ nhất
rSach_2cuc = zeros(1,N);
rSach_2cuc(1) = rSach(1);

for k = 2:N
    rSach_2cuc(k) = alpha*rSach_2cuc(k-1) + (1-alpha)*rSach(k);
end

% Thêm cùng một dãy nhiễu cho mọi số tap
Pnhieu = P_ref / 10^(SNR_tap2/10);
rng(2);
n = sqrt(Pnhieu)*randn(1,N);
r = rSach_2cuc + n;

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

BER_khong_eq_tap2 = nnz(bitDung_khong_eq ~= bitThu_khong_eq) ...
    / numel(bitDung_khong_eq);

fprintf('\n--- LED hai cuc, SNR = 22 dB ---\n');
fprintf('Khong can bang, BER = %.6f\n', BER_khong_eq_tap2);

for q = 1:numel(tap_thu2)

    soTap_hienTai = tap_thu2(q);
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
    BER_theo_tap2(q) = nnz(bitDung_tap ~= bitThu_tap) ...
                       / numel(bitDung_tap);

    fprintf('So tap = %d, BER = %.6f\n', ...
        soTap_hienTai, BER_theo_tap2(q));
end

% Vẽ BER theo số tap
BER_tap_ve2 = BER_theo_tap2;
BER_tap_ve2(BER_tap_ve2 == 0) = NaN;

figure;
semilogy(tap_thu2, BER_tap_ve2, '-o');
hold on;
yline(BER_khong_eq_tap2, 'k--', 'DisplayName', 'Không cân bằng');
legend('Cân bằng', 'Không cân bằng', 'Location', 'best');
grid on;
xlabel('Số tap');
ylabel('BER bit');
title('BER theo số tap, LED hai cực, mỗi cực 2 MHz, SNR = 22 dB');



