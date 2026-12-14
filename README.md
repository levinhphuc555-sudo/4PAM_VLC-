# Đồ án 2. Mô phỏng 4-PAM trong hệ thống VLC

Đồ án dùng MATLAB để khảo sát ảnh hưởng của băng thông LED đến tỉ lệ lỗi bit (BER) và đánh giá bộ cân bằng tuyến tính FIR tại bộ thu. Mô hình chính sử dụng một khâu thông thấp bậc một để mô phỏng đáp ứng của LED.

## Cách chạy

Tải các file `.m` về cùng một thư mục. Trong MATLAB, chọn thư mục đó làm **Current Folder**, mở file `chay_*.m` cần khảo sát và bấm **Run**. Các script tự nạp cấu hình cần thiết. File `chay_05_snr_muc_tieu.m` tự chạy file 03 và 04 để lấy dữ liệu BER.

## Các phép khảo sát

1. `chay_01_ber_khong_can_bang.m` vẽ BER theo SNR với LED 3 MHz và 5 MHz khi chưa cân bằng.
2. `chay_02_bang_thong_khong_can_bang.m` khảo sát BER theo băng thông LED chuẩn hóa tại SNR 15 dB.
3. `chay_03_baseline.m` so sánh LED 3 MHz với mô hình LED gần lý tưởng.
4. `chay_04_can_bang_5_tap.m` so sánh BER trước và sau cân bằng FIR 5 tap.
5. `chay_05_snr_muc_tieu.m` ước lượng SNR cần để đạt BER bằng 0,001.
6. `chay_06_so_tap.m` khảo sát ảnh hưởng của số tap đến BER.
7. `chay_07_so_tap_hai_cuc.m` lặp lại khảo sát số tap với mô hình gồm hai khâu thông thấp nối tiếp.
8. `chay_08_eye_diagram.m` vẽ eye diagram trước và sau cân bằng FIR 5 tap tại băng thông LED 2,5 MHz và SNR 30 dB.
9. `chay_09_ber_theo_Rs.m` khảo sát BER theo tốc độ symbol. SNR tham chiếu là 15 dB tại 10 Mbaud và phương sai nhiễu tăng theo tốc độ symbol.
10. `chay_10_bang_thong_co_can_bang.m` so sánh BER trước và sau cân bằng theo băng thông LED chuẩn hóa tại SNR 15 dB.

File `cau_hinh.m` tạo chuỗi 200.000 symbol 4-PAM và chứa các tham số dùng chung. Tốc độ symbol mặc định là 10 Mbaud.
