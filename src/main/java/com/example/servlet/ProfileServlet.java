package com.example.servlet;

import com.example.model.User;
import com.example.util.DatabaseUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 获取当前登录用户
        String username = (String) request.getSession().getAttribute("username");
        if (username == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        try (Connection conn = DatabaseUtil.getConnection()) {
            String sql = "SELECT username, email, phone, register_time, bio FROM users WHERE username = ?";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, username);
            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {
                User user = new User();
                user.setUsername(rs.getString("username"));
                String email = rs.getString("email");
                user.setEmail(email != null ? email : "未设置");
                user.setPhone(rs.getString("phone") != null ? rs.getString("phone") : "未设置");
                user.setRegisterTime(rs.getTimestamp("register_time"));
                user.setBio(rs.getString("bio") != null ? rs.getString("bio") : "这个人很懒，什么都没有写...");

                // 将用户信息存储到request中
                request.setAttribute("user", user);
            }

            // 转发到个人信息页面
            request.getRequestDispatcher("/profile.jsp").forward(request, response);

        } catch (SQLException e) {
            //noinspection CallToPrintStackTrace
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "获取用户信息失败");
        }
    }
} 