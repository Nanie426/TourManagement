package controller.admin;

import model.bean.Booking;
import model.bo.BookingBO;
import model.bo.TourBO;
import model.bo.UserBO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

@WebServlet("/admin/dashboard")
public class AdminDashboardServlet extends HttpServlet {

    private final TourBO tourBO = new TourBO();
    private final BookingBO bookingBO = new BookingBO();
    private final UserBO userBO = new UserBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        BigDecimal totalRevenue = bookingBO.getTotalRevenue();
        int totalBookings = bookingBO.getTotalBookingsCount();
        int pendingBookings = bookingBO.getBookingsCountByStatus("PENDING");
        int confirmedBookings = bookingBO.getBookingsCountByStatus("CONFIRMED");
        int completedBookings = bookingBO.getBookingsCountByStatus("COMPLETED");
        int cancelledBookings = bookingBO.getBookingsCountByStatus("CANCELLED");
        int totalTours = tourBO.countAllTours();
        int openTours = tourBO.countOpenTours();
        int totalUsers = userBO.countUsers();
        List<Booking> recentBookings = bookingBO.getAllBookings(null);
        if (recentBookings.size() > 8) {
            recentBookings = recentBookings.subList(0, 8);
        }

        request.setAttribute("totalRevenue", totalRevenue);
        request.setAttribute("totalBookings", totalBookings);
        request.setAttribute("pendingBookings", pendingBookings);
        request.setAttribute("confirmedBookings", confirmedBookings);
        request.setAttribute("completedBookings", completedBookings);
        request.setAttribute("cancelledBookings", cancelledBookings);
        request.setAttribute("totalTours", totalTours);
        request.setAttribute("openTours", openTours);
        request.setAttribute("totalUsers", totalUsers);
        request.setAttribute("recentBookings", recentBookings);
        request.setAttribute("dashboardLoaded", Boolean.TRUE);
        request.getRequestDispatcher("/admin/dashboard.jsp").forward(request, response);
    }
}
