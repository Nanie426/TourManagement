package model.bo;

import model.bean.Review;
import model.dao.ReviewDAO;

import java.util.List;

public class ReviewBO {

    private final ReviewDAO reviewDAO = new ReviewDAO();

    public List<Review> getReviewsByTour(int tourId) {
        return reviewDAO.findByTourId(tourId);
    }

    public double getAverageRating(int tourId) {
        return reviewDAO.getAverageRatingByTourId(tourId);
    }

    public boolean canUserReviewTour(int userId, int tourId) {
        return reviewDAO.canUserReviewTour(userId, tourId);
    }

    public String submitReview(int userId, int tourId, int rating, String comment) {
        if (rating < 1 || rating > 5) {
            return "Điểm đánh giá phải từ 1 đến 5 sao.";
        }
        if (!reviewDAO.canUserReviewTour(userId, tourId)) {
            return "Chỉ khách hàng đã xác nhận hoặc hoàn thành tour mới có thể đánh giá.";
        }
        Review review = new Review();
        review.setUserId(userId);
        review.setTourId(tourId);
        review.setRating(rating);
        review.setComment(comment != null ? comment.trim() : "");
        return reviewDAO.upsertReview(review) ? null : "Gửi đánh giá thất bại.";
    }
}
