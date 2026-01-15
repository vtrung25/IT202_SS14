 
create table users (
    user_id int primary key auto_increment,
    username varchar(50) not null,
    following_count int default 0,
    followers_count int default 0
);

create table followers (
    follower_id int not null,
    followed_id int not null,
    created_at datetime default current_timestamp,
    primary key (follower_id, followed_id),
    foreign key (follower_id) references users(user_id),
    foreign key (followed_id) references users(user_id)
);

create table follow_log (
    log_id int primary key auto_increment,
    follower_id int,
    followed_id int,
    error_message varchar(255),
    log_time datetime default current_timestamp
);


insert into users (username) values 
('nguyen_van_a'),
('tran_thi_b'), 
('le_van_c'); 


delimiter ;;
create procedure sp_follow_user(
    in p_follower_id int,
    in p_followed_id int
)
begin
    declare v_check_exist int;
    declare exit handler for sqlexception
    begin
        rollback;
        insert into follow_log (follower_id, followed_id, error_message) 
        values (p_follower_id, p_followed_id, 'lỗi hệ thống sql');
        select 'lỗi hệ thống' as 'kết quả';
    end;
    start transaction;
    if p_follower_id = p_followed_id then
        rollback;
        insert into follow_log (follower_id, followed_id, error_message) 
        values (p_follower_id, p_followed_id, 'không thể tự follow chính mình');
        select 'không thể tự follow chính mình' as 'kết quả';
    elseif (select count(*) from users where user_id in (p_follower_id, p_followed_id)) < 2 then
        rollback;
        insert into follow_log (follower_id, followed_id, error_message) 
        values (p_follower_id, p_followed_id, 'người dùng không tồn tại');
        select 'người dùng không tồn tại' as 'kết quả';

    elseif exists (select 1 from followers where follower_id = p_follower_id and followed_id = p_followed_id) then
        rollback;
        insert into follow_log (follower_id, followed_id, error_message) 
        values (p_follower_id, p_followed_id, 'đã follow trước đó');
        select 'bạn đã theo dõi người này rồi' as 'kết quả';
    else


        insert into followers (follower_id, followed_id) 
        values (p_follower_id, p_followed_id);

        update users 
        set following_count = following_count + 1 
        where user_id = p_follower_id;

        update users 
        set followers_count = followers_count + 1 
        where user_id = p_followed_id;

        commit;
        select 'thành công: đã theo dõi người dùng' as 'kết quả';
    end if;
end ;;
delimiter ;



call sp_follow_user(1, 2);

call sp_follow_user(1, 1);

call sp_follow_user(1, 2);

call sp_follow_user(1, 99);
select user_id, username, following_count, followers_count from users;
select follower_id, followed_id, created_at from followers;
select log_id, follower_id, followed_id, error_message, log_time from follow_log;