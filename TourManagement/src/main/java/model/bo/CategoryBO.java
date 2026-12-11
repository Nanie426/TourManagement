package model.bo;

import model.bean.Category;
import model.dao.CategoryDAO;

import java.util.List;

public class CategoryBO {

    private final CategoryDAO categoryDAO = new CategoryDAO();

    public List<Category> getAllCategories() {
        return categoryDAO.findAll();
    }

    public Category getCategoryById(int id) {
        return categoryDAO.findById(id);
    }

    public String saveCategory(Category category) {
        if (category.getName() == null || category.getName().trim().isEmpty()) {
            return "Tên danh mục không được để trống.";
        }
        category.setName(category.getName().trim());
        if (category.getId() > 0) {
            return categoryDAO.update(category) ? null : "Cập nhật danh mục thất bại.";
        }
        return categoryDAO.insert(category) ? null : "Thêm danh mục thất bại.";
    }

    public boolean deleteCategory(int id) {
        return categoryDAO.delete(id);
    }
}
