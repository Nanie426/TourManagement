<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:if test="${empty homeLoaded}">
    <jsp:forward page="/home"/>
</c:if>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Tour Du Lịch - Trang chủ</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>
<nav class="navbar">
    <a class="brand" href="${pageContext.request.contextPath}/home">TourManagement</a>
    <div class="nav-links">
        <a class="active" href="${pageContext.request.contextPath}/home">Danh sách Tour</a>
        <c:choose>
            <c:when test="${not empty sessionScope.user}">
                <a href="${pageContext.request.contextPath}/my-bookings">Lịch sử đặt tour</a>
                <c:if test="${sessionScope.user.role eq 'ADMIN'}">
                    <a href="${pageContext.request.contextPath}/admin/dashboard">Quản trị</a>
                </c:if>
                <span class="user-greeting">Xin chào, <c:out value="${sessionScope.user.fullName}"/></span>
                <a href="${pageContext.request.contextPath}/logout">Đăng xuất</a>
            </c:when>
            <c:otherwise>
                <a href="${pageContext.request.contextPath}/login">Đăng nhập</a>
                <a href="${pageContext.request.contextPath}/register">Đăng ký</a>
            </c:otherwise>
        </c:choose>
    </div>
</nav>

<div class="container">
    <div class="page-header">
        <h1>Khám phá các Tour Du lịch đang mở</h1>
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
        <form action="${pageContext.request.contextPath}/home" method="get" class="filter-bar">
            <div class="filter-group">
                <label for="keyword">Từ khóa / Điểm đến</label>
                <input type="text" id="keyword" name="keyword" class="form-control"
                       placeholder="Nhập tên tour, điểm đến hoặc nơi khởi hành..."
                       value="<c:out value='${keyword}'/>">
            </div>
            <div class="filter-group">
                <label for="categoryId">Danh mục tour</label>
                <select id="categoryId" name="categoryId" class="form-control">
                    <option value="">-- Tất cả danh mục --</option>
                    <c:forEach var="cat" items="${categories}">
                        <option value="${cat.id}" ${selectedCategoryId eq cat.id ? 'selected' : ''}>
                            <c:out value="${cat.name}"/>
                        </option>
                    </c:forEach>
                </select>
            </div>
            <div class="actions-inline">
                <button type="submit" class="btn btn-primary">Tìm kiếm</button>
                <a href="${pageContext.request.contextPath}/home" class="btn btn-secondary">Đặt lại</a>
            </div>
        </form>
    </div>

    <div class="card">
        <div class="table-wrapper">
            <table class="data-table">
                <thead>
                <tr>
                    <th>Hình ảnh</th>
                    <th>Tên tour</th>
                    <th>Danh mục</th>
                    <th>Điểm đến</th>
                    <th>Khởi hành</th>
                    <th>Thời lượng</th>
                    <th>Ngày đi</th>
                    <th>Giá tour</th>
                    <th>Chỗ trống</th>
                    <th>Thao tác</th>
                </tr>
                </thead>
                <tbody>
                <c:choose>
                    <c:when test="${empty tours}">
                        <tr>
                            <td colspan="10" style="text-align: center;">Không tìm thấy tour phù hợp.</td>
                        </tr>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="t" items="${tours}">
                            <tr>
                                <td>
                                    <c:set var="imgUrl" value="${not empty t.imageUrl ? t.imageUrl : 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e'}"/>
                                    <img class="tour-thumb" src="<c:out value='${imgUrl}'/>" alt="<c:out value='${t.title}'/>">
                                </td>
                                <td><strong><c:out value="${t.title}"/></strong></td>
                                <td><c:out value="${t.categoryName}"/></td>
                                <td><c:out value="${t.destination}"/></td>
                                <td><c:out value="${t.departureLocation}"/></td>
                                <td><c:out value="${t.duration}"/></td>
                                <td><fmt:formatDate value="${t.startDate}" pattern="dd/MM/yyyy"/></td>
                                <td class="price-text"><fmt:formatNumber value="${t.price}" type="number" groupingUsed="true"/> đ</td>
                                <td>${t.availableSlots} / ${t.maxSlots}</td>
                                <td>
                                    <a class="btn btn-primary btn-sm"
                                       href="${pageContext.request.contextPath}/tour-detail?id=${t.id}">Xem chi tiết</a>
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

<div class="footer">Hệ thống Quản lý Tour Du lịch</div>
</body>
</html>
