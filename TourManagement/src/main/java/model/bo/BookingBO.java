package model.bo;

import model.bean.Booking;
import model.dao.BookingDAO;

import java.math.BigDecimal;
import java.util.List;

public class BookingBO {

    private final BookingDAO bookingDAO = new BookingDAO();

    public String bookTour(int userId, int tourId, int numPeople, String note) {
        if (numPeople <= 0) {
            return "Số lượng khách phải lớn hơn 0.";
        }
        String cleanNote = note != null ? note.trim() : "";
        return bookingDAO.createBooking(userId, tourId, numPeople, cleanNote);
    }

    public String cancelByCustomer(int bookingId, int userId) {
        return bookingDAO.cancelByUser(bookingId, userId);
    }

    public String updateStatusByAdmin(int bookingId, String newStatus) {
        if (!"CONFIRMED".equals(newStatus) && !"CANCELLED".equals(newStatus) && !"COMPLETED".equals(newStatus)) {
            return "Trạng thái cập nhật không hợp lệ.";
        }
        return bookingDAO.updateStatusByAdmin(bookingId, newStatus);
    }

    public List<Booking> getBookingsByUser(int userId) {
        return bookingDAO.findByUserId(userId);
    }

    public List<Booking> getAllBookings(String statusFilter) {
        return bookingDAO.findAll(statusFilter);
    }

    public Booking getBookingById(int id) {
        return bookingDAO.findById(id);
    }

    public BigDecimal getTotalRevenue() {
        return bookingDAO.calculateTotalRevenue();
    }

    public int getTotalBookingsCount() {
        return bookingDAO.countAll();
    }

    public int getBookingsCountByStatus(String status) {
        return bookingDAO.countByStatus(status);
    }
}
