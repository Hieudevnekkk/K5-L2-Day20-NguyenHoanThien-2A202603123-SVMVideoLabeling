# Đánh giá pre-label

Model: **SegFormer-b0 (Cityscapes)** cho `drivable` (polygon) và `traffic_sign` (≥ 40 px) + **YOLO11m + ByteTrack + HSV** cho `traffic_light` (≥ 40 px, màu đèn) và biển báo dừng. Đo đối chiếu 10 track đầu / toàn bộ clip giao lộ `c02` (20 frame) giữa file pre-label (`9` track) và bản đã review (`28` track):

| Giữ | Sửa | Xoá | Bỏ sót | ID switch trước khi sửa |
|---:|---:|---:|---:|---:|
| 3 | 4 | 2 | 21 | 0 |

- **Tỉ lệ theo 9 track gợi ý:** Giữ nguyên `33.3%` (`3/9`), Sửa hình/thuộc tính `44.4%` (`4/9`), Xoá sai/nhiễu `22.2%` (`2/9`); so với `28` track thực tế sau review, model bỏ sót `21` track (`75.0%` số track cần có).
- **Lọc nhiễu trước Round 1:** Trên hẻm `c09` và `c10`, SegFormer-Cityscapes ban đầu nhận nhầm cờ đỏ và biển hiệu quán ăn thành `traffic_sign` (`8` track ở `c09`, `1` ở `c10`) và nhận nhầm vạch đi bộ `c02` thành `2` track `lane`; nhóm đã lọc bỏ trước khi gán.

## 3 chỗ model bỏ sót

1. **Vạch qua đường (`crosswalk`):** Model học trên COCO/Cityscapes detection không có lớp tách riêng vạch sọc qua đường ở `c02`, `c03`, `c04`, `c05`, `c08` nên bỏ sót hoàn toàn (phải vẽ tay 100%).
2. **Đèn & biển báo treo giàn long môn kiểu Việt Nam (`c02`, `c05`, `c08`):** Đèn mũi tên ngang kèm đồng hồ đếm ngược và biển chỉ dẫn xanh hình chữ nhật tiếng Việt góc cao bị YOLO COCO/SegFormer bỏ sót phần lớn các frame (`21` track bỏ sót tại `c02`).
3. **Vạch phân làn (`lane`) bị xe máy che hoặc mờ (`c03`, `c06`, `c08`):** Lưu lượng xe máy che khuất liên tục và độ tương phản thấp khiến bộ tách vạch màu trắng/vàng không nhận diện được ổn định (`0` track ở `c06`, `c07`, `c08`).

## Pre-label chốt cho Round 1 (2 dòng lý do)

- Dùng tổ hợp **SegFormer-b0 (Cityscapes) + YOLO11m/ByteTrack** làm pre-label cho Round 1 vì giúp tiết kiệm thời gian vẽ khung polygon `drivable` ở cả 10 clip (đặc biệt ở 2 hẻm `c09`, `c10` không có vạch) và giữ được track ID đèn giao thông ổn định (`0` ID switch ở `c02`).
- Nhóm vẫn bắt buộc kiểm tra toàn bộ 20 frame và vẽ bổ sung bằng keyframe + nội suy vì model bỏ sót `crosswalk`, `lane` và phần lớn biển báo Việt Nam (`21` track ở `c02`).
