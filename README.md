# sesar-lembang-hazard
Analisis bahaya seismik Sesar Lembang dengan Gutenberg-Richter dan HPP
Estimasi probabilitas gempa di Sesar Lembang (29 km, Jawa Barat) menggunakan hukum Gutenberg-Richter dan Homogeneous Poisson Process.
Data: katalog BMKG 2009–2026, 89 mainshock dalam buffer 25 km setelah deklusterisasi Gardner-Knopoff (1974).

## Hasil Utama

| Parameter | Nilai |
|---|---|
| b-value | 0,895 ± 0,119 |
| a-value (tahunan) | 2,888 |
| Magnitude of completeness | 2,7 |
| Periode ulang M≥5,0 | 39,3 tahun |
| P(M≥5,0 dalam 50 tahun) | 71,96% |

## Struktur Data

| File | Isi | Baris |
|---|---|---|
| `data/katalog_mainshock.csv` | Mainshock dalam buffer 25 km | 89 |
| `data/parameter_gr_hpp.csv` | Parameter hasil fitting | 13 |
| `data/tabel_probabilitas.csv` | Proyeksi HPP | 5 |
| `data/tabel_sensitivitas.csv` | Uji sensitivitas buffer | 5 |
| `data/sesar_lembang_trace.csv` | Koordinat trace sesar | 127 |

## Sumber Data

- Katalog gempa: BMKG
- Trace & Mmax sesar: Peta Sumber dan Bahaya Gempa Indonesia (PuSGeN, 2017)

## Referensi

- Gutenberg, B., & Richter, C. F. (1944). *BSSA*, 34(4), 185–188.
- Gardner, J. K., & Knopoff, L. (1974). *BSSA*, 64(5), 1363–1367.
- Wiemer, S., & Wyss, M. (2000). *BSSA*, 90(4), 859–869.
- Daryono, M. R., dkk. (2019). *Tectonophysics*.

---

Andini Dwi Kurnia Putri (140610230082)  
Program Studi Statistika, Universitas Padjadjaran, 2026  
