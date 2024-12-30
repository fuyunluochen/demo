package com.example.servlet;

import com.example.model.Room;
import com.example.util.DatabaseUtil;
import com.google.gson.Gson;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/dormitory/rooms")
public class RoomsServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String buildingIdStr = request.getParameter("buildingId");
        if (buildingIdStr == null || buildingIdStr.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "缺少宿舍楼ID");
            return;
        }

        int buildingId;
        try {
            buildingId = Integer.parseInt(buildingIdStr);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "无效的宿舍楼ID");
            return;
        }

        try (Connection conn = DatabaseUtil.getConnection()) {
            String sql = "SELECT * FROM dormitory_rooms WHERE building_id = ? ORDER BY floor, room_number";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setInt(1, buildingId);
            ResultSet rs = stmt.executeQuery();

            List<Room> rooms = new ArrayList<>();
            while (rs.next()) {
                Room room = new Room();
                room.setId(rs.getInt("id"));
                room.setFloor(rs.getInt("floor"));
                room.setRoomNumber(rs.getInt("room_number"));
                room.setCapacity(rs.getInt("capacity"));
                room.setCurrentOccupancy(rs.getInt("current_occupancy"));
                room.setStatus(rs.getString("status"));
                rooms.add(room);
            }

            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            new Gson().toJson(rooms, response.getWriter());

        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "数据库错误");
        }
    }
} 