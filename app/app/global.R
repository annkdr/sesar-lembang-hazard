# =====================================================================
#  global.R  |  Dashboard Bahaya Seismik Sesar Lembang
# ---------------------------------------------------------------------
#  File ini dijalankan SEKALI saat aplikasi dinyalakan, sebelum ui.R
#  dan server.R. Semua yang didefinisikan di sini bisa dipakai keduanya.
#
#  Isinya: konfigurasi, pemuatan data, dan fungsi bantu.
#  Tidak ada tampilan di sini.
# =====================================================================

library(shiny)
library(bs4Dash)
library(leaflet)
library(plotly)
library(DT)
library(dplyr)
library(sf)


# =====================================================================
# 1 | KONFIGURASI
# =====================================================================
# GANTI GH_USER dengan username GitHub Anda.
GH_USER   <- "andini-dwi"
GH_REPO   <- "sesar-lembang-hazard"
GH_BRANCH <- "main"

# "github" = baca dari internet (dipakai saat deploy)
# "lokal"  = baca dari folder di komputer (dipakai saat testing)
#
# Saat mengembangkan, pakai "lokal" supaya cepat dan tidak boros kuota.
# Sebelum deploy ke shinyapps.io, WAJIB ubah ke "github" -- server
# shinyapps.io tidak punya folder data Anda.
SUMBER       <- "github"
FOLDER_LOKAL <- "../data"

APP_JUDUL <- "Bahaya Seismik Sesar Lembang"
APP_SUB   <- "Gutenberg-Richter | Homogeneous Poisson Process"


# =====================================================================
# 2 | FUNGSI PEMUATAN DATA
# =====================================================================
# Menyusun alamat file, entah URL GitHub atau path lokal.
alamat <- function(nama) {
  if (SUMBER == "lokal") return(file.path(FOLDER_LOKAL, nama))
  sprintf("https://raw.githubusercontent.com/%s/%s/%s/data/%s",
          GH_USER, GH_REPO, GH_BRANCH, nama)
}

# check.names = FALSE mempertahankan nama kolom apa adanya.
# Tanpa ini, R mengubah "Time (UTC)" menjadi "Time..UTC." karena
# spasi dan tanda kurung bukan nama variabel yang sah di R.
#
# tryCatch dipakai supaya satu file yang hilang tidak mematikan
# seluruh aplikasi -- lebih baik satu halaman kosong daripada layar abu-abu.
baca <- function(nama) {
  tryCatch(
    read.csv(alamat(nama), check.names = FALSE, fileEncoding = "UTF-8"),
    error = function(e) {
      warning("Gagal memuat ", nama, ": ", conditionMessage(e))
      NULL
    }
  )
}

katalog   <- baca("katalog_mainshock.csv")
par_tab   <- baca("parameter_gr_hpp.csv")
prob_tab  <- baca("tabel_probabilitas.csv")
sens_tab  <- baca("tabel_sensitivitas.csv")
laju_tab  <- baca("tabel_laju_periode_ulang.csv")
gft_tab   <- baca("tabel_gft.csv")
pois_tab  <- baca("tabel_poisson.csv")
tembus_tab<- baca("tabel_tembus.csv")
trace_tab <- baca("sesar_lembang_trace.csv")


# =====================================================================
# 3 | AMBIL PARAMETER DARI TABEL RINGKASAN
# =====================================================================
# parameter_gr_hpp.csv berbentuk memanjang: kolom "Parameter" dan "Nilai".
# Fungsi ini mencari satu baris lalu mengembalikan nilainya sebagai angka.
#
# Dicoba cocok persis dulu, baru cocok sebagian. Ini penting karena
# "Mc" juga terkandung di dalam "N di atas Mc" -- tanpa pencocokan
# persis, keduanya bisa tertukar.
ambil <- function(kunci, default = NA_real_) {
  if (is.null(par_tab)) return(default)
  nama <- trimws(as.character(par_tab[[1]]))
  i <- which(nama == kunci)
  if (!length(i)) i <- grep(kunci, nama, fixed = TRUE)
  if (!length(i)) return(default)
  # gsub koma->titik berjaga-jaga kalau Excel menulis desimal pakai koma
  suppressWarnings(as.numeric(gsub(",", ".", as.character(par_tab[[2]][i[1]]))))
}

