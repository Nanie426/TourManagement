<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:if test="${empty usersLoaded}">
    <jsp:forward page="/admin/users"/>
</c:if>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Tài khoản - TourManagement</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>
<nav class="navbar">
    <a class="brand" href="${pageContext.request.contextPath}/admin/dashboard">TourManagement Admin</a>
    <div class="nav-links">
        <a href="${pageContext.request.contextPath}/admin/dashboard">Thống kê</a>
        <a href="${pageContext.request.contextPath}/admin/tours">Quản lý Tour</a>
        <a href="${pageContext.request.contextPath}/admin/bookings">Quản lý Đơn đặt</a>
        <a class="active" href="${pageContext.request.contextPath}/admin/users">Tài khoản</a>
        <a href="${pageContext.request.contextPath}/home">Trang khách</a>
        <span class="user-greeting"><c:out value="${sessionScope.user.fullName}"/></span>
        <a href="${pageContext.request.contextPath}/logout">Đăng xuất</a>
    </div>
</nav>

<div class="container">
    <div class="page-header">
        <h1>Quản lý Tài khoản người dùng</h1>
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
                    <th>Tên đăng nhập</th>
                    <th>Họ và tên</th>
                    <th>Email</th>
                    <th>Số điện thoại</th>
                    <th>Vai trò</th>
                    <th>Ngày tạo</th>
                    <th>Phân quyền</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="u" items="${users}">
                    <tr>
                        <td>#${u.id}</td>
                        <td><c:out value="${u.username}"/></td>
                        <td><c:out value="${u.fullName}"/></td>
                        <td><c:out value="${u.email}"/></td>
                        <td><c:out value="${u.phone}"/></td>
                        <td>
                            <span class="badge ${u.role eq 'ADMIN' ? 'badge-admin' : 'badge-customer'}">${u.role}</span>
                        </td>
                        <td><fmt:formatDate value="${u.createdAt}" pattern="dd/MM/yyyy HH:mm"/></td>
                        <td>
                            <c:choose>
                                <c:when test="${u.id eq sessionScope.user.id}">
                                    <span class="muted">Tài khoản hiện tại</span>
                                </c:when>
                                <c:otherwise>
                                    <form action="${pageContext.request.contextPath}/admin/users" method="post" class="actions-inline">
                                        <input type="hidden" name="userId" value="${u.id}">
                                        <select name="role" class="form-control" style="width: auto; padding: 4px 8px;">
                                            <option value="CUSTOMER" ${u.role eq 'CUSTOMER' ? 'selected' : ''}>CUSTOMER</option>
                                            <option value="ADMIN" ${u.role eq 'ADMIN' ? 'selected' : ''}>ADMIN</option>
                                        </select>
                                        <button type="submit" class="btn btn-primary btn-sm">Cập nhật</button>
                                    </form>
                                </c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</div>
</body>
</html>
