chay_03_baseline;
chay_04_can_bang_5_tap;

%% SNR cần để đạt BER = 1e-3 (SNR penalty so với baseline)

BER_muc_tieu = 1e-3;

% Mỗi hàng là một đường BER: baseline, không cân bằng, có cân bằng
BER_cac_duong = [BER_baseline(2,:);
                 BER_truoc_SNR;
                 BER_sau_SNR];

SNR_can = zeros(3,1);

for h = 1:3

    ber_h = BER_cac_duong(h,:);

    % Điểm SNR đầu tiên mà BER đã nhỏ hơn hoặc bằng mục tiêu
    q1 = find(ber_h <= BER_muc_tieu, 1);

    if isempty(q1) || q1 == 1
        SNR_can(h) = NaN;   % Đường chưa xuống tới mục tiêu trong khoảng SNR đã chạy
    else
        % BER bằng 0 không lấy log được, thay bằng nửa lỗi trên tổng số bit
        ber_sau = max(ber_h(q1), 1/(2*2*N));
        ber_truoc = ber_h(q1-1);

        % Nội suy tuyến tính theo log10(BER) giữa hai điểm SNR
        SNR_can(h) = SNR_dB(q1-1) + ...
            (log10(BER_muc_tieu) - log10(ber_truoc)) * ...
            (SNR_dB(q1) - SNR_dB(q1-1)) / ...
            (log10(ber_sau) - log10(ber_truoc));
    end
end

fprintf('\n--- SNR can de dat BER = 1e-3, LED 3 MHz ---\n');
fprintf('Baseline gan ly tuong: %.2f dB\n', SNR_can(1));
fprintf('Khong can bang       : %.2f dB, penalty = %.2f dB\n', ...
    SNR_can(2), SNR_can(2)-SNR_can(1));
fprintf('Co can bang 5 tap    : %.2f dB, penalty = %.2f dB\n', ...
    SNR_can(3), SNR_can(3)-SNR_can(1));


