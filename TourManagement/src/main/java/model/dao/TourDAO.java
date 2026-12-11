package model.dao;

import model.bean.Tour;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class TourDAO {

    private Tour mapRow(ResultSet rs) throws SQLException {
        Tour tour = new Tour();
        tour.setId(rs.getInt("id"));
        tour.setCategoryId(rs.getInt("category_id"));
        tour.setCategoryName(rs.getString("category_name"));
        tour.setTitle(rs.getString("title"));
        tour.setDestination(rs.getString("destination"));
        tour.setDepartureLocation(rs.getString("departure_location"));
        tour.setDuration(rs.getString("duration"));
        tour.setPrice(rs.getBigDecimal("price"));
        tour.setMaxSlots(rs.getInt("max_slots"));
        tour.setAvailableSlots(rs.getInt("available_slots"));
        tour.setStartDate(rs.getDate("start_date"));
        tour.setImageUrl(rs.getString("image_url"));
        tour.setDescription(rs.getString("description"));
        tour.setStatus(rs.getString("status"));
        return tour;
    }

    public List<Tour> findAll() {
        List<Tour> list = new ArrayList<>();
        String sql = "SELECT t.*, c.name AS category_name FROM tours t " +
                "JOIN categories c ON t.category_id = c.id ORDER BY t.id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return list;
    }

    public List<Tour> search(String keyword, Integer categoryId, String status) {
        List<Tour> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT t.*, c.name AS category_name FROM tours t " +
                "JOIN categories c ON t.category_id = c.id WHERE 1=1"
        );
        List<Object> params = new ArrayList<>();

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append(" AND (t.title LIKE ? OR t.destination LIKE ? OR t.departure_location LIKE ?)");
            String pattern = "%" + keyword.trim() + "%";
            params.add(pattern);
            params.add(pattern);
            params.add(pattern);
        }
        if (categoryId != null && categoryId > 0) {
            sql.append(" AND t.category_id = ?");
            params.add(categoryId);
        }
        if (status != null && !status.trim().isEmpty()) {
            sql.append(" AND t.status = ?");
            params.add(status.trim());
        }
        sql.append(" ORDER BY t.start_date ASC, t.id DESC");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                Object param = params.get(i);
                if (param instanceof Integer) {
                    ps.setInt(i + 1, (Integer) param);
                } else {
                    ps.setString(i + 1, (String) param);
                }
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

    public Tour findById(int id) {
        String sql = "SELECT t.*, c.name AS category_name FROM tours t " +
                "JOIN categories c ON t.category_id = c.id WHERE t.id = ?";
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

    public boolean insert(Tour tour) {
        String sql = "INSERT INTO tours (category_id, title, destination, departure_location, duration, " +
                "price, max_slots, available_slots, start_date, image_url, description, status) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, tour.getCategoryId());
            ps.setString(2, tour.getTitle());
            ps.setString(3, tour.getDestination());
            ps.setString(4, tour.getDepartureLocation());
            ps.setString(5, tour.getDuration());
            ps.setBigDecimal(6, tour.getPrice());
            ps.setInt(7, tour.getMaxSlots());
            ps.setInt(8, tour.getAvailableSlots());
            ps.setDate(9, tour.getStartDate());
            ps.setString(10, tour.getImageUrl());
            ps.setString(11, tour.getDescription());
            ps.setString(12, tour.getStatus());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    public boolean update(Tour tour) {
        String sql = "UPDATE tours SET category_id = ?, title = ?, destination = ?, departure_location = ?, " +
                "duration = ?, price = ?, max_slots = ?, available_slots = ?, start_date = ?, " +
                "image_url = ?, description = ?, status = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, tour.getCategoryId());
            ps.setString(2, tour.getTitle());
            ps.setString(3, tour.getDestination());
            ps.setString(4, tour.getDepartureLocation());
            ps.setString(5, tour.getDuration());
            ps.setBigDecimal(6, tour.getPrice());
            ps.setInt(7, tour.getMaxSlots());
            ps.setInt(8, tour.getAvailableSlots());
            ps.setDate(9, tour.getStartDate());
            ps.setString(10, tour.getImageUrl());
            ps.setString(11, tour.getDescription());
            ps.setString(12, tour.getStatus());
            ps.setInt(13, tour.getId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    public boolean delete(int id) {
        String deleteReviewsSql = "DELETE FROM reviews WHERE tour_id = ?";
        String deleteTourSql = "DELETE FROM tours WHERE id = ?";
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement psReviews = conn.prepareStatement(deleteReviewsSql);
                 PreparedStatement psTour = conn.prepareStatement(deleteTourSql)) {
                psReviews.setInt(1, id);
                psReviews.executeUpdate();

                psTour.setInt(1, id);
                int affected = psTour.executeUpdate();
                conn.commit();
                return affected > 0;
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

    public int countAll() {
        String sql = "SELECT COUNT(*) FROM tours";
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
        String sql = "SELECT COUNT(*) FROM tours WHERE status = ?";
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
}
