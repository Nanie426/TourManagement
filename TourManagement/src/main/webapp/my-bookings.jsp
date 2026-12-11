<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:if test="${empty bookingsLoaded}">
    <jsp:forward page="/my-bookings"/>
</c:if>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Lịch sử đặt tour - TourManagement</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>
<nav class="navbar">
    <a class="brand" href="${pageContext.request.contextPath}/home">TourManagement</a>
    <div class="nav-links">
        <a href="${pageContext.request.contextPath}/home">Danh sách Tour</a>
        <a class="active" href="${pageContext.request.contextPath}/my-bookings">Lịch sử đặt tour</a>
        <c:if test="${sessionScope.user.role eq 'ADMIN'}">
            <a href="${pageContext.request.contextPath}/admin/dashboard">Quản trị</a>
        </c:if>
        <span class="user-greeting">Xin chào, <c:out value="${sessionScope.user.fullName}"/></span>
        <a href="${pageContext.request.contextPath}/logout">Đăng xuất</a>
    </div>
</nav>

<div class="container">
    <div class="page-header">
        <h1>Lịch sử đặt tour của tôi</h1>
        <a href="${pageContext.request.contextPath}/home" class="btn btn-primary">Đặt thêm tour</a>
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
                    <th>Mã đơn</th>
                    <th>Tên tour</th>
                    <th>Điểm đến</th>
                    <th>Ngày khởi hành</th>
                    <th>Ngày đặt</th>
                    <th>Số khách</th>
                    <th>Tổng tiền</th>
                    <th>Ghi chú</th>
                    <th>Trạng thái</th>
                    <th>Thao tác</th>
                </tr>
                </thead>
                <tbody>
                <c:choose>
                    <c:when test="${empty bookings}">
                        <tr>
                            <td colspan="10" style="text-align: center;">Bạn chưa có đơn đặt tour nào.</td>
                        </tr>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="b" items="${bookings}">
                            <tr>
                                <td>#${b.id}</td>
                                <td>
                                    <a href="${pageContext.request.contextPath}/tour-detail?id=${b.tourId}">
                                        <c:out value="${b.tourTitle}"/>
                                    </a>
                                </td>
                                <td><c:out value="${b.tourDestination}"/></td>
                                <td><fmt:formatDate value="${b.tourStartDate}" pattern="dd/MM/yyyy"/></td>
                                <td><fmt:formatDate value="${b.bookingDate}" pattern="dd/MM/yyyy HH:mm"/></td>
                                <td>${b.numPeople}</td>
                                <td class="price-text"><fmt:formatNumber value="${b.totalPrice}" type="number" groupingUsed="true"/> đ</td>
                                <td><c:out value="${b.note}"/></td>
                                <td>
                                    <span class="badge badge-${fn:toLowerCase(b.status)}">${b.status}</span>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${b.status eq 'PENDING'}">
                                            <form action="${pageContext.request.contextPath}/booking" method="post"
                                                  onsubmit="return confirm('Bạn có chắc muốn hủy đơn #' + ${b.id} + '?');">
                                                <input type="hidden" name="action" value="cancel">
                                                <input type="hidden" name="bookingId" value="${b.id}">
                                                <button type="submit" class="btn btn-danger btn-sm">Hủy đơn</button>
                                            </form>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="muted">--</span>
                                        </c:otherwise>
                                    </c:choose>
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
