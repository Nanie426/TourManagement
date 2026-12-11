<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:if test="${empty toursLoaded}">
    <jsp:forward page="/admin/tours"/>
</c:if>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Tour - TourManagement</title>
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
        <h1>Quản lý danh sách Tour</h1>
        <a href="${pageContext.request.contextPath}/admin/tours?action=new" class="btn btn-success">+ Thêm Tour mới</a>
    </div>

    <c:if test="${not empty sessionScope.flashSuccess}">
        <div class="alert alert-success"><c:out value="${sessionScope.flashSuccess}"/></div>
        <c:remove var="flashSuccess" scope="session"/>
    </c:if>
    <c:if test="${not empty sessionScope.flashError}">
        <div class="alert alert-error"><c:out value="${sessionScope.flashError}"/></div>
        <c:remove var="flashError" scope="session"/>
    </c:if>

    <div class="card">
        <div class="table-wrapper">
            <table class="data-table">
                <thead>
                <tr>
                    <th>ID</th>
                    <th>Tên tour</th>
                    <th>Danh mục</th>
                    <th>Điểm đến</th>
                    <th>Ngày đi</th>
                    <th>Giá</th>
                    <th>Chỗ trống</th>
                    <th>Trạng thái</th>
                    <th>Thao tác</th>
                </tr>
                </thead>
                <tbody>
                <c:choose>
                    <c:when test="${empty tours}">
                        <tr>
                            <td colspan="9" style="text-align: center;">Chưa có tour nào.</td>
                        </tr>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="t" items="${tours}">
                            <tr>
                                <td>#${t.id}</td>
                                <td><strong><c:out value="${t.title}"/></strong></td>
                                <td><c:out value="${t.categoryName}"/></td>
                                <td><c:out value="${t.destination}"/></td>
                                <td><fmt:formatDate value="${t.startDate}" pattern="dd/MM/yyyy"/></td>
                                <td class="price-text"><fmt:formatNumber value="${t.price}" type="number" groupingUsed="true"/> đ</td>
                                <td>${t.availableSlots} / ${t.maxSlots}</td>
                                <td>
                                    <span class="badge ${t.status eq 'OPEN' ? 'badge-open' : 'badge-closed'}">
                                        ${t.status}
                                    </span>
                                </td>
                                <td>
                                    <div class="actions-inline">
                                        <a href="${pageContext.request.contextPath}/admin/tours?action=edit&id=${t.id}"
                                           class="btn btn-primary btn-sm">Sửa</a>
                                        <form action="${pageContext.request.contextPath}/admin/tours" method="post"
                                              onsubmit="return confirm('Xác nhận xóa tour #' + ${t.id} + '?');">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="id" value="${t.id}">
                                            <button type="submit" class="btn btn-danger btn-sm">Xóa</button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
                </tbody>
            </table>
        </div>
    </div>
</div>
</body>
</html>
