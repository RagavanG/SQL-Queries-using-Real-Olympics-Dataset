
--1. How many olympics games have been held?
select count(distinct games) games from athlete_events

--2. List down all Olympics games held so far.

select distinct year,season, city, games from athlete_events
--3. Mention the total no of nations who participated in each olympics game?

select games ,count(distinct a.NOC) from athlete_events a
inner join noc_regions n on a.NOC=n.NOC
group by Games
select * from noc_regions
--4.Which year saw the highest and lowest no of countries participating in olympics?
select distinct 
concat(FIRST_VALUE(games) over(order by country desc),' - ',FIRST_VALUE(country) over(order by country desc))
highest_country,
concat(FIRST_VALUE(games) over(order by country),' - ',FIRST_VALUE(country) over(order by country))
lowest_country

from (
select Games, count(distinct noc) country from athlete_events
group by Games)A


--5.Which nation has participated in all of the olympic games?
select  Team, count(distinct games) num from athlete_events
group by Team
having count(distinct games)=(select count(distinct games) from athlete_events)
order by Team

--6.Identify the sport which was played in all summer olympics.
select Sport,count(distinct games) no_of_games,
(select count(distinct Games)  from athlete_events
where Season='Summer' ) total_games
from athlete_events
where Season='Summer'
group by Sport
having count(distinct games)=(
select count(distinct Games) cnt from athlete_events
where Season='Summer'
group by Season)

--7.Which Sports were just played only once in the olympics?
select Sport,count(distinct games) no_of_games,max(Games) games
from athlete_events
group by Sport
having count(distinct games)=1
order by Sport


--8.Fetch the total no of sports played in each olympic games.

select games, count(sport) cnt_sports from (
select distinct games, sport from athlete_events)
a
group by Games
order by cnt_sports desc,Games
--9.Fetch details of the oldest athletes to win a gold medal.
select * from athlete_events 
where medal='Gold' and  age =(select max(age) from athlete_events where medal='Gold')



--10.Find the Ratio of male and female athletes participated in all olympic games.
with cte as (select sex , count(1) cnt
from athlete_events
group by Sex)
,rk as ( select *, ROW_NUMBER() over(order by cnt) rk from cte )
,min_rk as ( select * from rk where sex='F')
,max_rk as ( select * from rk where Sex='M')
select CONCAT(1,':',cast(round(max_rk.cnt*1.0/min_rk.cnt*1.0,2) as decimal(10,2))) ratio from min_rk,max_rk
--11.Fetch the top 5 athletes who have won the most gold medals.
select name ,team, cnt from (
select Name,team,count(1) cnt, dense_rank() over(order by count(1) desc) rk from athlete_events
where Medal='Gold'
group by Name,Team)A
where rk<6
order by cnt desc
--12.Fetch the top 5 athletes who have won the most medals (gold/silver/bronze).
select name,team , cnt from (
select name,team,count(Medal) cnt, dense_rank() over(order by count(1) desc) rk from athlete_events 
where Medal<>'NA'
group by Name,Team)A
where rk<=5
order by cnt desc

--13.Fetch the top 5 most successful countries in olympics. Success is defined by no of medals won.
select * from (
select n.region, count(*) cnt, DENSE_RANK() over(order by count(*) desc) rk 
from athlete_events a
inner join noc_regions n on a.noc=n.noc
where Medal<>'NA'
group by n.region)A
where rk<=5
order by rk 

--14.List down total gold, silver and broze medals won by each country.

select n.region,
sum(case when Medal='Gold' then 1 else 0 end) Gold ,
sum(case when Medal='Silver' then 1 else 0 end) Silver ,
sum(case when Medal='Bronze' then 1 else 0 end) Bronze 
from athlete_events a
inner join noc_regions n on a.noc=n.noc
where Medal<>'NA'
group by n.region
order by Gold desc,Silver desc,Bronze desc

--15.List down total gold, silver and broze medals won by each country corresponding to each olympic games.

