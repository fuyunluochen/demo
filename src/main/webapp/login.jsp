<%@ page contentType="text/html;charset=UTF-8" %>
<html>
<head>
    <title>登录</title>
    <link rel="stylesheet" type="text/css" href="static/css/common.css">
    <link rel="stylesheet" type="text/css" href="static/css/login.css">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <script src="static/js/login.js"></script>
</head>
<body>
    <div class="container">
        <div class="form-container">
            <h2>欢迎登录</h2>
            <%-- 显示错误消息 --%>
            <% if(request.getAttribute("error") != null) { %>
                <div class="error-message"><%= request.getAttribute("error") %></div>
            <% } %>
            <%-- 显示成功消息 --%>
            <% if(session.getAttribute("success") != null) { %>
                <div class="success-message"><%= session.getAttribute("success") %></div>
                <% session.removeAttribute("success"); %>
            <% } %>
            <form action="${pageContext.request.contextPath}/login" method="post">
                <div class="form-group">
                    <label for="username">用户名</label>
                    <input type="text" id="username" name="username" required placeholder="请输入用户名">
                </div>

                <div class="form-group">
                    <label for="password">密码</label>
                    <input type="password" id="password" name="password" required placeholder="请输入密码">
                </div>
                <input type="submit" value="登录" class="button login-button">
                <a href="${pageContext.request.contextPath}/register" class="link register-link">还没有账号？立即注册</a>
            </form>
        </div>
    </div>
</body>
</html>
