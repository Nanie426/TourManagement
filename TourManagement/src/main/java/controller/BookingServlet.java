package controller;

import model.bean.Booking;
import model.bean.User;
import model.bo.BookingBO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet({"/booking", "/my-bookings"})
public class BookingServlet extends HttpServlet {

    private final BookingBO bookingBO = new BookingBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        List<Booking> bookings = bookingBO.getBookingsByUser(user.getId());
        request.setAttribute("bookings", bookings);
        request.setAttribute("bookingsLoaded", Boolean.TRUE);
        request.getRequestDispatcher("/my-bookings.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");
        if ("cancel".equals(action)) {
            handleCancel(request, response, session, user);
        } else {
            handleCreate(request, response, session, user);
        }
    }

    private void handleCreate(HttpServletRequest request, HttpServletResponse response,
                              HttpSession session, User user) throws IOException {
        int tourId;
        int numPeople;
        try {
            tourId = Integer.parseInt(request.getParameter("tourId"));
            numPeople = Integer.parseInt(request.getParameter("numPeople"));
        } catch (NumberFormatException e) {
            session.setAttribute("flashError", "Dữ liệu đặt tour không hợp lệ.");
            response.sendRedirect(request.getContextPath() + "/home");
            return;
        }

        String note = request.getParameter("note");
        String error = bookingBO.bookTour(user.getId(), tourId, numPeople, note);
        if (error != null) {
            session.setAttribute("flashError", error);
            response.sendRedirect(request.getContextPath() + "/tour-detail?id=" + tourId);
            return;
        }

        session.setAttribute("flashSuccess", "Đặt tour thành công. Đơn của bạn đang chờ quản trị viên duyệt.");
        response.sendRedirect(request.getContextPath() + "/my-bookings");
    }

    private void handleCancel(HttpServletRequest request, HttpServletResponse response,
                              HttpSession session, User user) throws IOException {
        int bookingId;
        try {
            bookingId = Integer.parseInt(request.getParameter("bookingId"));
        } catch (NumberFormatException e) {
            session.setAttribute("flashError", "Mã đơn không hợp lệ.");
            response.sendRedirect(request.getContextPath() + "/my-bookings");
            return;
        }

        String error = bookingBO.cancelByCustomer(bookingId, user.getId());
        if (error != null) {
            session.setAttribute("flashError", error);
        } else {
            session.setAttribute("flashSuccess", "Đã hủy đơn đặt tour #" + bookingId + " thành công.");
        }
        response.sendRedirect(request.getContextPath() + "/my-bookings");
    }
}
