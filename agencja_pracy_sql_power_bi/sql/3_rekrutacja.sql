--lejek wg kanału
select * 
from agencja.vw_kandydaci vk 

--ile kandydatów w ogóle
select count(id_kandydata) as kandydat --9932
from agencja.vw_kandydaci vk 

--możliwy status rekrutacji
select distinct status_rekrutacji --W trakcie legalizacji, Rozmowa, Odrzucony, Zrezygnował, Brak kontaktu, Zatrudniony
from agencja.vw_kandydaci vk 

--ile kandydatów na jakim etapie
select count(id_kandydata) as kandydat, --W trakcie legalizacji 62, Rozmowa 6, Odrzucony 3432, Zrezygnował 2577, Brak kontaktu 2532, Zatrudniony 1323
		status_rekrutacji
from agencja.vw_kandydaci vk 
group by status_rekrutacji

--jaki kanał ile zrekrutował kandydatów
select count(vk.id_kandydata) as kandydat, --2(4729), 1(2744), 4(594), 3(506), 8(452), 5(416), 6(322), 7(169)
		vk.id_kanalu,
		kr.nazwa_kanalu
from agencja.vw_kandydaci vk 
left join agencja.kanaly_rekrutacji kr on kr.id_kanalu = vk.id_kanalu 
group by vk.id_kanalu, kr.nazwa_kanalu
order by kandydat desc

--przez jaki kanał ile zatrudnionych
select count(vk.id_kandydata) as kandydat, --2(337), 1(270), 3(192), 5(182), 6(126), 4(90), 7(66), 8(60)
		vk.id_kanalu,
		kr.nazwa_kanalu
from agencja.vw_kandydaci vk 
left join agencja.kanaly_rekrutacji kr on kr.id_kanalu = vk.id_kanalu 
where vk.status_rekrutacji = 'Zatrudniony'
group by vk.id_kanalu, kr.nazwa_kanalu
order by kandydat desc

--przez jaki kanał ile Zrezygnował oraz Brak kontaktu 
select count(vk.id_kandydata) as kandydat, --2(2591), 1(1523), 4(299), 8(226), 3(194), 5(144), 6(86), 7(46)
		vk.id_kanalu,
		kr.nazwa_kanalu
from agencja.vw_kandydaci vk 
left join agencja.kanaly_rekrutacji kr on kr.id_kanalu = vk.id_kanalu 
where vk.status_rekrutacji in ('Zrezygnował', 'Brak kontaktu')
group by vk.id_kanalu, kr.nazwa_kanalu
order by kandydat desc

--kandydaci zatrudnieni oraz konwersja %
select kr.nazwa_kanalu,
		vk.id_kanalu,
		count(vk.id_kandydata) filter(where vk.status_rekrutacji = 'Zatrudniony') as zatrudnieni,
		count(vk.id_kandydata) as kandydaci,
		round(count(vk.id_kandydata) filter(where vk.status_rekrutacji = 'Zatrudniony')::numeric / count(vk.id_kandydata) *100, 2) as konwersja_proc
from agencja.vw_kandydaci vk 
left join agencja.kanaly_rekrutacji kr on kr.id_kanalu = vk.id_kanalu 
group by vk.id_kanalu, kr.nazwa_kanalu
order by konwersja_proc desc

--Najwięcej zatrudnionych dają OLX i Facebook: 270 + 337= 607, czyli 46% wszystkich 1 323 zatrudnionych, mimo tego że ich konwersja wynosi 9,8% oraz 7%.
--44% konwersja w agencji partnerskiej z Ukrainy.
--Agencje partnerskie z Azji i Kolumbii: konwersja ok. 39%
--Polecenia pracowników: konwersja 38%
--OLX i Facebook dają ponad 2700 kandydatów, gdy reszta około 170-600


----------------------------------------------------------------------------------


--time to hire
select  kr.nazwa_kanalu,
		PERCENTILE_CONT(0.5) within group (order by vp.data_zatrudnienia - vk.data_zgloszenia) as mediana_dni_zatrudnienia
from agencja.vw_pracownicy vp
left join agencja.vw_kandydaci vk on vp.id_kandydata = vk.id_kandydata 
left join agencja.kanaly_rekrutacji kr on kr.id_kanalu = vk.id_kanalu 
group by kr.nazwa_kanalu
order by mediana_dni_zatrudnienia desc

