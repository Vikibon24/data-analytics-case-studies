--legalizacja
--duplikaty dokumentów dla 1 pracownika
select id_pracownika, typ_dokumentu
from agencja.vw_dokumenty vd 
group by id_pracownika, typ_dokumentu 
having count(*) > 1

--dokumenty aktywnych pracowników, które wygasają za 30/60/90 dni

select vp.id_pracownika,
		vp.narodowosc,
		k.nazwa_klienta,
		vd.typ_dokumentu,
		vd.data_waznosci,
		case 
			when vd.data_waznosci - '2026-11-30'::date < 0 then 'przeterminowany'
			when vd.data_waznosci - '2026-11-30'::date > 90 then 'więcej 90'
			when vd.data_waznosci - '2026-11-30'::date = 90 then '90'
			when vd.data_waznosci - '2026-11-30'::date >= 60 then '60-89'
			when vd.data_waznosci - '2026-11-30'::date >= 30 then '30-59'
			when vd.data_waznosci - '2026-11-30'::date < 30 then '0-29'
			when vd.typ_dokumentu = 'Powiadomienie o powierzeniu pracy' then 'bezterminowo'
			when vd.typ_dokumentu = 'Wniosek o kartę pobytu' then 'wniosek o kartę pobytu'
			when vd.data_waznosci is null then 'brak daty'
		end
		as dni
from agencja.vw_pracownicy vp
left join agencja.vw_dokumenty vd on vd.id_pracownika = vp.id_pracownika 
left join agencja.klienci k on vp.id_klienta = k.id_klienta 
where vp.uwagi is null and vp.data_zwolnienia is null
order by data_waznosci asc, id_pracownika asc

--dokumenty przeterminowane u aktywnych pracowników
with wygasniecie_dokumentow as (
	select vp.id_pracownika,
			vp.narodowosc,
			k.nazwa_klienta,
			vd.typ_dokumentu,
			vd.data_waznosci,
			case 
				when vd.data_waznosci - '2026-11-30'::date < 0 then 'przeterminowany'
				when vd.data_waznosci - '2026-11-30'::date > 90 then 'więcej 90'
				when vd.data_waznosci - '2026-11-30'::date = 90 then '90'
				when vd.data_waznosci - '2026-11-30'::date >= 60 then '60-89'
				when vd.data_waznosci - '2026-11-30'::date >= 30 then '30-59'
				when vd.data_waznosci - '2026-11-30'::date < 30 then '0-29'
				when vd.typ_dokumentu = 'Powiadomienie o powierzeniu pracy' then 'bezterminowo'
				when vd.typ_dokumentu = 'Wniosek o kartę pobytu' then 'wniosek o kartę pobytu'
				when vd.data_waznosci is null then 'brak daty'
			end
			as dni
	from agencja.vw_pracownicy vp
	left join agencja.vw_dokumenty vd on vd.id_pracownika = vp.id_pracownika 
	left join agencja.klienci k on vp.id_klienta = k.id_klienta 
	where vp.uwagi is null and vp.data_zwolnienia is null
)
select id_pracownika,
		typ_dokumentu,
		dni
from wygasniecie_dokumentow
where dni = 'przeterminowany'
order by id_pracownika 

--cudzoziemcy bez ważnego dokumentu pobytowego - wiza D, karta pobytu
select distinct typ_dokumentu
from agencja.vw_dokumenty vd 

with niewazne as (
	select vp.id_pracownika,
			vp.narodowosc,
			vd.typ_dokumentu,
			vd.data_waznosci
	from agencja.vw_pracownicy vp
	left join agencja.vw_dokumenty vd on vd.id_pracownika = vp.id_pracownika 
	where vp.uwagi is null 
					and vp.data_zwolnienia is null 
					and vp.narodowosc not in ('Polska', 'Ukraina')
					and (vd.typ_dokumentu in ('Wiza krajowa D', 'Karta pobytu') and vd.data_waznosci < '2026-11-30'::date)
),
wazne as (
select vp.id_pracownika,
			vp.narodowosc,
			vd.typ_dokumentu,
			vd.data_waznosci
	from agencja.vw_pracownicy vp
	left join agencja.vw_dokumenty vd on vd.id_pracownika = vp.id_pracownika 
	where vp.uwagi is null 
					and vp.data_zwolnienia is null 
					and vp.narodowosc not in ('Polska', 'Ukraina')
					and (vd.typ_dokumentu = 'Wniosek o kartę pobytu'
					or (vd.typ_dokumentu in ('Wiza krajowa D', 'Karta pobytu') and vd.data_waznosci >= '2026-11-30'::date))
),
porowniania_dokumentow as (
	select  n.id_pracownika as pracownik_niewazny,
			w.id_pracownika as pracownik_wazny,
			n.narodowosc,
			n.typ_dokumentu as niewazny_dokument,
			n.data_waznosci as koncowa_data,
			w.typ_dokumentu,
			w.data_waznosci
	from niewazne n
	left join wazne w on n.id_pracownika = w.id_pracownika 
)
select pracownik_niewazny,
		k.nazwa_klienta,
		pk.narodowosc,
		niewazny_dokument,
		koncowa_data
from porowniania_dokumentow pk 
left join agencja.vw_pracownicy vp on vp.id_pracownika = pk.pracownik_niewazny 
left join agencja.klienci k on vp.id_klienta = k.id_klienta 
where pracownik_wazny is null
order by koncowa_data asc

--status ukr do 04.03.2027 po klientach
select count(vp.id_pracownika) as pracownik,
		k.nazwa_klienta
