CREATE DATABASE IF NOT EXISTS discord_game_db_lab3;
USE discord_game_db_lab3;

--  Видалення існуючих таблиць та об'єктів
DROP TABLE IF EXISTS message_audios;
DROP TABLE IF EXISTS message_photos;
DROP TABLE IF EXISTS audios;
DROP TABLE IF EXISTS photos;
DROP TABLE IF EXISTS private_messages;
DROP TABLE IF EXISTS private_chats;
DROP TABLE IF EXISTS channel_messages;
DROP TABLE IF EXISTS channels;
DROP TABLE IF EXISTS server_members;
DROP TABLE IF EXISTS server_owners;
DROP TABLE IF EXISTS servers;
DROP TABLE IF EXISTS user_profiles;
DROP TABLE IF EXISTS users;

DROP TABLE IF EXISTS user_stats;

DROP PROCEDURE IF EXISTS insert_user_stat;
DROP PROCEDURE IF EXISTS insert_server_member_by_name;
DROP PROCEDURE IF EXISTS insert_10_nonames;
DROP PROCEDURE IF EXISTS show_max_points;
DROP FUNCTION IF EXISTS get_max_points;

DROP TABLE IF EXISTS users_log;
DROP PROCEDURE IF EXISTS cursor_random_split;
DROP TRIGGER IF EXISTS after_users_update;
DROP TRIGGER IF EXISTS after_users_delete;
DROP TRIGGER IF EXISTS prevent_member_delete;

