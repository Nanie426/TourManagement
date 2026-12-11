<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:if test="${empty tour}">
    <c:redirect url="/home"/>
</c:if>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title><c:out value="${tour.title}"/> - Chi tiết Tour</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>
<nav class="navbar">
    <a class="brand" href="${pageContext.request.contextPath}/home">TourManagement</a>
    <div class="nav-links">
        <a href="${pageContext.request.contextPath}/home">Danh sách Tour</a>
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
        <h1><c:out value="${tour.title}"/></h1>
        <a href="${pageContext.request.contextPath}/home" class="btn btn-secondary">Quay lại danh sách</a>
    </div>

    <c:if test="${not empty sessionScope.flashSuccess}">
        <div class="alert alert-success"><c:out value="${sessionScope.flashSuccess}"/></div>
        <c:remove var="flashSuccess" scope="session"/>
    </c:if>
    <c:if test="${not empty sessionScope.flashError}">
        <div class="alert alert-error"><c:out value="${sessionScope.flashError}"/></div>
        <c:remove var="flashError" scope="session"/>
    </c:if>

    <div class="detail-grid">
        <div>
            <div class="card">
                <c:set var="bannerUrl" value="${not empty tour.imageUrl ? tour.imageUrl : 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e'}"/>
                <img class="tour-banner" src="<c:out value='${bannerUrl}'/>" alt="<c:out value='${tour.title}'/>">
                <div style="margin-top: 16px;">
                    <table class="data-table">
                        <tbody>
                        <tr>
                            <th style="width: 180px;">Danh mục</th>
                            <td><c:out value="${tour.categoryName}"/></td>
                        </tr>
                        <tr>
                            <th>Điểm đến</th>
                            <td><c:out value="${tour.destination}"/></td>
                        </tr>
                        <tr>
                            <th>Điểm khởi hành</th>
                            <td><c:out value="${tour.departureLocation}"/></td>
                        </tr>
                        <tr>
                            <th>Thời lượng</th>
                            <td><c:out value="${tour.duration}"/></td>
                        </tr>
                        <tr>
                            <th>Ngày khởi hành</th>
                            <td><fmt:formatDate value="${tour.startDate}" pattern="dd/MM/yyyy"/></td>
                        </tr>
                        <tr>
                            <th>Giá tour / khách</th>
                            <td class="price-text"><fmt:formatNumber value="${tour.price}" type="number" groupingUsed="true"/> đ</td>
                        </tr>
                        <tr>
                            <th>Số chỗ còn trống</th>
                            <td><strong>${tour.availableSlots}</strong> / ${tour.maxSlots} chỗ</td>
                        </tr>
                        <tr>
                            <th>Trạng thái</th>
                            <td>
                                <span class="badge ${tour.status eq 'OPEN' ? 'badge-open' : 'badge-closed'}">
                                    ${tour.status}
                                </span>
                            </td>
                        </tr>
                        </tbody>
                    </table>
                </div>
                <div style="margin-top: 16px;">
                    <h3>Mô tả lịch trình</h3>
                    <p><c:out value="${tour.description}"/></p>
                </div>
            </div>

            <div class="card">
                <h3>Đánh giá từ khách hàng
                    <c:if test="${avgRating > 0}">
                        (<fmt:formatNumber value="${avgRating}" maxFractionDigits="1"/> / 5 sao)
                    </c:if>
                </h3>

                <c:if test="${canReview}">
                    <form action="${pageContext.request.contextPath}/tour-detail" method="post" style="margin-bottom: 18px;">
                        <input type="hidden" name="tourId" value="${tour.id}">
                        <div class="form-group">
                            <label for="rating">Số sao đánh giá</label>
                            <select id="rating" name="rating" class="form-control">
                                <option value="5">5 sao - Rất hài lòng</option>
                                <option value="4">4 sao - Hài lòng</option>
                                <option value="3">3 sao - Bình thường</option>
                                <option value="2">2 sao - Chưa hài lòng</option>
                                <option value="1">1 sao - Rất tệ</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="comment">Nhận xét của bạn</label>
                            <textarea id="comment" name="comment" class="form-control" placeholder="Chia sẻ trải nghiệm chuyến đi..."></textarea>
                        </div>
                        <button type="submit" class="btn btn-primary">Gửi đánh giá</button>
                    </form>
                </c:if>

                <c:choose>
                    <c:when test="${empty reviews}">
                        <p class="muted">Chưa có đánh giá nào cho tour này.</p>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="r" items="${reviews}">
                            <div class="review-item">
                                <div>
                                    <strong><c:out value="${r.userFullName}"/></strong>
                                    - <span class="badge badge-confirmed">${r.rating} / 5 sao</span>
                                    <span class="muted" style="margin-left: 8px;">
                                        <fmt:formatDate value="${r.createdAt}" pattern="dd/MM/yyyy HH:mm"/>
                                    </span>
                                </div>
                                <p style="margin: 6px 0 0;"><c:out value="${r.comment}"/></p>
                            </div>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <div class="card">
            <h3>Đặt tour ngay</h3>
            <p class="price-text" style="font-size: 20px; margin: 8px 0 14px;">
                <fmt:formatNumber value="${tour.price}" type="number" groupingUsed="true"/> đ / khách
            </p>
            <c:choose>
                <c:when test="${tour.status ne 'OPEN' or tour.availableSlots le 0}">
                    <div class="alert alert-error">Tour hiện không còn chỗ trống hoặc đã đóng đặt chỗ.</div>
                </c:when>
                <c:when test="${empty sessionScope.user}">
                    <p>Vui lòng đăng nhập để đặt tour này.</p>
                    <a href="${pageContext.request.contextPath}/login" class="btn btn-primary" style="width: 100%;">Đăng nhập để đặt tour</a>
                </c:when>
                <c:otherwise>
                    <form action="${pageContext.request.contextPath}/booking" method="post">
                        <input type="hidden" name="action" value="create">
                        <input type="hidden" name="tourId" value="${tour.id}">
                        <div class="form-group">
                            <label for="numPeople">Số lượng khách (tối đa ${tour.availableSlots})</label>
                            <input type="number" id="numPeople" name="numPeople" class="form-control"
                                   min="1" max="${tour.availableSlots}" value="1" required>
                        </div>
                        <div class="form-group">
                            <label for="note">Ghi chú</label>
                            <textarea id="note" name="note" class="form-control"
                                      placeholder="Yêu cầu đặc biệt về ăn uống, đón khách..."></textarea>
                        </div>
                        <button type="submit" class="btn btn-success" style="width: 100%;">Xác nhận đặt tour</button>
                    </form>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<div class="footer">Hệ thống Quản lý Tour Du lịch</div>
</body>
</html>
