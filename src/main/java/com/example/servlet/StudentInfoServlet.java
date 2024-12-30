package com.example.servlet;

import com.example.util.DatabaseUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/studentInfo")
public class StudentInfoServlet extends HttpServlet {
    private static final int PAGE_SIZE = 10;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 获取搜索参数
        String studentId = request.getParameter("studentId");
        String name = request.getParameter("name");
        String className = request.getParameter("className");
        int page = 1;
        try {
            page = Integer.parseInt(request.getParameter("page"));
        } catch (NumberFormatException e) {
            // 使用默认值1
        }

        try (Connection conn = DatabaseUtil.getConnection()) {
            // 构建查询条件
            StringBuilder whereClause = new StringBuilder();
            List<Object> params = new ArrayList<>();
            
            if (studentId != null && !studentId.trim().isEmpty()) {
                whereClause.append(" AND s.student_id LIKE ?");
                params.add("%" + studentId.trim() + "%");
            }
            if (name != null && !name.trim().isEmpty()) {
                whereClause.append(" AND s.name LIKE ?");
                params.add("%" + name.trim() + "%");
            }
            if (className != null && !className.trim().isEmpty()) {
                whereClause.append(" AND c.class_name LIKE ?");
                params.add("%" + className.trim() + "%");
            }

            // 计算总记录数
            String countSql = "SELECT COUNT(*) FROM students s " +
                            "JOIN classes c ON s.class_id = c.id " +
                            "JOIN dormitory_beds b ON s.bed_id = b.id " +
                            "JOIN dormitory_rooms r ON b.room_id = r.id " +
                            "JOIN dormitory_buildings db ON r.building_id = db.id" +
                            " WHERE 1=1" + whereClause;
            
            PreparedStatement countStmt = conn.prepareStatement(countSql);
            for (int i = 0; i < params.size(); i++) {
                countStmt.setObject(i + 1, params.get(i));
            }
            
            ResultSet countRs = countStmt.executeQuery();
            countRs.next();
            int totalRecords = countRs.getInt(1);
            int totalPages = (int) Math.ceil((double) totalRecords / PAGE_SIZE);

            // 查询学生数据
            String sql = "SELECT s.id, s.student_id, s.name, s.gender, s.phone, " +
                        "c.class_name, db.building_name, r.floor, r.room_number, b.bed_number " +
                        "FROM students s " +
                        "JOIN classes c ON s.class_id = c.id " +
                        "JOIN dormitory_beds b ON s.bed_id = b.id " +
                        "JOIN dormitory_rooms r ON b.room_id = r.id " +
                        "JOIN dormitory_buildings db ON r.building_id = db.id" +
                        " WHERE 1=1" + whereClause +
                        " ORDER BY s.student_id" +
                        " LIMIT ? OFFSET ?";
            
            PreparedStatement stmt = conn.prepareStatement(sql);
            int paramIndex = 1;
            for (Object param : params) {
                stmt.setObject(paramIndex++, param);
            }
            stmt.setInt(paramIndex++, PAGE_SIZE);
            stmt.setInt(paramIndex, (page - 1) * PAGE_SIZE);

            ResultSet rs = stmt.executeQuery();
            List<Map<String, Object>> students = new ArrayList<>();

            while (rs.next()) {
                Map<String, Object> student = new HashMap<>();
                student.put("id", rs.getInt("id"));
                student.put("studentId", rs.getString("student_id"));
                student.put("name", rs.getString("name"));
                student.put("gender", rs.getString("gender"));
                student.put("className", rs.getString("class_name"));
                student.put("dormitoryInfo", String.format("%s %d层%d房",
                    rs.getString("building_name"),
                    rs.getInt("floor"),
                    rs.getInt("room_number")));
                student.put("bedNumber", rs.getInt("bed_number"));
                student.put("phone", rs.getString("phone"));
                students.add(student);
            }

            // 设置请求属性
            request.setAttribute("students", students);
            request.setAttribute("currentPage", page);
            request.setAttribute("totalPages", totalPages);
            request.setAttribute("studentId", studentId);
            request.setAttribute("name", name);
            request.setAttribute("className", className);

            // 转发到JSP页面
            request.getRequestDispatcher("/studentInfo.jsp").forward(request, response);

        } catch (SQLException e) {
            //noinspection CallToPrintStackTrace
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "数据库错误");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
} 