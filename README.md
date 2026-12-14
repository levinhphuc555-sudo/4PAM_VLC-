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
```
## 3. Các cải tiến và bổ sung so với mã nguồn tham khảo
1. **Tăng độ phân giải thống kê:** Nâng số ký tự mô phỏng lên `N = 200.000` (tương đương `400.000 bit`) và kéo dài dải quét SNR từ `0 dB` đến `36 dB` (bước `2 dB`) để đo chính xác vùng BER thấp tới `10^-5`.
2. **Cố định hạt giống ngẫu nhiên (`rng`):** Sử dụng độc lập `rng(1)` cho chuỗi dữ liệu phát và `rng(2)` cho chuỗi nhiễu AWGN nhằm bảo đảm tính tái lập tuyệt đối giữa các lần chạy.
3. **Bổ sung bộ cân bằng tuyến tính FIR:** Xây dựng bộ cân bằng dựa trên bài toán bình phương tối thiểu `(X_train' * X_train) \ (X_train' * d_train)`, tách bạch hoàn toàn tập huấn luyện (`2.000` ký tự đầu) và tập kiểm tra (`197.996` ký tự).
4. **Mở rộng kịch bản khảo sát vật lý:** Bổ sung phép đo SNR penalty tại `BER = 10^-3`, khảo sát tỷ số băng thông chuẩn hóa `B_LED/Rs`, khảo sát tốc độ truyền `Rs` từ `5` đến `40 Mbaud`, mô hình LED hai cực nối tiếp và biểu đồ mắt lấy mẫu vượt mức `8 mẫu/ký tự`.

## 4. Tham số mô phỏng chính (`cau_hinh.m`)
* **Điều chế:** 4-PAM với 4 mức biên độ `{1, 3, 5, 7}`, ánh xạ mã Gray (`00 -> 1`, `01 -> 3`, `11 -> 5`, `10 -> 7`).
* **Công suất tham chiếu đầu phát:** `P_ref = 5` (phương sai của bốn mức phát quanh trung bình `4`).
* **Tốc độ ký hiệu mặc định:** `Rs = 10 Mbaud` (`Ts = 100 ns`).
* **Mô hình kênh LED:** Bộ lọc thông thấp bậc một `s[k] = alpha*s[k-1] + (1-alpha)*a[k]` với `alpha = exp(-2*pi*B_LED*Ts)`.
* **Bộ cân bằng mặc định:** FIR tuyến tính `5 tap`, huấn luyện trên `1.996` cửa sổ hợp lệ.

## 5. Hướng dẫn cài đặt và tái tạo kết quả
1. Mở **MATLAB** (phiên bản R2020b trở lên) và trỏ thư mục làm việc (`Current Folder`) về thư mục gốc của dự án.
2. Chạy lệnh sau trong Command Window: `run_all_experiments`
3. Toàn bộ 9 biểu đồ độ phân giải 300 DPI sẽ được xuất vào `results/figures/` và 7 tệp dữ liệu (`.mat`, `.csv`, `.json`) sẽ được lưu tại `results/data/`.
