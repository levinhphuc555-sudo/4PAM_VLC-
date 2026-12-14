%% run_all_experiments.m
% Chạy toàn bộ 10 kịch bản mô phỏng 4-PAM VLC, lưu hình ảnh (.png)
% và lưu kết quả số dưới dạng nhị phân (.mat) cùng văn bản (.csv, .json).

clear; clc; close all;

% Tạo cấu trúc thư mục lưu kết quả
dir_fig = fullfile('results', 'figures');
dir_data = fullfile('results', 'data');
if ~exist(dir_fig, 'dir'), mkdir(dir_fig); end
if ~exist(dir_data, 'dir'), mkdir(dir_data); end

fprintf('=== BAT DAU CHAY TOAN BO THI NGHIEM 4-PAM VLC ===\n\n');

%% 1. Chạy lần lượt các kịch bản mô phỏng và lưu hình ảnh
chay_01_ber_khong_can_bang;
BER_tatCa_luu = BER_tatCa;   % Lưu giữ kết quả BER 3 MHz và 5 MHz tránh bị ghi đè
exportgraphics(gcf, fullfile(dir_fig, 'fig01_ber_khong_can_bang.png'), 'Resolution', 300);

chay_02_bang_thong_khong_can_bang;
exportgraphics(gcf, fullfile(dir_fig, 'fig02_ber_theo_bang_thong_khong_eq.png'), 'Resolution', 300);

% chay_05 gọi sẵn chay_03_baseline và chay_04_can_bang_5_tap
chay_05_snr_muc_tieu;
fig_handles = findall(0, 'Type', 'figure');
exportgraphics(fig_handles(2), fullfile(dir_fig, 'fig03_so_sanh_baseline.png'), 'Resolution', 300);
exportgraphics(fig_handles(1), fullfile(dir_fig, 'fig04_ber_led3mhz_fir5tap.png'), 'Resolution', 300);

chay_06_so_tap;
exportgraphics(gcf, fullfile(dir_fig, 'fig05_ber_theo_so_tap_1cuc.png'), 'Resolution', 300);

chay_07_so_tap_hai_cuc;
exportgraphics(gcf, fullfile(dir_fig, 'fig06_ber_theo_so_tap_2cuc.png'), 'Resolution', 300);

chay_08_eye_diagram;
exportgraphics(gcf, fullfile(dir_fig, 'fig07_eye_diagram.png'), 'Resolution', 300);

chay_09_ber_theo_Rs;
exportgraphics(gcf, fullfile(dir_fig, 'fig08_ber_theo_Rs.png'), 'Resolution', 300);

chay_10_bang_thong_co_can_bang;
exportgraphics(gcf, fullfile(dir_fig, 'fig09_ber_theo_bang_thong_co_eq.png'), 'Resolution', 300);

%% 2. Xuất dữ liệu dạng bảng CSV chuẩn UTF-8
% Bảng 1: BER theo SNR (3 MHz, 5 MHz, 1000 MHz và FIR 5 tap)
T_snr = table(SNR_dB(:), BER_tatCa_luu(1,:).', BER_tatCa_luu(2,:).', ...
    BER_baseline(2,:).', BER_truoc_SNR(:), BER_sau_SNR(:), ...
    'VariableNames', {'SNR_dB', 'BER_3MHz_Full', 'BER_5MHz_Full', ...
    'BER_Baseline_1GHz', 'BER_3MHz_Test_NoEq', 'BER_3MHz_Test_FIR5'});
writetable(T_snr, fullfile(dir_data, 'ket_qua_BER_theo_SNR.csv'), 'Encoding', 'UTF-8');

% Bảng 2: BER theo băng thông chuẩn hóa B_LED/Rs
T_bw = table(tiLe_eq(:), (tiLe_eq*Rs/1e6).', BER_bandwidth(:), ...
    BER_truoc_band_eq(:), BER_sau_band_eq(:), ...
    'VariableNames', {'B_LED_tren_Rs', 'B_LED_MHz', 'BER_Full_KhongCanBang', ...
    'BER_Test_TruocCanBang', 'BER_Test_SauFIR5Tap'});
