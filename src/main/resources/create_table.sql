-- 创建数据库
CREATE DATABASE IF NOT EXISTS demo DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 使用数据库
USE demo;

-- 创建用户表
CREATE TABLE IF NOT EXISTS users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    phone VARCHAR(20),
    register_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    bio TEXT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 创建班级表
CREATE TABLE IF NOT EXISTS classes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    class_name VARCHAR(50) NOT NULL COMMENT '班级名称',
    major VARCHAR(50) NOT NULL COMMENT '专业',
    grade INT NOT NULL COMMENT '年级',
    class_number INT NOT NULL COMMENT '班号',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    UNIQUE KEY uk_major_grade_class (major, grade, class_number) COMMENT '专业年级班号唯一'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='班级信息表';

-- 创建宿舍楼表
CREATE TABLE IF NOT EXISTS dormitory_buildings (
    id INT PRIMARY KEY AUTO_INCREMENT,
    building_number INT NOT NULL COMMENT '楼栋号',
    building_name VARCHAR(50) NOT NULL COMMENT '楼栋名称',
    total_floors INT NOT NULL DEFAULT 6 COMMENT '总楼层数',
    gender ENUM('男', '女') NOT NULL COMMENT '性别',
    description TEXT COMMENT '描述信息',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    UNIQUE KEY uk_building_number (building_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='宿舍楼信息表';

-- 创建宿舍房间表
CREATE TABLE IF NOT EXISTS dormitory_rooms (
    id INT PRIMARY KEY AUTO_INCREMENT,
    building_id INT NOT NULL COMMENT '所属楼栋ID',
    floor INT NOT NULL COMMENT '楼层',
    room_number INT NOT NULL COMMENT '房间号(1-20)',
    capacity INT NOT NULL DEFAULT 6 COMMENT '房间容量',
    current_occupancy INT NOT NULL DEFAULT 0 COMMENT '当前入住人数',
    room_type VARCHAR(20) DEFAULT '标准间' COMMENT '房间类型',
    status ENUM('空闲', '已满', '维修中') NOT NULL DEFAULT '空闲' COMMENT '房间状态',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (building_id) REFERENCES dormitory_buildings(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    UNIQUE KEY uk_building_floor_room (building_id, floor, room_number),
    CHECK (floor >= 1 AND floor <= 6),
    CHECK (room_number >= 1 AND room_number <= 20),
    CHECK (capacity >= 1 AND capacity <= 6),
    CHECK (current_occupancy >= 0 AND current_occupancy <= capacity)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='宿舍房间信息表';

-- 创建床位表
CREATE TABLE IF NOT EXISTS dormitory_beds (
    id INT PRIMARY KEY AUTO_INCREMENT,
    room_id INT NOT NULL COMMENT '所属房间ID',
    bed_number INT NOT NULL COMMENT '床位号',
    status ENUM('空闲', '已占用', '维修中') NOT NULL DEFAULT '空闲' COMMENT '床位状态',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (room_id) REFERENCES dormitory_rooms(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    UNIQUE KEY uk_room_bed (room_id, bed_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='床位信息表';

-- 创建学生信息表
CREATE TABLE IF NOT EXISTS students (
    id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(20) NOT NULL UNIQUE COMMENT '学号',
    name VARCHAR(50) NOT NULL COMMENT '学生姓名',
    gender ENUM('男', '女') NOT NULL COMMENT '性别',
    phone VARCHAR(20) NOT NULL COMMENT '联系方式',
    class_id INT NOT NULL COMMENT '班级ID',
    bed_id INT COMMENT '床位ID',
    check_in_date DATE COMMENT '入住日期',
    check_out_date DATE COMMENT '退宿日期',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_student_id (student_id),
    INDEX idx_class_id (class_id),
    INDEX idx_bed_id (bed_id),
    FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (bed_id) REFERENCES dormitory_beds(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='学生信息表';

-- 插入示例班级数据
INSERT INTO classes (major, grade, class_number, class_name) VALUES
('计算机科学与技术', 2023, 1, '计算机科学2023-1班'),
('计算机科学与技术', 2023, 2, '计算机科学2023-2班'),
('软件工程', 2023, 1, '软件工程2023-1班'),
('软件工程', 2023, 2, '软件工程2023-2班'),
('人工智能', 2023, 1, '人工智能2023-1班'),
('人工智能', 2023, 2, '人工智能2023-2班'),
('网络工程', 2023, 1, '网络工程2023-1班'),
('网络工程', 2023, 2, '网络工程2023-2班'),
('数据科学与大数据技术', 2023, 1, '数据科学2023-1班'),
('数据科学与大数据技术', 2023, 2, '数据科学2023-2班');

-- 插入示例宿舍楼数据
INSERT INTO dormitory_buildings (building_number, building_name, gender, description) VALUES
(1, '卓越楼', '男', '男生宿舍楼'),
(2, '铭德楼', '女', '女生宿舍楼'),
(3, '博文楼', '男', '男生宿舍楼'),
(4, '志远楼', '女', '女生宿舍楼'),
(5, '远大楼', '女', '女生宿舍楼');

-- 为每栋楼创建房间
DELIMITER //
CREATE PROCEDURE create_rooms_for_building(IN building_id INT)
BEGIN
    DECLARE floor_num INT DEFAULT 1;
    DECLARE room_num INT DEFAULT 1;
    
    WHILE floor_num <= 6 DO
        SET room_num = 1;
        WHILE room_num <= 20 DO
            INSERT INTO dormitory_rooms (building_id, floor, room_number, capacity, status)
            VALUES (building_id, floor_num, room_num, 6, '空闲');
            
            SET room_num = room_num + 1;
        END WHILE;
        SET floor_num = floor_num + 1;
    END WHILE;
END //
DELIMITER ;

-- 为每个房间创建床位
DELIMITER //
CREATE PROCEDURE create_beds_for_room(IN room_id INT)
BEGIN
    DECLARE bed_num INT DEFAULT 1;
    DECLARE room_capacity INT;
    
    SELECT capacity INTO room_capacity
    FROM dormitory_rooms
    WHERE id = room_id;
    
    WHILE bed_num <= room_capacity DO
        INSERT INTO dormitory_beds (room_id, bed_number, status)
        VALUES (room_id, bed_num, '空闲');
        SET bed_num = bed_num + 1;
    END WHILE;
END //
DELIMITER ;

-- 执行存储过程创建房间和床位
DELIMITER //
CREATE PROCEDURE initialize_dormitory_data()
BEGIN
    DECLARE building_id INT;
    DECLARE room_id INT;
    DECLARE done INT DEFAULT FALSE;
    DECLARE building_cursor CURSOR FOR SELECT id FROM dormitory_buildings;
    DECLARE room_cursor CURSOR FOR SELECT id FROM dormitory_rooms;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    -- 为每栋楼创建房间
    OPEN building_cursor;
    building_loop: LOOP
        FETCH building_cursor INTO building_id;
        IF done THEN
            LEAVE building_loop;
        END IF;
        CALL create_rooms_for_building(building_id);
    END LOOP;
    CLOSE building_cursor;
    
    SET done = FALSE;
    
    -- 为每个房间创建床位
    OPEN room_cursor;
    room_loop: LOOP
        FETCH room_cursor INTO room_id;
        IF done THEN
            LEAVE room_loop;
        END IF;
        CALL create_beds_for_room(room_id);
    END LOOP;
    CLOSE room_cursor;
END //
DELIMITER ;

-- 执行初始化
CALL initialize_dormitory_data();

-- 清理存储过程
DROP PROCEDURE IF EXISTS create_rooms_for_building;
DROP PROCEDURE IF EXISTS create_beds_for_room;
DROP PROCEDURE IF EXISTS initialize_dormitory_data;
