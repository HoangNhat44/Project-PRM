STT
Tên màn hình
UI Elements
Mô tả chức năng
1
Dashboard
• Widget Tổng chi phí quy đổi: Hiển thị số tiền lớn nổi bật (Ví dụ: 1.200.000 đ/tháng).
• Widget Tóm tắt Thẻ tín dụng: Hiển thị danh sách thẻ ATM ảo, số tiền sao kê dự kiến kỳ này và thanh đếm ngược ngày chốt sao kê.
• Danh sách Subscription sắp đến hạn: Hiển thị 3-5 dịch vụ sắp trừ tiền nhất (gồm Icon, Tên, Số tiền, Số ngày còn lại).
• Phím tắt nhanh (Shortcut): Nút [+] Thêm thẻ tín dụng và [+] Thêm Subscription.


• Tính toán quy đổi: Tự động quy đổi các gói đóng theo năm về mốc 1 tháng để người dùng dễ quản lý tổng chi tiêu.
• Cảnh báo trực quan: Sử dụng màu sắc (Đỏ/Vàng) để cảnh báo nếu thẻ tín dụng sắp đến ngày chốt hoặc sắp đến hạn thanh toán mà chưa được xử lý.


2
Thêm Thẻ Tín Dụng 
• Trường nhập liệu: Tên thẻ/Ngân hàng (Ví dụ: Techcombank Visa).
• Dropdown chọn ngày: Ngày chốt sao kê (Chọn từ ngày 1 đến ngày 31 hàng tháng).
• Trường số: Số ngày gia hạn thanh toán (Số ngày ngân hàng cho phép miễn lãi kể từ ngày chốt sao kê).
• Nút bấm: Lưu thông tin thẻ, Hủy bỏ.


• Lưu cấu hình chu kỳ thẻ: Hệ thống dựa trên Ngày chốt sao kê và Số ngày gia hạn để tự động tính toán ra mốc Ngày đến hạn thanh toán của từng tháng, làm cơ sở để phân kỳ các giao dịch subscription lọt vào thẻ này. 
3
Thêm Subscription 
• Trường nhập/Chọn nhanh: Tên dịch vụ (Netflix, Spotify, ChatGPT Plus...).
• Trường số: Số tiền thanh toán.
• Dropdown chu kỳ: Hàng tháng hoặc Hàng năm.
• Dropdown chọn ngày: Ngày gia hạn tự động (Ngày ứng dụng đó tự động quét trừ tiền trên thẻ).


• Liên kết luồng tiền: Gắn gói dịch vụ định kỳ vào một thẻ tín dụng cụ thể. Đây là dữ liệu đầu vào cốt lõi để thuật toán tự động tính toán xem khoản tiền này sẽ lọt vào kỳ sao kê nào và khi nào người dùng phải trả tiền cho ngân hàng. 
4
Danh Sách Subscription 
• Thanh tìm kiếm (Search bar) theo tên dịch vụ.
• Bộ lọc (Filter) theo: Thẻ thanh toán, Chu kỳ (Tháng/Năm), Trạng thái (Đang bật / Đã hủy).
• Danh sách cuộn (List view) hiển thị toàn bộ dịch vụ: Mỗi dòng chứa Icon, Tên app, Số tiền, Thẻ đang liên kết và Ngày trừ tiền tiếp theo.


• Quản lý tập trung: Gom toàn bộ các khoản "ẩn" lặp đi lặp lại của người dùng vào một nơi, sắp xếp theo thứ tự thời gian tuyến tính (gói nào sắp trừ tiền xếp lên đầu) để dễ theo dõi và lên kế hoạch "cắt gọt". 
5
Chi Tiết Subscription / Thẻ tín dụng 
1. Khu vực Thông tin Gói dịch vụ:
• Icon dịch vụ, Tên gói (Ví dụ: Netflix Premium), Số tiền (260.000 đ), Chu kỳ (Hàng tháng), Ngày gia hạn định kỳ.
2. Khu vực Logic Thẻ Tín Dụng :
• Tên thẻ đang liên kết (Ví dụ: Techcombank Visa).
• Ô thông tin trạng thái phân kỳ:
- Thuộc kỳ sao kê tháng nào? (Ví dụ: Kỳ 20/05).
- Hạn chót phải trả tiền cho ngân hàng: (Ví dụ: Ngày 05/06).
3. Khu vực Trạng thái Giao dịch (Xử lý Edge Case):
• Nhãn trạng thái (Tag): [Dự kiến] / [Thành công] / [Thất bại - Lỗi thẻ].
• Nút bấm/Checkbox hành động nhanh: [Đánh dấu Giao dịch lỗi/Thất bại].
4. Khu vực Hành động:
• Nút Chỉnh sửa / Đánh dấu đã hủy gói này.
• Nút Hướng dẫn hủy nhanh dịch vụ gốc.
• Bóc tách và giải trình dòng tiền: Cho người dùng và Thầy thấy rõ mối quan hệ 1-1 giữa việc tiêu dùng app và nghĩa vụ trả nợ thẻ: Hệ thống tự động tính toán thời điểm giao dịch này lọt vào hóa đơn ngân hàng và ngày cụ thể cần nạp tiền để tránh bị phạt lãi.
• Xử lý rủi ro giao dịch (Thất bại): Trong trường hợp thẻ bị lỗi, hết hạn mức hoặc người dùng chủ động khóa thẻ khiến app không trừ được tiền: Người dùng bấm Đánh dấu Giao dịch lỗi/Thất bại.
➔ Logic hệ thống: Ngay lập tức chuyển trạng thái sang [Thất bại], đồng thời trừ số tiền này ra khỏi tổng dư nợ sao kê dự kiến của chiếc thẻ đó trên Dashboard để số liệu khớp hoàn toàn với thực tế tại ngân hàng.
• Đóng băng khi hủy gói: Nếu người dùng bấm Đánh dấu đã hủy gói, hệ thống sẽ tắt trạng thái hoạt động, dừng tính toán khoản tiền này cho các kỳ sao kê tiếp theo trong tương lai.


6
Cấu Hình Thông Báo 
• Mục Subscription: Công tắc Bật/Tắt nhắc nhở trước ngày gia hạn + Ô nhập Số ngày muốn nhắc trước (Mặc định là 3 ngày).
• Mục Thẻ tín dụng:
- Công tắc nhắc vào Ngày lên sao kê để đối soát hóa đơn.
- Công tắc nhắc trước Ngày đến hạn thanh toán (Mặc định nhắc trước 3 ngày và đúng ngày đáo hạn).
• Dropdown: Chọn khung giờ nhận thông báo hàng ngày.
• Nút bấm: Lưu cấu hình.


• Cấu hình Background Job: Thiết lập bộ lọc thời gian để hệ thống chạy ngầm tự động quét dữ liệu mỗi ngày, đảm bảo bắn thông báo đẩy (Push Notification) chính xác tới điện thoại, triệt tiêu hoàn toàn việc quên hủy app hoặc quên trả nợ thẻ. 

