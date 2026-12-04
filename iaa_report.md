# Đồng thuận (2 overlap clip: `c02` giao lộ có đèn & `c09` hẻm không vạch)

Đo đồng thuận **v0 (Round 1)** trên toàn bộ **5 thành viên** (`Chung`, `Duc`, `Dung`, `Hieu`, `Thien` — **10 cặp so sánh**, đầy đủ 20 frame/clip) bằng `analyze_day20.py`:

| Chỉ số | v0 (`c02` · giao lộ) | v0 (`c09` · hẻm) | v1 (`c02` sau lọc `CR-teamA-01` & team-gold*) | v1 (`c09` team-gold*) |
|---|---|---|---|---|
| **F1 theo lớp** | `drivable`: **0.995** · `crosswalk`: **0.795** · `traffic_light`: **0.341** · `traffic_sign`: **0.341** · `lane`: **0.000** | `drivable`: **0.895** *(không có lớp khác)* | `drivable`: **0.995** · `crosswalk`: **0.795** · `traffic_light`: **0.400** · `traffic_sign`: **0.596** *(+0.255)* | `drivable`: **1.000** *(đồng thuận 3/5 thành viên `Chung`/`Duc`/`Dung` chốt team-gold)* |
| **Độ lệch đường vạch (px)** | N/A *(chỉ 2/5 người vẽ `lane` ở `c02`: `Chung` tách 3 đoạn, `Dung` 1 đoạn nên không có cặp khớp)* | N/A *(hẻm không có vạch làn)* | N/A *(theo `CR-teamA-03`, không vẽ `lane` qua lòng giao lộ có `crosswalk`)* | N/A *(hẻm không có vạch làn)* |
| **Cohen's kappa** | `traffic_light.color`: **0.722** (`raw=0.878`, `n=271`) · `traffic_sign.sign_group`: **0.509** (`raw=0.674`, `n=371` — **< 0.6 cần sửa**) | N/A *(chỉ có lớp `drivable` không có thuộc tính rời)* | `traffic_light.color`: **0.724** (`raw=0.886`, `n=175`); `traffic_sign.sign_group` ở nhóm `≥40px` (`n=171`): **0.019** (bộc lộ rõ bất đồng biển xanh trên giá long môn cần `CR-teamA-02`) | N/A |
| **ID switch** | **0.4** lần/cặp trung bình (`Chung-Thien`: 2, `Duc-Hieu`: 1, `Hieu-Thien`: 1) | **0.4** lần/cặp (`Hieu` tách `drivable` thành 2 track `0` & `5`) | Giảm ở các track `traffic_sign` < 40px bị tách | **0** *(gộp 1 track liền suốt f0–f19 theo `CR-teamA-04`)* |
| **Flicker** | **2** lần (`teamA_c02_Hieu.xml`: track `3` f1→f2 `xanh→không rõ`, track `4` f2→f3 `đỏ→không rõ`) | **0** lần | **0** *(sau khi kiểm tra `QCV-22`)* | **0** |

*\*Ghi chú minh bạch về **v1**: Các tệp `cvat_export/` hiện tại là bản Round 1 của 5 thành viên kèm bản chốt **`teamA_c02_team-gold.xml`** (`12` track) và **`teamA_c09_team-gold.xml`** (`1` track). Chỉ số v1 phía trên đo tác động trực tiếp khi áp dụng quy tắc lọc `< 40 px` (`CR-teamA-01`) lên dữ liệu thật và đối chiếu với `team-gold` (xem bảng dưới); các thành viên cần export lại bản Round 2 sau khi Coach duyệt Form để khóa hoàn toàn v1.*

### F1 từng thành viên so với `team-gold` (Round 1 gốc → sau lọc `≥ 40 px` theo `CR-teamA-01`)

| Thành viên | `c02` Round 1 gốc | `c02` sau lọc `≥ 40 px` (`CR-teamA-01`) | `c09` Round 1 |
|---|---:|---:|---:|
| `Duc` | **0.906** | **0.885** | **1.000** |
| `Dung` | **0.648** | **0.703** | **1.000** |
| `Hieu` | **0.440** | **0.498** | **0.909** |
| `Thien` | **0.220** | **0.454** | **0.850** |
| `Chung` | **0.174** | **0.492** | **1.000** |

## 3 chỗ đồng thuận thấp nhất (đầu vào Task 5)

1. **`lane` trong giao lộ `c02` (`F1 = 0.000`):** `Chung` vẽ 3 đoạn `lane` ngắn, `Dung` vẽ 1 đoạn `lane` dài chạy ngang phía trên `crosswalk`, trong khi `Duc`, `Hieu`, `Thien` không vẽ `lane` bên trong lòng giao lộ → dẫn đến `CR-teamA-03`.
2. **`traffic_light` (`F1 = 0.341`) & `traffic_sign` (`F1 = 0.341`, `kappa = 0.509`):**
   - Bất đồng ngưỡng kích thước `40 px`: `Duc`/`Dung` bỏ các box < 40 px, còn `Chung` (20 track), `Thien` (16 track), `Hieu` (3 track) gán cả biển/đèn xa → dẫn đến `CR-teamA-01`.
   - Bất đồng đèn đếm ngược (`Duc` gộp cụm đèn + đếm ngược 1 box; `Dung` chỉ vẽ đếm ngược; `Thien`/`Hieu` tách 2 box) và phân loại biển mũi tên xanh chữ nhật (`chỉ dẫn` vs `hiệu lệnh` vs `không rõ`) → dẫn đến `CR-teamA-02`.
3. **`drivable` trong hẻm `c09` (`F1 = 0.895`, cặp thấp nhất `Hieu-Thien = 0.773`):** `Hieu` tách thêm track `drivable` thứ 2 từ f15–f19 (`ID switch = 1`) và vẽ 4 `road_curb` ngoài 5 lớp chính; `Thien` khoét sâu polygon tránh xe máy ở f14–f19 thay vì giữ lòng đường + `occluded` → dẫn đến `CR-teamA-04`.
