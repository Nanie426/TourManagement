package controller;

import model.bean.Review;
import model.bean.Tour;
import model.bean.User;
import model.bo.ReviewBO;
import model.bo.TourBO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/tour-detail")
public class TourDetailServlet extends HttpServlet {

    private final TourBO tourBO = new TourBO();
    private final ReviewBO reviewBO = new ReviewBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idParam = request.getParameter("id");
        int tourId;
        try {
            tourId = Integer.parseInt(idParam);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/home");
            return;
        }

        Tour tour = tourBO.getTourById(tourId);
        if (tour == null) {
            response.sendRedirect(request.getContextPath() + "/home");
            return;
        }

        List<Review> reviews = reviewBO.getReviewsByTour(tourId);
        double avgRating = reviewBO.getAverageRating(tourId);

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        boolean canReview = user != null && reviewBO.canUserReviewTour(user.getId(), tourId);

        request.setAttribute("tour", tour);
        request.setAttribute("reviews", reviews);
        request.setAttribute("avgRating", avgRating);
        request.setAttribute("canReview", canReview);
        request.getRequestDispatcher("/tour-detail.jsp").forward(request, response);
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

        int tourId;
        int rating;
        try {
            tourId = Integer.parseInt(request.getParameter("tourId"));
            rating = Integer.parseInt(request.getParameter("rating"));
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/home");
            return;
        }

        String comment = request.getParameter("comment");
        String error = reviewBO.submitReview(user.getId(), tourId, rating, comment);
        if (error != null) {
            session.setAttribute("flashError", error);
        } else {
            session.setAttribute("flashSuccess", "Cảm ơn bạn đã gửi đánh giá cho tour.");
        }
        response.sendRedirect(request.getContextPath() + "/tour-detail?id=" + tourId);
    }
}
