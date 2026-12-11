# Website Quản lý Tour Du lịch (TourManagement)

Ứng dụng web quản lý và đặt tour du lịch xây dựng theo mô hình **MVC 3 lớp** bằng **Java Servlet, JSP, JSTL, JDBC** và **MySQL**, triển khai trên **Apache Tomcat 9**.

---

## 1. Công nghệ sử dụng

- **Ngôn ngữ & Runtime:** Java 17
- **Backend:** Servlet 4.0, JSP 2.3, JSTL 1.2
- **Database & Driver:** MySQL / MariaDB, `mysql-connector-j` 8.4.0
- **Bảo mật:** `PreparedStatement`, Transaction (`FOR UPDATE`) đồng bộ chỗ trống (`available_slots`), `jBCrypt` 0.4, phân quyền qua `AuthFilter` và UTF-8 qua `EncodingFilter`
- **Frontend:** JSP + JSTL + CSS thuần (`src/main/webapp/assets/css/style.css`)
- **Build tool:** Apache Maven (`war` packaging)

---

## 2. Cấu trúc thư mục

```text
TourManagement/
├── pom.xml
├── tourmanagement.sql
└── src/main/
    ├── java/
    │   ├── controller/
    │   │   ├── AuthServlet.java
    │   │   ├── BookingServlet.java
    │   │   ├── HomeServlet.java
    │   │   ├── TourDetailServlet.java
    │   │   └── admin/
    │   │       ├── AdminBookingServlet.java
    │   │       ├── AdminDashboardServlet.java
    │   │       ├── AdminTourServlet.java
    │   │       └── AdminUserServlet.java
    │   ├── filter/
    │   │   ├── AuthFilter.java
    │   │   └── EncodingFilter.java
    │   └── model/
    │       ├── bean/   (User, Category, Tour, Booking, Review)
    │       ├── bo/     (UserBO, CategoryBO, TourBO, BookingBO, ReviewBO)
    │       └── dao/    (DBConnection, UserDAO, CategoryDAO, TourDAO, BookingDAO, ReviewDAO)
    └── webapp/
        ├── index.jsp
        ├── tour-detail.jsp
        ├── login.jsp
        ├── register.jsp
        ├── my-bookings.jsp
        ├── admin/
        │   ├── dashboard.jsp
        │   ├── manage-tours.jsp
        │   ├── tour-form.jsp
        │   ├── manage-bookings.jsp
        │   └── manage-users.jsp
        ├── assets/css/style.css
        └── WEB-INF/web.xml
```

---

## 3. Yêu cầu môi trường

- **JDK:** 17 trở lên
- **Apache Maven:** 3.x
- **Apache Tomcat:** 9.x (hỗ trợ `javax.servlet` 4.0)
- **MySQL Server** hoặc **MariaDB** (ví dụ qua XAMPP / MySQL Workbench / phpMyAdmin)

---

## 4. Hướng dẫn cài đặt và chạy dự án

### Bước 1: Tạo cơ sở dữ liệu MySQL

1. Khởi động MySQL / MariaDB (cổng mặc định `3306`).
2. Tạo database tên `tourmanagement` với bảng mã `utf8mb4_unicode_ci`:
   ```sql
   CREATE DATABASE IF NOT EXISTS tourmanagement
   CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```
3. Import file `tourmanagement.sql` vào database `tourmanagement` (qua phpMyAdmin, MySQL Workbench hoặc dòng lệnh):
   ```bash
   mysql -u root -p tourmanagement < tourmanagement.sql
   ```

### Bước 2: Cấu hình kết nối database

Kiểm tra file `src/main/java/model/dao/DBConnection.java` và chỉnh sửa nếu tên database, tài khoản hoặc mật khẩu MySQL trên máy bạn khác mặc định:

```java
private static final String URL = "jdbc:mysql://localhost:3306/tourmanagement?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Ho_Chi_Minh&characterEncoding=UTF-8";
private static final String USER = "root";
private static final String PASSWORD = "";
```

### Bước 3: Biên dịch và đóng gói dự án

