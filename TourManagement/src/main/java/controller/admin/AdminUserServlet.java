package controller.admin;

import model.bean.User;
import model.bo.UserBO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/admin/users")
public class AdminUserServlet extends HttpServlet {

    private final UserBO userBO = new UserBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<User> users = userBO.getAllUsers();
        request.setAttribute("users", users);
        request.setAttribute("usersLoaded", Boolean.TRUE);
        request.getRequestDispatcher("/admin/manage-users.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User currentAdmin = (session != null) ? (User) session.getAttribute("user") : null;
        if (currentAdmin == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        int userId;
        try {
            userId = Integer.parseInt(request.getParameter("userId"));
        } catch (NumberFormatException e) {
            session.setAttribute("flashError", "Mã tài khoản không hợp lệ.");
            response.sendRedirect(request.getContextPath() + "/admin/users");
            return;
        }

        String role = request.getParameter("role");
        String error = userBO.updateUserRole(userId, role, currentAdmin.getId());
        if (error != null) {
            session.setAttribute("flashError", error);
        } else {
            session.setAttribute("flashSuccess", "Đã cập nhật vai trò tài khoản #" + userId + ".");
        }
        response.sendRedirect(request.getContextPath() + "/admin/users");
    }
}
