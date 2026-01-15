use social_network;

create table friend_requests (
    request_id int primary key auto_increment,
    from_user_id int,
    to_user_id int,
    status enum('pending','accepted','rejected') default 'pending',
    foreign key (from_user_id) references users(user_id),
    foreign key (to_user_id) references users(user_id)
);

create table friends (
    user_id int,
    friend_id int,
    primary key (user_id, friend_id),
    foreign key (user_id) references users(user_id),
    foreign key (friend_id) references users(user_id)
);

alter table users
add column friends_count int default 0;

insert into friend_requests (from_user_id, to_user_id)
values (1, 2);

drop procedure if exists sp_accept_friend_request;
delimiter $$

create procedure sp_accept_friend_request(
    in p_request_id int,
    in p_to_user_id int
)
begin
    declare v_from_user int;
    declare v_status varchar(10);
    declare v_count int;

    declare exit handler for sqlexception
    begin
        rollback;
    end;

    set transaction isolation level repeatable read;
    start transaction;

    select from_user_id, status into v_from_user, v_status
    from friend_requests
    where request_id = p_request_id
    and to_user_id = p_to_user_id
    for update;

    if v_from_user is null or v_status <> 'pending' then
        rollback;
    else
        select count(*) into v_count
        from friends
        where user_id = v_from_user
        and friend_id = p_to_user_id;

        if v_count > 0 then
            rollback;
        else
            insert into friends (user_id, friend_id)
            values (v_from_user, p_to_user_id),
                   (p_to_user_id, v_from_user);

            update users
            set friends_count = friends_count + 1
            where user_id in (v_from_user, p_to_user_id);

            update friend_requests
            set status = 'accepted'
            where request_id = p_request_id;

            commit;
        end if;
    end if;
end$$

delimiter ;

call sp_accept_friend_request(1, 2);

select * from friends;
select user_id, friends_count from users;
select * from friend_requests;
