<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>${tour.id > 0 ? 'Chỉnh sửa Tour' : 'Thêm Tour mới'} - TourManagement</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>
<nav class="navbar">
    <a class="brand" href="${pageContext.request.contextPath}/admin/dashboard">TourManagement Admin</a>
    <div class="nav-links">
        <a href="${pageContext.request.contextPath}/admin/dashboard">Thống kê</a>
        <a class="active" href="${pageContext.request.contextPath}/admin/tours">Quản lý Tour</a>
        <a href="${pageContext.request.contextPath}/admin/bookings">Quản lý Đơn đặt</a>
        <a href="${pageContext.request.contextPath}/admin/users">Tài khoản</a>
        <a href="${pageContext.request.contextPath}/home">Trang khách</a>
        <span class="user-greeting"><c:out value="${sessionScope.user.fullName}"/></span>
        <a href="${pageContext.request.contextPath}/logout">Đăng xuất</a>
    </div>
</nav>

<div class="container">
    <div class="page-header">
        <h1>${tour.id > 0 ? 'Chỉnh sửa thông tin Tour' : 'Thêm Tour du lịch mới'}</h1>
        <a href="${pageContext.request.contextPath}/admin/tours" class="btn btn-secondary">Quay lại</a>
    </div>

    <div class="card">
        <c:if test="${not empty error}">
            <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/admin/tours" method="post">
            <input type="hidden" name="action" value="save">
            <c:if test="${tour.id > 0}">
                <input type="hidden" name="id" value="${tour.id}">
            </c:if>

            <div class="form-grid">
                <div class="form-group">
                    <label for="title">Tên tour</label>
                    <input type="text" id="title" name="title" class="form-control"
                           value="<c:out value='${tour.title}'/>" maxlength="200" required>
                </div>

                <div class="form-group">
                    <label for="categoryId">Danh mục</label>
                    <select id="categoryId" name="categoryId" class="form-control" required>
                        <c:forEach var="cat" items="${categories}">
                            <option value="${cat.id}" ${tour.categoryId eq cat.id ? 'selected' : ''}>
                                <c:out value="${cat.name}"/>
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <div class="form-group">
                    <label for="destination">Điểm đến</label>
                    <input type="text" id="destination" name="destination" class="form-control"
                           value="<c:out value='${tour.destination}'/>" maxlength="150" required>
                </div>

                <div class="form-group">
                    <label for="departureLocation">Điểm khởi hành</label>
                    <input type="text" id="departureLocation" name="departureLocation" class="form-control"
                           value="<c:out value='${tour.departureLocation}'/>" maxlength="150" required>
                </div>

                <div class="form-group">
                    <label for="duration">Thời lượng</label>
                    <input type="text" id="duration" name="duration" class="form-control"
                           placeholder="Ví dụ: 3 ngày 2 đêm"
                           value="<c:out value='${tour.duration}'/>" maxlength="50" required>
                </div>

                <div class="form-group">
                    <label for="startDate">Ngày khởi hành</label>
                    <input type="date" id="startDate" name="startDate" class="form-control"
                           value="${tour.startDate}" required>
                </div>

                <div class="form-group">
                    <label for="price">Giá tour (VNĐ)</label>
                    <input type="number" id="price" name="price" class="form-control"
                           step="0.01" min="1" value="${tour.price}" required>
                </div>

                <div class="form-group">
                    <label for="status">Trạng thái</label>
                    <select id="status" name="status" class="form-control">
                        <option value="OPEN" ${tour.status eq 'OPEN' ? 'selected' : ''}>OPEN</option>
                        <option value="CLOSED" ${tour.status eq 'CLOSED' ? 'selected' : ''}>CLOSED</option>
                    </select>
                </div>

                <div class="form-group">
                    <label for="maxSlots">Số chỗ tối đa</label>
                    <input type="number" id="maxSlots" name="maxSlots" class="form-control"
                           min="1" value="${tour.maxSlots > 0 ? tour.maxSlots : 20}" required>
                </div>

                <c:if test="${tour.id > 0}">
                    <div class="form-group">
                        <label for="availableSlots">Số chỗ còn trống</label>
                        <input type="number" id="availableSlots" name="availableSlots" class="form-control"
                               min="0" value="${tour.availableSlots}" required>
                    </div>
                </c:if>
            </div>

            <div class="form-group">
                <label for="imageUrl">Đường dẫn hình ảnh (URL)</label>
                <input type="text" id="imageUrl" name="imageUrl" class="form-control"
                       maxlength="500" value="<c:out value='${tour.imageUrl}'/>">
            </div>

            <div class="form-group">
                <label for="description">Mô tả chi tiết</label>
                <textarea id="description" name="description" class="form-control"><c:out value="${tour.description}"/></textarea>
            </div>

            <div class="actions-inline">
                <button type="submit" class="btn btn-primary">Lưu thông tin</button>
                <a href="${pageContext.request.contextPath}/admin/tours" class="btn btn-secondary">Hủy</a>
            </div>
        </form>
    </div>
</div>
</body>
</html>
