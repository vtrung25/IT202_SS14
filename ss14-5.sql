
create table  delete_log (
    log_id int auto_increment primary key,
    post_id int,
    deleted_by int,
    deleted_at datetime default current_timestamp
);

drop procedure if exists sp_delete_post;
delimiter $$

create procedure sp_delete_post(
    in p_post_id int,
    in p_user_id int
)
begin
    declare v_owner int;
    declare exit handler for sqlexception
    begin
        rollback;
    end;

    start transaction;

    select user_id into v_owner
    from posts
    where post_id = p_post_id
    for update;

    if v_owner is null or v_owner <> p_user_id then
        rollback;
    else
        delete from likes where post_id = p_post_id;
        delete from comments where post_id = p_post_id;
        delete from posts where post_id = p_post_id;

        update users
        set posts_count = posts_count - 1
        where user_id = p_user_id;

        insert into delete_log (post_id, deleted_by)
        values (p_post_id, p_user_id);

        commit;
    end if;
end$$

delimiter ;

call sp_delete_post(1, 1);
call sp_delete_post(2, 1);

select * from delete_log;
select * from posts;
select user_id, posts_count from users;