--Mediana czasu zatrudnienia wynosi 111-117 dni dla partnerów z Azji oraz Kolumbii. Ten czas prawdopodobnie zależy od oczekiwania na zezwolenie na pracę, wyrobienie wizy oraz dojazd do Polski.
--40 dni na oczekiwanie kandydatów do pracy od partnera z Ukrainy - osoby te mogą wjechać od razu w ramach ruchu bezwizowego albo wyrobić wizę. Czas oczekiwania na kandydata zależy od dostępności kandydata i jego możliwości przyjazdu do Polski.
--Reszta kandydatów zostaje zatrudniona w ciągu 7 -8 dni. Część osób nie potrzebuje zezwoleń. 
--Dla osób, które są w Polsce i potrzebują zezwolenia do pracy zostaje wyrobione oświadczenie o powierzeniu pracy, czas oczekiwania 7 dni. 
--Czas zatrudnienia 7-8 dni wynika najczęściej z potrzeby dojazdu osoby na miejsce pracy, zakwaterowania, wyrobienia orzeczenia lekarskiego, odbycia BHP, załatwienia własnych spraw.


---------------------------------------------------------------------------------


--koszt pozyskania jednego pracownika wg kanału
select *
from agencja.kanaly_rekrutacji kr 

--opłata za 3 lata
select kr.nazwa_kanalu,
		kr.koszt_staly_mies_pln,
		kr.oplata_za_zatrudnienie_pln,
		count(vk.id_pracownika) as pracownik,
		kr.koszt_staly_mies_pln * 36 + kr.oplata_za_zatrudnienie_pln * count(vk.id_pracownika) as koszty,
		round((kr.koszt_staly_mies_pln * 36 + kr.oplata_za_zatrudnienie_pln * count(vk.id_pracownika)) / count(vk.id_pracownika)) as koszty_za_1_pracownika
from agencja.kanaly_rekrutacji kr
left join agencja.vw_kandydaci vk on kr.id_kanalu = vk.id_kanalu
group by kr.nazwa_kanalu,
		kr.koszt_staly_mies_pln,
		kr.oplata_za_zatrudnienie_pln
order by koszty_za_1_pracownika desc

--Agencje partnerskie mają najwyższy koszt pozyskania jednego pracownika: od 800 zł do 3500 zł. Konwersja zatrudnienia od 39% do 44%. 
--Te wskaźniki mówią o wysokich kosztach i wysokich konwersjach.
--Polecenia łączą wysoką konwersję (38%) z niskim kosztem (500 zł) — to najlepsze połączenie wśród wszystkich kanałów.
--Dla reszty kanałów niska konwersja oraz niski koszt za pracownika. Oprócz Urzędu pracy, który nie pobiera opłat za pracownika, najniższy koszt firma ponosi przy Facebooku - 64 zł.
--OLX i Facebook mają niską konwersję, ale dzięki dużej liczbie kandydatów dają 46% wszystkich zatrudnionych przy niskim koszcie



-----------------------------------------------------------------------------------



--zestawienie zatrudnionych osób według narodowości i lat
select * 
from agencja.vw_pracownicy vp 

with liczba_pracownikow_narodowosc as (
	select extract(year from data_zatrudnienia) as rok,
			narodowosc,
			count(id_pracownika) as pracownicy
	from agencja.vw_pracownicy
	where data_zatrudnienia > '2023-12-31'
	group by rok, narodowosc
)
select rok,
		narodowosc,
		pracownicy,
		sum(pracownicy) over (partition by rok) as suma_w_roku,
		round(pracownicy::numeric / sum(pracownicy) over (partition by rok) * 100, 1) as udzial_proc
from liczba_pracownikow_narodowosc 
order by rok asc, udzial_proc desc

--Udział zatrudnionych z Ukrainy w ciągu 2024-2026 rr. spadł, z 64% do 40%, choć liczba zatrudnionych wzrosła z 164 do 256. 
--Udział osób z Białorusi oraz Polski wzrosł o 1,6 i 2 p.p. - z 2,8% do 4,4% oraz z 10% do 12%. 
--Uzbekistan został na tym samym poziomie 2,4%.  Mołdawia zmniejszyła swój udział z 4,7 do 1,7.
--W 2025 roku w ogóle nie było osób z Gruzji - prawdopodobnie weszły nowe przepisy o zatrudnieniu obywateli Gruzji i jest trudna sytuacja z otrzymaniem zezwoleń oraz wiz dla Gruzji.
--Udział pracowników z Azji oraz Kolumbii wzrosł: Kolumbia z 3,9 do 11,2, Nepal z 3,1 do 4,7, Indie z 2,4 do 7, Filipiny z 1,6 do 10,1.
--Właśnie wzrostem pracowników z Azji i Kolumbii można wyjaśnić sytuację ze zmniejszeniem udziału innych krajów.
--Rośnie udział Azji oraz Kolumbii – kanałów, które charakteryzują się najdłuższym czasem rekrutacji (111–117 dni) oraz najwyższymi kosztami (do 3500 PLN). W rezultacie proces pozyskiwania pracowników przez agencję staje się coraz bardziej kosztowny.



