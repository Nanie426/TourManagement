package model.bo;

import model.bean.Category;
import model.bean.Tour;
import model.dao.BookingDAO;
import model.dao.CategoryDAO;
import model.dao.TourDAO;

import java.math.BigDecimal;
import java.util.List;

public class TourBO {

    private final TourDAO tourDAO = new TourDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final BookingDAO bookingDAO = new BookingDAO();

    public List<Tour> getAllTours() {
        return tourDAO.findAll();
    }

    public List<Tour> searchTours(String keyword, Integer categoryId, String status) {
        return tourDAO.search(keyword, categoryId, status);
    }

    public Tour getTourById(int id) {
        return tourDAO.findById(id);
    }

    public List<Category> getAllCategories() {
        return categoryDAO.findAll();
    }

    public String saveTour(Tour tour) {
        if (tour.getTitle() == null || tour.getTitle().trim().isEmpty() || tour.getTitle().trim().length() > 200) {
            return "Tên tour không hợp lệ (tối đa 200 ký tự).";
        }
        if (tour.getDestination() == null || tour.getDestination().trim().isEmpty() || tour.getDestination().trim().length() > 150) {
            return "Điểm đến không hợp lệ (tối đa 150 ký tự).";
        }
        if (tour.getDepartureLocation() == null || tour.getDepartureLocation().trim().isEmpty() || tour.getDepartureLocation().trim().length() > 150) {
            return "Điểm khởi hành không hợp lệ (tối đa 150 ký tự).";
        }
        if (tour.getDuration() == null || tour.getDuration().trim().isEmpty() || tour.getDuration().trim().length() > 50) {
            return "Thời lượng tour không hợp lệ (tối đa 50 ký tự).";
        }
        if (tour.getImageUrl() != null && tour.getImageUrl().trim().length() > 500) {
            return "Đường dẫn hình ảnh tối đa 500 ký tự.";
        }
        if (tour.getPrice() == null || tour.getPrice().compareTo(BigDecimal.ZERO) <= 0) {
            return "Giá tour phải lớn hơn 0.";
        }
        if (tour.getMaxSlots() <= 0) {
            return "Số chỗ tối đa phải lớn hơn 0.";
        }
        if (tour.getAvailableSlots() < 0 || tour.getAvailableSlots() > tour.getMaxSlots()) {
            return "Số chỗ còn trống phải nằm trong khoảng từ 0 đến số chỗ tối đa.";
        }
        if (tour.getStartDate() == null) {
            return "Vui lòng chọn ngày khởi hành.";
        }
        if (!"OPEN".equals(tour.getStatus()) && !"CLOSED".equals(tour.getStatus())) {
            tour.setStatus("OPEN");
        }

        tour.setTitle(tour.getTitle().trim());
        tour.setDestination(tour.getDestination().trim());
        tour.setDepartureLocation(tour.getDepartureLocation().trim());
        tour.setDuration(tour.getDuration().trim());

        if (tour.getId() > 0) {
            return tourDAO.update(tour) ? null : "Cập nhật tour thất bại.";
        }
        return tourDAO.insert(tour) ? null : "Thêm tour mới thất bại.";
    }

    public String deleteTour(int id) {
        if (bookingDAO.countByTourId(id) > 0) {
            return "Không thể xóa tour đã có đơn đặt. Hãy chuyển trạng thái tour sang CLOSED.";
        }
        return tourDAO.delete(id) ? null : "Xóa tour thất bại.";
    }

    public int countAllTours() {
        return tourDAO.countAll();
    }

    public int countOpenTours() {
        return tourDAO.countByStatus("OPEN");
    }
}