select games, n.region,

sum(case when Medal='Gold' then 1 else 0 end) Gold ,
sum(case when Medal='Silver' then 1 else 0 end) Silver ,
sum(case when Medal='Bronze' then 1 else 0 end) Bronze 
from athlete_events a
inner join noc_regions n on a.noc=n.noc
where Medal<>'NA'
group by Games ,n.region
order by Games ,n.region

--16.Identify which country won the most gold, most silver and most bronze medals in each olympic games.
 
 
 with cte as (
 select games, region,
 
sum(case when Medal='Gold' then 1 else 0 end) Gold ,
sum(case when Medal='Silver' then 1 else 0 end) Silver ,
sum(case when Medal='Bronze' then 1 else 0 end) Bronze 
from athlete_events a
inner join noc_regions n on a.noc=n.noc
where Medal<>'NA'
group by Games ,region
)
,cte1 as (select   games, region, MAX(gold) gold, max(silver) silver, max(bronze) bronze
  from cte 
group by Games , region)
select distinct Games,
 
 concat(first_value(region) over(partition by games order  by gold desc) 
 ,'-',first_value(gold) over(partition by games order  by gold desc) )Gold ,
  concat(first_value(region) over(partition by games order  by silver desc) 
 ,'-',first_value(silver) over(partition by games order  by silver desc)) silver ,
  concat(first_value(region) over(partition by games order  by bronze desc) 
 ,'-',first_value(bronze) over(partition by games order  by bronze desc)) bronze 
 from  cte1
  
order by Games



--17.Identify which country won the most gold, most silver, most bronze medals and the most medals
--in each olympic games.
with cte as (
 select games, region,
 
sum(case when Medal='Gold' then 1 else 0 end) Gold ,
sum(case when Medal='Silver' then 1 else 0 end) Silver ,
sum(case when Medal='Bronze' then 1 else 0 end) Bronze ,
sum(case when medal<>'NA' then 1 else 0 end) medal
from athlete_events a
inner join noc_regions n on a.noc=n.noc
where Medal<>'NA'
group by Games ,region
)
,cte1 as (select   games, region, MAX(gold) gold, max(silver) silver, max(bronze) bronze, max(medal) medal
  from cte 
group by Games , region)
select distinct Games,
 
 concat(first_value(region) over(partition by games order  by gold desc) 
 ,'-',first_value(gold) over(partition by games order  by gold desc) )Gold ,
  concat(first_value(region) over(partition by games order  by silver desc) 
 ,'-',first_value(silver) over(partition by games order  by silver desc)) silver ,
  concat(first_value(region) over(partition by games order  by bronze desc) 
 ,'-',first_value(bronze) over(partition by games order  by bronze desc)) bronze ,
   concat(first_value(region) over(partition by games order  by medal desc) 
 ,'-',first_value(medal) over(partition by games order  by medal desc)) medal 
 from  cte1
  
order by Games





--18.Which countries have never won gold medal but have won silver/bronze medals?
select * from (
 select  region,
 
sum(case when Medal='Gold' then 1 else 0 end) Gold ,
sum(case when Medal='Silver' then 1 else 0 end) Silver ,
sum(case when Medal='Bronze' then 1 else 0 end) Bronze 
from athlete_events a
inner join noc_regions n on a.noc=n.noc
where Medal<>'NA'
group by region
)A
where Gold=0 and (Silver>0 or Bronze>0)
order by gold desc, silver desc, Bronze desc

	






--19.In which Sport/event, India has won highest medals.

select  top 1 Sport, count(medal) cnt from athlete_events a
where Team='India' and Medal<>'NA'
group by Sport
order by cnt desc

--20.Break down all olympic games where india won medal for Hockey and how many medals in each olympic games.
select team,sport,games, 
count(1)  total_medals
 from athlete_events a
where Team='India' and Medal<>'NA' and Sport='Hockey'
group by team,sport,Games
order by total_medals desc
