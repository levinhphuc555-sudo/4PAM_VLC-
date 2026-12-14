Rs = 10e6;               % Tốc độ phát: 10 triệu symbol mỗi giây
Ts = 1/Rs;               % Thời gian của một symbol, tính bằng giây
muc = [1 3 5 7];

rng(1);
N = 2e5;                 % Tăng số symbol để BER ổn định hơn
iphat = randi(4,1,N);
a = muc(iphat);

SNR_dB = 0:2:36;          % Thêm điểm SNR và kéo dài tới 36 dB
B_led_thu = [3e6 5e6];   % Hai băng thông cần so sánh
BER_tatCa = zeros(2,numel(SNR_dB));
P_ref = 5;                % Công suất AC tham chiếu cố định

gray = [0 0;
        0 1;
        1 1;
        1 0];

% Đổi chuỗi phát thành bit Gray
phat = zeros(N,2);

for k = 1:N
    i = (a(k)+1)/2;
    phat(k,:) = gray(i,:);
end

