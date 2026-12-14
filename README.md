# Mô phỏng Hệ thống 4-PAM VLC Giới hạn Băng thông LED và Cân bằng Tuyến tính FIR

Kho lưu trữ này chứa mã nguồn MATLAB, dữ liệu thực nghiệm và biểu đồ phục vụ đồ án nghiên cứu về suy giảm tỷ lệ lỗi bit (BER) do nhiễu liên ký hiệu (ISI) trong hệ thống truyền thông ánh sáng nhìn thấy (VLC) điều chế 4-PAM và giải pháp cân bằng tuyến tính FIR.

## 1. Thông tin thực hiện
* **Sinh viên thực hiện:** Lê Vĩnh Phúc (MSSV: 2312685)
* **Đơn vị:** Khoa Điện - Điện tử, Trường Đại học Bách khoa - ĐHQG-HCM
* **Mã nguồn tham khảo nền tảng:** [fbs2112/Visible-Light-Communication](https://github.com/fbs2112/Visible-Light-Communication)

## 2. Cấu trúc thư mục dự án
```text
├── cau_hinh.m                          # Khai báo tham số hệ thống, tạo chuỗi 4-PAM và mã hóa Gray
├── chay_01_ber_khong_can_bang.m        # Khảo sát BER theo SNR (LED 3 MHz và 5 MHz, chưa cân bằng)
├── chay_02_bang_thong_khong_can_bang.m # Khảo sát BER theo tỷ số B_LED/Rs tại SNR = 15 dB
├── chay_03_baseline.m                  # So sánh LED 3 MHz với kênh tham chiếu gần lý tưởng (1 GHz)
├── chay_04_can_bang_5_tap.m            # Đánh giá bộ cân bằng FIR 5 tap (Least Squares) theo SNR
├── chay_05_snr_muc_tieu.m              # Nội suy SNR cần thiết tại ngưỡng BER = 10^-3 và tính SNR penalty
├── chay_06_so_tap.m                    # Khảo sát ảnh hưởng của số tap (1 đến 21) trên LED 1 cực
├── chay_07_so_tap_hai_cuc.m            # Khảo sát số tap trên kênh LED 2 cực nối tiếp (mỗi cực 2 MHz)
├── chay_08_eye_diagram.m               # Vẽ biểu đồ mắt (oversampling 8x) trước và sau cân bằng
├── chay_09_ber_theo_Rs.m               # Đánh giá BER khi mở rộng tốc độ ký hiệu Rs (5 đến 40 Mbaud)
├── chay_10_bang_thong_co_can_bang.m    # So sánh BER trước và sau cân bằng 5 tap theo tỷ số B_LED/Rs
├── run_all_experiments.m               # Script tổng hợp chạy toàn bộ 10 kịch bản và xuất dữ liệu/hình ảnh
└── results/
    ├── data/                           # Chứa file kết quả .mat, .csv và .json
    └── figures/                        # Chứa 9 biểu đồ kết quả độ phân giải cao (.png)
