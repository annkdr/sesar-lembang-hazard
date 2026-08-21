# =====================================================================
#  app.R  |  Dashboard Bahaya Seismik Sesar Lembang
# ---------------------------------------------------------------------
#  Berisi ui (tampilan) dan server (logika). global.R dimuat otomatis
#  oleh Shiny sebelum file ini, jadi semua data dan fungsi di sana
#  sudah tersedia.
# =====================================================================


# =====================================================================
#  U I
# =====================================================================
ui <- dashboardPage(
  title = APP_JUDUL,
  fullscreen = TRUE,
  dark = NULL,          # NULL = tanpa tombol mode gelap, tampilan konsisten

  # ---------------------------------------------------------------
  header = dashboardHeader(
    title = dashboardBrand(title = "Sesar Lembang", color = "olive"),
    skin = "light", status = "white",
    tags$span(style = "font-weight:600;", APP_JUDUL),
    tags$span(style = "color:#7F8C8D; margin-left:12px;", APP_SUB)
  ),

  # ---------------------------------------------------------------
  sidebar = dashboardSidebar(
    skin = "light", status = "olive", elevation = 1,
    sidebarMenu(
      id = "menu",
      menuItem("Beranda",      tabName = "beranda",  icon = icon("house")),
      menuItem("Peta & Data",  tabName = "peta",     icon = icon("map-location-dot")),
      menuItem("Analisis GR",  tabName = "gr",       icon = icon("chart-line")),
      menuItem("Probabilitas", tabName = "prob",     icon = icon("percent")),
      menuItem("Metodologi",   tabName = "metode",   icon = icon("book"))
    ),
    tags$hr(),
    tags$div(
      style = "padding:12px; font-size:12px; color:#5D6D7E;",
      tags$b("Program Studi Statistika"), tags$br(),
      "Universitas Padjadjaran", tags$br(), tags$br(),
      "Data: BMKG & PuSGeN"
    )
  ),

  # ---------------------------------------------------------------
  body = dashboardBody(

    tags$head(tags$style(HTML("
      .small-box .inner h3 { font-size: 1.7rem; }
      .content-wrapper { background-color: #F7F9F9; }
      .rumus { background:#FFFFFF; border-left:4px solid #1B5E4A;
               padding:10px 14px; margin:8px 0; font-family:Georgia,serif; }
    "))),
    # MathJax merender notasi matematika seperti \\(\\lambda\\) menjadi
    # simbol sungguhan, bukan teks mentah.
    withMathJax(),

    tabItems(

      # ===========================================================
      # HALAMAN 1 | BERANDA
      # ===========================================================
      tabItem(
        tabName = "beranda",

        fluidRow(
          valueBoxOutput("kpi_n",    width = 3),
          valueBoxOutput("kpi_b",    width = 3),
          valueBoxOutput("kpi_tr",   width = 3),
          valueBoxOutput("kpi_p50",  width = 3)
        ),

        fluidRow(
          box(
            title = "Tentang analisis ini", width = 8,
            status = "olive", solidHeader = TRUE, collapsible = FALSE,
            tags$p("Dashboard ini menyajikan estimasi peluang terjadinya gempa bumi
                    di sekitar Sesar Lembang, Jawa Barat. Sesar ini membentang
                    sekitar 29 km di utara Kota Bandung dan tergolong sesar aktif."),
            tags$p("Metode yang dipakai menggabungkan dua hal: hukum
                    Gutenberg-Richter untuk menggambarkan hubungan antara
                    besar dan frekuensi gempa, serta Homogeneous Poisson Process
                    untuk mengubah frekuensi itu menjadi peluang dalam
                    rentang waktu tertentu."),
            tags$h5("Alur pengolahan", style = "margin-top:18px;"),
            tags$ol(
              tags$li("Katalog gempa BMKG disaring ke wilayah Jawa Barat"),
              tags$li("Deklusterisasi Gardner-Knopoff (1974) memisahkan gempa
                       utama dari gempa susulan dan gempa pendahulu"),
              tags$li("Kejadian dipilih berdasarkan jarak ke garis sesar"),
              tags$li("Magnitude of completeness ditentukan agar hanya bagian
                       katalog yang lengkap yang dimodelkan"),
              tags$li("Parameter Gutenberg-Richter diduga dengan maximum likelihood"),
              tags$li("Peluang dihitung dengan proses Poisson")
            )
          ),
          box(
            title = "Parameter model", width = 4,
            status = "olive", solidHeader = TRUE,
            tableOutput("tbl_ringkas")
          )
        ),

        fluidRow(
          box(
            title = "Landasan matematis", width = 12,
            status = "olive", solidHeader = TRUE, collapsible = TRUE,
            fluidRow(
              column(
                6,
                tags$h6("Hukum Gutenberg-Richter"),
                tags$div(class = "rumus",
                         "$$\\log_{10} N(M \\geq m) = a - bm$$"),
                tags$p(tags$small("Nilai ", tags$i("b"), " menggambarkan
                       perbandingan jumlah gempa kecil terhadap gempa besar.
                       Nilai mendekati 1 lazim untuk kerak benua.")),

                tags$h6("Bentuk terpotong pada Mmax", style = "margin-top:16px;"),
                tags$div(class = "rumus",
                         "$$\\lambda(m) = \\lambda_{M_c}\\,
                          \\frac{e^{-\\beta(m-M_c)} - e^{-\\beta(M_{max}-M_c)}}
                                {1 - e^{-\\beta(M_{max}-M_c)}}$$"),
                tags$p(tags$small("Pemotongan diperlukan karena panjang sesar
                       membatasi magnitudo maksimum yang mungkin terjadi."))
              ),
              column(
                6,
                tags$h6("Proses Poisson homogen"),
                tags$div(class = "rumus",
                         "$$N_t \\sim \\text{Poisson}(\\lambda t)$$"),
                tags$p(tags$small("Jumlah gempa dalam t tahun mengikuti sebaran
                       Poisson dengan rerata ", tags$i("\\(\\lambda t\\)"), ".")),

                tags$h6("Peluang minimal satu kejadian", style = "margin-top:16px;"),
                tags$div(class = "rumus",
                         "$$P(N_t \\geq 1) = 1 - e^{-\\lambda t}$$"),
                tags$p(tags$small("Inilah angka yang lazim dikutip sebagai
                       peluang gempa dalam sekian tahun ke depan."))
              )
            ),
            tags$div(
              style = "background:#FEF9E7; border-left:4px solid #F39C12;
                       padding:10px 14px; margin-top:14px;",
              tags$small(tags$b("Catatan. "),
                "Model Poisson mengandaikan kejadian saling bebas dan lajunya
                 tetap sepanjang waktu. Untuk sesar tunggal yang mengumpulkan
                 regangan lalu melepaskannya, andaian ini merupakan
                 penyederhanaan. Hasil di sini paling tepat dibaca sebagai
                 estimasi orde besaran, bukan ramalan.")
            )
          )
        )
      ),

      # ===========================================================
      # HALAMAN 2 | PETA & DATA
      # ===========================================================
      tabItem(
        tabName = "peta",

        fluidRow(
          box(
            title = "Kontrol tampilan", width = 3,
            status = "olive", solidHeader = TRUE,

            sliderInput("f_mag", "Rentang magnitudo",
                        min = MAG_MIN, max = MAG_MAX,
                        value = c(MAG_MIN, MAG_MAX), step = 0.1),

            sliderInput("f_thn", "Rentang tahun",
                        min = TAHUN_MIN, max = TAHUN_MAX,
                        value = c(TAHUN_MIN, TAHUN_MAX),
                        step = 1, sep = ""),

            radioButtons("f_warna", "Warna titik menurut",
                         c("Magnitudo" = "mag", "Kedalaman" = "dep"),
                         inline = TRUE),

            checkboxGroupInput(
              "f_layer", "Tampilkan",
              c("Garis sesar" = "sesar", "Zona buffer" = "buffer",
                "Batas kabupaten" = "kab"),
              selected = c("sesar", "buffer")),

            tags$hr(),
            tags$small(style = "color:#5D6D7E;",
                       "Ukuran lingkaran sebanding dengan magnitudo.
                        Klik titik untuk melihat rinciannya.")
          ),

          box(
            title = "Peta kejadian gempa utama", width = 9,
            status = "olive", solidHeader = TRUE,
            leafletOutput("peta", height = 560)
          )
        ),

        fluidRow(
          infoBoxOutput("ib_jml",  width = 3),
          infoBoxOutput("ib_maks", width = 3),
          infoBoxOutput("ib_dep",  width = 3),
          infoBoxOutput("ib_jrk",  width = 3)
        ),

        fluidRow(
          box(
            title = "Sebaran magnitudo", width = 6,
            status = "olive", solidHeader = TRUE,
            plotlyOutput("plot_hist", height = 300)
          ),
          box(
            title = "Kejadian menurut tahun", width = 6,
            status = "olive", solidHeader = TRUE,
            plotlyOutput("plot_tahun", height = 300)
          )
        ),

        fluidRow(
          box(
            title = "Katalog gempa utama", width = 12,
            status = "olive", solidHeader = TRUE, collapsible = TRUE,
            DTOutput("tbl_katalog")
          )
        )
      ),

      # ===========================================================
      # HALAMAN 3 | ANALISIS GUTENBERG-RICHTER
      # ===========================================================
      tabItem(
        tabName = "gr",

        fluidRow(
          box(
            title = "Sebaran frekuensi-magnitudo", width = 8,
            status = "olive", solidHeader = TRUE,
            plotlyOutput("plot_fmd", height = 460),
            tags$small(style = "color:#5D6D7E;",
              "Titik menunjukkan jumlah kumulatif kejadian dengan magnitudo
               di atas nilai tertentu. Garis merupakan model Gutenberg-Richter
               terpotong yang diduga dari data di kanan garis putus-putus.")
          ),
          box(
            title = "Hasil pendugaan", width = 4,
            status = "olive", solidHeader = TRUE,
            tags$h6("Nilai b"),
            tags$div(style = "font-size:2rem; font-weight:600; color:#1B5E4A;",
                     textOutput("txt_b", inline = TRUE)),
            tags$p(textOutput("txt_b_ci", inline = TRUE)),
            tags$hr(),
            tags$h6("Nilai a tahunan"),
            tags$div(style = "font-size:1.5rem; font-weight:600;",
                     textOutput("txt_a", inline = TRUE)),
            tags$hr(),
            tags$p(tags$small(
              "Pendugaan memakai maximum likelihood (Aki, 1965; Utsu, 1965),
               bukan regresi kuadrat terkecil. Regresi memberi bobot sama
               pada tiap bin magnitudo, padahal bin gempa besar hanya berisi
               satu atau dua kejadian sehingga jauh lebih tidak pasti.
               Maximum likelihood memperhitungkan hal itu."))
          )
        ),

        fluidRow(
          box(
            title = "Penentuan magnitude of completeness", width = 6,
            status = "olive", solidHeader = TRUE, collapsible = TRUE,
            plotlyOutput("plot_gft", height = 300),
            tags$small(style = "color:#5D6D7E;",
              "Goodness-of-fit test membandingkan sebaran amatan dengan
               sebaran sintetis pada berbagai nilai Mc. Nilai Mc terpilih
               adalah yang kecocokannya tertinggi.")
          ),
          box(
            title = "Uji sensitivitas radius buffer", width = 6,
            status = "olive", solidHeader = TRUE, collapsible = TRUE,
            plotlyOutput("plot_sens", height = 300),
            tags$small(style = "color:#5D6D7E;",
              "Nilai b relatif stabil pada radius 25 sampai 30 km lalu
               berubah tajam pada radius yang lebih besar. Perubahan itu
               menandakan masuknya kejadian dari sumber gempa lain.")
          )
        ),

        fluidRow(
          box(title = "Tabel goodness-of-fit", width = 6,
              status = "olive", solidHeader = TRUE, collapsible = TRUE,
              DTOutput("tbl_gft")),
          box(title = "Tabel sensitivitas", width = 6,
              status = "olive", solidHeader = TRUE, collapsible = TRUE,
              DTOutput("tbl_sens"))
        )
      ),

      # ===========================================================
      # HALAMAN 4 | PROBABILITAS
      # ===========================================================
      tabItem(
        tabName = "prob",

        fluidRow(
          box(
            title = "Kalkulator peluang", width = 3,
            status = "olive", solidHeader = TRUE,

            sliderInput("k_mag", "Magnitudo minimum",
                        min = max(MC, 3), max = MMAX - 0.1,
                        value = 5.0, step = 0.1),

            sliderInput("k_thn", "Horizon waktu (tahun)",
                        min = 1, max = 200, value = 50, step = 1),

            tags$hr(),
            tags$small(style = "color:#5D6D7E;",
              "Angka dihitung langsung dari parameter model, bukan diambil
               dari tabel. Geser kedua penggeser untuk melihat perubahannya.")
          ),

          column(
            9,
            fluidRow(
              valueBoxOutput("kb_lambda", width = 4),
              valueBoxOutput("kb_tr",     width = 4),
              valueBoxOutput("kb_prob",   width = 4)
            ),
            fluidRow(
              box(
                title = "Peluang jumlah kejadian", width = 12,
                status = "olive", solidHeader = TRUE,
                plotlyOutput("plot_pois", height = 260),
                tags$small(style = "color:#5D6D7E;",
                  "Peluang minimal satu kejadian di atas hanya menjawab
                   ada atau tidak. Grafik ini merinci berapa banyak
                   kejadian yang mungkin terjadi.")
              )
            )
          )
        ),

        fluidRow(
          box(
            title = "Kurva peluang terhadap waktu", width = 8,
            status = "olive", solidHeader = TRUE,
            plotlyOutput("plot_kurva", height = 400),
            tags$small(style = "color:#5D6D7E;",
              "Setiap garis naik dari nol menuju nilai jenuhnya dan tidak
               pernah menurun. Garis putus-putus menandai peluang 50 persen.")
          ),
          box(
            title = "Magnitudo yang ditampilkan", width = 4,
            status = "olive", solidHeader = TRUE,
            checkboxGroupInput(
              "kurva_mag", NULL,
              choices = c("M ≥ 4,5" = "4.5", "M ≥ 5,0" = "5",
                          "M ≥ 5,5" = "5.5", "M ≥ 6,0" = "6",
                          "M ≥ 6,5" = "6.5"),
              selected = c("4.5", "5", "5.5", "6")),
            tags$hr(),
            tags$h6("Waktu mencapai peluang tertentu"),
            tableOutput("tbl_tembus")
          )
        ),

        fluidRow(
          box(title = "Tabel peluang", width = 6,
              status = "olive", solidHeader = TRUE, collapsible = TRUE,
              DTOutput("tbl_prob")),
          box(title = "Laju dan periode ulang", width = 6,
              status = "olive", solidHeader = TRUE, collapsible = TRUE,
              DTOutput("tbl_laju"))
        )
      ),

      # ===========================================================
      # HALAMAN 5 | METODOLOGI
      # ===========================================================
      tabItem(
        tabName = "metode",

        fluidRow(
          box(
            title = "Sumber data", width = 6,
            status = "olive", solidHeader = TRUE,
            tags$table(
              class = "table table-sm",
              tags$tr(tags$td(tags$b("Katalog gempa")),
                      tags$td("Badan Meteorologi, Klimatologi, dan Geofisika")),
              tags$tr(tags$td(tags$b("Geometri sesar")),
                      tags$td("Peta Sumber dan Bahaya Gempa Indonesia, PuSGeN")),
              tags$tr(tags$td(tags$b("Batas administrasi")),
                      tags$td("Rupa Bumi Indonesia, Badan Informasi Geospasial")),
              tags$tr(tags$td(tags$b("Periode amatan")),
                      tags$td(textOutput("txt_periode", inline = TRUE))),
              tags$tr(tags$td(tags$b("Radius buffer")),
                      tags$td(paste(BUFFER, "km dari garis sesar")))
            )
          ),
          box(
            title = "Keterbatasan", width = 6,
            status = "olive", solidHeader = TRUE,
            tags$ul(
              tags$li("Periode amatan sekitar 18 tahun jauh lebih pendek
                       daripada periode ulang gempa besar. Estimasi peluang
                       untuk magnitudo tinggi karena itu bersandar pada
                       ekstrapolasi model, bukan pada kejadian yang teramati."),
              tags$li("Model Poisson mengandaikan laju tetap. Sesar tunggal
                       sesungguhnya menunjukkan pola siklus regangan yang
                       tidak sepenuhnya memenuhi andaian ini."),
              tags$li("Periode ulang hasil ekstrapolasi Gutenberg-Richter untuk
                       magnitudo besar lebih panjang daripada catatan
                       paleoseismologi. Selisih semacam ini lazim ditemukan dan
                       dikenal sebagai persoalan gempa karakteristik
                       (Schwartz & Coppersmith, 1984)."),
              tags$li("Ketelitian penentuan lokasi hiposenter memengaruhi
                       kejadian mana yang tercakup dalam buffer.")
            )
          )
        ),

        fluidRow(
          box(
            title = "Rujukan", width = 12,
            status = "olive", solidHeader = TRUE,
            tags$ul(
              tags$li("Aki, K. (1965). Maximum likelihood estimate of b in the
                       formula log N = a - bM. Bulletin of the Earthquake
                       Research Institute, 43, 237-239."),
              tags$li("Gardner, J. K., & Knopoff, L. (1974). Is the sequence of
                       earthquakes in Southern California, with aftershocks
                       removed, Poissonian? BSSA, 64(5), 1363-1367."),
              tags$li("Gutenberg, B., & Richter, C. F. (1944). Frequency of
                       earthquakes in California. BSSA, 34(4), 185-188."),
              tags$li("Schwartz, D. P., & Coppersmith, K. J. (1984). Fault
                       behavior and characteristic earthquakes. Journal of
                       Geophysical Research, 89(B7), 5681-5698."),
              tags$li("Shi, Y., & Bolt, B. A. (1982). The standard error of the
                       magnitude-frequency b value. BSSA, 72(5), 1677-1687."),
              tags$li("Wiemer, S., & Wyss, M. (2000). Minimum magnitude of
                       completeness in earthquake catalogs. BSSA, 90(4), 859-869.")
            ),
            tags$hr(),
            tags$p(tags$small(
              "Dashboard ini merupakan bagian dari tugas akhir pada Program
               Studi Statistika, Universitas Padjadjaran. Hasil bersifat
               akademis dan bukan pengganti kajian bahaya seismik resmi."))
          )
        )
      )
    )
  ),

  controlbar = NULL,
  footer = dashboardFooter(
    left = "Program Studi Statistika, Universitas Padjadjaran",
    right = "Data: BMKG, PuSGeN, BIG"
  )
)


# =====================================================================
#  S E R V E R
# =====================================================================
server <- function(input, output, session) {

  # ---------------------------------------------------------------
  # HALAMAN 1 | BERANDA
  # ---------------------------------------------------------------
  output$kpi_n <- renderValueBox({
    valueBox(value = format(N_TOT, big.mark = "."),
             subtitle = "Gempa utama dalam buffer",
             icon = icon("location-dot"), color = "olive")
  })

  output$kpi_b <- renderValueBox({
    valueBox(value = format(round(BVAL, 3), nsmall = 3),
             subtitle = "Nilai b", icon = icon("chart-line"), color = "teal")
  })

  output$kpi_tr <- renderValueBox({
    tr <- periode_ulang(laju_trunc(5.0))
    valueBox(value = paste0(round(tr), " th"),
             subtitle = "Periode ulang M ≥ 5,0",
             icon = icon("clock-rotate-left"), color = "warning")
  })

  output$kpi_p50 <- renderValueBox({
    p <- prob_hpp(laju_trunc(5.0), 50) * 100
    valueBox(value = paste0(round(p, 1), "%"),
             subtitle = "Peluang M ≥ 5,0 dalam 50 tahun",
             icon = icon("triangle-exclamation"), color = "danger")
  })

  output$tbl_ringkas <- renderTable({
    data.frame(
      Parameter = c("Radius buffer", "Panjang sesar", "Gempa utama",
                    "Periode amatan", "Mc", "N di atas Mc",
                    "b", "a tahunan", "Mmax", "Laju geser"),
      Nilai = c(paste(BUFFER, "km"), paste(round(PANJANG, 2), "km"),
                N_TOT, paste(round(T_THN, 2), "tahun"), MC, N_MC,
                paste0(round(BVAL, 4), " ± ", round(SDB, 4)),
                round(AVAL, 4), MMAX, paste(SLIP, "mm/th"))
    )
  }, striped = TRUE, spacing = "xs", width = "100%")

  output$txt_periode <- renderText({
    paste0(TAHUN_MIN, "-", TAHUN_MAX, " (", round(T_THN, 2), " tahun)")
  })

  # ---------------------------------------------------------------
  # HALAMAN 2 | PETA & DATA
  # ---------------------------------------------------------------
  # reactive() menghitung ulang hanya saat input yang dipakainya berubah,
  # dan hasilnya dipakai bersama oleh peta, kotak info, grafik, dan tabel.
  # Tanpa ini, penyaringan yang sama akan dihitung lima kali.
  kat_filter <- reactive({
    req(katalog)
    katalog |>
      filter(mag  >= input$f_mag[1], mag  <= input$f_mag[2],
             tahun >= input$f_thn[1], tahun <= input$f_thn[2])
  })

  # Peta digambar sekali dengan renderLeaflet, lalu diperbarui dengan
  # leafletProxy. Kalau seluruh peta digambar ulang tiap kali penggeser
  # bergeser, posisi dan tingkat perbesaran akan kembali ke awal --
  # sangat mengganggu saat pengguna sedang mengamati satu wilayah.
  output$peta <- renderLeaflet({
    p <- leaflet() |>
      addProviderTiles("CartoDB.Positron",   group = "Terang") |>
      addProviderTiles("OpenStreetMap",      group = "Jalan") |>
      addProviderTiles("Esri.WorldImagery",  group = "Satelit") |>
      addProviderTiles("OpenTopoMap",        group = "Topografi") |>
      addLayersControl(
        baseGroups = c("Terang", "Jalan", "Satelit", "Topografi"),
        options = layersControlOptions(collapsed = TRUE)) |>
      setView(lng = 107.62, lat = -6.84, zoom = 10) |>
      addScaleBar(position = "bottomleft")
    p
  })

  observe({
    d <- kat_filter()
    pal <- if (input$f_warna == "mag") pal_mag else
           colorNumeric("Blues", domain = range(katalog$dep, na.rm = TRUE))
    nilai <- if (input$f_warna == "mag") d$mag else d$dep

    prox <- leafletProxy("peta") |> clearGroup("titik") |>
      clearGroup("geom") |> clearControls()

    if ("kab" %in% input$f_layer && !is.null(kab_sf)) {
      prox <- prox |> addPolygons(
        data = kab_sf, group = "geom",
        fillColor = "transparent", color = "#95A5A6",
        weight = 1, opacity = 0.7,
        label = ~as.character(kab_sf[[1]]))
    }
    if ("buffer" %in% input$f_layer && !is.null(buffer_sf)) {
      prox <- prox |> addPolygons(
        data = buffer_sf, group = "geom",
        fillColor = WARNA$utama, fillOpacity = 0.08,
        color = WARNA$utama, weight = 1.5, dashArray = "5,5",
        label = paste("Zona buffer", BUFFER, "km"))
    }
    if ("sesar" %in% input$f_layer && !is.null(trace_sf)) {
      prox <- prox |> addPolylines(
        data = trace_sf, group = "geom",
        color = WARNA$aksen, weight = 4, opacity = 0.9,
        label = "Sesar Lembang")
    }

    if (nrow(d)) {
      prox |> addCircleMarkers(
        data = d, lng = ~lon, lat = ~lat, group = "titik",
        # Jari-jari dibuat sebanding dengan magnitudo agar gempa besar
        # langsung terlihat menonjol tanpa perlu membaca legenda.
        radius = ~pmax(3, (mag - MAG_MIN + 0.5) * 3),
        fillColor = pal(nilai), fillOpacity = 0.75,
        color = "#FFFFFF", weight = 1,
        popup = ~paste0(
          "<b>M ", mag, "</b><br>",
          "Tanggal: ", tanggal, "<br>",
          "Kedalaman: ", dep, " km<br>",
          "Jarak ke sesar: ", round(jrk, 1), " km<br>",
          "Koordinat: ", round(lat, 3), ", ", round(lon, 3))
      ) |>
        addLegend("topright", pal = pal, values = nilai, opacity = 0.85,
                  title = if (input$f_warna == "mag") "Magnitudo" else "Kedalaman (km)")
    } else prox
  })

  output$ib_jml <- renderInfoBox({
    infoBox("Kejadian", nrow(kat_filter()), icon = icon("list"),
            color = "olive", fill = TRUE)
  })
  output$ib_maks <- renderInfoBox({
    d <- kat_filter()
    infoBox("Magnitudo maksimum",
            if (nrow(d)) paste("M", max(d$mag)) else "-",
            icon = icon("arrow-up"), color = "danger", fill = TRUE)
  })
  output$ib_dep <- renderInfoBox({
    d <- kat_filter()
    infoBox("Median kedalaman",
            if (nrow(d)) paste(round(median(d$dep, na.rm = TRUE), 1), "km") else "-",
            icon = icon("arrows-down-to-line"), color = "info", fill = TRUE)
  })
  output$ib_jrk <- renderInfoBox({
    d <- kat_filter()
    infoBox("Rerata jarak ke sesar",
            if (nrow(d)) paste(round(mean(d$jrk, na.rm = TRUE), 1), "km") else "-",
            icon = icon("ruler"), color = "warning", fill = TRUE)
  })

  output$plot_hist <- renderPlotly({
    d <- kat_filter(); req(nrow(d) > 0)
    plot_ly(d, x = ~mag, type = "histogram",
            marker = list(color = WARNA$utama, line = list(color = "white", width = 1)),
            xbins = list(size = 0.2), hovertemplate = "M %{x}<br>%{y} kejadian<extra></extra>") |>
      layout(xaxis = list(title = "Magnitudo"),
             yaxis = list(title = "Jumlah"),
             shapes = list(list(type = "line", x0 = MC, x1 = MC,
                                y0 = 0, y1 = 1, yref = "paper",
                                line = list(color = WARNA$aksen, dash = "dash"))),
             annotations = list(list(x = MC, y = 1, yref = "paper",
                                     text = paste("Mc =", MC), showarrow = FALSE,
                                     yanchor = "bottom", font = list(size = 11))),
             margin = list(t = 30))
  })

  output$plot_tahun <- renderPlotly({
    d <- kat_filter(); req(nrow(d) > 0)
    agg <- d |> count(tahun)
    plot_ly(agg, x = ~tahun, y = ~n, type = "bar",
            marker = list(color = WARNA$netral),
            hovertemplate = "%{x}<br>%{y} kejadian<extra></extra>") |>
      layout(xaxis = list(title = "Tahun", dtick = 2),
             yaxis = list(title = "Jumlah"), margin = list(t = 30))
  })

  output$tbl_katalog <- renderDT({
    d <- kat_filter()
    tabel_dt(data.frame(
      Tanggal = d$tanggal, Magnitudo = d$mag, Kedalaman = d$dep,
      Lintang = round(d$lat, 4), Bujur = round(d$lon, 4),
      `Jarak ke sesar (km)` = round(d$jrk, 2), check.names = FALSE))
  })

  # ---------------------------------------------------------------
  # HALAMAN 3 | ANALISIS GR
  # ---------------------------------------------------------------
  output$txt_b    <- renderText(format(round(BVAL, 4), nsmall = 4))
  output$txt_b_ci <- renderText({
    paste0("Galat baku ", round(SDB, 4),
           ". Selang kepercayaan bootstrap 95 persen ",
           round(BLO, 3), " sampai ", round(BHI, 3), ".")
  })
  output$txt_a <- renderText(format(round(AVAL, 4), nsmall = 4))

  output$plot_fmd <- renderPlotly({
    req(katalog)
    # Hitung sebaran kumulatif: berapa kejadian dengan M >= tiap nilai bin
    bins <- seq(floor(MAG_MIN * 10) / 10, MAG_MAX, by = 0.1)
    kum  <- sapply(bins, function(m) sum(katalog$mag >= m - 1e-9))
    obs  <- data.frame(m = bins, n = kum) |> filter(n > 0)

    # Garis model pada rentang di atas Mc
    mg  <- seq(MC, MMAX - 0.05, by = 0.05)
    fit <- data.frame(m = mg, n = laju_trunc(mg) * T_THN) |> filter(n > 0.5)

    plot_ly() |>
      add_markers(data = obs, x = ~m, y = ~n, name = "Amatan kumulatif",
                  marker = list(color = WARNA$utama, size = 8, opacity = 0.8),
                  hovertemplate = "M ≥ %{x}<br>%{y} kejadian<extra></extra>") |>
      add_lines(data = fit, x = ~m, y = ~n, name = "Model GR terpotong",
                line = list(color = WARNA$aksen, width = 2.5),
                hovertemplate = "M ≥ %{x}<br>%{y:.1f} model<extra></extra>") |>
      layout(
        # Sumbu logaritmik penting: hukum Gutenberg-Richter berbentuk
        # garis lurus hanya pada skala log, sehingga kecocokan model
        # bisa dinilai secara sekilas.
        yaxis = list(type = "log", title = "Jumlah kumulatif"),
        xaxis = list(title = "Magnitudo"),
        shapes = list(list(type = "line", x0 = MC, x1 = MC, y0 = 0, y1 = 1,
                           yref = "paper",
                           line = list(color = "#27AE60", dash = "dash"))),
        annotations = list(list(x = MC, y = 1, yref = "paper",
                                text = paste("Mc =", MC), showarrow = FALSE,
                                yanchor = "bottom", font = list(size = 11))),
        legend = list(x = 0.65, y = 0.95), margin = list(t = 30))
  })

  output$plot_gft <- renderPlotly({
    req(gft_tab)
    nm <- names(gft_tab)
    plot_ly(gft_tab, x = ~get(nm[1]), y = ~get(nm[4]), type = "scatter",
            mode = "lines+markers",
            line = list(color = WARNA$utama), marker = list(size = 6),
            hovertemplate = "Mc %{x}<br>R %{y:.1f}%<extra></extra>") |>
      layout(xaxis = list(title = "Mc kandidat"),
             yaxis = list(title = "Kecocokan (%)"),
             shapes = list(list(type = "line", x0 = MC, x1 = MC, y0 = 0, y1 = 1,
                                yref = "paper",
                                line = list(color = WARNA$aksen, dash = "dash"))),
             margin = list(t = 30))
  })

  output$plot_sens <- renderPlotly({
    req(sens_tab)
    nm <- names(sens_tab)
    plot_ly(sens_tab) |>
      add_trace(x = ~get(nm[1]), y = ~get(nm[5]), type = "scatter",
                mode = "lines+markers", name = "Nilai b",
                line = list(color = WARNA$utama, width = 2.5),
                marker = list(size = 8),
                error_y = list(array = sens_tab[[6]], color = WARNA$netral),
                hovertemplate = "Buffer %{x} km<br>b %{y:.3f}<extra></extra>") |>
      layout(xaxis = list(title = "Radius buffer (km)"),
             yaxis = list(title = "Nilai b"),
             shapes = list(list(type = "rect", x0 = 24, x1 = 31, y0 = 0, y1 = 1,
                                yref = "paper", fillcolor = "#27AE60",
                                opacity = 0.08, line = list(width = 0))),
             margin = list(t = 30), showlegend = FALSE)
  })

  output$tbl_gft  <- renderDT(tabel_dt(rapi(gft_tab)))
  output$tbl_sens <- renderDT(tabel_dt(rapi(sens_tab)))

  # ---------------------------------------------------------------
  # HALAMAN 4 | PROBABILITAS
  # ---------------------------------------------------------------
  lam <- reactive(laju_trunc(input$k_mag))

  output$kb_lambda <- renderValueBox({
    valueBox(value = format(round(lam(), 5), nsmall = 5),
             subtitle = paste0("Laju tahunan M ≥ ", input$k_mag),
             icon = icon("wave-square"), color = "teal")
  })
  output$kb_tr <- renderValueBox({
    valueBox(value = paste0(round(periode_ulang(lam()), 1), " th"),
             subtitle = "Periode ulang rata-rata",
             icon = icon("clock-rotate-left"), color = "warning")
  })
  output$kb_prob <- renderValueBox({
    p <- prob_hpp(lam(), input$k_thn) * 100
    valueBox(value = paste0(round(p, 2), "%"),
             subtitle = paste0("Peluang minimal satu kejadian dalam ",
                               input$k_thn, " tahun"),
             icon = icon("percent"), color = "danger")
  })

  output$plot_pois <- renderPlotly({
    lt <- lam() * input$k_thn
    k  <- 0:max(6, ceiling(lt + 3 * sqrt(lt)))
    p  <- prob_tepat(k, lam(), input$k_thn) * 100
    # Batang dengan peluang tertinggi diberi warna berbeda supaya
    # jumlah kejadian yang paling mungkin langsung terbaca.
    warna <- ifelse(p == max(p), WARNA$aksen, WARNA$utama)

    plot_ly(x = k, y = p, type = "bar", marker = list(color = warna),
            hovertemplate = "%{x} kejadian<br>%{y:.2f}%<extra></extra>") |>
      layout(xaxis = list(title = "Jumlah kejadian", dtick = 1),
             yaxis = list(title = "Peluang (%)"), margin = list(t = 20))
  })

  output$plot_kurva <- renderPlotly({
    req(length(input$kurva_mag) > 0)
    thn <- 1:150
    warna <- c("#E67E22", "#C0392B", "#8E44AD", "#2980B9", "#16A085")
    p <- plot_ly()
    for (i in seq_along(input$kurva_mag)) {
      m  <- as.numeric(input$kurva_mag[i])
      # Tiap magnitudo dihitung terpisah dengan lajunya sendiri
      pr <- prob_hpp(laju_trunc(m), thn) * 100
      p <- p |> add_lines(x = thn, y = pr,
                          name = paste0("M ≥ ", m),
                          line = list(color = warna[(i - 1) %% 5 + 1], width = 2.5),
                          hovertemplate = paste0("M ≥ ", m,
                            "<br>%{x} tahun<br>%{y:.1f}%<extra></extra>"))
    }
    p |> layout(
      xaxis = list(title = "Horizon waktu (tahun)"),
      yaxis = list(title = "Peluang minimal satu kejadian (%)", range = c(0, 100)),
      shapes = list(list(type = "line", x0 = 0, x1 = 150, y0 = 50, y1 = 50,
                         line = list(color = "#BDC3C7", dash = "dot"))),
      legend = list(x = 0.75, y = 0.25), margin = list(t = 30))
  })

  output$tbl_tembus <- renderTable({
    mg <- c(4.5, 5, 5.5, 6, 6.5)
    tembus <- function(m, target) {
      l <- laju_trunc(m)
      # Dibalik secara analitis dari P = 1 - exp(-lambda*t):
      #   t = -ln(1 - P) / lambda
      t <- -log(1 - target) / l
      if (!is.finite(t) || t > 500) "> 500" else format(round(t, 1), nsmall = 1)
    }
    data.frame(
      Magnitudo = paste0("M ≥ ", mg),
      `P 50%` = sapply(mg, tembus, target = 0.5),
      `P 90%` = sapply(mg, tembus, target = 0.9),
      check.names = FALSE)
  }, striped = TRUE, spacing = "xs", width = "100%")

  output$tbl_prob <- renderDT(tabel_dt(rapi(prob_tab)))
  output$tbl_laju <- renderDT(tabel_dt(rapi(laju_tab)))
}


shinyApp(ui, server)
