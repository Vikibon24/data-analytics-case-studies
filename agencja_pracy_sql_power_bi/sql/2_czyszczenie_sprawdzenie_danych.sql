--tablica z pomyłkami
create table agencja.rejestr_problemow
	(problem text, tabela text,liczba_wierszy int, poprawka text)

insert into agencja.rejestr_problemow 
			(problem, tabela, liczba_wierszy, poprawka)
	  values('duplikaty', 'dokumenty', 12, 'w widoku vw_dokumenty zostawiony jeden wiersz z grupy (najmniejsze id_dokumentu')
	  
delete from agencja.rejestr_problemow 
where problem = 'duplicaty'

--sprawdzenie tablicy dokumenty: duplikaty, daty, kompletność
select *
from agencja.dokumenty

--sprawdzanie dat ważności 
select count(*)  
from agencja.vw_dokumenty vd 
where vd.data_waznosci is null and vd.typ_dokumentu = 'Paszport'

--dodanie problemy do tabeli
insert into agencja.rejestr_problemow 
			(problem, tabela, liczba_wierszy, poprawka)
	  values('paszport bez daty waznosci', 'dokumenty', 8, 'nie poprawiono - brak danych')
	  

--sprawdzanie dat
	  select *  
from agencja.vw_dokumenty vd 
where vd.data_waznosci <= vd.data_wydania 
	
--dodanie problemy do tabeli
insert into agencja.rejestr_problemow 
			(problem, tabela, liczba_wierszy, poprawka)
	  values('data waznosci przed data wydania', 'dokumenty', 5, 'nire poprawiono - do sprawdzenia')		

--tworzenie nowej poprawionej view
create view agencja.vw_dokumenty as
select id_dokumentu,	
		id_pracownika,
		typ_dokumentu,
		data_wydania,
		data_waznosci,
		status_dokumentu 
from agencja.dokumenty
where id_dokumentu in (select min(id_dokumentu) from agencja.dokumenty group by id_pracownika,
																				typ_dokumentu,
																				data_wydania,
																				data_waznosci,
																				status_dokumentu)
	  
create or replace view agencja.vw_dokumenty as
select id_dokumentu,	
		id_pracownika,
		typ_dokumentu,
		data_wydania,
		data_waznosci,
		status_dokumentu, 
		case
			when typ_dokumentu = 'Paszport' and data_waznosci is null then 'brak daty waznosci'
			when data_waznosci < data_wydania then 'data waznosci przed data wydania'
		end 
from agencja.dokumenty
where id_dokumentu in (select min(id_dokumentu) from agencja.dokumenty group by id_pracownika,
																				typ_dokumentu,
																				data_wydania,
																				data_waznosci,
																				status_dokumentu)

alter view agencja.vw_dokumenty rename column "case" to uwagi

update agencja.rejestr_problemow 
set poprawka = 'kolumna "uwagi": data waznosci przed data wydania'
where poprawka = 'nie poprawiono - do sprawdzenia' and tabela = 'dokumenty'

update agencja.rejestr_problemow 
set poprawka = 'kolumna "uwagi": brak daty ważności'
where poprawka = 'kolumna "uwagi": nie poprawiono - brak danych'
																				
--sprawdzenie tabeli kandydaci																				
select distinct k.narodowosc 
from agencja.kandydaci k 

select count(*)
from agencja.kandydaci
where narodowosc not in ('Ukraina', 'Indie', 'Polska', 'Białoruś', 'Kolumbia', 'Mołdawia', 'Nepal', 'Gruzja', 'Uzbekistan', 'Filipiny')

--dodanie problemy do tabeli
insert into agencja.rejestr_problemow 
			(problem, tabela, liczba_wierszy, poprawka)
	  values('bledna nazwa kraju', 'kandydaci', 290, 'trim, initcap, case when')

--query z poprawionymi danymi
	  select id_kandydata,	
		data_zgloszenia,
		id_kanalu,
		id_rekrutera,
		case 
			when initcap(trim(narodowosc)) = 'Ukraine' then 'Ukraina'
			when initcap(trim(narodowosc)) = 'Columbia' then 'Kolumbia'
			when initcap(trim(narodowosc)) = 'Philippines' then 'Filipiny'
			else initcap(trim(narodowosc))
		end as narodowosc,
		status_rekrutacji,
		id_pracownika
from agencja.kandydaci

--sprawdzenie na duplikaty 
select count(*),	
  		min(id_kandydata),
  		max(id_kandydata),
		data_zgloszenia,
		id_kanalu,
		id_rekrutera,
		case 
			when initcap(trim(narodowosc)) = 'Ukraine' then 'Ukraina'
			when initcap(trim(narodowosc)) = 'Columbia' then 'Kolumbia'
			when initcap(trim(narodowosc)) = 'Philippines' then 'Filipiny'
			else initcap(trim(narodowosc))
		end as narodowosc,
		status_rekrutacji,
		id_pracownika 
from agencja.kandydaci
where id_pracownika is not null
group by 	
		data_zgloszenia,
		id_kanalu,
		id_rekrutera,
		status_rekrutacji,
		id_pracownika,
		narodowosc
having count(*)>1

--tworzenie poprawionej view
create view agencja.vw_kandydaci as
select  id_kandydata,
		data_zgloszenia,
		id_kanalu,
		id_rekrutera,
		case 
			when initcap(trim(narodowosc)) = 'Ukraine' then 'Ukraina'
			when initcap(trim(narodowosc)) = 'Columbia' then 'Kolumbia'
			when initcap(trim(narodowosc)) = 'Philippines' then 'Filipiny'
			else initcap(trim(narodowosc))
		end as narodowosc,
		status_rekrutacji,
		id_pracownika 
