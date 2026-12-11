package model.dao;

import model.bean.Booking;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class BookingDAO {

    private Booking mapRow(ResultSet rs) throws SQLException {
        Booking booking = new Booking();
        booking.setId(rs.getInt("id"));
        booking.setUserId(rs.getInt("user_id"));
        booking.setTourId(rs.getInt("tour_id"));
        booking.setBookingDate(rs.getTimestamp("booking_date"));
        booking.setNumPeople(rs.getInt("num_people"));
        booking.setTotalPrice(rs.getBigDecimal("total_price"));
        booking.setNote(rs.getString("note"));
        booking.setStatus(rs.getString("status"));
        booking.setUserFullName(rs.getString("user_full_name"));
        booking.setUserEmail(rs.getString("user_email"));
        booking.setUserPhone(rs.getString("user_phone"));
        booking.setTourTitle(rs.getString("tour_title"));
        booking.setTourDestination(rs.getString("tour_destination"));
        booking.setTourStartDate(rs.getDate("tour_start_date"));
        return booking;
    }

    public String createBooking(int userId, int tourId, int numPeople, String note) {
        String selectTourSql = "SELECT price, available_slots, status FROM tours WHERE id = ? FOR UPDATE";
        String updateSlotsSql = "UPDATE tours SET available_slots = available_slots - ? WHERE id = ? AND available_slots >= ?";
        String insertBookingSql = "INSERT INTO bookings (user_id, tour_id, num_people, total_price, note, status) VALUES (?, ?, ?, ?, ?, 'PENDING')";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                BigDecimal price;
                int availableSlots;
                String status;

                try (PreparedStatement psTour = conn.prepareStatement(selectTourSql)) {
                    psTour.setInt(1, tourId);
                    try (ResultSet rs = psTour.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return "Tour không tồn tại.";
                        }
                        price = rs.getBigDecimal("price");
                        availableSlots = rs.getInt("available_slots");
                        status = rs.getString("status");
                    }
                }

                if (!"OPEN".equalsIgnoreCase(status)) {
                    conn.rollback();
                    return "Tour hiện đã đóng đặt chỗ.";
                }
                if (availableSlots < numPeople) {
                    conn.rollback();
                    return "Số chỗ trống không đủ (còn " + availableSlots + " chỗ).";
                }

                try (PreparedStatement psUpdate = conn.prepareStatement(updateSlotsSql)) {
                    psUpdate.setInt(1, numPeople);
                    psUpdate.setInt(2, tourId);
                    psUpdate.setInt(3, numPeople);
                    if (psUpdate.executeUpdate() == 0) {
                        conn.rollback();
                        return "Không thể giữ chỗ, vui lòng thử lại.";
                    }
                }

                BigDecimal totalPrice = price.multiply(BigDecimal.valueOf(numPeople));
                try (PreparedStatement psInsert = conn.prepareStatement(insertBookingSql)) {
                    psInsert.setInt(1, userId);
                    psInsert.setInt(2, tourId);
                    psInsert.setInt(3, numPeople);
                    psInsert.setBigDecimal(4, totalPrice);
                    psInsert.setString(5, note);
                    psInsert.executeUpdate();
                }

                conn.commit();
                return null;
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    public String cancelByUser(int bookingId, int userId) {
        String selectSql = "SELECT tour_id, num_people, status FROM bookings WHERE id = ? AND user_id = ? FOR UPDATE";
        String updateBookingSql = "UPDATE bookings SET status = 'CANCELLED' WHERE id = ?";
        String restoreSlotsSql = "UPDATE tours SET available_slots = LEAST(max_slots, available_slots + ?) WHERE id = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                int tourId;
                int numPeople;
                String status;

                try (PreparedStatement psSelect = conn.prepareStatement(selectSql)) {
                    psSelect.setInt(1, bookingId);
                    psSelect.setInt(2, userId);
                    try (ResultSet rs = psSelect.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return "Không tìm thấy đơn đặt tour.";
                        }
                        tourId = rs.getInt("tour_id");
                        numPeople = rs.getInt("num_people");
                        status = rs.getString("status");
                    }
                }

                if (!"PENDING".equalsIgnoreCase(status)) {
                    conn.rollback();
                    return "Chỉ có thể hủy đơn đang ở trạng thái chờ duyệt (PENDING).";
                }

                try (PreparedStatement psUpdate = conn.prepareStatement(updateBookingSql)) {
                    psUpdate.setInt(1, bookingId);
                    psUpdate.executeUpdate();
                }

                try (PreparedStatement psRestore = conn.prepareStatement(restoreSlotsSql)) {
                    psRestore.setInt(1, numPeople);
                    psRestore.setInt(2, tourId);
                    psRestore.executeUpdate();
                }

                conn.commit();
                return null;
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    public String updateStatusByAdmin(int bookingId, String newStatus) {
        String selectSql = "SELECT tour_id, num_people, status FROM bookings WHERE id = ? FOR UPDATE";
        String updateBookingSql = "UPDATE bookings SET status = ? WHERE id = ?";
        String restoreSlotsSql = "UPDATE tours SET available_slots = LEAST(max_slots, available_slots + ?) WHERE id = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                int tourId;
                int numPeople;
                String currentStatus;

                try (PreparedStatement psSelect = conn.prepareStatement(selectSql)) {
                    psSelect.setInt(1, bookingId);
                    try (ResultSet rs = psSelect.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return "Đơn đặt tour không tồn tại.";
                        }
                        tourId = rs.getInt("tour_id");
                        numPeople = rs.getInt("num_people");
                        currentStatus = rs.getString("status");
                    }
                }

                if (currentStatus.equalsIgnoreCase(newStatus)) {
                    conn.commit();
                    return null;
                }

                if ("CANCELLED".equalsIgnoreCase(currentStatus) || "COMPLETED".equalsIgnoreCase(currentStatus)) {
                    conn.rollback();
                    return "Không thể thay đổi trạng thái của đơn đã hủy hoặc đã hoàn thành.";
                }

                if ("COMPLETED".equalsIgnoreCase(newStatus) && !"CONFIRMED".equalsIgnoreCase(currentStatus)) {
                    conn.rollback();
                    return "Chỉ đơn đã xác nhận (CONFIRMED) mới có thể chuyển sang hoàn thành (COMPLETED).";
                }

                try (PreparedStatement psUpdate = conn.prepareStatement(updateBookingSql)) {
                    psUpdate.setString(1, newStatus);
                    psUpdate.setInt(2, bookingId);
                    psUpdate.executeUpdate();
                }

                if ("CANCELLED".equalsIgnoreCase(newStatus)) {
                    try (PreparedStatement psRestore = conn.prepareStatement(restoreSlotsSql)) {
                        psRestore.setInt(1, numPeople);
                        psRestore.setInt(2, tourId);
                        psRestore.executeUpdate();
                    }
                }

                conn.commit();
                return null;
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    public List<Booking> findByUserId(int userId) {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT b.*, u.full_name AS user_full_name, u.email AS user_email, u.phone AS user_phone, " +
                "t.title AS tour_title, t.destination AS tour_destination, t.start_date AS tour_start_date " +
                "FROM bookings b " +
                "JOIN users u ON b.user_id = u.id " +
                "JOIN tours t ON b.tour_id = t.id " +
                "WHERE b.user_id = ? " +
                "ORDER BY b.booking_date DESC, b.id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return list;
    }

    public List<Booking> findAll(String statusFilter) {
        List<Booking> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT b.*, u.full_name AS user_full_name, u.email AS user_email, u.phone AS user_phone, " +
                "t.title AS tour_title, t.destination AS tour_destination, t.start_date AS tour_start_date " +
                "FROM bookings b " +
                "JOIN users u ON b.user_id = u.id " +
                "JOIN tours t ON b.tour_id = t.id "
        );
        boolean hasFilter = statusFilter != null && !statusFilter.trim().isEmpty();
        if (hasFilter) {
            sql.append("WHERE b.status = ? ");
        }
        sql.append("ORDER BY b.booking_date DESC, b.id DESC");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            if (hasFilter) {
                ps.setString(1, statusFilter.trim());
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return list;
    }

    public Booking findById(int id) {
        String sql = "SELECT b.*, u.full_name AS user_full_name, u.email AS user_email, u.phone AS user_phone, " +
                "t.title AS tour_title, t.destination AS tour_destination, t.start_date AS tour_start_date " +
                "FROM bookings b " +
                "JOIN users u ON b.user_id = u.id " +
                "JOIN tours t ON b.tour_id = t.id " +
                "WHERE b.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return null;
    }

    public int countByTourId(int tourId) {
        String sql = "SELECT COUNT(*) FROM bookings WHERE tour_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, tourId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return 0;
    }

    public int countAll() {
        String sql = "SELECT COUNT(*) FROM bookings";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return 0;
    }

    public int countByStatus(String status) {
        String sql = "SELECT COUNT(*) FROM bookings WHERE status = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return 0;
    }

    public BigDecimal calculateTotalRevenue() {
        String sql = "SELECT COALESCE(SUM(total_price), 0) FROM bookings WHERE status IN ('CONFIRMED', 'COMPLETED')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getBigDecimal(1);
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return BigDecimal.ZERO;
    }
}
