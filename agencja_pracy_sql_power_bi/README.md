# WorkBridge Agencja Pracy — Rekrutacja, rotacja, legalizacja i mieszkania

## Narzędzia
- **SQL (PostgreSQL w chmurze Neon, DBeaver):** JOIN, CTE, podzapytania, CASE WHEN, COUNT … FILTER, funkcje okna (LAG, SUM … OVER), generate_series, PERCENTILE_CONT, views
- **Power BI:** Power Query, model danych z tabelą kalendarza, DAX (CALCULATE, USERELATIONSHIP, REMOVEFILTERS, AVERAGEX, MEDIANX, DATEDIFF, HASONEVALUE), formatowanie warunkowe, nawigacja między stronami

## O projekcie

WorkBridge to agencja pracy tymczasowej, która działa od grudnia 2023 r. Zatrudnia Polaków i cudzoziemców (Ukraina, Białoruś, Gruzja, Mołdawia, Uzbekistan, Kolumbia, Filipiny, Indie, Nepal) i kieruje ich do 8 klientów (produkcja, logistyka, przetwórstwo, budownictwo). Agencja ma własne mieszkania dla pracowników.

Przeanalizowałam dane z 3 lat (01.12.2023 – 30.11.2026): 9 932 zgłoszenia kandydatów, 1 323 pracowników, 4 903 dokumenty i 44 mieszkania. **Data raportu: 30.11.2026.**

Pytania zarządu:
- **Kierownik rekrutacji:** „Które kanały dają pracowników, którzy zostają, a które tylko kosztują?”
- **Kierownik legalizacji:** „Które dokumenty wygasają w najbliższych miesiącach? Czy ktoś pracuje bez ważnego dokumentu?”
- **Kierownik zakwaterowania:** „Ile płacimy za puste łóżka? Gdzie brakuje miejsc?”

---

## Najważniejsze wnioski

### 1. Rekrutacja: dużo kandydatów nie znaczy dobrych pracowników
- Konwersja kandydat → pracownik wynosi **13,3%** (1 323 z 9 932).
- **Facebook i OLX** dają najwięcej kandydatów (4 729 i 2 744) i **46% wszystkich zatrudnionych** (337 + 270 = 607), ale mają najniższą konwersję (7,1% i 9,8%).
- **Agencje partnerskie** (Ukraina, Azja, Kolumbia) mają konwersję 39–44%, ale są najdroższe: **800–3 500 zł** za jednego pracownika. Rekrutacja z Azji i Kolumbii trwa najdłużej: mediana **111–117 dni** (zezwolenie na pracę, wiza, przyjazd). Pozostałe kanały: 7–8 dni.
- **Polecenia pracowników** łączą wysoką konwersję (37,9%) z niskim kosztem (500 zł). To najlepsze połączenie wśród wszystkich kanałów.
- Rekruterzy: najwięcej osób zatrudnia Katarzyna C. (481), ale ok. **44%** jej pracowników odchodzi w ciągu 90 dni. Olena D. zatrudniła 267 osób i ma najniższy odsetek odejść: ok. **21%**. Liczba zatrudnionych nie mówi o jakości rekrutacji.

### 2. Struktura zatrudnienia się zmienia
- Udział pracowników z Ukrainy spadł z **64% (2024)** do **40% (2026)**, choć ich liczba wzrosła ze 164 do 256.
- Rośnie udział Kolumbii (3,9% → 11,2%), Filipin (1,6% → 10,1%) i Indii (2,4% → 7,0%), czyli kanałów z najdłuższą i najdroższą rekrutacją. Pozyskanie pracownika staje się coraz droższe.

### 3. Rotacja jest bardzo wysoka
- Rotacja roczna: **154% (2024)**, **102% (2025)**, **113% (2026, 11 miesięcy)**. W ciągu roku agencja traci więcej osób, niż średnio zatrudnia.
- **35,5%** osób odchodzi w ciągu 90 dni (398 z 1 122).
- Kanał: Facebook **52,1%**, Urząd pracy 50,0%, OLX 39,9%; najmniej: Azja **13,8%**, Kolumbia 17,0%, polecenia 20,1%.
- Umowa: umowa zlecenie **42,9%**, umowa o pracę **28,6%**.
- Zakwaterowanie: mieszkanie własne **41,2%**, mieszkanie firmowe **31,1%**.
- Powody odejść (824 osoby): inna praca 33,7%, powrót do kraju 21,7%, niestawienie się do pracy 14,4%, **warunki pracy 12,7%**, **wygaśnięcie dokumentów 5,2% (43 osoby)**. Na te dwa ostatnie powody agencja ma bezpośredni wpływ.

