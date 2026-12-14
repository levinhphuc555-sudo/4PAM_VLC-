cau_hinh;

%% Thử bộ cân bằng tuyến tính FIR 5 tap tại SNR = 15 dB

B_led = 3e6;
SNR_eq = 15;
soTap = 5;
soMauHuanLuyen = 2000;

% Tạo tín hiệu sau LED
alpha = exp(-2*pi*B_led*Ts);

rSach = zeros(1,N);
rSach(1) = a(1);

for k = 2:N
    rSach(k) = alpha*rSach(k-1) + (1-alpha)*a(k);
end

% Thêm nhiễu
Pnhieu = P_ref / 10^(SNR_eq/10);
rng(2);
n = sqrt(Pnhieu)*randn(1,N);
r = rSach + n;

% Mỗi hàng của X chứa soTap mẫu thu liên tiếp
soMau = N - soTap + 1;
X = zeros(soMau,soTap);
d = zeros(soMau,1);

for k = 1:soMau
    X(k,:) = r(k:k+soTap-1);
    d(k) = a(k + floor(soTap/2));
end

% Tạo tập huấn luyện
soDongHuanLuyen = soMauHuanLuyen - soTap + 1;
X_train = X(1:soDongHuanLuyen,:);
d_train = d(1:soDongHuanLuyen);

% Bỏ các cửa sổ ở ranh giới để dữ liệu không chồng nhau
viTriDauTapKiemTra = soDongHuanLuyen + soTap;
X_test = X(viTriDauTapKiemTra:end,:);
d_test = d(viTriDauTapKiemTra:end);

% Bộ thu không cân bằng dùng mẫu ở giữa nhóm
r_test = X_test(:,floor(soTap/2)+1);
b_khong_can_bang = zeros(size(r_test));

for k = 1:numel(r_test)
    if r_test(k) < 2
        b_khong_can_bang(k) = 1;
    elseif r_test(k) < 4
        b_khong_can_bang(k) = 3;
    elseif r_test(k) < 6
        b_khong_can_bang(k) = 5;
    else
        b_khong_can_bang(k) = 7;
    end
end

% Tìm trọng số tuyến tính từ tập huấn luyện
w = (X_train' * X_train) \ (X_train' * d_train);
w_eye = w;   % Lưu trọng số để dùng ở phần eye
% Áp dụng bộ cân bằng lên tập kiểm tra
y = X_test * w;
d_test_15 = d_test;
r_test_15 = r_test;
y_15 = y;

for mucDangXet = [1 3 5 7]
    chon = (d_test_15 == mucDangXet);

    fprintf('Muc %d: truoc = %.3f, sau = %.3f\n', ...
        mucDangXet, std(r_test_15(chon)), std(y_15(chon)));
end
% Chọn mức 4-PAM gần mức ước lượng nhất
b_eq = zeros(size(y));

for k = 1:numel(y)
    [giaTriNho,viTri] = min(abs(y(k)-muc));
    b_eq(k) = muc(viTri);
end

% Đổi symbol phát trong tập kiểm tra thành bit Gray
dung = d_test(:);
phat_test = zeros(numel(dung),2);

for k = 1:numel(dung)
    i = (dung(k)+1)/2;
    phat_test(k,:) = gray(i,:);
end

% Đổi kết quả không cân bằng thành bit Gray
thu_truoc = zeros(numel(b_khong_can_bang),2);

for k = 1:numel(b_khong_can_bang)
    i = (b_khong_can_bang(k)+1)/2;
    thu_truoc(k,:) = gray(i,:);
end

% Đổi kết quả sau cân bằng thành bit Gray
thu_sau = zeros(numel(b_eq),2);

for k = 1:numel(b_eq)
    i = (b_eq(k)+1)/2;
    thu_sau(k,:) = gray(i,:);
end

% Tính BER bit trước và sau cân bằng
BER_bit_truoc = nnz(phat_test ~= thu_truoc)/numel(phat_test);
BER_bit_sau = nnz(phat_test ~= thu_sau)/numel(phat_test);

fprintf('BER bit truoc can bang = %.6f\n', BER_bit_truoc);
fprintf('BER bit sau can bang   = %.6f\n', BER_bit_sau);

% Tính SER sau cân bằng
soSymbolLoi_eq = nnz(b_eq(:) ~= dung);
SER_eq = soSymbolLoi_eq/numel(dung);
fprintf('SER sau can bang = %.6f\n', SER_eq);


