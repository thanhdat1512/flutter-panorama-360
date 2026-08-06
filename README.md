# 360 Virtual Tour & Panorama Viewer

## 1. Giới thiệu ngắn về ứng dụng
Đây là ứng dụng di động cho phép người dùng khám phá các không gian 360 độ (Virtual Tour) thông qua ảnh Panorama. Ứng dụng cung cấp trải nghiệm mượt mà, hỗ trợ tương tác với các điểm đánh dấu (Hotspot) để xem thông tin chi tiết hoặc chuyển đổi giữa các không gian khác nhau. Đặc biệt, ứng dụng có tích hợp chế độ xem VR (Virtual Reality) hỗ trợ kính Cardboard.

## 2. Kiến trúc dự án
Dự án được xây dựng theo kiến trúc phân lớp cơ bản (MVC/MVVM-lite) nhằm tách biệt logic và giao diện:
*   **Models:** Định nghĩa cấu trúc dữ liệu (`SpaceLocation`, `Room`, `Hotspot`).
*   **Data:** Quản lý dữ liệu giả lập (MockData) dưới dạng danh sách Object.
*   **Controllers:** Quản lý trạng thái xem 360 bằng `PanoramaViewController` (kế thừa `ChangeNotifier`) giúp đồng bộ hóa dữ liệu giữa các luồng (ví dụ: đồng bộ hai mắt trong chế độ VR).
*   **UI/Widgets:** Xây dựng giao diện với các component tái sử dụng (như `GlassContainer`, `AppImage`).

## 3. Các thư viện đã sử dụng
Để bám sát yêu cầu ưu tiên giải pháp Native và hạn chế phụ thuộc, dự án hầu như không sử dụng thư viện bên ngoài cho tính năng cốt lõi.
*   **Flutter SDK (dart:ui, material):** Xây dựng toàn bộ logic render 360, gesture và UI.
*   **google_fonts (Phiên bản tương thích):** Sử dụng font chữ 'Inter' để tối ưu hóa trải nghiệm đọc và tính thẩm mỹ cho UI.

## 4. Các tính năng đã hoàn thành
*   **Màn hình Home:** Hiển thị danh sách các không gian 360, hỗ trợ tìm kiếm và phân loại (Filter).
*   **Native Panorama Viewer:** Render ảnh 360 mượt mà bằng Canvas/Stack của Flutter, hỗ trợ xoay (Pan), phóng to/thu nhỏ (Zoom), và tự động xoay (Auto-Rotate).
*   **Hệ thống Hotspot:** 
    *   **Info Hotspot:** Hiển thị Popup (Glassmorphism) chứa thông tin chi tiết, giá tiền và thông số sản phẩm.
    *   **Navigation Hotspot:** Cho phép chuyển cảnh mượt mà giữa các phòng (Rooms).
*   **Tính năng bổ sung (Extra):** 
    *   Chế độ VR Stereo (Chia đôi màn hình cho kính VR).
    *   Hiệu ứng quán tính (Inertia momentum) khi vuốt và thả tay.

## 5. Giải thích giải pháp đã lựa chọn
**Vấn đề:** Các giải pháp xem 360 thông thường thường nhúng WebGL (Three.js/Pannellum) qua WebView, gây tiêu tốn RAM, rớt FPS và có độ trễ khi giao tiếp qua JS Bridge.

**Giải pháp:** Tôi tự xây dựng Widget `PanoramaCanvas` bằng 100% Native Flutter thuần.
*   **Cách thức hoạt động:** Sử dụng kỹ thuật Seamless Tiling (ghép 4 ảnh liên tiếp trên một trục ngang) kết hợp với `GestureDetector` để ánh xạ thao tác vuốt của người dùng thành toạ độ `Yaw` và `Pitch`. 
*   **Ưu điểm:** Giải pháp này loại bỏ hoàn toàn WebView, tận dụng tối đa engine render của Flutter giúp ứng dụng đạt FPS tối đa ngay cả trên máy cấu hình yếu. Thêm vào đó, việc Hotspot là các Widget thuần của Flutter giúp dễ dàng tạo các animation phức tạp (hiệu ứng nhịp tim, popup kính mờ).

## 6. Những khó khăn gặp phải
*   **Xử lý toán học cho thao tác vuốt:** Việc chuyển đổi chính xác khoảng cách vuốt (pixels) trên màn hình phẳng thành góc xoay 360 độ (Yaw/Pitch) đòi hỏi việc tinh chỉnh các hằng số toán học để thao tác tay có cảm giác tự nhiên nhất.
*   **Hiệu ứng quán tính (Inertia):** Để ảnh không dừng lại đột ngột khi người dùng thả tay, tôi phải thiết lập `AnimationController` tính toán vận tốc lướt (velocity) để nội suy tọa độ trượt thêm một đoạn ngắn.
*   **Giới hạn của Phép chiếu Trụ (Cylindrical Projection):** Giải pháp cuộn ảnh ngang hoàn hảo cho trục X (Yaw), nhưng ở trục Y (Pitch) tại các điểm cực (Zenith/Nadir) sẽ bị biến dạng nếu nhìn thẳng lên trần hoặc xuống sàn. Tôi đã giải quyết bằng cách thiết lập `.clamp(-0.35, 0.35)` cho trục Pitch.

## 7. Hướng phát triển nếu có thêm thời gian
1.  **Chuyển sang render bằng Skia/Fragment Shaders:** Thay vì dùng kỹ thuật Tiling, tôi sẽ viết custom shader (GLSL) để wrap ảnh Equirectangular thành hình cầu (Sphere) thực sự, giải quyết triệt để góc nhìn trần/sàn nhà.
2.  **Sử dụng Cảm biến (Gyroscope):** Tích hợp thư viện `sensors_plus` để người dùng có thể xoay điện thoại trong không gian thực nhằm thay đổi góc nhìn 360.
3.  **Tối ưu Loading ảnh lớn:** Phân mảnh ảnh (Image Tiling) để chỉ tải những vùng ảnh đang nằm trong khung hình (Field of View) thay vì tải toàn bộ bức ảnh độ phân giải cao cùng lúc.