--  Створення таблиць
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE, 
    password_hash VARCHAR(255) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE user_profiles (
    user_id INT PRIMARY KEY,
    bio TEXT,
    avatar_url VARCHAR(255),
    status ENUM('online', 'offline', 'dnd', 'idle') DEFAULT 'offline',
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE servers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    game_name VARCHAR(100) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 3NF: Замість дублювання імен/email використано user_id
CREATE TABLE server_owners (
    id INT AUTO_INCREMENT PRIMARY KEY,
    server_id INT NOT NULL UNIQUE, 
    user_id INT NOT NULL,
    assigned_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (server_id) REFERENCES servers(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE server_members (
    server_id INT NOT NULL,
    user_id INT NOT NULL,
    joined_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (server_id, user_id),
    FOREIGN KEY (server_id) REFERENCES servers(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE channels (
    id INT AUTO_INCREMENT PRIMARY KEY,
    server_id INT NOT NULL,
    name VARCHAR(50) NOT NULL,
    channel_type ENUM('text', 'voice') DEFAULT 'text',
    FOREIGN KEY (server_id) REFERENCES servers(id) ON DELETE CASCADE
);

CREATE TABLE channel_messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    channel_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (channel_id) REFERENCES channels(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE private_chats (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user1_id INT NOT NULL,
    user2_id INT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (user1_id, user2_id), 
    FOREIGN KEY (user1_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (user2_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE private_messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    chat_id INT NOT NULL,
    sender_id INT NOT NULL,
    content TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (chat_id) REFERENCES private_chats(id) ON DELETE CASCADE,
    FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE photos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    file_url VARCHAR(255) NOT NULL,
    file_size_kb INT,
    width INT,
    height INT,
    uploaded_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE audios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    file_url VARCHAR(255) NOT NULL,
    duration_seconds INT NOT NULL,
    uploaded_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE message_photos (
    message_id INT NOT NULL,
    photo_id INT NOT NULL,
    PRIMARY KEY (message_id, photo_id),
    FOREIGN KEY (message_id) REFERENCES channel_messages(id) ON DELETE CASCADE,
    FOREIGN KEY (photo_id) REFERENCES photos(id) ON DELETE CASCADE
);

CREATE TABLE message_audios (
    message_id INT NOT NULL,
    audio_id INT NOT NULL,
    PRIMARY KEY (message_id, audio_id),
    FOREIGN KEY (message_id) REFERENCES channel_messages(id) ON DELETE CASCADE,
    FOREIGN KEY (audio_id) REFERENCES audios(id) ON DELETE CASCADE
);

-- Створення індексів
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_channel_messages_created ON channel_messages(created_at);
CREATE INDEX idx_private_messages_created ON private_messages(created_at);
-- Додаткові індекси
CREATE INDEX idx_channels_server_id ON channels(server_id);
CREATE INDEX idx_channel_messages_channel_id ON channel_messages(channel_id);

-- Заповнення даними (10-15 записів на таблицю)
INSERT INTO users (username, email, password_hash) VALUES
('Marko', 'mark0@example.com', 'hash123'),
('GamerX', 'gamerx@example.com', 'hash456'),
('Ninja', 'ninja@example.com', 'hash789'),
('ProPlayer', 'pro@example.com', 'hash000'),
('Noob', 'noob@example.com', 'hash111'),
('Oksana', 'oksana@example.com', 'hash222'),
('Taras_UA', 'taras@example.com', 'hash333'),
('Alex99', 'alex99@example.com', 'hash444'),
('AnnaSniper', 'anna@example.com', 'hash555'),
('DenysBoss', 'denys@example.com', 'hash666');

INSERT INTO user_profiles (user_id, bio, avatar_url, status) VALUES
(1, 'Люблю шутери', 'http://img.com/avatar1.jpg', 'online'),
(2, 'Будую замки в Minecraft', 'http://img.com/avatar2.jpg', 'idle'),
(3, 'Тільки мід', 'http://img.com/avatar3.jpg', 'dnd'),
(4, 'Професійний гравець', 'http://img.com/avatar4.jpg', 'offline'),
(5, 'Вчуся грати', 'http://img.com/avatar5.jpg', 'online'),
(6, 'Фанатка RPG', 'http://img.com/avatar6.jpg', 'online'),
(7, 'Кіберспорт', 'http://img.com/avatar7.jpg', 'dnd'),
(8, 'Стрімер на Twitch', 'http://img.com/avatar8.jpg', 'idle'),
(9, 'Хедшоти онлі', 'http://img.com/avatar9.jpg', 'online'),
(10, 'Клан-лідер', 'http://img.com/avatar10.jpg', 'offline');

INSERT INTO servers (name, game_name) VALUES
('CS2 UA', 'Counter-Strike 2'),
('Minecraft Builders', 'Minecraft'),
('Dota 2 Ranked', 'Dota 2'),
('GTA V RP', 'GTA V'),
('Valorant Chill', 'Valorant'),
('Rust Survivors', 'Rust'),
('Apex Legends UA', 'Apex Legends'),
('WoW Raid Guild', 'World of Warcraft'),
('Tarkov LFG', 'Escape from Tarkov'),
('Genshin Impact UA', 'Genshin Impact');

INSERT INTO server_owners (server_id, user_id) VALUES
(1, 1), 
(2, 2), 
(3, 3), 
(4, 4), 
(5, 5),
(6, 6),
(7, 7),
(8, 8),
(9, 9),
(10, 10);

INSERT INTO server_members (server_id, user_id) VALUES
(1, 1), (1, 2), (1, 3), (1, 6), (1, 7),
(2, 2), (2, 4), (2, 5), (2, 8), (2, 10),
(3, 3), (3, 1), (3, 9), (3, 6),
(4, 4), (4, 5), (4, 10), (4, 7);

INSERT INTO channels (server_id, name, channel_type) VALUES
(1, 'general', 'text'),
(1, 'voice-lobby', 'voice'),
(2, 'build-ideas', 'text'),
(3, 'tactics', 'text'),
(4, 'rp-chat', 'text'),
(1, 'announcements', 'text'),
(2, 'voice-builders', 'voice'),
(5, 'looking-for-group', 'text'),
(6, 'base-designs', 'text'),
(7, 'highlights', 'text');

INSERT INTO channel_messages (channel_id, user_id, content) VALUES
(1, 1, 'Привіт всім! Йдемо грати?'),
(1, 2, 'Давайте через 10 хвилин.'),
(3, 2, 'Дивіться, який замок я збудував!'),
(4, 3, 'Який пік беремо на мід?'),
(5, 4, 'Зустрічаємось біля мерії.'),
(1, 6, 'Хто піде зі мною в рейд?'),
(1, 7, 'Чекаю ще 5 хвилин.'),
(1, 1, 'Гаразд, починаємо!'),
(3, 8, 'Оцініть мої нові алмазні обладунки.'),
(3, 10, 'Зараз піду в шахту.');

INSERT INTO private_chats (user1_id, user2_id) VALUES
(1, 2),
(1, 3),
(2, 4),
(3, 5),
(4, 5),
(6, 7),
(8, 9),
(1, 10),
(2, 6),
(3, 8);

INSERT INTO private_messages (chat_id, sender_id, content) VALUES
(1, 1, 'Ти тут?'),
(1, 2, 'Так, що сталось?'),
(2, 1, 'Кинь інвайт в лобі.'),
(3, 2, 'Готовий до турніру?'),
(4, 5, 'Як справи?'),
(6, 6, 'Ти бачив новий патч?'),
(7, 9, 'Заходь в гру.'),
(8, 10, 'Привіт, клан-лідер тут.'),
(9, 2, 'Допоможеш з ресурсами?'),
(10, 8, 'Дякую за гру!');

INSERT INTO photos (file_url, file_size_kb, width, height) VALUES
('http://img.com/1.jpg', 1500, 1920, 1080),
('http://img.com/2.jpg', 800, 1280, 720),
('http://img.com/3.jpg', 2500, 2560, 1440),
('http://img.com/4.jpg', 500, 800, 600),
('http://img.com/5.jpg', 3200, 3840, 2160),
('http://img.com/6.jpg', 1200, 1920, 1080),
('http://img.com/7.jpg', 900, 1600, 900),
('http://img.com/8.jpg', 2100, 2560, 1440),
('http://img.com/9.jpg', 450, 800, 600),
('http://img.com/10.jpg', 3000, 3840, 2160);

INSERT INTO audios (file_url, duration_seconds) VALUES
('http://audio.com/voice1.mp3', 15),
('http://audio.com/voice2.mp3', 45),
('http://audio.com/voice3.mp3', 120),
('http://audio.com/voice4.mp3', 5),
('http://audio.com/voice5.mp3', 30),
('http://audio.com/voice6.mp3', 60),
('http://audio.com/voice7.mp3', 10),
('http://audio.com/voice8.mp3', 25),
('http://audio.com/voice9.mp3', 90),
('http://audio.com/voice10.mp3', 40);

INSERT INTO message_photos (message_id, photo_id) VALUES
(3, 1),
(3, 2),
(5, 3),
(1, 4),
(2, 5),
(8, 6),
(9, 7),
(10, 8),
(4, 9),
(6, 10);

INSERT INTO message_audios (message_id, audio_id) VALUES
(1, 1),
(2, 2),
(4, 3),
(5, 4),
(3, 5),
(6, 6),
(7, 7),
(8, 8),
(9, 9),
(10, 10);


--  Створюємо таблицю БЕЗ фізичного зовнішнього ключа
CREATE TABLE user_stats (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    matches_played INT DEFAULT 0,
    points INT DEFAULT 0
);

--  перевіряє наявність user_id
DELIMITER //
CREATE TRIGGER check_user_exists_before_insert
BEFORE INSERT ON user_stats
FOR EACH ROW
BEGIN
    DECLARE user_count INT;
    
    -- Шукаємо, чи є такий user_id
    SELECT COUNT(*) INTO user_count FROM users WHERE id = NEW.user_id;
    
    IF user_count = 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Помилка цілісності: Користувача з таким ID не існує!';
    END IF;
END //
DELIMITER ;

DELIMITER //

-- Процедура 1: Параметризована вставка в нову таблицю user_stats
CREATE PROCEDURE insert_user_stat(IN p_user_id INT, IN p_matches INT, IN p_points INT)
BEGIN
    INSERT INTO user_stats (user_id, matches_played, points) 
    VALUES (p_user_id, p_matches, p_points);
END //

-- Процедура 2: Вставка в стикувальну таблицю M:M за реальними іменами
CREATE PROCEDURE insert_server_member_by_name(IN p_username VARCHAR(50), IN p_server_name VARCHAR(100))
BEGIN
    DECLARE v_user_id INT;
    DECLARE v_server_id INT;
    
    -- ID користувача
    SELECT id INTO v_user_id FROM users WHERE username = p_username LIMIT 1;
    
    -- ID сервера
    SELECT id INTO v_server_id FROM servers WHERE name = p_server_name LIMIT 1;

    IF v_user_id IS NOT NULL AND v_server_id IS NOT NULL THEN
        INSERT INTO server_members (user_id, server_id, joined_at) 
        VALUES (v_user_id, v_server_id, NOW());
    ELSE
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Помилка: Користувача або сервер з такою назвою не знайдено';
    END IF;
END //
DELIMITER ;

-- 3: Пакетна вставка 10 стрічок (динамічне продовження нумерації Noname...)
DELIMITER //
CREATE PROCEDURE insert_10_nonames()
BEGIN
    DECLARE v_start INT DEFAULT 0;
    DECLARE i INT DEFAULT 1;

    -- Просто рахуємо, скільки 'Noname' вже є в базі
    SELECT COUNT(*) INTO v_start 
    FROM users 
    WHERE username LIKE 'Noname%';

    -- Якщо їх 10, то v_start = 10. Нові імена та імейли будуть від 11 до 20.
    WHILE i <= 10 DO
        INSERT INTO users (username, email, password_hash) 
        VALUES (
            CONCAT('Noname', v_start + i), 
            CONCAT('noname', v_start + i, '@test.com'), 
            '12345'
        );
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

-- 4: Користувацька функція (рахуємо MAX балів) та її виклик
DELIMITER //
CREATE FUNCTION get_max_points() 
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE max_val INT;
    
    SELECT MAX(points) INTO max_val FROM user_stats;
    
    RETURN IFNULL(max_val, 0); 
END //

CREATE PROCEDURE show_max_points()
BEGIN
    SELECT get_max_points() AS 'Максимальна кількість очок серед гравців';
END //
DELIMITER ;

-- 5: Три додаткові тригери
CREATE TABLE IF NOT EXISTS users_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    action VARCHAR(50),
    action_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //
-- Тригер 1: Вести лог при оновленні даних користувача
CREATE TRIGGER after_users_update
AFTER UPDATE ON users
FOR EACH ROW
BEGIN
    INSERT INTO users_log (user_id, action) VALUES (OLD.id, 'ОНОВЛЕННЯ ДАНИХ');
END //

-- Тригер 2: Вести лог при видаленні користувача
CREATE TRIGGER after_users_delete
AFTER DELETE ON users
FOR EACH ROW
BEGIN
    INSERT INTO users_log (user_id, action) VALUES (OLD.id, 'ВИДАЛЕННЯ');
END //

-- Тригер 3: Заборонити видалення стрічок з таблиці server_members
CREATE TRIGGER prevent_member_delete
BEFORE DELETE ON server_members
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' 
    SET MESSAGE_TEXT = 'Помилка: Видалення записів з таблиці server_members суворо заборонено!';
END //
DELIMITER ;

-- 6: Курсор (динамічне створення 2 таблиць + копіювання)
DELIMITER //
CREATE PROCEDURE cursor_random_split()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_id INT;
    DECLARE v_username VARCHAR(100);
    
    DECLARE v_time_stamp VARCHAR(100);
    DECLARE table1_name VARCHAR(100);
    DECLARE table2_name VARCHAR(100);
    
    DECLARE user_cursor CURSOR FOR SELECT id, username FROM users LIMIT 10;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    -- Форматуємо час для назви
    SET v_time_stamp = DATE_FORMAT(NOW(), '%Y%m%d_%H%M%S');
    SET table1_name = CONCAT('users_copy1_', v_time_stamp);
    SET table2_name = CONCAT('users_copy2_', v_time_stamp);

    -- перша таблиця
    SET @sql1 = CONCAT('CREATE TABLE ', table1_name, ' (id INT, username VARCHAR(100))');
    PREPARE stmt1 FROM @sql1;
    EXECUTE stmt1;
    DEALLOCATE PREPARE stmt1;

    -- друга таблиця
    SET @sql2 = CONCAT('CREATE TABLE ', table2_name, ' (id INT, username VARCHAR(100))');
    PREPARE stmt2 FROM @sql2;
    EXECUTE stmt2;
    DEALLOCATE PREPARE stmt2;

    OPEN user_cursor;

    read_loop: LOOP
        FETCH user_cursor INTO v_id, v_username;
        IF done THEN
            LEAVE read_loop;
        END IF;

        SET @v_id = v_id;
        SET @v_username = v_username;

        IF RAND() > 0.5 THEN
            SET @insert_q = CONCAT('INSERT INTO ', table1_name, ' VALUES (?, ?)');
        ELSE
            SET @insert_q = CONCAT('INSERT INTO ', table2_name, ' VALUES (?, ?)');
        END IF;

        PREPARE stmt_insert FROM @insert_q;
        EXECUTE stmt_insert USING @v_id, @v_username;
        DEALLOCATE PREPARE stmt_insert;

    END LOOP;

    CLOSE user_cursor;
END //
DELIMITER ;