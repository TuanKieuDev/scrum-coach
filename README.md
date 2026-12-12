# 🎓 PSM I Exam Prep (Luyện Thi Scrum Master I)

Ứng dụng Flutter luyện thi chứng chỉ **Professional Scrum Master I (PSM I)** theo chuẩn **Scrum Guide 2020**, kết nối **Firebase Cloud Firestore**, lấy cảm hứng thiết kế từ ứng dụng [PSM I Exam Prep trên Google Play](https://play.google.com/store/apps/details?id=com.exampass.psm&hl=vi).

---

## 🌟 Tính Năng Nổi Bật (Tương tự ExamPass PSM)

### 1. 📊 Bảng điều khiển thông minh (Home Dashboard)
- **Chỉ số Khả năng Đỗ (Readiness Score Gauge)**: Đánh giá xác suất vượt qua kỳ thi dựa trên lịch sử làm bài và độ chính xác (chuẩn đạt >= 85%).
- **Thống kê nhanh (KPIs)**: Tổng số câu đã giải, độ chính xác %, chuỗi học tập (streak), số đề đã thi.
- **Mục tiêu ôn luyện nổi bật**: Nút hành động nhanh để bắt đầu Mock Exam hoặc Luyện tập 10 câu ngẫu nhiên.

### 2. 🏆 Kỳ thi thử chuẩn Scrum.org (Mock Exam Simulator)
- **Quy chuẩn 100% kỳ thi thật**:
  - Hỗ trợ câu hỏi đơn (Single-choice) & câu hỏi nhiều đáp án (Multiple-choice).
  - Đồng hồ đếm ngược (60 phút).
  - Tiêu chuẩn đỗ chuẩn Scrum.org: **85%** (tối thiểu 68/80 câu).
- **Bộ điều hướng câu hỏi (Question Navigator)**:
  - Xem danh sách lưới tất cả các câu (Đã làm: xanh, Cắm cờ: vàng, Chưa làm: xám).
  - Cảnh báo câu chưa làm trước khi nộp bài.

### 3. 📚 Luyện tập theo 4 Trụ cột Scrum Guide 2020
- **Lý thuyết & Giá trị Scrum (Scrum Theory & Values)**: Chủ nghĩa kinh nghiệm (Empiricism), 3 Trụ cột (Minh bạch, Thanh tra, Thích ứng) & 5 Giá trị Scrum.
- **Trách nhiệm trong Scrum (Scrum Accountabilities)**: Scrum Master (True Leader), Product Owner (Tối đa hóa giá trị), Developers (Tự quản lý & chất lượng).
- **Các sự kiện Scrum (Scrum Events)**: Sprint, Sprint Planning, Daily Scrum (15 phút), Sprint Review, Sprint Retrospective.
- **Tạo tác & Cam kết (Artifacts & Commitments)**: Product Backlog (Product Goal), Sprint Backlog (Sprint Goal), Increment (Definition of Done).

### 4. 💡 Chế độ Luyện tập có Giải thích Tức thì (Practice Mode)
- Nút "Kiểm tra đáp án" -> Phản hồi xanh/đỏ ngay lập tức.
- **Hộp giải thích chi tiết trích dẫn trực tiếp Scrum Guide 2020** (Song ngữ Anh - Việt).

### 5. 🎯 Báo cáo Kết quả & Xem lại bài thi (Result & Review)
- Phân tích điểm mạnh / yếu theo 4 chủ đề kiến thức Scrum.
- Bộ lọc xem lại: **Tất cả | Câu làm sai | Câu làm đúng | Câu đã cắm cờ**.
- Nút "Luyện tập lại các câu sai" để biến điểm yếu thành điểm mạnh.

### 6. ❌ Ngân hàng câu sai (Mistake Bank) & 🔖 Câu hỏi đã lưu (Bookmarks)
- Tự động gom các câu trả lời sai vào ngân hàng ôn tập.
- Khi làm đúng trong các bài thi sau, câu hỏi sẽ được tự động xóa khỏi danh sách câu sai.
- Đánh dấu các câu hỏi khó để xem lại mọi lúc.

### 7. 📖 Scrum Guide Flashcards
- 13 thẻ học nhanh các thuật ngữ, định nghĩa, timebox và lưu ý quan trọng của Scrum Guide 2020.
- Thao tác lật thẻ và chuyển thẻ mượt mà.

---

## ☁️ Cấu Trúc Database Firebase Cloud Firestore

Ứng dụng tương thích hoàn toàn với Firebase Cloud Firestore thông qua 2 collection:

### 1. Collection `questions`
```json
{
  "id": "q1",
  "question": "Scrum dựa trên thuyết kinh nghiệm (Empiricism)... Ba trụ cột là gì?",
  "options": [
    "Lập kế hoạch, Thực thi, Đánh giá",
    "Minh bạch, Thanh tra, Thích ứng",
    "Tôn trọng, Cởi mở, Cam kết",
    "Tự quản lý, Chéo chức năng, Tinh gọn"
  ],
  "correctAnswers": [1],
  "explanation": "Theo Scrum Guide 2020: Ba trụ cột gồm Minh bạch, Thanh tra, và Thích ứng...",
  "topic": "Scrum Theory",
  "difficulty": "easy"
}
```

### 2. Collection `exam_history`
```json
{
  "id": "result_1698681234567",
  "title": "Thi thử chuẩn PSM I",
  "scorePercentage": 88,
  "isPassed": true,
  "totalQuestions": 30,
  "correctCount": 26,
  "timeSpentSeconds": 1420,
  "timestamp": "2026-10-30T21:45:00.000Z",
  "topicTotal": {
    "Scrum Theory": 8,
    "Scrum Roles": 8,
    "Scrum Events": 7,
    "Scrum Artifacts": 7
  },
  "topicCorrect": {
    "Scrum Theory": 7,
    "Scrum Roles": 8,
    "Scrum Events": 6,
    "Scrum Artifacts": 5
  }
}
```

---

## 🚀 Hướng Dẫn Kết Nối Firebase Cho Dự Án

### Bước 1: Thêm cấu hình Firebase vào dự án
- **Android**: Tải file `google-services.json` từ Firebase Console và đặt vào:
  ```
  scrum_exam_prep/android/app/google-services.json
  ```
- **iOS**: Tải file `GoogleService-Info.plist` và đặt vào:
  ```
  scrum_exam_prep/ios/Runner/GoogleService-Info.plist
  ```
*(Nếu chưa thêm file, ứng dụng sẽ tự động chuyển sang chế độ **Offline Fallback** với đầy đủ bộ câu hỏi mẫu tích hợp sẵn mà không bị lỗi crash).*

### Bước 2: Đồng bộ 1 chạm lên Firestore
1. Mở ứng dụng, vào tab **Hồ sơ** -> chọn **Firebase Firestore** (hoặc nhấn icon Cloud ở góc trên bên phải màn hình Trang chủ).
2. Nhấn nút **"Tải câu hỏi lên Firestore"**.
3. Toàn bộ 30+ câu hỏi chuẩn Scrum Guide 2020 sẽ được tự động đồng bộ lên collection `questions` trên Firebase của bạn!

---

## 💻 Cách Chạy Ứng Dụng

```bash
cd d:\Flutter\Projects\scrum_exam_prep
flutter pub get
flutter run
```
