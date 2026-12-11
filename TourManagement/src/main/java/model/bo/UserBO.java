package model.bo;

import model.bean.User;
import model.dao.UserDAO;
import org.mindrot.jbcrypt.BCrypt;

import java.util.List;

public class UserBO {

    private final UserDAO userDAO = new UserDAO();

    public User login(String username, String password) {
        if (username == null || username.trim().isEmpty() || password == null || password.isEmpty()) {
            return null;
        }
        User user = userDAO.findByUsername(username.trim());
        if (user == null) {
            return null;
        }
        String storedPassword = user.getPassword();
        boolean matched;
        if (storedPassword != null && (storedPassword.startsWith("$2a$") || storedPassword.startsWith("$2b$") || storedPassword.startsWith("$2y$"))) {
            matched = BCrypt.checkpw(password, storedPassword);
        } else {
            matched = password.equals(storedPassword);
        }
        if (matched) {
            user.setPassword(null);
            return user;
        }
        return null;
    }

    public String register(String username, String password, String fullName, String email, String phone) {
        if (username == null || username.trim().length() < 3 || username.trim().length() > 50) {
            return "Tên đăng nhập phải từ 3 đến 50 ký tự.";
        }
        if (password == null || password.length() < 6) {
            return "Mật khẩu phải có ít nhất 6 ký tự.";
        }
        if (fullName == null || fullName.trim().isEmpty() || fullName.trim().length() > 100) {
            return "Họ và tên không hợp lệ (tối đa 100 ký tự).";
        }
        if (email == null || email.trim().length() > 100
                || !email.trim().matches("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")) {
            return "Email không hợp lệ.";
        }
        String cleanPhone = phone != null ? phone.trim() : "";
        if (!cleanPhone.isEmpty() && !cleanPhone.matches("^[0-9+\\-\\s]{8,15}$")) {
            return "Số điện thoại phải từ 8 đến 15 ký tự hợp lệ.";
        }

        String cleanUsername = username.trim();
        String cleanEmail = email.trim();

        if (userDAO.existsByUsername(cleanUsername)) {
            return "Tên đăng nhập đã tồn tại.";
        }
        if (userDAO.existsByEmail(cleanEmail)) {
            return "Email đã được sử dụng.";
        }

        User user = new User();
        user.setUsername(cleanUsername);
        user.setPassword(BCrypt.hashpw(password, BCrypt.gensalt()));
        user.setFullName(fullName.trim());
        user.setEmail(cleanEmail);
        user.setPhone(cleanPhone);
        user.setRole("CUSTOMER");

        return userDAO.insert(user) ? null : "Đăng ký tài khoản thất bại.";
    }

    public List<User> getAllUsers() {
        return userDAO.findAll();
    }

    public User getUserById(int id) {
        return userDAO.findById(id);
    }

    public String updateUserRole(int userId, String role, int currentAdminId) {
        if (userId == currentAdminId) {
            return "Không thể tự thay đổi quyền của chính mình.";
        }
        if (!"ADMIN".equals(role) && !"CUSTOMER".equals(role)) {
            return "Quyền không hợp lệ.";
        }
        return userDAO.updateRole(userId, role) ? null : "Cập nhật quyền thất bại.";
    }

    public int countUsers() {
        return userDAO.countUsers();
    }
}
