# Guideline gán nhãn · Lab Ngày 20 (Phiên bản v1)

Cập nhật từ `v0` sau Task 5 theo các đề xuất `CR-teamA-01` đến `CR-teamA-04`. Áp dụng thống nhất cho **toàn bộ 10 clip (2 overlap + 8 clip riêng)** ở Round 2.

## 1. Năm lớp chính của nhóm & thuộc tính

| Lớp | Hình vẽ | Thuộc tính bắt buộc | Quy tắc chốt ở v1 |
|---|---|---|---|
| `drivable` | Polygon | `occluded` | Vùng mặt đường xe chạy được (kể cả hẻm `c09`, `c10`). **Giữ 1 track duy nhất** suốt f0–f19 (`CR-teamA-04`). |
| `lane` | Polyline | `line_type` (`liền`/`đứt`/`đôi`), `line_color` (`trắng`/`vàng`), `occluded` | Vẽ dọc tim vạch ở đường dẫn; **không vẽ xuyên lòng giao lộ** có `crosswalk` (`CR-teamA-03`). |
| `traffic_light` | Rectangle | `color` (`đỏ`/`vàng`/`xanh`/`không rõ`), `occluded` | Chỉ gán khi cao **≥ 40 px** (`CR-teamA-01`). **Gộp đèn + đồng hồ đếm ngược gắn liền thành 1 box** (`CR-teamA-02`). |
| `traffic_sign` | Rectangle | `sign_group` (`cấm`/`nguy hiểm`/`hiệu lệnh`/`chỉ dẫn`/`phụ`/`không rõ`), `occluded` | Chỉ gán khi cao **≥ 40 px** (`CR-teamA-01`). Biển chỉ dẫn hướng xanh hình chữ nhật trên giá long môn chọn **`chỉ dẫn`** (`CR-teamA-02`). |
| `crosswalk` | Polygon | `occluded` | Vạch sọc ngang qua đường tại nút giao (`c02`–`c05`, `c08`), ôm phần nhìn thấy, không vẽ xuyên qua xe. |

- **Vùng không gán (loại D):** Xe máy, ô tô, người đi bộ (chỉ đánh dấu `occluded` cho phần tử đường); dải nắp capo; dòng chữ tốc độ/GPS/watermark và **dải chữ quảng cáo xanh ở đáy `c03`** (`CR-teamA-04`).

## 2. Quy tắc video bắt buộc & điểm sửa từ v0 → v1

1. **`CR-teamA-01` · Ngưỡng 40 px tuyệt đối:** Không gán `traffic_light` hay `traffic_sign` nếu chiều cao box `< 40 px` trên frame 1280×720. Track chỉ mở ở frame đầu tiên box đạt `≥ 40 px`.
2. **`CR-teamA-02` · Đèn đếm ngược & nhóm biển QCVN 41:** Một cụm đèn tín hiệu + bộ đếm giây gắn liền trên giá long môn = **1 box `traffic_light`**. Biển chỉ hướng đường xanh chữ nhật (`Đường Hậu Giang`, mũi tên đi thẳng/rẽ) = `chỉ dẫn` (không gán `hiệu lệnh`).
3. **`CR-teamA-03` · Vạch `lane` tại giao lộ:** Không vẽ `lane` băng ngang vùng giao lộ/trên vạch `crosswalk`.
4. **`CR-teamA-04` · Theo dõi `drivable` trong hẻm bị che:** Không tách track `drivable` mới khi xe máy/người đi qua; giữ nguyên 1 ID, bo viền phần mặt đường thấy được và đặt `occluded = yes`.
5. **Chống flicker & giật hình (`QCV-22`, `QCV-23`):** Chỉ đổi `color` tại đúng frame đèn đổi thật; không chuyển về `không rõ` giữa các frame ban ngày nhìn rõ. Dùng keyframe cách 4–5 frame + nội suy mượt.
