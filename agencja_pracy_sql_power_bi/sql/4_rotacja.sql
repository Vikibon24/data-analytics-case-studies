--rotacja miesięczna: aktywni na koniec miesiąca

--tabela z końcową datą każdego miesiąca
with koniec_mies as (
	select (poczatek_miesiaca + interval '1 month' - interval '1 day')::date as koniec_miesiaca
	from generate_series('2023-12-01'::date, '2026-11-01'::date, '1 month'::interval) as poczatek_miesiaca 
)
select count(vp.id_pracownika) as ilosc_pracownikow,
		km.koniec_miesiaca
from koniec_mies km
left join agencja.vw_pracownicy vp on vp.data_zatrudnienia <= km.koniec_miesiaca and (vp.data_zwolnienia > km.koniec_miesiaca or vp.data_zwolnienia is null) and vp.uwagi is null
group by koniec_miesiaca
order by km.koniec_miesiaca 

--ilość najętych w każdym miesiącu
select count(id_pracownika) as ilosc_pracownikow,
		date_trunc('month', data_zatrudnienia)::date as mies_zatrudnienia
from agencja.vw_pracownicy
where uwagi is null
group by mies_zatrudnienia
order by mies_zatrudnienia asc

----ilość odejść w każdym miesiącu
select count(id_pracownika) as ilosc_pracownikow,
		date_trunc('month', data_zwolnienia)::date as mies_zwolnienia
from agencja.vw_pracownicy
where uwagi is null and data_zwolnienia is not null
group by mies_zwolnienia
order by mies_zwolnienia asc

--współczynnik rotacji % = odejścia ÷ avg aktywnych na koniec poprzedniegi i danego miesiąca × 100.
with koniec_mies as (
	select (poczatek_miesiaca + interval '1 month' - interval '1 day')::date as koniec_miesiaca
	from generate_series('2023-12-01'::date, '2026-11-01'::date, '1 month'::interval) as poczatek_miesiaca 
),
aktywny_miesiac as (
	select count(vp.id_pracownika) as ilosc_pracownikow,
			km.koniec_miesiaca,
			date_trunc('month', km.koniec_miesiaca)::date as miesiac
	from koniec_mies km
	left join agencja.vw_pracownicy vp on vp.data_zatrudnienia <= km.koniec_miesiaca and (vp.data_zwolnienia > km.koniec_miesiaca or vp.data_zwolnienia is null) and vp.uwagi is null
	group by koniec_miesiaca
),
odejscia as (
	select count(id_pracownika) as ilosc_pracownikow,
			date_trunc('month', data_zwolnienia)::date as mies_zwolnienia
	from agencja.vw_pracownicy
	where uwagi is null and data_zwolnienia is not null
	group by mies_zwolnienia
),
rotacja_mies as (
	select coalesce(o.ilosc_pracownikow, 0) as ilosc_zwolnionych,
		   am.ilosc_pracownikow as ilosc_aktywnych,
		   am.miesiac,
		   nullif((lag(am.ilosc_pracownikow) over (order by am.miesiac) + am.ilosc_pracownikow) / 2.0, 0) as srednia_aktywnych,
		   round(
		   			coalesce(o.ilosc_pracownikow, 0) / 
		   			nullif((lag(am.ilosc_pracownikow) over (order by am.miesiac) + am.ilosc_pracownikow) / 2.0, 0)
		   			* 100, 
		   			1
		   		) as mies_rotacja_proc
	from aktywny_miesiac am
	left join odejscia o on am.miesiac = o.mies_zwolnienia 
)
select  extract(year from miesiac) as rok,
		sum(ilosc_zwolnionych) as zwolnieni,
	   round(avg(srednia_aktywnych), 1) as srednia_roczna_aktywnych,
	   round(sum(ilosc_zwolnionych) / nullif(avg(srednia_aktywnych), 0) * 100, 1) as roczna_rotacja
from rotacja_mies 
group by rok
order by rok

--odejścia w ciągu 90 dni, zatrudnieni za 90 dni do 30.11.2026, zwolnieni w ciągu 90 dni

--odejścia za kanałem rekrutacji
select count(vp.id_pracownika) as zatrudnieni,
	   count(vp.id_pracownika) filter (where vp.data_zwolnienia is not null and (vp.data_zwolnienia - vp.data_zatrudnienia) <= 90) as zwolnieni,
	   round(count(vp.id_pracownika) filter (where vp.data_zwolnienia is not null and (vp.data_zwolnienia - vp.data_zatrudnienia) <= 90)::numeric / 
	 		 count(vp.id_pracownika) 
	   		 * 100,
	   		 1
	   	    )
	 		 as rotacja_za_kanalem,
		kr.nazwa_kanalu 