%% So sánh BER theo SNR: không cân bằng và có cân bằng

B_led = 3e6;
soTap = 5;
soMauHuanLuyen = 2000;

BER_truoc_SNR = zeros(1,numel(SNR_dB));
BER_sau_SNR = zeros(1,numel(SNR_dB));

% Tạo các symbol mục tiêu
soMau = N - soTap + 1;
d = zeros(soMau,1);

for k = 1:soMau
    d(k) = a(k + floor(soTap/2));
end

soDongHuanLuyen = soMauHuanLuyen - soTap + 1;

for q = 1:numel(SNR_dB)

    SNR_hienTai = SNR_dB(q);

    % Tạo tín hiệu sau LED
    alpha = exp(-2*pi*B_led*Ts);
    rSach = zeros(1,N);
    rSach(1) = a(1);

    for k = 2:N
        rSach(k) = alpha*rSach(k-1) + (1-alpha)*a(k);
    end

    % Thêm nhiễu
    Pnhieu = P_ref / 10^(SNR_hienTai/10);
    rng(2);
    n = sqrt(Pnhieu)*randn(1,N);
    r = rSach + n;

    % Gom các nhóm 5 mẫu thu
    X = zeros(soMau,soTap);

    for k = 1:soMau
        X(k,:) = r(k:k+soTap-1);
    end

    % Tách tập huấn luyện và tập kiểm tra
    X_train = X(1:soDongHuanLuyen,:);
    d_train = d(1:soDongHuanLuyen);

    % Bỏ cửa sổ ở ranh giới để hai tập không chồng lấn
    viTriDauTapKiemTra = soDongHuanLuyen + soTap;
    X_test = X(viTriDauTapKiemTra:end,:);
    d_test = d(viTriDauTapKiemTra:end);

    % Bộ thu không cân bằng: quyết định từ mẫu giữa
    r_test = X_test(:,floor(soTap/2)+1);
    b_truoc = zeros(size(r_test));

    for k = 1:numel(r_test)
        if r_test(k) < 2
            b_truoc(k) = 1;
        elseif r_test(k) < 4
            b_truoc(k) = 3;
        elseif r_test(k) < 6
            b_truoc(k) = 5;
        else
            b_truoc(k) = 7;
        end
    end

    % Huấn luyện bộ cân bằng và áp dụng lên tập kiểm tra
    w = (X_train' * X_train) \ (X_train' * d_train);
    y = X_test * w;

    b_sau = zeros(size(y));

    for k = 1:numel(y)
        [giaTriNho,viTri] = min(abs(y(k)-muc));
        b_sau(k) = muc(viTri);
    end

    % Đổi symbol phát và symbol thu thành bit Gray
    bitDung = zeros(numel(d_test),2);
    bitTruoc = zeros(numel(d_test),2);
    bitSau = zeros(numel(d_test),2);

    for k = 1:numel(d_test)
        i = (d_test(k)+1)/2;
        j = (b_truoc(k)+1)/2;
        m = (b_sau(k)+1)/2;

        bitDung(k,:) = gray(i,:);
        bitTruoc(k,:) = gray(j,:);
        bitSau(k,:) = gray(m,:);
    end

    % Tính BER trước và sau cân bằng
    BER_truoc_SNR(q) = nnz(bitDung ~= bitTruoc)/numel(bitDung);
    BER_sau_SNR(q) = nnz(bitDung ~= bitSau)/numel(bitDung);

    fprintf('SNR = %2d dB, BER truoc = %.6f, BER sau = %.6f\n', ...
        SNR_hienTai, BER_truoc_SNR(q), BER_sau_SNR(q));
end

% Vẽ hai đường BER
BER_truoc_ve = BER_truoc_SNR;
BER_sau_ve = BER_sau_SNR;
BER_truoc_ve(BER_truoc_ve == 0) = NaN;
BER_sau_ve(BER_sau_ve == 0) = NaN;

figure;
semilogy(SNR_dB, BER_truoc_ve, '-o', ...
    'DisplayName','Không cân bằng');
hold on;
semilogy(SNR_dB, BER_sau_ve, '-s', ...
    'DisplayName','Có cân bằng 5 tap');

grid on;
xlabel('SNR (dB)');
ylabel('BER bit');
title('BER theo SNR, LED 3 MHz');
legend('Location','southwest');


