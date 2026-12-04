# Lab Ngày 20: Xưởng nhãn video Road/SVM

Học viên: Nguyễn Hoàn Thiện (2A202603123)

## Sản phẩm

| File | Nội dung |
|---|---|
| `sources.csv`, `contact_sheet.jpg` | Thông tin 10 clip × 20 frame (1280 px); ảnh ghép đã làm mờ biển số/mặt người (`frames/` giữ trên Drive/máy nhóm theo `QCD-26`) |
| `guideline_v0.pdf`, `guideline_v1.pdf`, `changelog.md` | Guideline và nhật ký thay đổi |
| `cvat_export/` | CVAT for video 1.1; overlap clip có file từng người và team-gold |
| `iaa_report.md` | Đồng thuận v0 và v1 |
| `prelabel_report.md` | Đánh giá pre-label |
| `edge_cases.csv` | Ít nhất 5 ca, kèm mã form (ít nhất 3 form) |
| `qc2_sheet.csv`, `decision.md` | Phiếu QC 2 và memo quyết định |
| `present.pdf` | 5 slide |

## Cắt frame

```powershell
powershell -ExecutionPolicy Bypass -File .\cut.ps1 -Video "raw\v01.mp4" -Start 00:01:23 -Clip c01 -Team teamA
```

```powershell
powershell -ExecutionPolicy Bypass -File .\cutyt.ps1 -Url "<youtube-url>" -Start 00:01:32 -Clip c01 -Team teamA
```
