CREATE TABLE users (

    user_id INT AUTO_INCREMENT PRIMARY KEY,

    username VARCHAR(50) NOT NULL,

    total_posts INT DEFAULT 0

);

 

-- 2. Tạo bảng Posts (Bài viết)

CREATE TABLE posts (

    post_id INT AUTO_INCREMENT PRIMARY KEY,

    user_id INT,

    content TEXT,

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(user_id)

);

 

-- 3. Tạo dữ liệu mẫu

INSERT INTO users (username, total_posts) VALUES ('nguyen_van_a', 0);

INSERT INTO users (username, total_posts) VALUES ('le_thi_b', 0);

drop procedure if exists sp_create_post;

delimiter $$

-- Task 1 + 2
create procedure sp_create_post(
    in p_user_id int,
    in p_content text
)
begin
	declare exit handler for sqlexception
	begin
		rollback;
        signal sqlstate '45000'
        set message_text = 'loi he thong';
    end;
-- validate: noi dung rong hoac null
    if p_content is null or trim(p_content) = '' then
		signal sqlstate '45000'
        set message_text = 'noi dung bai viet khong duoc rong';
    end if;
    
    start transaction;

-- them bai viet
    insert into posts(user_id, content) values (p_user_id, p_content);

    -- tang so luong bai viet
    update users
    set total_posts = total_posts + 1
    where user_id = p_user_id;

    commit;
end $$
-- Task 3
call sp_create_post(1, 'đức anh, ai ae với mày');
select * from posts where user_id = 1;
select * from users where user_id = 1;

call sp_create_post(9999, 'alo vũ à em');
call sp_create_post(2, null);