from agencja.vw_pracownicy vp
left join agencja.vw_dokumenty vd on vd.id_pracownika = vp.id_pracownika 
left join agencja.klienci k on vp.id_klienta = k.id_klienta 
where vp.uwagi is null and vp.data_zwolnienia is null and vd.typ_dokumentu = 'Status UKR (PESEL UKR)'
group by k.nazwa_klienta
order by pracownik desc

--status ukr do 04.03.2027 ogółem
select count(vp.id_pracownika) as pracownik
from agencja.vw_pracownicy vp
left join agencja.vw_dokumenty vd on vd.id_pracownika = vp.id_pracownika 
where vp.uwagi is null and vp.data_zwolnienia is null and vd.typ_dokumentu = 'Status UKR (PESEL UKR)'


-----------------------------------------------------------------------------------------------------


--Status UKR — ryzyko jednego dnia
--191 aktywnych pracowników z Ukrainy (38,6% wszystkich 495 aktywnych na 30.11.2026) ma status UKR ważny do 04.03.2027. Wszyscy tracą podstawę legalnego pobytu i pracy tego samego dnia.
--Do tej daty zostały ok. 3 miesiące. Jeśli dział legalizacji ma złożyć dokumenty dla wszystkich, oznacza to ok. 64 sprawy miesięcznie, czyli znacznie więcej niż zwykle.
--Najbardziej zależni od pracowników z Ukrainy są klienci: [klient 1 — X osób], [klient 2 — Y osób]. Dla nich brak legalizacji na czas może oznaczać zatrzymanie pracy na liniach.
--Rekomendacja: od razu zaplanować złożenie wniosków o nową podstawę pobytu (np. kartę pobytu CUKR; należy sprawdzić aktualne przepisy), 
--zacząć od klientów z największą liczbą Ukraińców, co miesiąc monitorować postęp (ilu złożyło wniosek, ilu jeszcze nie) i przygotować klientów na ryzyko braków kadrowych.








create view agencja.vw_dokumenty_niewazne as
with niewazne as (
	select vp.id_pracownika,
			vp.narodowosc,
			vd.typ_dokumentu,
			vd.data_waznosci
	from agencja.vw_pracownicy vp
	left join agencja.vw_dokumenty vd on vd.id_pracownika = vp.id_pracownika 
	where vp.uwagi is null 
					and vp.data_zwolnienia is null 
					and vp.narodowosc not in ('Polska', 'Ukraina')
					and (vd.typ_dokumentu in ('Wiza krajowa D', 'Karta pobytu') and vd.data_waznosci < '2026-11-30'::date)
),
wazne as (
select vp.id_pracownika,
			vp.narodowosc,
			vd.typ_dokumentu,
			vd.data_waznosci
	from agencja.vw_pracownicy vp
	left join agencja.vw_dokumenty vd on vd.id_pracownika = vp.id_pracownika 
	where vp.uwagi is null 
					and vp.data_zwolnienia is null 
					and vp.narodowosc not in ('Polska', 'Ukraina')
					and (vd.typ_dokumentu = 'Wniosek o kartę pobytu'
					or (vd.typ_dokumentu in ('Wiza krajowa D', 'Karta pobytu') and vd.data_waznosci >= '2026-11-30'::date))
),
porowniania_dokumentow as (
	select  n.id_pracownika as pracownik_niewazny,
			w.id_pracownika as pracownik_wazny,
			n.narodowosc,
			n.typ_dokumentu as niewazny_dokument,
			n.data_waznosci as koncowa_data,
			w.typ_dokumentu,
			w.data_waznosci
	from niewazne n
	left join wazne w on n.id_pracownika = w.id_pracownika 
)
select pracownik_niewazny,
		k.nazwa_klienta,
		pk.narodowosc,
		niewazny_dokument,
		koncowa_data
from porowniania_dokumentow pk 
left join agencja.vw_pracownicy vp on vp.id_pracownika = pk.pracownik_niewazny 
left join agencja.klienci k on vp.id_klienta = k.id_klienta 
where pracownik_wazny is null
order by koncowa_data asc



create view agencja.vw_wygasajace_dokumenty as 
select vp.id_pracownika,
		vp.narodowosc,
		k.nazwa_klienta,
		vd.typ_dokumentu,
		vd.data_waznosci,
		case 
			when vd.data_waznosci - '2026-11-30'::date < 0 then 'przeterminowany'
			when vd.data_waznosci - '2026-11-30'::date > 90 then 'więcej 90'
			when vd.data_waznosci - '2026-11-30'::date = 90 then '90'
			when vd.data_waznosci - '2026-11-30'::date >= 60 then '60-89'
			when vd.data_waznosci - '2026-11-30'::date >= 30 then '30-59'
			when vd.data_waznosci - '2026-11-30'::date < 30 then '0-29'
			when vd.typ_dokumentu = 'Powiadomienie o powierzeniu pracy' then 'bezterminowo'
			when vd.typ_dokumentu = 'Wniosek o kartę pobytu' then 'wniosek o kartę pobytu'
			when vd.data_waznosci is null then 'brak daty'
		end
		as dni
from agencja.vw_pracownicy vp
left join agencja.vw_dokumenty vd on vd.id_pracownika = vp.id_pracownika 
left join agencja.klienci k on vp.id_klienta = k.id_klienta 
where vp.uwagi is null and vp.data_zwolnienia is null
order by data_waznosci asc, id_pracownika asc






















