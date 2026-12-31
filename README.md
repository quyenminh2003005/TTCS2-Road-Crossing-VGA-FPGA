# VGA Game – Road Crossing trên FPGA

Đề tài cá nhân Thực tập cơ sở 2. Thiết kế RTL bằng Verilog, sử dụng Digilent Arty A7-35T, Pmod VGA RGB444 và màn hình VGA. Game nguyên bản: điều khiển người đi bộ qua 4 làn xe, cộng điểm khi tới đích, dừng khi va chạm.

## Điều khiển

| Nút | Tác dụng |
|---|---|
| BTN0 | Phải |
| BTN1 | Trái |
| BTN2 | Lên |
| BTN3 | Xuống |
| SW0 | Gạt lên để reset, gạt xuống để chơi |
| SW1 | Gạt lên để hiển thị 8 dải màu VGA kiểm tra, gạt xuống để trở về game |
| LED3 | Sáng khi va chạm |

Giữ nút để di chuyển liên tiếp. Mỗi lần qua đích điểm tăng 1, nhân vật trở về dưới đường. Điểm 00–99.

## Cấu trúc

- `src/top.v`: kết nối các module và giao tiếp với board.
- `src/vga_ctrl.v`: bộ đếm ngang/dọc, tín hiệu HS/VS, 640×480, pixel enable 25 MHz từ clock 100 MHz (~59,52 Hz).
- `src/button_sync.v`: đồng bộ hai FF và chống dội nút 5 ms.
- `src/game_logic.v`: di chuyển, 4 xe, kiểm tra giao nhau hai hình chữ nhật, điểm và trạng thái thua.
- `src/graphics.v`: vẽ đường, xe, nhân vật, chữ và điểm; màu RGB444.
- `constraints/arty_a7.xdc`: chân FPGA Arty A7-35T Rev D/E với Pmod VGA Rev C.
- `sim/tb_game.v`, `sim/tb_vga.v`: kiểm tra logic game và timing VGA, có câu lệnh báo PASS hoặc lỗi.
- `create_project.tcl`, `build_bitstream.tcl`: tạo project và build tự động trên Vivado.
- `build_direct.tcl`: build trực tiếp không cần project; đã tạo bitstream thành công trên Vivado 2019.2.
- `results/`: bitstream và báo cáo thực tế sau tổng hợp, place & route.

## Tình trạng kiểm chứng trên máy tính

- Vivado 2019.2: tổng hợp, đặt mạch, đi dây và tạo `results/RoadCrossing.bit` thành công.
- Timing: WNS +0,963 ns, TNS 0 ns, 0 đường setup vi phạm tại clock 100 MHz.
- Tài nguyên: 917/20800 LUT (4,41%), 196/41600 thanh ghi (0,47%), không dùng BRAM/DSP.
- DRC: 0 lỗi, cảnh báo cấu hình CFGBVS/CONFIG_VOLTAGE chưa khai báo; không ngăn tạo bitstream.
- Testbench chưa chạy hết do XSim 2019.2 trên máy báo lỗi nội bộ khi biên dịch mã C sinh tự động (XSIM 43-3409). Hai file testbench đã được chuẩn bị; thử lại trên Vivado phòng thực hành.
- Chưa test thật với kit và màn hình, chưa có kết quả thực nghiệm.

## Tạo project bằng Vivado (2019.2 hoặc phiên bản cùng hỗ trợ part)

1. Giải nén vào một đường dẫn ngắn, không dấu, không có khoảng trắng, ví dụ `C:/RoadCrossing` hoặc `D:/RoadCrossing`.
2. Mở Vivado. Ở cửa sổ Tcl Console, gõ `source C:/RoadCrossing/create_project.tcl` (sửa đường dẫn theo thư mục thực tế).
3. Tên part: `xc7a35ticsg324-1L`; top module: `top`.
4. Run Simulation → Run Behavioral Simulation. Testbench mặc định là `tb_game`; bấm Run All nếu cần, xem Tcl Console. Để thử VGA, trong Simulation Sources nhấn phải `tb_vga` → Set as Top rồi chạy lại. `Run All` kéo dài khoảng một khung hình (16,8 ms dữ liệu mô phỏng, không phải thời gian thực).
5. Run Synthesis → Run Implementation → Generate Bitstream. Kiểm tra timing summary, nếu WNS âm cần chỉnh trước khi tin cậy kết quả.
6. File bit nằm trong `build/RoadCrossing.runs/impl_1/top.bit`.

