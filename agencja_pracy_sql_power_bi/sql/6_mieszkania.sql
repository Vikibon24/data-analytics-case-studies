--mieszkania, zakwaterowanie, koszty

select *
from agencja.vw_zakwaterowanie
where (uwagi not like '%własne%' or uwagi is null) 
		and data_od <= '2026-11-30' 
		and (data_do > '2026-11-30' or data_do is null)
order by data_od desc

select sum(liczba_miejsc)
from agencja.mieszkania

--puste miejsca, koszty, %
with zajete as (
	select id_mieszkania,
			count(id_pracownika) as zajete_miejsca
	from agencja.vw_zakwaterowanie
	where (uwagi not like '%własne%' or uwagi is null) 
				and data_od <= '2026-11-30' 
				and (data_do > '2026-11-30' or data_do is null)
	group by id_mieszkania
)
select m.id_mieszkania,
		m.miasto, 
		m.adres,
		liczba_miejsc,
		coalesce(z.zajete_miejsca, 0) as zajete,
		liczba_miejsc - coalesce(z.zajete_miejsca, 0) as wolne,
		case
			when round(m.koszt_najmu_mies_pln / liczba_miejsc * (liczba_miejsc - coalesce(z.zajete_miejsca, 0))) < 0 then 0
			else round(m.koszt_najmu_mies_pln / liczba_miejsc * (liczba_miejsc - coalesce(z.zajete_miejsca, 0)))
		end as koszt_najmu,
		round((coalesce(z.zajete_miejsca, 0) / liczba_miejsc::numeric), 3) * 100 as oblozenie_proc
from agencja.mieszkania m
left join zajete z on z.id_mieszkania = m.id_mieszkania
order by oblozenie_proc  desc

--ilość miejsc, zajete, wolne, koszt, obłożenie - group by miasto 
with zajete as (
	select id_mieszkania,
			count(id_pracownika) as zajete_miejsca
	from agencja.vw_zakwaterowanie
	where (uwagi not like '%własne%' or uwagi is null) 
				and data_od <= '2026-11-30' 
				and (data_do > '2026-11-30' or data_do is null)
	group by id_mieszkania
),
koszty as (
	select m.id_mieszkania,
			m.miasto, 
		 	m.adres,
			liczba_miejsc,
			coalesce(z.zajete_miejsca, 0) as zajete,
			liczba_miejsc - coalesce(z.zajete_miejsca, 0) as wolne,
			case
				when round(m.koszt_najmu_mies_pln / liczba_miejsc * (liczba_miejsc - coalesce(z.zajete_miejsca, 0))) < 0 then 0
				else round(m.koszt_najmu_mies_pln / liczba_miejsc * (liczba_miejsc - coalesce(z.zajete_miejsca, 0)))
			end as koszt_najmu,
			round((coalesce(z.zajete_miejsca, 0) / liczba_miejsc::numeric), 2) * 100 as oblozenie_proc
	from agencja.mieszkania m
	left join zajete z on z.id_mieszkania = m.id_mieszkania
)
select 	miasto,
		sum(liczba_miejsc) as miejsca,
		sum(zajete) as zajete,
		sum(wolne) as wolne,
		sum(koszt_najmu) as koszt_pustych,
		round(sum(zajete) / sum(liczba_miejsc), 3) * 100 as oblozenie
from koszty
group by miasto
order by oblozenie desc
		


------------------------------------------------------------------------------------------------------------------------------------


--Mieszkania — obłożenie na 30.11.2026
--Agencja ma 372 miejsca w 44 mieszkaniach; zajętych jest 314 (obłożenie 84,4%). Za puste łóżka firma płaci ok. 43 600 zł miesięcznie, czyli ok. 523 000 zł rocznie.
--Brakuje miejsc w Krakowie: obłożenie 92,5%, a mieszkanie 1 jest przepełnione (7 osób na 6 miejsc; do sprawdzenia pobyt pracownika 2254). 
--Gliwice też są blisko pełnego obłożenia (89,6%).
--Najwięcej pustych miejsc jest w Bielsku-Białej (74,0%) i Tarnowie (79,3%). Te dwa miasta to razem ok. 19 400 zł miesięcznie, czyli 44% kosztu pustych łóżek.
--Rekomendacja: nowych pracowników w Bielsku-Białej i Tarnowie kwaterować najpierw w istniejących mieszkaniach; rozważyć rezygnację z jednego mieszkania w tych miastach; 
--w Krakowie zaplanować dodatkowe miejsca, zanim przyjdą nowi pracownicy.





CREATE VIEW agencja.vw_oblozenie AS 
with zajete as (
	select id_mieszkania,
			count(id_pracownika) as zajete_miejsca
	from agencja.vw_zakwaterowanie
	where (uwagi not like '%własne%' or uwagi is null) 
				and data_od <= '2026-11-30' 
				and (data_do > '2026-11-30' or data_do is null)
	group by id_mieszkania
),
koszty as (
	select m.id_mieszkania,
			m.miasto, 
		 	m.adres,
			liczba_miejsc,
			coalesce(z.zajete_miejsca, 0) as zajete,
			liczba_miejsc - coalesce(z.zajete_miejsca, 0) as wolne,
			case
				when round(m.koszt_najmu_mies_pln / liczba_miejsc * (liczba_miejsc - coalesce(z.zajete_miejsca, 0))) < 0 then 0
				else round(m.koszt_najmu_mies_pln / liczba_miejsc * (liczba_miejsc - coalesce(z.zajete_miejsca, 0)))
			end as koszt_najmu,
			round((coalesce(z.zajete_miejsca, 0) / liczba_miejsc::numeric), 2) * 100 as oblozenie_proc
	from agencja.mieszkania m
	left join zajete z on z.id_mieszkania = m.id_mieszkania
)
select 	miasto,
		sum(liczba_miejsc) as miejsca,
		sum(zajete) as zajete,
		sum(wolne) as wolne,
		sum(koszt_najmu) as koszt_pustych,
		round(sum(zajete) / sum(liczba_miejsc), 3) * 100 as oblozenie
from koszty
group by miasto
order by oblozenie desc
		



create view agencja.vw_mieszkania as 
with zajete as (
	select id_mieszkania,
			count(id_pracownika) as zajete_miejsca
	from agencja.vw_zakwaterowanie
	where (uwagi not like '%własne%' or uwagi is null) 
				and data_od <= '2026-11-30' 
				and (data_do > '2026-11-30' or data_do is null)
	group by id_mieszkania
)
select m.id_mieszkania,
		m.miasto, 
		m.adres,
		liczba_miejsc,
		coalesce(z.zajete_miejsca, 0) as zajete,
		liczba_miejsc - coalesce(z.zajete_miejsca, 0) as wolne,
		case
			when round(m.koszt_najmu_mies_pln / liczba_miejsc * (liczba_miejsc - coalesce(z.zajete_miejsca, 0))) < 0 then 0
			else round(m.koszt_najmu_mies_pln / liczba_miejsc * (liczba_miejsc - coalesce(z.zajete_miejsca, 0)))
		end as koszt_najmu,
		round((coalesce(z.zajete_miejsca, 0) / liczba_miejsc::numeric), 3) * 100 as oblozenie_proc
from agencja.mieszkania m
left join zajete z on z.id_mieszkania = m.id_mieszkania
order by oblozenie_proc  desc

