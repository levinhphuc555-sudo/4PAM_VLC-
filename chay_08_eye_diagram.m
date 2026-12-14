cau_hinh;

%% Eye diagram trước và sau cân bằng 5 tap

soMauMoiSymbol = 8;
soTap = 5;
B_led_eye = 2.5e6;       % B_LED/Rs = 0.25, ISI rõ hơn so với 3 MHz
SNR_eye = 30;            % SNR cao để thấy ISI thay vì bị nhiễu che

% Huấn luyện lại w_eye đúng với điều kiện của eye (B_led_eye, SNR_eye).
% Bộ trọng số cũ được huấn luyện ở 3 MHz, 15 dB nên không còn phù hợp.
alpha_huanLuyen = exp(-2*pi*B_led_eye*Ts);

rSach_huanLuyen = zeros(1,N);
rSach_huanLuyen(1) = a(1);

for k = 2:N
    rSach_huanLuyen(k) = alpha_huanLuyen*rSach_huanLuyen(k-1) ...
        + (1-alpha_huanLuyen)*a(k);
end

Pnhieu_huanLuyen = P_ref/10^(SNR_eye/10);
rng(2);
n_huanLuyen = sqrt(Pnhieu_huanLuyen)*randn(1,N);
r_huanLuyen = rSach_huanLuyen + n_huanLuyen;

soMauHuanLuyen_eye = 2000;
soDongHuanLuyen_eye = soMauHuanLuyen_eye - soTap + 1;

X_eye = zeros(soDongHuanLuyen_eye,soTap);
d_eye = zeros(soDongHuanLuyen_eye,1);

for k = 1:soDongHuanLuyen_eye
    X_eye(k,:) = r_huanLuyen(k:k+soTap-1);
    d_eye(k) = a(k + floor(soTap/2));
end

w_eye = (X_eye' * X_eye) \ (X_eye' * d_eye);

% Mỗi symbol được chia thành 8 mẫu để vẽ dạng tín hiệu theo thời gian
tinHieu_os = repelem(a,soMauMoiSymbol);

% Mô phỏng LED trên tín hiệu lấy mẫu nhanh
alpha_eye = exp(-2*pi*B_led_eye/(Rs*soMauMoiSymbol));
rSach_os = zeros(size(tinHieu_os));
rSach_os(1) = tinHieu_os(1);

for k = 2:numel(tinHieu_os)
    rSach_os(k) = alpha_eye*rSach_os(k-1) ...
        + (1-alpha_eye)*tinHieu_os(k);
end

% Thêm nhiễu. Ở mẫu cuối mỗi symbol dùng cùng nhiễu như mô phỏng BER.
Pnhieu_eye = P_ref/10^(SNR_eye/10);

rng(3);
n_eye = sqrt(Pnhieu_eye)*randn(size(rSach_os));

rng(2);
n_eye(soMauMoiSymbol:soMauMoiSymbol:end) = ...
    sqrt(Pnhieu_eye)*randn(1,N);

r_eye_truoc = rSach_os + n_eye;

% Áp dụng 5 trọng số. Mỗi tap cách tap kế tiếp 1 symbol, tức 8 mẫu.
nuaTap = floor(soTap/2);
khoangMau = nuaTap*soMauMoiSymbol;

viTri = (1+khoangMau):(numel(r_eye_truoc)-khoangMau);
r_eye_sau = NaN(size(r_eye_truoc));
r_eye_sau(viTri) = 0;

for j = 1:soTap
    doLech = (j-1-nuaTap)*soMauMoiSymbol;

    r_eye_sau(viTri) = r_eye_sau(viTri) ...
        + w_eye(j)*r_eye_truoc(viTri+doLech);
end

% Vẽ 500 đoạn, mỗi đoạn dài 2 symbol
soMauQuanhTam = -soMauMoiSymbol:soMauMoiSymbol;
thoiGian = soMauQuanhTam/soMauMoiSymbol;
viTriVe = 2005:2504;

figure;

% Màu tương ứng với mức phát 1, 3, 5, 7
mauMuc = [0.00 0.45 0.74;   % Mức 1
    0.85 0.33 0.10;   % Mức 3
    0.47 0.67 0.19;   % Mức 5
    0.49 0.18 0.56];  % Mức 7

% Eye trước cân bằng
subplot(2,1,1);
hold on;

for k = viTriVe
    mauQuyetDinh = k*soMauMoiSymbol;
    viTriDoan = mauQuyetDinh + soMauQuanhTam;

    % Symbol phát tại thời điểm quyết định x = 0
    mucPhat = a(k);
    chiSoMau = (mucPhat+1)/2;

    h = plot(thoiGian,r_eye_truoc(viTriDoan), ...
        'Color',mauMuc(chiSoMau,:),'LineWidth',0.6);
    h.Color(4) = 0.25;   % Làm mờ để thấy chỗ các đường chồng lên nhau
end

xline(0,'k:');
yline(2,'k--');
yline(4,'k--');
yline(6,'k--');
grid on;
xlim([-1 1]);
ylim([-1 9]);
xlabel('Thời gian so với thời điểm quyết định (chu kỳ symbol)');
ylabel('Biên độ tín hiệu thu');
title(sprintf('Eye trước cân bằng, B_{LED}/R_s = %.2f, SNR = %d dB', B_led_eye/Rs, SNR_eye));

% Eye sau cân bằng
subplot(2,1,2);
hold on;

for k = viTriVe
    mauQuyetDinh = k*soMauMoiSymbol;
    viTriDoan = mauQuyetDinh + soMauQuanhTam;

    % Cùng symbol phát và màu như hình phía trên
    mucPhat = a(k);
    chiSoMau = (mucPhat+1)/2;

    h = plot(thoiGian,r_eye_sau(viTriDoan), ...
        'Color',mauMuc(chiSoMau,:),'LineWidth',0.6);
    h.Color(4) = 0.25;   % Làm mờ để thấy chỗ các đường chồng lên nhau
end

xline(0,'k:');
yline(2,'k--');
yline(4,'k--');
yline(6,'k--');
grid on;
xlim([-1 1]);
ylim([-1 9]);
xlabel('Thời gian so với thời điểm quyết định (chu kỳ symbol)');
ylabel('Biên độ sau cân bằng');
title(sprintf('Eye sau cân bằng FIR 5 tap, B_{LED}/R_s = %.2f, SNR = %d dB', B_led_eye/Rs, SNR_eye));

