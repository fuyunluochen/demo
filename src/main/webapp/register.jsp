<%@ page contentType="text/html;charset=UTF-8" %>
<html>
<head>
    <title>注册</title>
    <link rel="stylesheet" type="text/css" href="static/css/common.css">
    <link rel="stylesheet" type="text/css" href="static/css/register.css">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <script src="static/js/register.js"></script>
</head>
<body>
    <div class="container">
        <div class="form-container">
            <h2>创建账号</h2>
            <%-- 显示错误消息 --%>
            <% if(request.getAttribute("error") != null) { %>
                <div class="error-message"><%= request.getAttribute("error") %></div>
            <% } %>
            <form action="${pageContext.request.contextPath}/register" method="post">
                <div class="form-group">
                    <label for="username">用户名</label>
                    <input type="text" id="username" name="username" required placeholder="请输入用户名">
                </div>
                <div class="form-group">
                    <label for="password">密码</label>
                    <input type="password" id="password" name="password" required placeholder="请输入密码">
                </div>
                <div class="form-group confirm-password">
                    <label for="confirmPassword">确认密码</label>
                    <input type="password" id="confirmPassword" name="confirmPassword" required placeholder="请再次输入密码">
                </div>
                <input type="submit" value="注册" class="button register-button">
                <a href="${pageContext.request.contextPath}/login" class="link login-link">已有账号？返回登录</a>
            </form>
        </div>
    </div>
</body>
</html>
