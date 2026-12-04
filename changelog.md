# Nhật ký thay đổi guideline

| Phiên bản | Thay đổi | Mã form |
|---|---|---|
| v0 | Chọn 5 lớp chính (`drivable`, `lane`, `traffic_light`, `traffic_sign`, `crosswalk`) thay vì 9 lớp vì 2/10 clip là hẻm không vạch (`c09`, `c10`), ưu tiên phần tử xuất hiện nhiều và tập trung kiểm tra theo chuỗi 20 frame trong 210 phút. | *Khởi tạo v0* |
| v1 | **Ngưỡng 40 px bắt buộc cho `traffic_light` và `traffic_sign`:** Cấm gán mọi box có chiều cao < 40 px trên ảnh 1280×720 (kể cả biển phụ/biển tốc độ ở xa trên giàn/vỉa hè trong `c02`, `c08`). Chỉ bắt đầu track từ frame đầu tiên box đạt ≥ 40 px; kiểm bằng script trước khi nộp. | `CR-teamA-01` |
| v1 | **Chuẩn hóa đèn đếm ngược & nhóm biển chỉ dẫn QCVN 41:** (1) Gộp cụm 3 bóng đèn tín hiệu và đồng hồ đếm ngược gắn liền trên cùng khung thành **1 box `traffic_light`** (không tách riêng thành 2 box và không chỉ vẽ riêng ô đếm ngược); (2) Biển chữ nhật nền xanh ghi tên đường/mũi tên chỉ hướng trên giá long môn (`c02`) gán `sign_group = chỉ dẫn` (không gán `hiệu lệnh` hay `không rõ`). | `CR-teamA-02` |
| v1 | **Không vẽ `lane` xuyên lòng giao lộ (`c02`):** Tại khu vực nút giao có vạch `crosswalk`, không vẽ `lane` chạy ngang phía trên hoặc cắt ngang qua giao lộ; chỉ vẽ `lane` trên phần đường dẫn trước/sau giao lộ nơi có vạch phân làn rõ ràng. | `CR-teamA-03` |
| v1 | **Giữ 1 track `drivable` liên tục trong hẻm (`c09`) & loại vùng chữ quảng cáo (`c03`):** Trong hẻm nhỏ có xe máy/người đi bộ đi ngang che khuất tạm thời, giữ nguyên **1 track `drivable` duy nhất** từ f0–f19 (không tách track mới), cắt vòng né vật cản nhìn thấy và đặt `occluded = yes`. Với `c03`, mép dưới polygon `drivable` dừng phía trên dải chữ quảng cáo xanh & GPS (loại D). | `CR-teamA-04` |
