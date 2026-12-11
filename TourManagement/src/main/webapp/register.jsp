<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đăng ký tài khoản - TourManagement</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>
<nav class="navbar">
    <a class="brand" href="${pageContext.request.contextPath}/home">TourManagement</a>
    <div class="nav-links">
        <a href="${pageContext.request.contextPath}/home">Danh sách Tour</a>
        <a href="${pageContext.request.contextPath}/login">Đăng nhập</a>
        <a class="active" href="${pageContext.request.contextPath}/register">Đăng ký</a>
    </div>
</nav>

<div class="container">
    <div class="card form-box">
        <h2 style="margin-top: 0;">Đăng ký tài khoản khách hàng</h2>

        <c:if test="${not empty error}">
            <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/register" method="post">
            <div class="form-group">
                <label for="username">Tên đăng nhập</label>
                <input type="text" id="username" name="username" class="form-control"
                       value="<c:out value='${username}'/>" minlength="3" maxlength="50" required>
            </div>
            <div class="form-group">
                <label for="fullName">Họ và tên</label>
                <input type="text" id="fullName" name="fullName" class="form-control"
                       value="<c:out value='${fullName}'/>" maxlength="100" required>
            </div>
            <div class="form-group">
                <label for="email">Email</label>
                <input type="email" id="email" name="email" class="form-control"
                       value="<c:out value='${email}'/>" maxlength="100" required>
            </div>
            <div class="form-group">
                <label for="phone">Số điện thoại</label>
                <input type="text" id="phone" name="phone" class="form-control"
                       value="<c:out value='${phone}'/>" maxlength="15">
            </div>
            <div class="form-group">
                <label for="password">Mật khẩu</label>
                <input type="password" id="password" name="password" class="form-control" minlength="6" required>
            </div>
            <div class="form-group">
                <label for="confirmPassword">Nhập lại mật khẩu</label>
                <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" minlength="6" required>
            </div>
            <button type="submit" class="btn btn-primary" style="width: 100%;">Đăng ký</button>
        </form>

        <p style="margin-top: 14px; text-align: center;">
            Đã có tài khoản? <a href="${pageContext.request.contextPath}/login">Đăng nhập</a>
        </p>
    </div>
</div>
</body>
</html>
