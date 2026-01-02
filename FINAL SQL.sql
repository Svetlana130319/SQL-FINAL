create database customers_transactions;
update customers set Gender = null where Gender = '';
select * from customers;
select * from transactions;
update customers set Age = null where Age = '';
alter table customers modify Age int null;

create table Transactions
(date_new date,
Id_check int,
ID_client int,
Count_products decimal(10,3),
Sum_payment decimal(10,2));

load data infile "C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\TRANSACTIONS_final.csv"
into table  Transactions
fields terminated by ','
lines terminated by '\n'
ignore  1 rows;

show variables like 'secure_file_priv';



#список клиентов с непрерывной историей за год, то есть каждый месяц на регулярной основе без пропусков за указанный годовой период, 
#средний чек за период с 01.06.2015 по 01.06.2016, 
#средняя сумма покупок за месяц, количество всех операций по клиенту за период

select * from customers;
select * from transactions;

select 
    id_client,
    sum(sum_payment) / count(distinct id_check) as avg_check,
    sum(sum_payment) / 12 as avg_per_month,
    count(id_check) as total
from transactions
where date_new >= '2015-06-01' and date_new < '2016-06-01'
and id_client in (
	select id_client
    from transactions
    where date_new >= '2015-06-01' and date_new < '2016-06-01'
    group by id_client
    having count(distinct date_format(date_new, '%y-%m')) = 12
)
group by id_client;

#информацию в разрезе месяцев:
#средняя сумма чека в месяц;
#среднее количество операций в месяц;
#среднее количество клиентов, которые совершали операции;
#долю от общего количества операций за год и долю в месяц от общей суммы операций;
#вывести % соотношение M/F/NA в каждом месяце с их долей затрат
#M (Male) — мужчины. F (Female) — женщины. NA — те, по кому информации о поле в базе нет.





select * from customers;
select * from transactions;

select 
    date_format(date_new, '%d.%m.%Y') as month_name,
    sum(sum_payment) / count(distinct id_check) as avg_check, #средняя сумма чека в месяц;
    count(id_check) / count(distinct id_client) as ops_per_client, #среднее количество операций в месяц;
    count(distinct id_client) as unique_clients #среднее количество клиентов, которые совершали операции;
from transactions
where date_new >= '2015-06-01' and date_new < '2016-06-01'
group by month_name;

#долю от общего количества операций за год и долю в месяц от общей суммы операций;
#вывести % соотношение M/F/NA в каждом месяце с их долей затрат
#M (Male) — мужчины. F (Female) — женщины. NA — те, по кому информации о поле в базе нет.
select 
    date_format(t.date_new, '%d.%m.%Y') as month_name,
    ifnull(c.gender, 'Na') as user_gender,
    count(distinct t.id_client) as clients_count,
    sum(t.sum_payment) * 1.0 / sum(sum(t.sum_payment)) over(partition by date_format(t.date_new, '%d.%m.%Y')) as spend_pct
from transactions t
left join customers c on t.id_client = c.id_client
where t.date_new >= '2015-06-01' and t.date_new < '2016-06-01'
group by month_name, user_gender;

select  # для себя
    date_format(t.date_new, '%d.%m.%Y') as month_name,
    ifnull(c.gender, 'Na') as user_gender,
    count(distinct t.id_client) as clients_count,
    sum(t.sum_payment) as total_money
from transactions t
left join customers c on t.id_client = c.id_client
where t.date_new >= '2015-06-01' and t.date_new < '2016-06-01'
group by month_name, user_gender;

#возрастные группы клиентов с шагом 10 лет и отдельно клиентов, у которых нет данной информации, 
#с параметрами сумма и количество операций за весь период, и поквартально - средние показатели и %.
#Возрастные группы (шаг 10 лет)

select 
    case 
        when c.age is null then 'Na'
        else concat(floor(c.age/10)*10, '-', floor(c.age/10)*10+9)
    end as age_group,
    sum(t.sum_payment) as total_amount,
    count(t.id_check) as total_ops
from transactions t
left join customers c on t.id_client = c.id_client
where t.date_new >= '2015-06-01' and t.date_new < '2016-06-01'
group by age_group;







