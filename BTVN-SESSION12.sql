CREATE DATABASE MiniSocial;
USE MiniSocial;

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100),
    password VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    content TEXT,
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE likes (
    like_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    post_id INT,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE
);

CREATE TABLE comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    post_id INT,
    comment_text TEXT,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE
);

CREATE TABLE friends (
    friend_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    friend_user_id INT,
    status VARCHAR(20),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (friend_user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE INDEX idx_posts_created_at
ON posts(created_at);

CREATE VIEW view_user_info AS
SELECT 
    user_id,
    username,
    email,
    created_at
FROM users;

CREATE VIEW view_post_statistics AS
SELECT
    p.post_id,
    u.username,
    p.content,
    COUNT(DISTINCT l.like_id) AS total_likes,
    COUNT(DISTINCT c.comment_id) AS total_comments
FROM posts p
LEFT JOIN users u
ON p.user_id = u.user_id
LEFT JOIN likes l
ON p.post_id = l.post_id
LEFT JOIN comments c
ON p.post_id = c.post_id
WHERE p.is_deleted = FALSE
GROUP BY p.post_id, u.username, p.content;

DELIMITER //

CREATE PROCEDURE sp_add_user(
    IN p_username VARCHAR(100),
    IN p_password VARCHAR(100),
    IN p_email VARCHAR(100)
)
BEGIN

    DECLARE cnt INT;

    SELECT COUNT(*)
    INTO cnt
    FROM users
    WHERE email = p_email;

    IF cnt > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Email da duoc su dung';
    ELSE
        INSERT INTO users(username,password,email)
        VALUES(p_username,p_password,p_email);
    END IF;

END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE sp_create_post(
    IN p_user_id INT,
    IN p_content TEXT,
    OUT p_new_post_id INT
)
BEGIN

    INSERT INTO posts(user_id,content)
    VALUES(p_user_id,p_content);

    SET p_new_post_id = LAST_INSERT_ID();

END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE sp_get_friends(
    IN p_user_id INT,
    IN p_limit INT,
    IN p_offset INT
)
BEGIN

    SELECT
        u.user_id,
        u.username,
        u.email
    FROM friends f
    JOIN users u
    ON f.friend_user_id = u.user_id
    WHERE f.user_id = p_user_id
    AND f.status = 'accepted'
    LIMIT p_limit OFFSET p_offset;

END //

DELIMITER ;

INSERT INTO users(username,password,email)
VALUES
('hoang','123','hoang@gmail.com'),
('minh','123','minh@gmail.com'),
('linh','123','linh@gmail.com');

INSERT INTO posts(user_id,content)
VALUES
(1,'hello moi nguoi'),
(2,'hom nay vui'),
(3,'dang hoc sql');

INSERT INTO likes(user_id,post_id)
VALUES
(1,2),
(2,1),
(3,1);

INSERT INTO comments(user_id,post_id,comment_text)
VALUES
(2,1,'hay qua'),
(3,1,'ok ban'),
(1,3,'co gang');

INSERT INTO friends(user_id,friend_user_id,status)
VALUES
(1,2,'accepted'),
(1,3,'accepted'),
(2,3,'pending');

CALL sp_add_user('tuan','123','tuan@gmail.com');

SET @newid = 0;

CALL sp_create_post(1,'bai viet moi',@newid);

SELECT @newid;

CALL sp_get_friends(1,10,0);

SELECT * FROM view_user_info;

SELECT * FROM view_post_statistics;