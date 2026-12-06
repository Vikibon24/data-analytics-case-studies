select  'pracownicy' as tabela, -- jeden wiersz = jeden pracownik, unikalna kolumna 'id_pracownika'
		count(*) as liczba_wierszy
from agencja.pracownicy p 
union all 
select  'kandydaci' as tabela, --jeden wiersz = jeden kandydat, unikalna kolumna 'id_kandydata'
		count(*) as liczba_wierszy
from agencja.kandydaci k 
union all
select  'dokumenty' as tabela, -- jeden wiersz = jeden dokument dla jednego pracownika, unikalna kolmna 'id_dokumentu'
		count(*) as liczba_wierszy
from agencja.dokumenty d 
union all 
select  'godziny_pracy' as tabela, --jeden wiersz = godziny pracy jednego pracownika w jednym miesącu, unikalna kolumna 'id_pracownika'
		count(*) as liczba_wierszy
from agencja.godziny_pracy gp
union all
select  'zakwaterowanie' as tabela, --jeden wiersz = jeden pobyt jednego pracownika w jednym mieszkaniu, unikalna kolumna 'id_zakwaterowania'
		count(*) as liczba_wierszy
from agencja.zakwaterowanie z
union all
select  'klienci' as tabela, --jeden wiersz = jeden klient, unikalna kolumna 'id_klienta'
		count(*) as liczba_wierszy
from agencja.klienci kl
union all
select  'mieszkania' as tabela, --jeden wiersz = jedno mieszkanie, unikalna kolumna 'id_mieszkania'
		count(*) as liczba_wierszy
from agencja.mieszkania m 
union all
select  'kanaly_rekrutacji' as tabela, --jeden wiersz = jeden kanal, unikalna kolumna 'id_kanalu'
		count(*) as liczba_wierszy
from agencja.kanaly_rekrutacji kr 
union all
select  'pracownicy_biura' as tabela, --jeden wiersz = jeden pracownik_biura, unikalna kolumna 'id_pracownika_biura'
		count(*) as liczba_wierszy
from agencja.pracownicy_biura
union all
select  'dzialy' as tabela, --jeden wiersz = jeden dział, unikalna kolumna 'id_dzialu'
		count(*) as liczba_wierszy
from agencja.dzialy d 


--ilu pracowników było aktywnych na dzień 31.12.2024, 31.12.2025 i 30.11.2026? 
--pracownik zwolniony w dniu 31.12.2024, 31.12.2025 i 30.11.2026 - nie jest liczony jako akywny w dniu 31.12.2024, 31.12.2025 i 30.11.2026?
select sum(
		case when data_zatrudnienia <= '2026-11-30' and (data_zwolnienia > '2026-11-30' or data_zwolnienia is null) then 1 else 0 end) as aktywni_2026,
		sum(
		case when data_zatrudnienia < '2026-01-01' and (data_zwolnienia > '2025-12-31' or data_zwolnienia is null) 
		     then 1 else 0 end) as aktywni_2025,
		sum(
		case when data_zatrudnienia < '2025-01-01' and (data_zwolnienia > '2024-12-31' or data_zwolnienia is null) 
			 then 1 else 0 end) as aktywni_2024
from agencja.pracownicy 

--with filter
select count(*) filter(where data_zatrudnienia <= '2026-11-30' and (data_zwolnienia > '2026-11-30' or data_zwolnienia is null)) as aktywni_2026,
		count(*) filter(where data_zatrudnienia < '2026-01-01' and (data_zwolnienia > '2025-12-31' or data_zwolnienia is null)) as aktywni_2025,
		count(*) filter(where data_zatrudnienia < '2025-01-01' and (data_zwolnienia > '2024-12-31' or data_zwolnienia is null)) as aktywni_2024
from agencja.pracownicy 






















































