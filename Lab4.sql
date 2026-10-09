--1. Для каждой страны из справочника COUNTRY, указать количество
--заказчиков из этой страны и суммарную стоимость заказов,
--сделанных ими.

select c.country, count(distinct c.customer), sum(s.total_value) 
	from customer c 
	join sales s using(cust_no)
	group by c.country 
	
--2. Для каждой страны из справочника COUNTRY, указать количество
--работающих в этой стране сотрудников фирмы.

select e.job_country, count(e.full_name) as workers
	from employee e 
	group by e.job_country  
	
--3. Для каждого отдела выдать руководителя отдела и количество
--сотрудников в отделе.

select d.department, e.full_name as mngr_name, count(e2.emp_no) as workers_in_company
	from department d 
	left join employee e on d.mngr_no = e.emp_no
	left join employee e2 on d.dept_no = e2.dept_no 
	group by d.dept_no, e.full_name

	
--4. Для каждой вакансии (должность, страна, квалификация) выдать
--количество сотрудников, работающих на данной должности.
	
select j.job_code, count(e.job_code)
	from job j 
	left join employee e using(job_code, job_grade, job_country)
	group by j.job_code 
	
--5. Выдать список сотрудников, работающих в Канаде и в Англии с
--указанием их оклада.

select e.full_name, e.salary, e.job_country 
	from employee e 
	where e.job_country = 'Canada' or e.job_country = 'England'

--6. Выдать список руководителей проектов, указав сумму, на которую
--им изменили зарплату и дату изменения. Если зарплату не
--изменяли, то оставить эти поля пустыми.

select e.full_name, sh.new_salary - sh.old_salary as change_salary, sh.change_date  
	from project p 
	join employee e on p.team_leader = e.emp_no 
	left join salary_history sh using(emp_no)

--7. Для примеров 5 и 6 выполните следующие эксперименты.
--Комбинируя в запросах и операции объединения режимы DISTINCT
--и ALL определить, как будут отличаться результаты в каждом
--конкретном случае. Когда будет не только правильное, но и
--эффективное выполнение запроса для каждой из задач.
	
select  JOB_COUNTRY
	FROM JOB
union
SELECT COUNTRY
	FROM CUSTOMER;

select  JOB_COUNTRY
	FROM JOB
union all
SELECT COUNTRY
	FROM CUSTOMER;

select distinct JOB_COUNTRY
	FROM JOB
union
select distinct COUNTRY
	FROM CUSTOMER;

SELECT FULL_NAME,'MANAGER' AS TITLE
	FROM EMPLOYEE E
	JOIN DEPARTMENT D ON E.EMP_NO=D.MNGR_NO
union
SELECT FULL_NAME,'TEAM_LEADER'
	FROM EMPLOYEE F
	JOIN PROJECT P ON F.EMP_NO=P.TEAM_LEADER
	
SELECT FULL_NAME,'MANAGER' AS TITLE
	FROM EMPLOYEE E
	JOIN DEPARTMENT D ON E.EMP_NO=D.MNGR_NO
union all
SELECT FULL_NAME,'TEAM_LEADER'
	FROM EMPLOYEE F
	JOIN PROJECT P ON F.EMP_NO=P.TEAM_LEADER
	
select distinct FULL_NAME,'MANAGER' AS TITLE
	FROM EMPLOYEE E
	JOIN DEPARTMENT D ON E.EMP_NO=D.MNGR_NO
UNION
select distinct FULL_NAME,'TEAM_LEADER'
	FROM EMPLOYEE F
	JOIN PROJECT P ON F.EMP_NO=P.TEAM_LEADER
	
--8. Составить список товаров, находящихся на складах с указанием
--города нахождения склада.

select g.nomenclature, w."name", w.town 
	from goods g 
	join goods_wh gw using(id_goods)
	join warehouse w using(id_wh)

--9. Составить список складов, на которых нет остатков товаров с
--указанием города нахождения склада.
select w."name", w.town 
	from warehouse w 
	left join goods_wh gw using (id_wh)
	where gw.id_wh is null
	
--10.Для каждого товара определить дату последней операции с этим
--товаром (тип операции не имеет значения).
	
select g.nomenclature, max(o.op_date) as date_last_op, o.typeop 
	from goods g
	left join operation o on g.id_goods = o.id_goods 
	group by g.nomenclature, g.id_goods, o.typeop 

--11.Для каждого поставщика определить максимальную стоимость
--среди его операций.
	
select a.name_ag, max(o.price)
	from agent a 
	left join operation o using (id_ag)
	group by a.name_ag
	
--12.Для каждого склада определить количество разных товаров в
--операциях с этим складом (тип операции не имеет значения)

select w."name", count(distinct o.id_goods) as unic_subject
	from warehouse w 
	left join operation o using(id_wh)
	group by w."name", o.id_wh
	
--13.Составить список всех городов, задействованных в работе системы
--«Учет на складе».
	
select w.town 
	from warehouse w 
	where w.town is not null
union 
select a.town 
	from agent a 
	where a.town is not null
	
--14.Найти количество разных товаров, с которыми работал каждый
--поставщик.
select a.name_ag, count(distinct o.id_goods) 
	from agent a 
	join operation o using(id_ag)
	group by a.name_ag 

--15.Найти минимальную стоимость операции для каждого поставщика.
select a.name_ag, min(o.price)
	from agent a
	join operation o using(id_ag)
	group by a.name_ag 
	
--16. Для каждого склада определить суммарное количество хранящихся
--на нем товаров. 
select w."name", sum(gw.quantity) 
	from warehouse w 
	join goods_wh gw using(id_wh)
	group by w."name" 