BUFFER <- ambil("Buffer (km)",        25)
PANJANG<- ambil("Panjang trace (km)", 29.82)
N_TOT  <- ambil("N mainshock buffer", 89)
T_THN  <- ambil("T (tahun)",          17.57)
MC     <- ambil("Mc",                 2.7)
N_MC   <- ambil("N di atas Mc",       52)
BVAL   <- ambil("b-value",            0.8951)
SDB    <- ambil("sd b",               0.1185)
BLO    <- ambil("b CI bawah",         0.709)
BHI    <- ambil("b CI atas",          1.164)
AVAL   <- ambil("a-value tahunan",    2.8879)
MMAX   <- ambil("Mmax",               7.0)
SLIP   <- ambil("Slip rate",          4.5)

# Laju tahunan kejadian di atas Mc. Ini jangkar seluruh perhitungan
# probabilitas: berapa gempa M>=Mc per tahun.
LAMBDA_MC <- N_MC / T_THN


# =====================================================================
# 4 | FUNGSI INTI: LAJU DAN PROBABILITAS
# =====================================================================
# Gutenberg-Richter terpotong (truncated) pada Mmax.
#
#   lambda(M>=m) = lambda_Mc * [exp(-B(m-Mc)) - exp(-B(Mmax-Mc))]
#                              / [1 - exp(-B(Mmax-Mc))]
#   dengan B = b * ln(10)
#
# Versi terpotong dipakai (bukan GR polos) karena sesar sepanjang 29 km
# secara fisik tidak mampu menghasilkan gempa di atas M 7,0. GR polos
# akan memberi peluang tak nol untuk M 8 -- mustahil secara geologi.
laju_trunc <- function(m) {
  B <- BVAL * log(10)
  pemb <- exp(-B * (m - MC)) - exp(-B * (MMAX - MC))
  peny <- 1 - exp(-B * (MMAX - MC))
  hasil <- LAMBDA_MC * pemb / peny
  hasil[m >= MMAX] <- 0      # di atas Mmax, laju nol menurut definisi
  hasil[m < MC]    <- NA     # di bawah Mc katalog tidak lengkap
  hasil
}

# Peluang MINIMAL SATU kejadian dalam t tahun, sifat dasar proses Poisson.
prob_hpp <- function(lambda, t) 1 - exp(-lambda * t)

# Periode ulang = kebalikan laju. Perlu diingat saat menjelaskan ke
# penguji: "39 tahun" bukan berarti gempa datang tiap 39 tahun sekali
# secara teratur, melainkan rata-rata jangka panjang.
periode_ulang <- function(lambda) ifelse(lambda > 0, 1 / lambda, Inf)

# Peluang terjadi TEPAT k gempa dalam t tahun.
prob_tepat <- function(k, lambda, t) dpois(k, lambda * t)


# =====================================================================
# 5 | SIAPKAN KATALOG
# =====================================================================
if (!is.null(katalog)) {
  names(katalog) <- trimws(names(katalog))

  # Cari nama kolom secara luwes -- kalau suatu saat nama kolom di
  # Excel berubah, aplikasi tetap jalan tanpa perlu diedit.
  cari_kol <- function(df, pola) {
    i <- grep(pola, names(df), ignore.case = TRUE)
    if (length(i)) names(df)[i[1]] else NA_character_
  }
  k_lat  <- cari_kol(katalog, "^lat")
  k_lon  <- cari_kol(katalog, "^lon|^bujur")
  k_mag  <- cari_kol(katalog, "^mag")
  k_dep  <- cari_kol(katalog, "^dep|kedalaman")
  k_jrk  <- cari_kol(katalog, "jarak")
  k_tgl  <- cari_kol(katalog, "^date|tanggal")

  katalog$lat <- as.numeric(katalog[[k_lat]])
  katalog$lon <- as.numeric(katalog[[k_lon]])
  katalog$mag <- as.numeric(katalog[[k_mag]])
  katalog$dep <- if (!is.na(k_dep)) as.numeric(katalog[[k_dep]]) else NA
  katalog$jrk <- if (!is.na(k_jrk)) as.numeric(katalog[[k_jrk]]) else NA

  if (!is.na(k_tgl)) {
    katalog$tanggal <- as.Date(katalog[[k_tgl]])
    katalog$tahun   <- as.numeric(format(katalog$tanggal, "%Y"))
  } else {
    katalog$tanggal <- as.Date(NA); katalog$tahun <- NA
  }
  katalog <- katalog[!is.na(katalog$lat) & !is.na(katalog$lon), ]
}

