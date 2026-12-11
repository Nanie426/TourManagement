<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:if test="${empty dashboardLoaded}">
    <jsp:forward page="/admin/dashboard"/>
</c:if>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Bảng điều khiển quản trị - TourManagement</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>
<nav class="navbar">
    <a class="brand" href="${pageContext.request.contextPath}/admin/dashboard">TourManagement Admin</a>
    <div class="nav-links">
        <a class="active" href="${pageContext.request.contextPath}/admin/dashboard">Thống kê</a>
        <a href="${pageContext.request.contextPath}/admin/tours">Quản lý Tour</a>
        <a href="${pageContext.request.contextPath}/admin/bookings">Quản lý Đơn đặt</a>
        <a href="${pageContext.request.contextPath}/admin/users">Tài khoản</a>
        <a href="${pageContext.request.contextPath}/home">Trang khách</a>
        <span class="user-greeting"><c:out value="${sessionScope.user.fullName}"/></span>
        <a href="${pageContext.request.contextPath}/logout">Đăng xuất</a>
    </div>
</nav>

<div class="container">
    <div class="page-header">
        <h1>Bảng điều khiển thống kê</h1>
    </div>

    <div class="stats-grid">
        <div class="stat-card green">
            <div class="stat-label">Tổng doanh thu (Đã duyệt / Hoàn thành)</div>
            <div class="stat-value"><fmt:formatNumber value="${totalRevenue}" type="number" groupingUsed="true"/> đ</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Tổng số đơn đặt tour</div>
            <div class="stat-value">${totalBookings}</div>
        </div>
        <div class="stat-card amber">
            <div class="stat-label">Đơn chờ duyệt (PENDING)</div>
            <div class="stat-value">${pendingBookings}</div>
        </div>
        <div class="stat-card slate">
            <div class="stat-label">Tour đang mở / Tổng tour</div>
            <div class="stat-value">${openTours} / ${totalTours}</div>
        </div>
    </div>

    <div class="card">
        <h3 style="margin-top: 0;">Thống kê đơn đặt theo trạng thái</h3>
        <div class="table-wrapper">
            <table class="data-table">
                <thead>
                <tr>
                    <th>Chờ duyệt (PENDING)</th>
                    <th>Đã xác nhận (CONFIRMED)</th>
                    <th>Hoàn thành (COMPLETED)</th>
                    <th>Đã hủy (CANCELLED)</th>
                    <th>Tổng người dùng</th>
                </tr>
                </thead>
                <tbody>
                <tr>
                    <td><span class="badge badge-pending">${pendingBookings}</span></td>
                    <td><span class="badge badge-confirmed">${confirmedBookings}</span></td>
                    <td><span class="badge badge-completed">${completedBookings}</span></td>
                    <td><span class="badge badge-cancelled">${cancelledBookings}</span></td>
                    <td><strong>${totalUsers}</strong></td>
                </tr>
                </tbody>
            </table>
        </div>
    </div>

    <div class="card">
        <div class="page-header" style="margin-bottom: 12px;">
            <h3 style="margin: 0;">Đơn đặt tour gần đây</h3>
            <a href="${pageContext.request.contextPath}/admin/bookings" class="btn btn-primary btn-sm">Xem tất cả đơn</a>
        </div>
        <div class="table-wrapper">
            <table class="data-table">
                <thead>
                <tr>
                    <th>Mã đơn</th>
                    <th>Khách hàng</th>
                    <th>Tour</th>
                    <th>Ngày đặt</th>
                    <th>Số khách</th>
                    <th>Tổng tiền</th>
                    <th>Trạng thái</th>
                </tr>
                </thead>
                <tbody>
                <c:choose>
                    <c:when test="${empty recentBookings}">
                        <tr>
                            <td colspan="7" style="text-align: center;">Chưa có đơn đặt tour nào.</td>
                        </tr>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="b" items="${recentBookings}">
                            <tr>
                                <td>#${b.id}</td>
                                <td><c:out value="${b.userFullName}"/></td>
                                <td><c:out value="${b.tourTitle}"/></td>
                                <td><fmt:formatDate value="${b.bookingDate}" pattern="dd/MM/yyyy HH:mm"/></td>
                                <td>${b.numPeople}</td>
                                <td class="price-text"><fmt:formatNumber value="${b.totalPrice}" type="number" groupingUsed="true"/> đ</td>
                                <td><span class="badge badge-${fn:toLowerCase(b.status)}">${b.status}</span></td>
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
