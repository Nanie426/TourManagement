package controller;

import model.bean.Category;
import model.bean.Tour;
import model.bo.TourBO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet({"/home", ""})
public class HomeServlet extends HttpServlet {

    private final TourBO tourBO = new TourBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword = request.getParameter("keyword");
        String categoryIdParam = request.getParameter("categoryId");
        Integer categoryId = null;

        if (categoryIdParam != null && !categoryIdParam.trim().isEmpty()) {
            try {
                categoryId = Integer.parseInt(categoryIdParam.trim());
            } catch (NumberFormatException ignored) {
            }
        }

        List<Category> categories = tourBO.getAllCategories();
        List<Tour> tours = tourBO.searchTours(keyword, categoryId, "OPEN");

        request.setAttribute("categories", categories);
        request.setAttribute("tours", tours);
        request.setAttribute("keyword", keyword != null ? keyword : "");
        request.setAttribute("selectedCategoryId", categoryId);
        request.setAttribute("homeLoaded", Boolean.TRUE);
        request.getRequestDispatcher("/index.jsp").forward(request, response);
    }
}
