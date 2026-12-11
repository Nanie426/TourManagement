<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:if test="${empty bookingsLoaded}">
    <jsp:forward page="/admin/bookings"/>
</c:if>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Đơn đặt tour - TourManagement</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>
<nav class="navbar">
    <a class="brand" href="${pageContext.request.contextPath}/admin/dashboard">TourManagement Admin</a>
    <div class="nav-links">
        <a href="${pageContext.request.contextPath}/admin/dashboard">Thống kê</a>
        <a href="${pageContext.request.contextPath}/admin/tours">Quản lý Tour</a>
        <a class="active" href="${pageContext.request.contextPath}/admin/bookings">Quản lý Đơn đặt</a>
        <a href="${pageContext.request.contextPath}/admin/users">Tài khoản</a>
        <a href="${pageContext.request.contextPath}/home">Trang khách</a>
        <span class="user-greeting"><c:out value="${sessionScope.user.fullName}"/></span>
        <a href="${pageContext.request.contextPath}/logout">Đăng xuất</a>
    </div>
</nav>

<div class="container">
    <div class="page-header">
        <h1>Quản lý Đơn đặt tour</h1>
        <div>
            <strong>Tổng đơn:</strong> ${totalBookings} |
            <strong>Tổng doanh thu:</strong>
            <span class="price-text"><fmt:formatNumber value="${totalRevenue}" type="number" groupingUsed="true"/> đ</span>
        </div>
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
        <form action="${pageContext.request.contextPath}/admin/bookings" method="get" class="filter-bar">
            <div class="filter-group" style="max-width: 280px;">
                <label for="status">Lọc theo trạng thái</label>
                <select id="status" name="status" class="form-control">
                    <option value="">-- Tất cả trạng thái --</option>
                    <option value="PENDING" ${selectedStatus eq 'PENDING' ? 'selected' : ''}>PENDING (Chờ duyệt)</option>
                    <option value="CONFIRMED" ${selectedStatus eq 'CONFIRMED' ? 'selected' : ''}>CONFIRMED (Đã xác nhận)</option>
                    <option value="COMPLETED" ${selectedStatus eq 'COMPLETED' ? 'selected' : ''}>COMPLETED (Hoàn thành)</option>
                    <option value="CANCELLED" ${selectedStatus eq 'CANCELLED' ? 'selected' : ''}>CANCELLED (Đã hủy)</option>
                </select>
            </div>
            <button type="submit" class="btn btn-primary">Lọc</button>
        </form>
    </div>

    <div class="card">
        <div class="table-wrapper">
            <table class="data-table">
                <thead>
                <tr>
                    <th>Mã</th>
                    <th>Khách hàng</th>
                    <th>Liên hệ</th>
                    <th>Tên tour</th>
                    <th>Ngày đặt</th>
                    <th>Số khách</th>
                    <th>Tổng tiền</th>
                    <th>Ghi chú</th>
                    <th>Trạng thái</th>
                    <th>Xử lý</th>
                </tr>
                </thead>
                <tbody>
                <c:choose>
                    <c:when test="${empty bookings}">
                        <tr>
                            <td colspan="10" style="text-align: center;">Không có đơn đặt tour nào.</td>
                        </tr>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="b" items="${bookings}">
                            <tr>
                                <td>#${b.id}</td>
                                <td><c:out value="${b.userFullName}"/></td>
                                <td>
                                    <div><c:out value="${b.userEmail}"/></div>
                                    <div class="muted"><c:out value="${b.userPhone}"/></div>
                                </td>
                                <td><c:out value="${b.tourTitle}"/></td>
                                <td><fmt:formatDate value="${b.bookingDate}" pattern="dd/MM/yyyy HH:mm"/></td>
                                <td>${b.numPeople}</td>
                                <td class="price-text"><fmt:formatNumber value="${b.totalPrice}" type="number" groupingUsed="true"/> đ</td>
                                <td><c:out value="${b.note}"/></td>
                                <td><span class="badge badge-${fn:toLowerCase(b.status)}">${b.status}</span></td>
                                <td>
                                    <div class="actions-inline">
                                        <c:if test="${b.status eq 'PENDING'}">
                                            <form action="${pageContext.request.contextPath}/admin/bookings" method="post">
                                                <input type="hidden" name="bookingId" value="${b.id}">
                                                <input type="hidden" name="status" value="CONFIRMED">
                                                <input type="hidden" name="currentFilter" value="${selectedStatus}">
                                                <button type="submit" class="btn btn-success btn-sm">Duyệt</button>
                                            </form>
                                            <form action="${pageContext.request.contextPath}/admin/bookings" method="post"
                                                  onsubmit="return confirm('Hủy đơn #' + ${b.id} + ' và hoàn lại chỗ trống?');">
                                                <input type="hidden" name="bookingId" value="${b.id}">
                                                <input type="hidden" name="status" value="CANCELLED">
                                                <input type="hidden" name="currentFilter" value="${selectedStatus}">
                                                <button type="submit" class="btn btn-danger btn-sm">Hủy</button>
                                            </form>
                                        </c:if>
                                        <c:if test="${b.status eq 'CONFIRMED'}">
                                            <form action="${pageContext.request.contextPath}/admin/bookings" method="post">
                                                <input type="hidden" name="bookingId" value="${b.id}">
                                                <input type="hidden" name="status" value="COMPLETED">
                                                <input type="hidden" name="currentFilter" value="${selectedStatus}">
                                                <button type="submit" class="btn btn-primary btn-sm">Hoàn thành</button>
                                            </form>
                                            <form action="${pageContext.request.contextPath}/admin/bookings" method="post"
                                                  onsubmit="return confirm('Hủy đơn #' + ${b.id} + ' và hoàn lại chỗ trống?');">
                                                <input type="hidden" name="bookingId" value="${b.id}">
                                                <input type="hidden" name="status" value="CANCELLED">
                                                <input type="hidden" name="currentFilter" value="${selectedStatus}">
                                                <button type="submit" class="btn btn-danger btn-sm">Hủy</button>
                                            </form>
                                        </c:if>
                                        <c:if test="${b.status eq 'COMPLETED' or b.status eq 'CANCELLED'}">
                                            <span class="muted">--</span>
                                        </c:if>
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
