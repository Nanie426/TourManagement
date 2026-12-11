package controller.admin;

import model.bean.Category;
import model.bean.Tour;
import model.bo.TourBO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Date;
import java.util.List;

@WebServlet("/admin/tours")
public class AdminTourServlet extends HttpServlet {

    private final TourBO tourBO = new TourBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");

        if ("new".equals(action)) {
            List<Category> categories = tourBO.getAllCategories();
            Tour tour = new Tour();
            tour.setStatus("OPEN");
            request.setAttribute("categories", categories);
            request.setAttribute("tour", tour);
            request.getRequestDispatcher("/admin/tour-form.jsp").forward(request, response);
            return;
        }

        if ("edit".equals(action)) {
            int id;
            try {
                id = Integer.parseInt(request.getParameter("id"));
            } catch (NumberFormatException e) {
                response.sendRedirect(request.getContextPath() + "/admin/tours");
                return;
            }
            Tour tour = tourBO.getTourById(id);
            if (tour == null) {
                response.sendRedirect(request.getContextPath() + "/admin/tours");
                return;
            }
            request.setAttribute("categories", tourBO.getAllCategories());
            request.setAttribute("tour", tour);
            request.getRequestDispatcher("/admin/tour-form.jsp").forward(request, response);
            return;
        }

        List<Tour> tours = tourBO.getAllTours();
        request.setAttribute("tours", tours);
        request.setAttribute("toursLoaded", Boolean.TRUE);
        request.getRequestDispatcher("/admin/manage-tours.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        HttpSession session = request.getSession(true);

        if ("delete".equals(action)) {
            int id;
            try {
                id = Integer.parseInt(request.getParameter("id"));
            } catch (NumberFormatException e) {
                session.setAttribute("flashError", "Mã tour không hợp lệ.");
                response.sendRedirect(request.getContextPath() + "/admin/tours");
                return;
            }
            String error = tourBO.deleteTour(id);
            if (error != null) {
                session.setAttribute("flashError", error);
            } else {
                session.setAttribute("flashSuccess", "Đã xóa tour thành công.");
            }
            response.sendRedirect(request.getContextPath() + "/admin/tours");
            return;
        }

        Tour tour = buildTourFromRequest(request);
        String parseError = (String) request.getAttribute("parseError");
        if (parseError != null) {
            request.setAttribute("error", parseError);
            request.setAttribute("tour", tour);
            request.setAttribute("categories", tourBO.getAllCategories());
            request.getRequestDispatcher("/admin/tour-form.jsp").forward(request, response);
            return;
        }

        String error = tourBO.saveTour(tour);
        if (error != null) {
            request.setAttribute("error", error);
            request.setAttribute("tour", tour);
            request.setAttribute("categories", tourBO.getAllCategories());
            request.getRequestDispatcher("/admin/tour-form.jsp").forward(request, response);
            return;
        }

        session.setAttribute("flashSuccess", tour.getId() > 0 ? "Cập nhật tour thành công." : "Thêm tour mới thành công.");
        response.sendRedirect(request.getContextPath() + "/admin/tours");
    }

    private void setFirstParseError(HttpServletRequest request, String message) {
        if (request.getAttribute("parseError") == null) {
            request.setAttribute("parseError", message);
        }
    }

    private Tour buildTourFromRequest(HttpServletRequest request) {
        Tour tour = new Tour();
        String idParam = request.getParameter("id");
        if (idParam != null && !idParam.trim().isEmpty()) {
            try {
                tour.setId(Integer.parseInt(idParam.trim()));
            } catch (NumberFormatException ignored) {
            }
        }
        try {
            String catParam = request.getParameter("categoryId");
            tour.setCategoryId(Integer.parseInt(catParam != null ? catParam.trim() : ""));
        } catch (NumberFormatException e) {
            setFirstParseError(request, "Vui lòng chọn danh mục hợp lệ.");
        }
        tour.setTitle(request.getParameter("title"));
        tour.setDestination(request.getParameter("destination"));
        tour.setDepartureLocation(request.getParameter("departureLocation"));
        tour.setDuration(request.getParameter("duration"));
        tour.setImageUrl(request.getParameter("imageUrl"));
        tour.setDescription(request.getParameter("description"));
        tour.setStatus(request.getParameter("status"));

        try {
            String priceParam = request.getParameter("price");
            tour.setPrice(new BigDecimal(priceParam != null ? priceParam.trim() : ""));
        } catch (Exception e) {
            setFirstParseError(request, "Giá tour không hợp lệ.");
        }
        try {
            String maxParam = request.getParameter("maxSlots");
            int maxSlots = Integer.parseInt(maxParam != null ? maxParam.trim() : "");
            tour.setMaxSlots(maxSlots);
            if (tour.getId() > 0) {
                String availParam = request.getParameter("availableSlots");
                if (availParam != null && !availParam.trim().isEmpty()) {
                    tour.setAvailableSlots(Integer.parseInt(availParam.trim()));
                } else {
                    tour.setAvailableSlots(maxSlots);
                }
            } else {
                tour.setAvailableSlots(maxSlots);
            }
        } catch (Exception e) {
            setFirstParseError(request, "Số chỗ không hợp lệ.");
        }
        try {
            String dateParam = request.getParameter("startDate");
            tour.setStartDate(Date.valueOf(dateParam != null ? dateParam.trim() : ""));
        } catch (Exception e) {
            setFirstParseError(request, "Ngày khởi hành không hợp lệ.");
        }
        return tour;
    }
}