Nếu luồng tạo project gặp lỗi trong Vivado cũ, có thể mở một phiên Vivado chưa mở project rồi gõ `source C:/RoadCrossing/build_direct.tcl` tại Tcl Console hoặc dùng sẵn bitstream trong `results/`. Script này đã chạy thành công trên máy tạo dự án.

## Kết nối phòng thực hành

**Tắt nguồn kit và xác định đúng kiểu module trước khi cắm.** XDC này chỉ áp dụng Arty A7-35T Rev D/E, Pmod VGA Rev C và dây đúng như bảng. Không cắm theo vị trí đoán. Nhờ cán bộ phòng thực hành xác nhận nếu bộ kit dùng module khác hoặc chân/header khác.

| Pmod VGA | Arty A7 | Tín hiệu |
|---|---|---|
| J1 chân 1–4 | JA chân 1–4 | R0–R3 |
| J1 chân 7–10 | JA chân 7–10 | B0–B3 |
| J2 chân 1–4 | JB chân 1–4 | G0–G3 |
| J2 chân 7,8 | JB chân 7,8 | HS, VS |
| J1/J2 chân 5,11 | JA/JB chân 5,11 | GND |
| J1/J2 chân 6,12 | JA/JB chân 6,12 | 3.3V |

Kết nối bằng dây Pmod phù hợp, chú ý chân 1, GND và 3,3 V không bị đảo. Kết nối VGA vào màn hình, chọn input VGA/PC, USB data vào cổng PROG của kit. Bật nguồn. Không cần hàn mạch mới.

## Nạp và test

1. Vivado → Open Hardware Manager → Open Target → Auto Connect.
2. Chọn FPGA nhận diện được, kiểm tra là XC7A35T. Program Device, chọn file `results/RoadCrossing.bit` (nếu đã build) hoặc `top.bit` từ project.
3. SW0=1 rồi về 0. SW1=1: kiểm tra dải trắng/vàng/cyan/xanh lá/tím/đỏ/xanh dương/đen. SW1=0: game.
4. Giữ BTN2 để đi lên; thử rẽ trái/phải bằng BTN1/BTN0. Thử va vào xe, kiểm tra màn hình CRASH và LED3. Gạt SW0 để chơi lại.
5. Quay video màn hình và kit cùng lúc, chụp ảnh Timing Summary, Utilization, dạng sóng testbench để dùng trong báo cáo.

Nếu No Signal: kiểm tra input VGA, dây HS/VS, pin J1/J2, đúng bitstream và board; nếu đồng bộ nhưng sai màu kiểm tra chân RGB. Tần số 25 MHz xấp xỉ chuẩn 25,175 MHz và cần kiểm tra với màn hình thực tế.

## Tham khảo kỹ thuật

- Digilent Arty A7 master XDC: https://github.com/Digilent/digilent-xdc/blob/master/Arty-A7-35-Master.xdc
- Digilent Pmod VGA manual: https://digilent.com/reference/_media/reference/pmod/pmodvga/pmodvga_rm.pdf
- Tham khảo cách tổ chức project: https://github.com/zuri1476/TTCS2-Tetris-VGA-FPGA (mã game Tetris không được sao chép).

Kết quả phần cứng chỉ được công nhận sau khi test thật; không ghi kết quả thực nghiệm khi chưa thực hiện.
## Video demo thực tế

Video minh họa trò chơi Road Crossing chạy trên kit FPGA Arty A7-35T và màn hình VGA.

[Xem video demo trên Google Drive](https://drive.google.com/file/d/1dxhqKyT7rhY0gHqUo783zIzvm6DOzUV-/view?usp=sharing)

## Báo cáo đề tài

- [Đọc báo cáo PDF trực tiếp trên Google Drive](https://drive.google.com/file/d/1Bp4h3iBt-f_Ewn4xkbxIAzQ-0UvP3TVY/view?usp=sharing)
- [Tải báo cáo PDF từ GitHub](./Bao_cao_TTCS2_DT070136.pdf)
