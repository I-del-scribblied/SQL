select 
* 
from CovidDeaths 
where continent is not null
order by 3,4 

--select 
--* 
--from Vaccinations 
--order by 3,4

--Select data that we are going to be using
select location, date , total_cases, new_cases,total_deaths,population
from CovidDeaths
order by 1,2 

--Looking at total cases Vs Total Deaths
--Shows likelihood of dying if you contract covid in your country
select location, date , total_cases, total_deaths,(total_deaths/total_cases)*100 
as deathPercentage
from CovidDeaths
where location like '%States%'
order by 1,2 

--Looking at total Cases vs population
--shows what percentage of population got covid
select location, date , total_cases, population,(total_cases/population)*100 
as CovidPercentagePopulation
from CovidDeaths
--where location like '%States%'
order by 1,2 

--Looking at Countries with highest Infection rate compared to population
select location,population, MAX(total_cases) as highest_Case,MAX((total_cases/population))*100 
as PercentPopulationInfected
from CovidDeaths
--where location like '%States%'
group by location,population
order by PercentPopulationInfected desc 

--showing countries with Highest Death count per population
select location,max(cast(total_deaths as int)) as totaldeathcount
from CovidDeaths
--where location like '%States%'
where continent is not null
group by location
order by totaldeathcount desc 

--let's break things down by continent 
select continent, max(cast(total_deaths as int)) as totaldeathCount
from CovidDeaths
where continent is not null 
group by continent
order by totaldeathCount desc



--Showing contintents with highest death count per population
select continent, max(cast(total_deaths as int)) as totaldeathCount
from CovidDeaths
--where location like '%States%'
where continent is not null 
group by continent
order by totaldeathCount desc 


-- Global Numbers 
select sum(new_cases) as total_cases,sum(cast(new_deaths as int))as total_deaths,sum(cast(new_deaths as int))/sum(new_cases)*100
as deathpercentage
from CovidDeaths
--where location like '%states%'
where continent is not null
--group by date
order by 1,2 

--Looking at total Population Vs Vaccinations
--use cte
with PopvsVac(continent,location,date,population, new_vaccinations,
RollingPeopleVaccinated)
as
(
select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations
,sum(cast(vac.new_vaccinations as int))over(partition by dea.location order by dea.location,
dea.date) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
from CovidDeaths dea
join Vaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order by 2,3
)
select * ,(RollingPeopleVaccinated/population)*100
from PopvsVac

--temp table

create table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_Vaccinations numeric ,
RollingPeopleVaccinated numeric
)
insert into #PercentPopulationVaccinated
select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations
,sum(cast(vac.new_vaccinations as int))over(partition by dea.location order by dea.location,
dea.date) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
from CovidDeaths dea
join Vaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order by 2,3 

select * ,(RollingPeopleVaccinated/population)*100
from #PercentPopulationVaccinated


--creating view to store data for later visualization
create view PercentPopulationVaccinated as
select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations
,sum(cast(vac.new_vaccinations as int))over(partition by dea.location order by dea.location,
dea.date) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
from CovidDeaths dea
join Vaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order by 2,3 
select * 
from PercentPopulationVaccinated