from agencja.kandydaci

--sprawdzenie pracownicy
select *
from agencja.pracownicy

select *
from agencja.pracownicy
where data_zatrudnienia > data_zwolnienia 
																				
insert into agencja.rejestr_problemow 
			(problem, tabela, liczba_wierszy, poprawka)
	  values('data zatrudnienia > daty zwolnienia', 'pracownicy', 4, 'nie poprawiono - do sprawdzenia')	
	  
update agencja.rejestr_problemow 
set poprawka = 'kolumna "uwagi": data zatrudnienia > daty zwolnienia'
where poprawka = 'nie poprawiono - do sprawdzenia'

select *
from agencja.pracownicy
where powod_odejscia  is null and data_zwolnienia is not null
																				
insert into agencja.rejestr_problemow 
			(problem, tabela, liczba_wierszy, poprawka)
	  values('nie został wpisany powód odejscia', 'pracownicy', 6, 'wpisano - brak danych')																					
																				
create view agencja.vw_pracownicy as
select  id_pracownika,
		id_kandydata,
		narodowosc,
		plec,
		data_zatrudnienia,
		data_zwolnienia,
		coalesce(powod_odejscia, 'Brak danych') as powod_odejscia,
		id_klienta,
		typ_umowy,
		zakwaterowanie, 
		stawka_pracownika_pln_h,
		stanowisko
from agencja.pracownicy

create or replace view agencja.vw_pracownicy as
select  id_pracownika,
		id_kandydata,
		narodowosc,
		plec,
		data_zatrudnienia,
		data_zwolnienia,
		coalesce(powod_odejscia, 'Brak danych') as powod_odejscia,
		id_klienta,
		typ_umowy,
		zakwaterowanie, 
		stawka_pracownika_pln_h,
		stanowisko,
		case when data_zatrudnienia > data_zwolnienia then 'data zatrudnienia przed datą zwolnienia' end as uwagi
from agencja.pracownicy
																				
--sprawdzenie zakwaterowanie
select * 
from agencja.zakwaterowanie

select data_od, 
		data_do,
		id_mieszkania,
		id_pracownika
from agencja.zakwaterowanie z 
where z.id_pracownika in (select id_pracownika
							from agencja.zakwaterowanie
							group by id_pracownika
							having count(*) > 1)
order by id_pracownika asc, data_od asc

insert into agencja.rejestr_problemow 
			(problem, tabela, liczba_wierszy, poprawka)
	  values('nakładają się daty zakwaterowania', 'zakwaterowanie', 6, 'wpisano - do sprawdzenia, nakładają się pobyty')	

update agencja.rejestr_problemow 
set poprawka = 'kolumna "uwagi": do sprawdzenia, mieszkanie własne'
where poprawka = 'wpisano - do sprawdzenia, mieszkanie własne'

create view agencja.vw_zakwaterowanie as	
select id_zakwaterowania,
		id_pracownika,
		id_mieszkania,
		data_od, 
		data_do,
		case 
			when id_pracownika in (select id_pracownika
								from agencja.zakwaterowanie
								group by id_pracownika
								having count(*) > 1) 
			then 'do sprawdzenia'
		end as uwagi
from agencja.zakwaterowanie z 
																				
create or replace view agencja.vw_zakwaterowanie as	
select id_zakwaterowania,
		id_pracownika,
		id_mieszkania,
		data_od, 
		data_do,
		case 
			when id_pracownika in (select id_pracownika
								from agencja.zakwaterowanie
								group by id_pracownika
								having count(*) > 1) 
			then 'do sprawdzenia - nakładają się pobyty'
		end as uwagi
from agencja.zakwaterowanie z 			

update agencja.rejestr_problemow 
set poprawka = 'nie poprawiono - do sprawdzenia'
where poprawka = 'nire poprawiono - do sprawdzenia'
																										
update agencja.rejestr_problemow 
set poprawka = '6 osób (12 wierszy), do sprawdzenia, nakładają się pobyty'
where poprawka = 'wpisano - do sprawdzenia, nakładają się pobyty'																				
																				
																				
--mieszkanie własne a osoby w zakwaterowaniu firmowym
select *
from agencja.zakwaterowanie z
left join agencja.pracownicy p on p.id_pracownika = z.id_pracownika
where p.zakwaterowanie = 'Mieszkanie własne'

create or replace view agencja.vw_zakwaterowanie as	
select id_zakwaterowania,
		id_pracownika,
		id_mieszkania,
		data_od, 
		data_do,
		case 
			when id_pracownika in (select id_pracownika
								from agencja.zakwaterowanie
								group by id_pracownika
								having count(*) > 1) 
			then 'do sprawdzenia - nakładają się pobyty'
			when id_pracownika in (select z.id_pracownika
									from agencja.zakwaterowanie z
									left join agencja.pracownicy p on p.id_pracownika = z.id_pracownika
									where p.zakwaterowanie = 'Mieszkanie własne')
			then 'do sprawdzenia, mieszkanie własne'
		end as uwagi
from agencja.zakwaterowanie z 																					
																				
insert into agencja.rejestr_problemow 
			(problem, tabela, liczba_wierszy, poprawka)
	  values('osoba z „mieszkaniem własnym” zakwaterowana w mieszkaniu firmowym', 'zakwaterowanie, pracownicy', 5, 'wpisano - do sprawdzenia, mieszkanie własne')																					
																				
																				
																				
																				
																				
																				
	