Mở terminal tại thư mục gốc `TourManagement` (nơi chứa `pom.xml`) và chạy:

```bash
mvn clean package
```

Sau khi build thành công (`BUILD SUCCESS`), Maven sẽ tạo:
- File WAR: `target/TourManagement.war`
- Thư mục webapp đã giải nén: `target/TourManagement/`

### Bước 4: Triển khai lên Apache Tomcat 9

Chọn **một trong hai cách** sau:

- **Cách 1 (Khuyên dùng - Deploy bằng WAR):**
  1. Copy file `target/TourManagement.war` vào thư mục `<TOMCAT_HOME>/webapps/`.
  2. Chạy `<TOMCAT_HOME>/bin/startup.bat` (Windows) hoặc `startup.sh` (Linux/macOS).
  *(Lưu ý: Nếu mã nguồn dự án đang đặt bên trong `<TOMCAT_HOME>/webapps/`, tránh đặt trùng tên thư mục với context path đang deploy để Tomcat không nạp nhầm thư mục mã nguồn thay vì bản build.)*

- **Cách 2 (Chạy trực tiếp từ IDE - IntelliJ IDEA / Eclipse):**
  1. Mở dự án dưới dạng **Maven Project**.
  2. Cấu hình **Tomcat 9 Server** (chọn artifact `TourManagement:war exploded` với Application context là `/TourManagement`).
  3. Nhấn **Run** để khởi chạy server.

---

## 5. Đường dẫn truy cập & Tài khoản mẫu

Sau khi Tomcat khởi động thành công (mặc định cổng `8080`):

- **Trang chủ (Khách hàng):** `http://localhost:8080/TourManagement/` hoặc `http://localhost:8080/TourManagement/home`
- **Đăng nhập:** `http://localhost:8080/TourManagement/login`
- **Đăng ký:** `http://localhost:8080/TourManagement/register`
- **Lịch sử đặt tour (cần đăng nhập):** `http://localhost:8080/TourManagement/my-bookings`
- **Trang quản trị (ADMIN):** `http://localhost:8080/TourManagement/admin/dashboard`

### Tài khoản mẫu có sẵn trong `tourmanagement.sql`

| Vai trò | Tên đăng nhập | Mật khẩu |
| :--- | :--- | :--- |
| `ADMIN` | `admin` | `admin123` |
| `CUSTOMER` | `nguyenvana` | `123456` |
| `CUSTOMER` | `tranthib` | `123456` |

*(Các tài khoản đăng ký mới qua `/register` sẽ được băm mật khẩu bằng BCrypt và gán vai trò `CUSTOMER`.)*

---

## 6. Các chức năng chính

### Khách hàng (`CUSTOMER`)
- Xem danh sách tour đang mở (`OPEN`), tìm kiếm theo từ khóa/điểm đến và lọc theo danh mục.
- Xem chi tiết tour, số chỗ còn trống và đánh giá từ khách đã đi.
- Đặt tour trực tuyến (hệ thống tự động tính `total_price` và khóa dòng dữ liệu bằng transaction để trừ `available_slots`).
- Xem lịch sử đặt tour và hủy đơn khi trạng thái còn là `PENDING` (tự động hoàn lại chỗ trống).
- Gửi hoặc cập nhật đánh giá (1–5 sao) cho tour đã được xác nhận (`CONFIRMED`) hoặc hoàn thành (`COMPLETED`).

### Quản trị viên (`ADMIN`)
- Xem thống kê tổng doanh thu (`CONFIRMED`, `COMPLETED`), tổng số đơn theo từng trạng thái và danh sách đơn gần đây.
- Thêm, sửa, xóa tour (chặn xóa tour đã có đơn đặt để bảo toàn dữ liệu).
- Lọc danh sách đơn đặt tour; duyệt (`CONFIRMED`), hoàn thành (`COMPLETED`) hoặc hủy đơn (`CANCELLED` kèm hoàn lại `available_slots`).
- Xem danh sách tài khoản và phân quyền `ADMIN` / `CUSTOMER`.