from agencja.vw_pracownicy vp
left join agencja.vw_kandydaci vk on vp.id_pracownika = vk.id_pracownika 
left join agencja.kanaly_rekrutacji kr on vk.id_kanalu = kr.id_kanalu
where vp.uwagi is null and vp.data_zatrudnienia <= '2026-11-30'::date - interval '90 days'
group by nazwa_kanalu
order by rotacja_za_kanalem desc

--odejścia za typem umowy
select count(id_pracownika) as zatrudnieni,
	   count(id_pracownika) filter (where data_zwolnienia is not null and (data_zwolnienia - data_zatrudnienia) <= 90) as zwolnieni,
	   round(count(id_pracownika) filter (where data_zwolnienia is not null and (data_zwolnienia - data_zatrudnienia) <= 90)::numeric / 
	 		 count(id_pracownika) 
	   		 * 100,
	   		 1
	   	    )
	 		 as rotacja_za_umowa,
		typ_umowy 
from agencja.vw_pracownicy 
where uwagi is null and data_zatrudnienia <= '2026-11-30'::date - interval '90 days'
group by typ_umowy 
order by rotacja_za_umowa desc

--odejścia za zakwaterowaniem
select count(id_pracownika) as zatrudnieni,
	   count(id_pracownika) filter (where data_zwolnienia is not null and (data_zwolnienia - data_zatrudnienia) <= 90) as zwolnieni,
	   round(count(id_pracownika) filter (where data_zwolnienia is not null and (data_zwolnienia - data_zatrudnienia) <= 90)::numeric / 
	 		 count(id_pracownika) 
	   		 * 100,
	   		 1
	   	    )
	 		 as rotacja_za_zakwaterowniem,
	   zakwaterowanie 
from agencja.vw_pracownicy 
where uwagi is null and data_zatrudnienia <= '2026-11-30'::date - interval '90 days'
group by zakwaterowanie
order by rotacja_za_zakwaterowniem desc

--rotacja, powody odejść
select count(id_pracownika) as zwolnieni,
	   round(
				count(id_pracownika)::numeric / 
				sum(count(id_pracownika)) over () *
				100,
				1
	 		) as udzial_proc,
		powod_odejscia
from agencja.vw_pracownicy
where data_zwolnienia is not null and uwagi is null
group by powod_odejscia 
order by udzial_proc desc



-------------------------------------------------------------------------------------------------------------------------------------




--1. Rotacja roczna jest bardzo wysoka. W 2025 r. odeszło 240 osób przy średnio 228 aktywnych, czyli rotacja 105%. 
--W 2026 r. (do listopada) było to 471 osób przy średnio 411 aktywnych: 115%. 
--Agencja w ciągu roku wymienia więcej osób, niż średnio zatrudnia. 2024 r. (167%) liczono od bardzo małej bazy, więc trudno go porównywać.
--2. Co trzecia osoba odchodzi w ciągu 90 dni: 398 z 1 122 zatrudnionych (35,5%).
--Kanał: najszybciej odchodzą osoby z Facebooka (52,1%), Urzędu pracy (50,0%) i OLX (39,9%). 
--Najdłużej zostają osoby z agencji partnerskich z Azji (13,8%) i Kolumbii (17,0%) oraz z poleceń (20,1%). Tanie kanały dają dużo ludzi, ale połowa z nich szybko odchodzi.
--Umowa: umowa zlecenie 42,9% wobec umowy o pracę 28,6%.
--Zakwaterowanie: mieszkanie własne 41,2% wobec mieszkania firmowego 31,1%.
--3. Powody odejść (824 osoby): najczęściej inna praca (33,7%), powrót do kraju (21,7%) i niestawienie się do pracy (14,4%). 43 osoby (5,2%) odeszły przez wygaśnięcie dokumentów. 
--Tych odejść można było uniknąć dzięki lepszemu monitorowaniu terminów w dziale legalizacji.
--Rekomendacja: rozwijać polecenia pracowników (niski koszt i niska rotacja), częściej proponować umowę o pracę i mieszkanie firmowe, a w dziale legalizacji wprowadzić alerty o kończących się dokumentach.





























