### 4. Legalizacja: największe ryzyko prawne
- **23 aktywnych cudzoziemców nie ma ważnego dokumentu pobytowego** (wiza, karta pobytu ani złożony wniosek). Przeterminowana wiza to problem tylko wtedy, gdy nie ma nowego dokumentu: 38 innych osób z przeterminowaną wizą ma już kartę pobytu albo wniosek.
- **25 przeterminowanych dokumentów do pracy:** 16 badań lekarskich, 6 zezwoleń typ A, 3 oświadczenia.
- W ciągu 30 dni wygasa **20 dokumentów**, w ciągu 30–59 dni **10**, w ciągu 60–89 dni **20**.
- **191 pracowników z Ukrainy (38,6% wszystkich 495 aktywnych)** ma status UKR ważny do **04.03.2027**. Wszyscy tracą podstawę pobytu tego samego dnia. Do tej daty zostały ok. 3 miesiące, czyli ok. 64 sprawy miesięcznie dla działu legalizacji.

### 5. Mieszkania: płacimy za puste łóżka
- Agencja ma **372 miejsca**, zajętych jest **314** (obłożenie **84,4%**). Puste łóżka kosztują **43 607 zł miesięcznie** (ok. 523 000 zł rocznie).
- **Brakuje miejsc w Krakowie** (92,5%) i w Gliwicach (89,6%).
- **Najwięcej pustych miejsc jest w Bielsku-Białej (74,0%) i Tarnowie (79,3%)**: razem ok. 19 400 zł miesięcznie, czyli 44% kosztu pustych łóżek.
- Mieszkanie przy ul. Ogrodowej 26/26 w Krakowie jest przepełnione (7 osób na 6 miejsc), ale jedna z tych osób została zwolniona 25.11.2026 i nadal jest przypisana do mieszkania. Do sprawdzenia.

**Rekomendacje:**
1. Rozwijać polecenia pracowników: niski koszt i niska rotacja.
2. Ograniczyć rekrutację przez Facebook albo lepiej sprawdzać kandydatów: co drugi odchodzi w ciągu 90 dni.
3. Częściej proponować umowę o pracę i mieszkanie firmowe: rotacja jest wtedy niższa.
4. Od razu zająć się 23 osobami bez dokumentu pobytowego i zaplanować legalizację 191 osób ze statusem UKR przed 04.03.2027.
5. Wprowadzić automatyczne alerty o kończących się dokumentach: 43 osoby odeszły przez wygaśnięcie dokumentów.
6. Dopasować liczbę miejsc w mieszkaniach do zapotrzebowania klientów w każdym mieście: sprawdzić z klientami plany zatrudnienia w Bielsku-Białej i Tarnowie. Jeśli zapotrzebowanie nie wzrośnie, rozważyć rezygnację z części mieszkań. W Krakowie zaplanować dodatkowe miejsca przed nowymi zatrudnieniami.

---

## Dane

Schemat `agencja` w PostgreSQL, 10 tabel:

| Tabela | Wiersze | Jeden wiersz to… |
|---|---|---|
| `kandydaci` | 9 932 | jedno zgłoszenie kandydata |
| `pracownicy` | 1 323 | jeden pracownik |
| `dokumenty` | 4 903 | jeden dokument jednego pracownika |
| `godziny_pracy` | 9 171 | godziny jednego pracownika w jednym miesiącu |
| `zakwaterowanie` | 774 | jeden pobyt jednego pracownika w jednym mieszkaniu (od–do) |
| `mieszkania` | 44 | jedno mieszkanie |
| `pracownicy_biura` | 17 | jeden pracownik biura |
| `kanaly_rekrutacji` | 8 | jeden kanał |
| `klienci` | 8 | jeden klient |
| `dzialy` | 6 | jeden dział |

```mermaid
erDiagram
    kanaly_rekrutacji ||--o{ kandydaci : "id_kanalu"
    pracownicy_biura ||--o{ kandydaci : "id_rekrutera"
    dzialy ||--o{ pracownicy_biura : "id_dzialu"
    kandydaci ||--o| pracownicy : "id_kandydata"
    klienci ||--o{ pracownicy : "id_klienta"
    pracownicy ||--o{ dokumenty : "id_pracownika"
    pracownicy ||--o{ godziny_pracy : "id_pracownika"
    pracownicy ||--o{ zakwaterowanie : "id_pracownika"
    mieszkania ||--o{ zakwaterowanie : "id_mieszkania"

    kanaly_rekrutacji { int id_kanalu PK }
    dzialy { int id_dzialu PK }
    pracownicy_biura { int id_pracownika_biura PK
                       int id_dzialu FK }
    kandydaci { int id_kandydata PK
                int id_kanalu FK
                int id_rekrutera FK }
    klienci { int id_klienta PK }
    pracownicy { int id_pracownika PK
                 int id_kandydata FK
                 int id_klienta FK }
    dokumenty { int id_dokumentu PK
                int id_pracownika FK }
    godziny_pracy { int id_pracownika PK
                    date miesiac PK }
    mieszkania { int id_mieszkania PK }
    zakwaterowanie { int id_zakwaterowania PK
                     int id_pracownika FK
                     int id_mieszkania FK }
```

**Problemy z danymi, które znalazłam** (zapisane w tabeli `rejestr_problemow`):