TAHUN_MIN <- if (!is.null(katalog)) min(katalog$tahun, na.rm = TRUE) else 2009
TAHUN_MAX <- if (!is.null(katalog)) max(katalog$tahun, na.rm = TRUE) else 2026
MAG_MIN   <- if (!is.null(katalog)) floor(min(katalog$mag, na.rm = TRUE)*10)/10 else 1.3
MAG_MAX   <- if (!is.null(katalog)) ceiling(max(katalog$mag, na.rm = TRUE)*10)/10 else 4.8


# =====================================================================
# 6 | GEOMETRI: TRACE SESAR DAN ZONA BUFFER
# =====================================================================
trace_sf <- NULL; buffer_sf <- NULL

if (!is.null(trace_tab)) {
  nm <- names(trace_tab)
  # File hasil ekspor bisa berisi lon/lat (sudah dikonversi) atau X/Y
  # (masih UTM 48S). Keduanya ditangani.
  i_lon <- grep("^lon|^bujur", nm, ignore.case = TRUE)
  i_lat <- grep("^lat|^lintang", nm, ignore.case = TRUE)

  if (length(i_lon) && length(i_lat)) {
    koor <- as.matrix(trace_tab[, c(nm[i_lon[1]], nm[i_lat[1]])])
    crs_asal <- 4326
  } else {
    koor <- as.matrix(trace_tab[, c("X", "Y")])
    crs_asal <- 32748          # UTM Zone 48S, satuan meter
  }

  trace_sf <- st_sfc(st_linestring(koor), crs = crs_asal)

  # Buffer WAJIB dihitung dalam CRS bersatuan meter. Kalau dilakukan
  # pada CRS derajat, angka 25000 diartikan 25.000 derajat -- padahal
  # keliling Bumi hanya 360 derajat.
  buffer_sf <- trace_sf |>
    st_transform(32748) |>
    st_buffer(BUFFER * 1000) |>
    st_transform(4326)

  trace_sf <- st_transform(trace_sf, 4326)
}

# Basemap administrasi kabupaten/kota (hasil preprocessing Colab)
kab_sf <- tryCatch({
  u <- if (SUMBER == "lokal") file.path(FOLDER_LOKAL, "jabar_kabupaten.geojson")
       else sprintf("https://raw.githubusercontent.com/%s/%s/%s/data/jabar_kabupaten.geojson",
                    GH_USER, GH_REPO, GH_BRANCH)
  st_read(u, quiet = TRUE)
}, error = function(e) NULL)


# =====================================================================
# 7 | TEMA WARNA
# =====================================================================
WARNA <- list(
  utama  = "#1B5E4A",   # hijau tua - identitas
  aksen  = "#C0392B",   # merah bata - garis fit, sesar
  netral = "#5D6D7E",
  terang = "#F4F6F7"
)

# Palet magnitudo dipakai bersama oleh peta dan grafik agar konsisten:
# titik oranye di peta = batang oranye di grafik.
pal_mag <- colorNumeric("YlOrRd", domain = c(MAG_MIN, MAG_MAX))

# Pembulatan seragam untuk tampilan tabel
rapi <- function(df, digit = 4) {
  num <- sapply(df, is.numeric)
  df[num] <- lapply(df[num], function(x) round(x, digit))
  df
}

# Tabel DT dengan tombol unduh dan pengaturan yang sama di semua halaman
tabel_dt <- function(df, judul = NULL) {
  datatable(
    df, rownames = FALSE, extensions = "Buttons",
    options = list(
      dom = "Bfrtip", buttons = c("copy", "csv", "excel"),
      pageLength = 10, scrollX = TRUE,
      language = list(search = "Cari:", lengthMenu = "Tampilkan _MENU_ baris",
                      info = "Baris _START_-_END_ dari _TOTAL_",
                      paginate = list(previous = "Sebelumnya", `next` = "Berikutnya"))
    ),
    caption = judul
  )
}