-----------------------------------------------------------------------------------



--rekruterzy
select k.id_kandydata,
		k.id_kanalu,
		k.id_rekrutera, 
		k.status_rekrutacji,
		k.id_pracownika,
		pb.imie_nazwisko
from agencja.kandydaci k
left join agencja.pracownicy_biura pb on k.id_rekrutera = pb.id_pracownika_biura 

--ilość kandydatów
select count(k.id_kandydata) as kandydatow, --2 - 3819, 1 - 2294, 3 - 1873, 4 - 1276, 5 - 670
		pb.imie_nazwisko,
		k.id_rekrutera
from agencja.kandydaci k
left join agencja.pracownicy_biura pb on k.id_rekrutera = pb.id_pracownika_biura 
group by k.id_rekrutera, pb.imie_nazwisko
order by kandydatow desc

--ilość zatrudnionych
select count(k.id_kandydata) as kandydatow, --2 - 481, 1 - 320, 3 - 267, 4 - 171, 5 - 84
		pb.imie_nazwisko,
		k.id_rekrutera
from agencja.kandydaci k
left join agencja.pracownicy_biura pb on k.id_rekrutera = pb.id_pracownika_biura 
where k.status_rekrutacji = 'Zatrudniony'
group by k.id_rekrutera, pb.imie_nazwisko
order by kandydatow desc

--konwersja zrekrutowanych i pracujących
select pb.imie_nazwisko,
		vk.id_rekrutera,
		count(vk.id_kandydata) as kandydatow, 
		count(vk.id_kandydata) filter(where  vk.status_rekrutacji = 'Zatrudniony') as pracownik,
		round(count(vk.id_kandydata) filter(where  vk.status_rekrutacji = 'Zatrudniony') / count(vk.id_kandydata):: numeric * 100, 1) as konwersja_proc
from agencja.vw_kandydaci vk
left join agencja.pracownicy_biura pb on vk.id_rekrutera = pb.id_pracownika_biura 
group by vk.id_rekrutera, pb.imie_nazwisko
order by kandydatow desc

--% osób zatrudnionych, które odeszły w ciągu 90 dni od daty zatrudnienia
select  pb.imie_nazwisko,
		vk.id_rekrutera,
		pb.data_zatrudnienia,
		count(vp.id_pracownika) as zatrudn_min_90_dni,
		count(vp.id_pracownika) filter(where vp.data_zwolnienia <= vp.data_zatrudnienia + interval '90 days') as zwoln_do_90_dni,
		round(count(vp.id_pracownika) filter(where vp.data_zwolnienia <= vp.data_zatrudnienia + interval '90 days') / count(vp.id_pracownika)::numeric * 100) as proc_zwolnion
from agencja.vw_pracownicy vp
left join agencja.vw_kandydaci vk on vp.id_kandydata = vk.id_kandydata 
left join agencja.pracownicy_biura pb on vk.id_rekrutera = pb.id_pracownika_biura 
where uwagi is null and vp.data_zatrudnienia <= '2026-11-30'::date - interval '90 days'
group by  pb.imie_nazwisko,
		  vk.id_rekrutera,
		  pb.data_zatrudnienia
order by proc_zwolnion desc

--Najwięcej pracowników zatrudnia rekruter 2 (481 osób), ale jednocześnie ma najwyższy odsetek odejść w ciągu 90 dni: ok. 44%. Prawie co druga zatrudniona przez niego osoba odchodzi przed upływem trzech miesięcy.
--Najlepszą jakość rekrutacji ma rekruter 3: 267 zatrudnionych i tylko ok. 21% odejść w ciągu 90 dni, czyli dwa razy mniej niż rekruter 2.
--Rekruter 5 pracuje od marca 2026, ma najmniej zatrudnionych (84) i wysoki odsetek odejść (ok. 43%). To może wynikać z krótkiego stażu i warto zaplanować dla niego wdrożenie albo mentoring.
--Wniosek: liczba zatrudnionych nie mówi o jakości rekrutacji. Warto oceniać rekruterów nie tylko za liczbę zatrudnień, ale także za to, ile osób zostaje po 90 dniach.




