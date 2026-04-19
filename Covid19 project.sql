Select * from PortfolioProject..CovidDeaths
where continent is not null and date is not null
order by 3,4

--Select * from PortfolioProject..CovidVacinations$
--order by 3,4
---- select the data where we are gonna to be using

Select Location,date,total_cases,new_cases,total_deaths,population
from  PortfolioProject..CovidDeaths
where continent is not null and date is not null
order by 3,4

----Looking at total Cases vs total Deaths
---- Show likelihood of dying  if you contact covid in your country 
Select Location, date, total_cases, total_deaths, 
(total_deaths / NULLIF(total_cases,0)) *100 as DeathPercentage
from PortfolioProject..CovidDeaths
where continent is not null and date is not null and location LIKE 'Singapore'
order by 1,2

------ Looking at total cases vs population
------ show what percentage of population got covid
Select Location, date,population,total_cases,
(total_cases /population) *100 as InfectionPercentageOfPopulation
from PortfolioProject..CovidDeaths
where location like 'malay%' and continent is not null and date is not null
order by 1,2

------ Looking at country with highest infection rate

Select Location,population,
MAX (total_cases)as HighestInfectionCount,MAX (total_cases /population) *100 as InfectionPercentageOfPopulation
from PortfolioProject..CovidDeaths
where location like '%pore%'
Group by location,population
order by InfectionPercentageOfPopulation desc

------ Showing country with highest death count

Select Location,population,
MAX (cast(total_deaths as int))as HighestDeathCount --MAX (total_deaths /population) *100 as DeathPercentageOfPopulation
from PortfolioProject..CovidDeaths
--where location like '%pore%'
where continent is not null and date is not null
Group by location,population
order by HighestDeathCount desc

----- Showing continent with highest death count

Select continent,
MAX (cast(total_deaths as int))as HighestDeathCount --MAX (total_deaths /population) *100 as DeathPercentageOfPopulation
from PortfolioProject..CovidDeaths
where continent is not null and date is not null
Group by continent
order by HighestDeathCount desc

----- Showing location with highest death count

Select location,
MAX (cast(total_deaths as int))as HighestDeathCount --MAX (total_deaths /population) *100 as DeathPercentageOfPopulation
from PortfolioProject..CovidDeaths
where continent is null and date is not null
Group by location
order by HighestDeathCount desc

------ Start
Select date, SUM(new_cases) as TotalCases,SUM(new_deaths) as TotalDeaths --Location,date,total_cases,total_deaths,
--(total_deaths / NULLIF( total_cases,0))*100 as DeathPercentage
from PortfolioProject..CovidDeaths
where continent is not null 
and total_cases is not null 
and total_deaths is not null
Group by date
HAVING SUM(new_cases) <> 0
order by 1,2

-----GLOBAL NUMBER
Select 
SUM(new_cases) as TotalCases,
SUM(cast(new_deaths as int)) as TotalDeaths,
(SUM(cast(new_deaths as int)) / NULLIF(SUM(new_cases),0))*100 as DeathPercantage
from PortfolioProject..CovidDeaths
where continent is not null 
--Group By location,continent
HAVING (SUM(cast(new_deaths as int)) / NULLIF(SUM(new_cases),0))*100 <>0  AND
       (SUM(cast(new_deaths as int)) / NULLIF(SUM(new_cases), 0))*100 <= 100  ----to show the percentage rate below or same with 100%

Order By 1,2

----Looking Total Population vs vacinations

    Select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
    SUM(CAST(vac.new_vaccinations AS float)) OVER
    (Partition by dea.location Order by dea.location,dea.date) as RollingPeopleVaccinated
    from PortfolioProject..CovidDeaths as  dea
    Join PortfolioProject..[PortfolioProject..CovidVacinations] as vac
    on dea.Location = vac.location and
    dea.date = vac.date 
    where new_vaccinations is not null and dea.continent is not null
    order by 2,3
    
    --- USE CTE
        With PopulationvsVaccinations (Continent,location,date,population,new_vaccinations,RollingPeopleVaccinated)
        as (
              Select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
        SUM(CAST(ISNULL( vac.new_vaccinations,0) AS float))
        OVER (Partition by dea.location Order by dea.location,dea.date) as RollingPeopleVaccinated 
        from PortfolioProject..CovidDeaths as  dea 
        Join PortfolioProject..[PortfolioProject..CovidVacinations] as vac
        on dea.Location = vac.location and
        dea.date = vac.date 
        where new_vaccinations is not null and dea.continent is not null
        --order by 2,3 
        )
        Select *, (RollingPeopleVaccinated/population) *100 as DosesPerHundred
        From PopulationvsVaccinations
        where location = 'Singapore'

  ---TEMP TABLE
        Drop Table if exists #PercentagePopulationVaccinated
        Create Table #PercentagePopulationVaccinated (
        Continent nvarchar(255),
        Location  nvarchar(255),
        Date datetime,
        Population numeric,
        New_Vaccinations numeric,
        RollingPoepleVaccinated numeric
       )

       Insert into #PercentagePopulationVaccinated

              Select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
        SUM(CAST(ISNULL( vac.new_vaccinations,0) AS float))
        OVER (Partition by dea.location Order by dea.location,dea.date) as RollingPeopleVaccinated 
        from PortfolioProject..CovidDeaths as  dea 
        Join PortfolioProject..[PortfolioProject..CovidVacinations] as vac
        on dea.Location = vac.location and
        dea.date = vac.date 
        where new_vaccinations is not null and dea.continent is not null
        --order by 2,3 
        Select * from #PercentagePopulationVaccinated
      

  -- Create view to show data for later visualizations

  Create view PercentagePopulationVaccinated as

              Select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
        SUM(CAST(ISNULL( vac.new_vaccinations,0) AS float))
        OVER (Partition by dea.location Order by dea.location,dea.date) as RollingPeopleVaccinated 
        from PortfolioProject..CovidDeaths as  dea 
        Join PortfolioProject..[PortfolioProject..CovidVacinations] as vac
        on dea.Location = vac.location and
        dea.date = vac.date 
        where new_vaccinations is not null and dea.continent is not null