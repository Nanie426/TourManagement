package controller.admin;

import model.bean.Booking;
import model.bo.BookingBO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/admin/bookings")
public class AdminBookingServlet extends HttpServlet {

    private final BookingBO bookingBO = new BookingBO();

    private String normalizeStatusFilter(String status) {
        if (status == null) {
            return "";
        }
        String trimmed = status.trim().toUpperCase();
        if ("PENDING".equals(trimmed) || "CONFIRMED".equals(trimmed)
                || "COMPLETED".equals(trimmed) || "CANCELLED".equals(trimmed)) {
            return trimmed;
        }
        return "";
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String statusFilter = normalizeStatusFilter(request.getParameter("status"));
        List<Booking> bookings = bookingBO.getAllBookings(statusFilter);

        request.setAttribute("bookings", bookings);
        request.setAttribute("selectedStatus", statusFilter);
        request.setAttribute("totalRevenue", bookingBO.getTotalRevenue());
        request.setAttribute("totalBookings", bookingBO.getTotalBookingsCount());
        request.setAttribute("bookingsLoaded", Boolean.TRUE);
        request.getRequestDispatcher("/admin/manage-bookings.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(true);
        int bookingId;
        try {
            bookingId = Integer.parseInt(request.getParameter("bookingId"));
        } catch (NumberFormatException e) {
            session.setAttribute("flashError", "Mã đơn không hợp lệ.");
            response.sendRedirect(request.getContextPath() + "/admin/bookings");
            return;
        }

        String status = request.getParameter("status");
        String error = bookingBO.updateStatusByAdmin(bookingId, status);
        if (error != null) {
            session.setAttribute("flashError", error);
        } else {
            session.setAttribute("flashSuccess", "Đã cập nhật trạng thái đơn #" + bookingId + " thành " + status + ".");
        }

        String filter = normalizeStatusFilter(request.getParameter("currentFilter"));
        String redirectUrl = request.getContextPath() + "/admin/bookings";
        if (!filter.isEmpty()) {
            redirectUrl += "?status=" + filter;
        }
        response.sendRedirect(redirectUrl);
    }
}