writetable(T_bw, fullfile(dir_data, 'ket_qua_BER_theo_bang_thong.csv'), 'Encoding', 'UTF-8');

% Bảng 3: BER theo số tap trên mô hình 1 cực và 2 cực
T_tap = table(tap_thu(:), BER_theo_tap(:), BER_theo_tap2(:), ...
    'VariableNames', {'So_Tap', 'BER_1Cuc_3MHz_15dB', 'BER_2Cuc_2MHz_22dB'});
writetable(T_tap, fullfile(dir_data, 'ket_qua_BER_theo_so_tap.csv'), 'Encoding', 'UTF-8');

% Bảng 4: BER theo tốc độ ký hiệu Rs
T_rs = table((Rs_thu/1e6).', BER_truoc_Rs(1,:).', BER_sau_Rs(1,:).', ...
    BER_truoc_Rs(2,:).', BER_sau_Rs(2,:).', ...
    'VariableNames', {'Rs_Mbaud', 'BER_3MHz_Truoc', 'BER_3MHz_Sau', ...
    'BER_5MHz_Truoc', 'BER_5MHz_Sau'});
writetable(T_rs, fullfile(dir_data, 'ket_qua_BER_theo_Rs.csv'), 'Encoding', 'UTF-8');

% Bảng 5: SNR yêu cầu đạt BER = 1e-3 và SNR penalty
CauHinh = {'Baseline_1GHz'; 'LED_3MHz_KhongCanBang'; 'LED_3MHz_FIR_5Tap'};
Penalty_dB = [0; SNR_can(2) - SNR_can(1); SNR_can(3) - SNR_can(1)];
T_target = table(CauHinh, SNR_can(:), Penalty_dB, ...
    'VariableNames', {'Cau_Hinh', 'SNR_Dat_1e3_dB', 'SNR_Penalty_dB'});
writetable(T_target, fullfile(dir_data, 'ket_qua_SNR_muc_tieu.csv'), 'Encoding', 'UTF-8');

%% 3. Xuất dữ liệu cấu trúc JSON
summary_struct = struct();
summary_struct.thong_so_chung = struct('Rs_Mbaud', Rs/1e6, 'N_symbols', N, ...
    'P_ref', P_ref, 'muc_4PAM', muc);
summary_struct.snr_15dB_LED3MHz = struct('BER_truoc', BER_bit_truoc, ...
    'BER_sau', BER_bit_sau, 'SER_sau', SER_eq, 'trong_so_w', w_eye(:).');
summary_struct.snr_dat_BER_1e3_dB = struct('Baseline', SNR_can(1), ...
    'Khong_can_bang', SNR_can(2), 'Co_can_bang_5tap', SNR_can(3));
summary_struct.ranh_gioi_bang_thong = struct('ti_le_B_tren_Rs', tiLe_eq, ...
    'BER_truoc', BER_truoc_band_eq, 'BER_sau_5tap', BER_sau_band_eq);

json_str = jsonencode(summary_struct, 'PrettyPrint', true);
fid = fopen(fullfile(dir_data, 'tong_hop_ket_qua.json'), 'w', 'n', 'UTF-8');
fwrite(fid, json_str, 'char');
fclose(fid);

%% 4. Lưu toàn bộ biến workspace dạng nhị phân MAT
BER_tatCa = BER_tatCa_luu;
save(fullfile(dir_data, 'du_lieu_mo_phong_4PAM_VLC.mat'), ...
    'Rs', 'N', 'P_ref', 'SNR_dB', 'BER_tatCa', 'tiLe', 'BER_bandwidth', ...
    'tiLe_eq', 'BER_truoc_band_eq', 'BER_sau_band_eq', ...
    'BER_baseline', 'BER_truoc_SNR', 'BER_sau_SNR', 'SNR_can', ...
    'tap_thu', 'BER_theo_tap', 'BER_theo_tap2', 'Rs_thu', ...
    'BER_truoc_Rs', 'BER_sau_Rs', 'w_eye');

fprintf('\n=== HOAN TAT! Da luu 9 hinh anh va du lieu (.mat, .csv, .json) vao thu muc results/ ===\n');