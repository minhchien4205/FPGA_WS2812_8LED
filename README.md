# WS2812 IP – Điều khiển 8 LED RGB trên FPGA Arty A7-35T

## 1. Giới thiệu

Đề tài thiết kế IP phát giao thức WS2812 (NeoPixel) để điều khiển 8 LED RGB bằng ngôn ngữ VHDL. IP được tích hợp với bộ xử lý MicroBlaze thông qua giao tiếp AXI4-Lite trên kit FPGA Digilent Arty A7-35T.

MicroBlaze thực hiện ghi dữ liệu màu vào các thanh ghi của IP và phát lệnh bắt đầu truyền. Khối WS2812 Core tạo tín hiệu điều khiển LED theo yêu cầu thời gian của giao thức WS2812.

## 2. Thông số kỹ thuật

- FPGA: Digilent Arty A7-35T.
- Công cụ: Vivado 2018.3 và Xilinx SDK.
- Ngôn ngữ thiết kế phần cứng: VHDL.
- Ngôn ngữ lập trình MicroBlaze: C.
- Giao tiếp: AXI4-Lite 32 bit.
- Tần số clock: 100 MHz.
- Số lượng LED: 8 LED WS2812 RGB.
- Dữ liệu mỗi LED: 24 bit theo thứ tự GRB.
- Tổng độ dài khung dữ liệu: 192 bit.
- Địa chỉ cơ sở của IP: `0x44A00000`.

## 3. Thông số thời gian giao thức WS2812

| Thông số | Thời gian | Số chu kỳ clock |
|---|---:|---:|
| T0H | 400 ns | 40 |
| T0L | 850 ns | 85 |
| T1H | 800 ns | 80 |
| T1L | 450 ns | 45 |
| Reset Low | 300 µs | 30000 |

## 4. Bản đồ thanh ghi

| Thanh ghi | Offset | Chức năng |
|---|---|---|
| CONTROL | 0x00 | Phát lệnh START |
| STATUS | 0x04 | Đọc trạng thái BUSY |
| LED0 | 0x08 | Dữ liệu màu LED 0 |
| LED1 | 0x0C | Dữ liệu màu LED 1 |
| LED2 | 0x10 | Dữ liệu màu LED 2 |
| LED3 | 0x14 | Dữ liệu màu LED 3 |
| LED4 | 0x18 | Dữ liệu màu LED 4 |
| LED5 | 0x1C | Dữ liệu màu LED 5 |
| LED6 | 0x20 | Dữ liệu màu LED 6 |
| LED7 | 0x24 | Dữ liệu màu LED 7 |

## 5. Nguyên lý hoạt động

1. MicroBlaze kiểm tra trạng thái BUSY của IP.
2. Ghi dữ liệu màu GRB vào 8 thanh ghi LED.
3. Ghi lệnh START vào thanh ghi CONTROL.
4. WS2812 Core lưu dữ liệu và phát lần lượt 192 bit.
5. Duy trì tín hiệu đầu ra ở mức thấp trong 300 µs để LED chốt dữ liệu.
6. IP trở về trạng thái IDLE và sẵn sàng nhận lệnh tiếp theo.

## 6. Cấu trúc thư mục

- `ip_repo/`: Mã nguồn và IP WS2812 đã đóng gói.
- `WS2812_Test/`: Project mô phỏng và kiểm thử IP.
- `WS2812_System/`: Project tích hợp MicroBlaze, IP WS2812 và chương trình điều khiển trên SDK.

## 7. Kết quả kiểm thử

IP đã được kiểm thử bằng Behavioral Simulation trên Vivado và thực nghiệm trên kit FPGA Arty A7-35T.

Các nội dung kiểm thử bao gồm:

- Hoạt động đọc và ghi thanh ghi qua AXI4-Lite.
- Hoạt động của tín hiệu START và BUSY.
- Thời gian phát bit 0 và bit 1.
- Quá trình truyền khung dữ liệu 192 bit.
- Thời gian Reset Low.
- Điều khiển màu sắc của 8 LED WS2812 trên phần cứng thực tế.

Kết quả kiểm thử cho thấy IP hoạt động đúng theo chức năng thiết kế.

## 8. Hướng dẫn sử dụng

### 8.1. Chuẩn bị

- Cài đặt Vivado 2018.3 và Xilinx SDK.
- Cài đặt Board Files của Digilent Arty A7-35T.
- Tải repository bằng **Code → Download ZIP** và giải nén.

### 8.2. Mở IP WS2812

- Mở file `ip_repo/edit_ws2812_v1_0.xpr` bằng Vivado.
- Xem và chỉnh sửa mã nguồn VHDL trong cửa sổ Sources.

### 8.3. Mở project kiểm thử

- Mở file `.xpr` trong thư mục `WS2812_Test`.
- Chọn **Run Simulation → Run Behavioral Simulation** để chạy mô phỏng và kiểm tra tín hiệu.

### 8.4. Mở project hệ thống

- Mở file `.xpr` trong thư mục `WS2812_System`.
- Vào **Settings → IP → Repository**, thêm đường dẫn đến thư mục `ip_repo` đã tải về.
- Chọn **Open Block Design** để xem hệ thống.
- Chọn **Generate Bitstream** nếu cần tạo lại Bitstream.

### 8.5. Chạy chương trình trên FPGA

- Chọn **File → Export → Export Hardware**, tích chọn **Include bitstream**.
- Chọn **File → Launch SDK**.
- Mở Application Project có sẵn và biên dịch chương trình.
- Kết nối kit FPGA, chọn **Program FPGA**.
- Chọn **Run As → Launch on Hardware (System Debugger)** để chạy chương trình điều khiển LED.

**Lưu ý:** Cần cập nhật lại đường dẫn IP Repository và các file nguồn nếu Vivado báo lỗi khi mở project trên máy tính khác.
