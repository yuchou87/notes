# SQL Cookbook 学习笔记

## 1. 查询记录

### 1.1 查询所有行和列

```sql
select * from emp
```

### 1.2 查询特定条件的行

```sql
select * from emp where deptno = 10
```

### 1.3 多条件查询行

```sql
select * from emp where deptno = 10 or comm is not null or sal <= 2000 and deptno = 20
```

### 1.4 查询特定列

```sql
select ename, deptno, sal from emp
```

### 1.5 查询命名列

```sql
select sal as salary, comm as comission from emp
```

### 1.6 查询特定条件的命名列

```sql
select * from (select sal as salary, comm as comission from emp where salary < 5000)
```

### 1.7 连接列值

```sql
-- postgres
select ename || ' WORKS AS A '||job as msg from emp where deptno = 10

-- mysql
select concat(ename, ' WORKS AS A ', job) as msg from emp where deptno = 10
```

### 1.8 SELECT 过程使用条件逻辑

```sql
select ename, sal,
    case when sal <= 2000 then 'UNDERPAID'
        when sal >= 4000 then 'OVERPAID'
        else 'OK'
    end as status
from emp
```

### 1.9 限制返回行的数量

```sql
select * from emp limit 5
```

### 1.10 返回随机的记录

```sql
-- mysql
select ename, job from emp order by rand() limit 5

-- postgres
select ename, job from emp order by random() limit 5
```

### 1.11 查询空值

```sql
select * from emp where comm is null
```

### 1.12 处理空值（coalesce）

```sql
select coalesce(comm, 0) from emp
```

### 1.13 搜索模式（like）

```sql
select ename, job from emp where deptno in (10, 20) and (ename like '%I%' or job like '%ER')
```

## 2. 查询结果排序

### 2.1 返回特定查询结果（order by）

```sql
-- asc：升序   desc：降序
select ename, job, sal from emp where deptno = 10 order by sal asc
```

### 2.2 多字段排序

```sql
select empno, deptno, sal, ename, job from emp order by deptno, sal desc
```

### 2.3 子字符串排序

```sql
select ename, job from emp order by substr(job, length(job)-1)
```

### 2.4 混合数据排序

```sql
select data from V order by replace(data,replace(translate(data, '0123456789', '##########'), '#', ''), '')

select data from V order by replace(translate(data, '0123456789', '##########'), '#', '')
```

### 2.4 处理空值（排序）

```sql
select ename, sal, comm, case when comm is null then 0 else 1 end as is null from emp order by is_null desc, comm desc
```

### 2.5 数据条件排序

```sql
select ename, sal, job, comm from emp order by case when job = 'SALESMAN' then comm else sal end
```

## 3. 多表操作

### 3.1 合并多表

```sql
select ename as ename_and_dname, deptno from emp where deptno = 10 union all select '--------', null from t1 union all select dname, deptno from dept
```

### 3.2 合并关联行

```sql
select e.ename, d.loc from emp e, dept d where e.deptno = d.deptno and e.deptno = 10
```

### 3.3 合并两表公共的行

```sql
-- mysql
select e.empno, e.ename, e.job, e.sal, e.deptno from emp e, V where e.ename = v.ename and e.job = v.job and e.sal = v.sal

select e.empno, e.ename, e.job, e.sal, e.deptno from emp e join V on (e.ename = v.ename and e.job = v.job and e.sal = v.sal)

-- postgres
select empno, ename, job, sal, deptno from emp where (ename, job, sal) in (select ename, job, sal from emp intersect select ename, job, sal from V)
```

### 3.4 两表 Except 操作

```sql
-- postgres
select deptno from dept except select deptno from emp

-- mysql
select deptno from where deptno not in (select deptno from emp)
```

### 3.5 两表 left outer join

```sql
select d.* from dept d left outer join emp e on (d.deptno = e.deptno) where e.deptno is null
```

### 3.6 多层 join

```sql
select e.ename, d.loc, eb.received from emp e join dept d on (e.deptno = d.deptno) left join emp_bonus eb on (e.empno = eb.empno) order by 2

select e.ename, d.loc, (select eb.recevied from emp_bonus eb where eb.empno = e.empno) as received from emp e, dept d where e.deptno = d.deptno order by 2
```

### 3.7
