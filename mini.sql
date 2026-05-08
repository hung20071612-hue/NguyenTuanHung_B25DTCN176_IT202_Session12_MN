CREATE DATABASE SOCIAL_NETWORKING_MANAGEMENT;
USE SOCIAL_NETWORKING_MANAGEMENT;


CREATE TABLE Users (
	user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Posts (
	post_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users (user_id) ON DELETE CASCADE
);

CREATE TABLE Comments (
	comment_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT,
    user_id INT,
	content TEXT,
    create_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users (user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES Posts(post_id) ON DELETE CASCADE
);

CREATE TABLE Friends (
	user_id INT,
    friend_id INT,
    status VARCHAR(20) CHECK (status IN ('pending','accepted')),
    PRIMARY KEY (user_id, friend_id),
    CONSTRAINT CHECK (user_id != friend_id),
    FOREIGN KEY (user_id) REFERENCES Users (user_id) ON DELETE CASCADE,
    FOREIGN KEY (friend_id) REFERENCES Users (user_id) ON DELETE CASCADE
);

CREATE TABLE Likes (
	user_id INT,
    post_id INT,
    PRIMARY KEY (user_id, post_id),
    FOREIGN KEY (user_id) REFERENCES Users (user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES Posts(post_id) ON DELETE CASCADE
);

INSERT INTO Users (user_id, username, password, email, created_at) VALUES
(1, 'alice', '$2y$10$hash_alice', 'alice@gmail.com', '2025-01-01 08:00:00'),
(2, 'bob', '$2y$10$hash_bob', 'bob@gmail.com', '2025-01-02 09:15:00'),
(3, 'charlie', '$2y$10$hash_charlie', 'charlie@gmail.com', '2025-01-03 10:30:00'),
(4, 'david', '$2y$10$hash_david', 'david@gmail.com', '2025-01-04 11:00:00'),
(5, 'emma', '$2y$10$hash_emma', 'emma@gmail.com', '2025-01-05 14:20:00'),
(6, 'frank', '$2y$10$hash_frank', 'frank@gmail.com', '2025-01-06 15:45:00'),
(7, 'grace', '$2y$10$hash_grace', 'grace@gmail.com', '2025-01-07 16:10:00'),
(8, 'henry', '$2y$10$hash_henry', 'henry@gmail.com', '2025-01-08 17:25:00'),
(9, 'isabella', '$2y$10$hash_isabella', 'isabella@gmail.com', '2025-01-09 18:40:00'),
(10, 'jack', '$2y$10$hash_jack', 'jack@gmail.com', '2025-01-10 19:55:00');


INSERT INTO Posts (post_id, user_id, content, created_at) VALUES
(1, 1, 'Hello everyone! This is my first post.', '2025-02-01 08:00:00'),
(2, 2, 'Enjoying SQL database design today.', '2025-02-01 09:00:00'),
(3, 3, 'Just watched a great movie last night.', '2025-02-01 10:15:00'),
(4, 4, 'Learning backend development with Node.js.', '2025-02-01 11:30:00'),
(5, 5, 'Beautiful weather in Hanoi today!', '2025-02-01 12:45:00'),
(6, 1, 'Working on my social network project.', '2025-02-02 08:20:00'),
(7, 6, 'Coffee and coding = perfect combo.', '2025-02-02 09:50:00'),
(8, 7, 'Anyone interested in database optimization?', '2025-02-02 11:10:00'),
(9, 8, 'Weekend football match was amazing!', '2025-02-02 14:35:00'),
(10, 9, 'Testing edge cases for SQL procedures.', '2025-02-02 16:00:00');


INSERT INTO Comments (comment_id, post_id, user_id, content, create_at) VALUES
(1, 1, 2, 'Welcome to the platform!', '2025-02-01 08:10:00'),
(2, 1, 3, 'Nice to see you here.', '2025-02-01 08:20:00'),
(3, 2, 1, 'SQL is really powerful.', '2025-02-01 09:15:00'),
(4, 3, 5, 'What movie did you watch?', '2025-02-01 10:30:00'),
(5, 4, 6, 'Node.js is awesome!', '2025-02-01 11:45:00'),
(6, 5, 7, 'Weather is great indeed.', '2025-02-01 13:00:00'),
(7, 6, 8, 'Good luck with your project!', '2025-02-02 08:40:00'),
(8, 7, 9, 'Coffee always helps coding.', '2025-02-02 10:05:00'),
(9, 8, 10, 'Indexing is very important.', '2025-02-02 11:30:00'),
(10, 10, 4, 'Edge case testing saves lives.', '2025-02-02 16:20:00');


INSERT INTO Friends (user_id, friend_id, status) VALUES
(1, 2, 'accepted'),
(1, 3, 'pending'),
(2, 3, 'accepted'),
(2, 4, 'accepted'),
(3, 5, 'pending'),
(4, 5, 'accepted'),
(5, 6, 'accepted'),
(6, 7, 'pending'),
(7, 8, 'accepted'),
(9, 10, 'accepted');



INSERT INTO Likes (user_id, post_id) VALUES
(1, 2),
(1, 3),
(2, 1),
(2, 6),
(3, 1),
(3, 2),
(4, 5),
(5, 4),
(6, 7),
(10, 8);

-- R01
CREATE VIEW vw_UserInfo AS 
SELECT user_id, username, email, created_at
FROM Users;

SELECT * FROM vw_UserInfo;


-- R02
CREATE VIEW vw_PostStatistics AS
SELECT p.post_id AS 'Mã bình luận', p.content AS 'Nội dung', u.username AS 'Tác giả', 
( SELECT COUNT(*) FROM Likes l WHERE l.post_id = p.post_id ) AS 'Tổng số like',
( SELECT COUNT(*) FROM Comments c WHERE c.post_id = p.post_id ) AS 'Tổng số bình luận'
FROM Posts p
JOIN Users u ON  p.user_id = u.user_id
LEFT JOIN Likes l ON p.post_id = l.post_id;

SELECT * FROM vw_PostStatistics;

-- R03
DELIMITER // 
CREATE PROCEDURE Add_new_user ( IN p_username VARCHAR(50), IN p_password VARCHAR(255), IN p_email VARCHAR(100))
BEGIN 
	IF EXISTS (
		SELECT 1
        FROM Users u
        WHERE u.email = p_email
    ) THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Email đã được sử dụng';
    
    ELSE 
		INSERT INTO Users( username, password, email ) VALUES ( p_username, p_password, p_email);
    END IF;
    
END //

DELIMITER ;


-- R04
DELIMITER //
CREATE PROCEDURE ADD_TO_POST (IN p_user_id INT, IN p_content TEXT, OUT p_post_id INT)
BEGIN 
	INSERT INTO posts (user_id, content) VALUES (p_user_id, p_content);
    SET p_post_id = LAST_INSERT_ID();
END //
DELIMITER ;

-- R05
DELIMITER //
CREATE PROCEDURE GET_FRIEND_LIST (IN p_user_id INT, IN p_limit INT, IN p_offset INT)
BEGIN 
	SELECT v.username, v.email, v.created_at
    FROM vw_UserInfo v
    WHERE v.user_id IN (
        SELECT friend_id FROM friends WHERE user_id = p_user_id AND status = 'accepted'
        UNION
        SELECT user_id FROM friends WHERE friend_id = p_user_id AND status = 'accepted'
    )
    LIMIT p_limit
    OFFSET p_offset;
END //
DELIMITER ;


-- R06 
CREATE INDEX idx_post_created_at ON Posts(created_at DESC);