| Problem | Tabela | Wiersze | Co zrobiłam |
|---|---|---|---|
| Różne zapisy narodowości (UKRAINA, Ukraine, Philippines…) | kandydaci | 290 | Ujednolicone w widoku (TRIM, INITCAP, CASE) |
| Duplikaty dokumentów | dokumenty | 12 | W widoku zostaje jeden wiersz z grupy |
| Paszport bez daty ważności | dokumenty | 8 | Oznaczone „do sprawdzenia” |
| Data ważności przed datą wydania | dokumenty | 5 | Oznaczone „do sprawdzenia” |
| Data zwolnienia przed datą zatrudnienia | pracownicy | 4 | Oznaczone, nie liczone w analizie |
| Zwolniony bez powodu odejścia | pracownicy | 6 | „Brak danych” |
| Nakładające się pobyty w mieszkaniach | zakwaterowanie | 6 osób (12 wierszy) | Oznaczone „do sprawdzenia” |
| „Mieszkanie własne”, a osoba mieszka w mieszkaniu firmowym | zakwaterowanie, pracownicy | 5 | Oznaczone, nie liczone w obłożeniu |

Oryginalnych tabel nie zmieniałam. Wszystkie poprawki są w widokach `vw_...`.

---

## Kroki

1. **Model danych:** diagram ER, liczba wierszy, co jest jednym wierszem w każdej tabeli, liczba aktywnych pracowników na koniec każdego roku (144 → 334 → 495).
2. **Jakość danych:** profilowanie każdej tabeli, rejestr problemów, czyste widoki.
3. **Rekrutacja:** lejek, konwersja, mediana czasu zatrudnienia i koszt pozyskania wg kanału; struktura narodowości wg roku; jakość pracy rekruterów.
4. **Rotacja:** aktywni na koniec każdego miesiąca (generate_series), przyjęcia, odejścia, rotacja; odejścia w ciągu 90 dni wg kanału, umowy i zakwaterowania; powody odejść.
5. **Legalizacja:** dokumenty wygasające w ciągu 30/60/90 dni, dokumenty przeterminowane, cudzoziemcy bez ważnego dokumentu pobytowego, status UKR.
6. **Mieszkania:** obłożenie i koszt pustych miejsc wg mieszkania i miasta.
7. **Dashboard w Power BI:** dane z widoków w Neon, tabela kalendarza z aktywną relacją do daty zatrudnienia i nieaktywną do daty zwolnienia (USERELATIONSHIP).

### Wskaźniki
- **Konwersja** = zatrudnieni ÷ kandydaci
- **Odejścia w ciągu 90 dni** = osoby, które odeszły w ciągu 90 dni ÷ osoby zatrudnione co najmniej 90 dni przed datą raportu
- **Rotacja roczna** = odejścia w roku ÷ średnia liczba aktywnych z 12 końców miesięcy
- **Koszt pozyskania** = (koszt stały kanału × 36 miesięcy + opłata za zatrudnienie × liczba zatrudnionych) ÷ liczba zatrudnionych
- **Obłożenie** = zajęte miejsca ÷ wszystkie miejsca
- **Koszt pustych miejsc** = koszt najmu ÷ liczba miejsc × wolne miejsca

### Założenia i ograniczenia
- Aktywny pracownik w danym dniu: zatrudniony najpóźniej tego dnia i niezwolniony albo zwolniony później.
- Odejścia w ciągu 90 dni liczę tylko dla osób zatrudnionych co najmniej 90 dni przed datą raportu: nowe osoby nie miały jeszcze szansy odejść.
- Rok 2026 ma tylko 11 miesięcy. Grudzień 2023 pominęłam w strukturze narodowości (tylko jeden miesiąc).
- Koszt pozyskania zakłada, że każdy kanał działał przez wszystkie 36 miesięcy.
- W danych kandydatów nie ma imienia, PESEL ani numeru paszportu, dlatego duplikatów wśród niezatrudnionych kandydatów nie można sprawdzić.
- Status UKR wszystkich Ukraińców jest ważny do 04.03.2027; oświadczenie i badania: 2 lata; wiza D: 1 rok. 
- Marża i finanse klientów nie są częścią analizy.

---

## Dashboard

5 stron: **Rekrutacja** · **Rotacja** · **Legalizacja** · **Mieszkania** · **Struktura zatrudnienia**

📄 [Cały dashboard (PDF)](agencja_dashboard.pdf)

---

## Pliki

- [agencja_pracy.sql](agencja_pracy.sql)        
- sql:
    - [1_model_danych.sql](sql/1_model_danych.sql)
    - [2_czyszczenie_sprawdzenie_danych.sql](sql/2_czyszczenie_sprawdzenie_danych.sql)
    - [3_rekrutacja.sql](sql/3_rekrutacja.sql)
    - [4_rotacja.sql](sql/4_rotacja.sql)
    - [5_legalizacja.sql](sql/5_legalizacja.sql)
    - [6_mieszkania.sql](sql/6_mieszkania.sql)
- [agencja.pbix](agencja.pbix)
- [agencja_dashboard.pdf](agencja_dashboard.pdf)


*Firma jest fikcyjna, dane są syntetyczne i zostały stworzone do nauki.*