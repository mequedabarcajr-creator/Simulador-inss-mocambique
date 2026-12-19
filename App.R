library(shiny)
library(shinydashboard)

ui <- dashboardPage(
  dashboardHeader(title = "Simulador INSS Moçambique"),
  dashboardSidebar(
    sidebarMenu(
      menuItem("Pensão por Velhice", tabName = "velhice", icon = icon("user-clock")),
      menuItem("Pensão por Invalidez", tabName = "invalidez", icon = icon("wheelchair")),
      menuItem("Pensão de Sobrevivência", tabName = "sobrevivencia", icon = icon("users")),
      menuItem("Pensão Reduzida", tabName = "reduzida", icon = icon("percent")),
      menuItem("Subsídios", tabName = "subsidios", icon = icon("medkit")),
      menuItem("Prestações por Morte", tabName = "morte", icon = icon("cross")),
      menuItem("Sobre a Lei", tabName = "sobre", icon = icon("book"))
    )
  ),
  dashboardBody(
    tags$head(
      tags$style(HTML("
        .footer-custom {
          background-color: #222d32;
          color: #b8c7ce;
          text-align: center;
          padding: 20px 15px 25px 15px;
          margin-top: 30px;
          border-top: 3px solid #00a65a;
          font-size: 13px;
          line-height: 1.6;
        }
        .footer-custom b { color: #ffffff; }
        .footer-custom .disclaimer {
          font-size: 11.5px;
          color: #8aa4af;
          max-width: 850px;
          margin: 10px auto 0 auto;
          text-align: justify;
        }
      "))
    ),
    tabItems(
      # ===== ABA 1 - VELHICE + ART 32 =====
      tabItem(tabName = "velhice",
              h2("Pensão por Velhice - Art. 29 a 32"), p("PV = N / 420 x RMM"),
              fluidRow(
                box(title = "Os teus dados", width = 4, status = "primary", solidHeader = TRUE,
                    selectInput("sexo_v", "Sexo:", c("Homem", "Mulher")),
                    numericInput("idade_v", "Idade actual:", 55, min = 18, max = 90),
                    radioButtons("tipo_tempo_v", "Tempo em:", c("Anos" = "anos", "Meses" = "meses"), inline = TRUE),
                    numericInput("tempo_v", "Tempo de contribuição:", 20, min = 0),
                    numericInput("rmm_v", "RMM - últimos 5 anos (MT):", 25000, min = 0),
                    numericInput("sal_min_v", "Salário mínimo mais baixo (MT):", 6500, min = 0),
                    actionButton("calc_v", "Calcular", class = "btn-primary btn-block")
                ),
                box(title = "Resultado", width = 8, status = "success", solidHeader = TRUE,
                    valueBoxOutput("v_pensao", width = 12), verbatimTextOutput("v_detalhe"), uiOutput("v_alerta")
                )
              ),
              fluidRow(
                box(title = "Art. 32 - Pagar Diferença - Dc = RMM x (1+i) x Tc x Nf", width = 12, status = "danger", solidHeader = TRUE,
                    fluidRow(
                      column(4, numericInput("i_art32", "Taxa i (ex: 0.05):", 0.05, min = 0, max = 1, step = 0.01)),
                      column(4, numericInput("tc_art32", "Taxa Tc:", 0.07, min = 0, max = 1, step = 0.01)),
                      column(4, br(), actionButton("calc_art32", "Calcular Diferença", class = "btn-danger btn-block"))
                    ), br(), verbatimTextOutput("v_art32"), uiOutput("v_alerta_art32")
                )
              )
      ),
      # ===== ABA 2 - INVALIDEZ =====
      tabItem(tabName = "invalidez",
              h2("Pensão por Invalidez - Art. 37 a 39"), p("PI = N / 420 x RMM x i / I"),
              fluidRow(
                box(title = "Os teus dados", width = 4, status = "warning", solidHeader = TRUE,
                    selectInput("sexo_inv", "Sexo:", c("Homem", "Mulher")),
                    numericInput("i_inv", "Idade na invalidez (i):", 40, min = 18, max = 65),
                    radioButtons("tipo_tempo_inv", "Tempo em:", c("Anos" = "anos", "Meses" = "meses"), inline = TRUE),
                    numericInput("tempo_inv", "Total contribuições (N):", 10, min = 0),
                    numericInput("meses_5anos_inv", "Meses nos últimos 5 anos:", 30, min = 0),
                    numericInput("rmm_inv", "RMM (MT):", 20000, min = 0),
                    numericInput("sal_min_inv", "Salário mínimo mais baixo (MT):", 6500, min = 0),
                    actionButton("calc_inv", "Calcular", class = "btn-warning btn-block")
                ),
                box(title = "Resultado", width = 8, status = "warning", solidHeader = TRUE,
                    valueBoxOutput("v_pensao_inv", width = 12), verbatimTextOutput("v_detalhe_inv"), uiOutput("v_alerta_inv")
                )
              )
      ),
      # ===== ABA 3 - SOBREVIVÊNCIA =====
      tabItem(tabName = "sobrevivencia",
              h2("Pensão de Sobrevivência - Art. 40"), p("Vitalícia: 40% PV + 20% PV x d | Temporária: 30% PV + 20% PV x d"),
              fluidRow(
                box(title = "Dados do falecido", width = 4, status = "info", solidHeader = TRUE,
                    selectInput("tipo_sob", "Tipo:", c("Vitalícia" = "vitalicia", "Temporária" = "temporaria")),
                    radioButtons("tipo_tempo_sob", "Tempo em:", c("Anos" = "anos", "Meses" = "meses"), inline = TRUE),
                    numericInput("tempo_sob", "Tempo falecido (N):", 20, min = 0),
                    numericInput("rmm_sob", "RMM falecido (MT):", 25000, min = 0),
                    numericInput("d_sob", "Nº órfãos (d):", 2, min = 0, max = 10),
                    numericInput("sal_min_sob", "Salário mínimo mais baixo (MT):", 6500, min = 0),
                    actionButton("calc_sob", "Calcular", class = "btn-info btn-block")
                ),
                box(title = "Resultado", width = 8, status = "info", solidHeader = TRUE,
                    valueBoxOutput("v_pensao_sob", width = 12), verbatimTextOutput("v_detalhe_sob"), uiOutput("v_alerta_sob")
                )
              )
      ),
      # ===== ABA 4 - REDUZIDA =====
      tabItem(tabName = "reduzida",
              h2("Pensão Reduzida - Art. 33"), p("Reduzida = 50% x PV | 120 a 239 meses | NÃO aplica Mínima"),
              fluidRow(
                box(title = "Os teus dados", width = 4, status = "success", solidHeader = TRUE,
                    selectInput("sexo_red", "Sexo:", c("Homem", "Mulher")),
                    numericInput("idade_red", "Idade actual:", 55, min = 18, max = 90),
                    radioButtons("tipo_tempo_red", "Tempo em:", c("Anos" = "anos", "Meses" = "meses"), inline = TRUE),
                    numericInput("tempo_red", "Tempo contribuição:", 15, min = 0),
                    numericInput("rmm_red", "RMM (MT):", 20000, min = 0),
                    numericInput("sal_min_red", "Salário mínimo mais baixo (MT):", 6500, min = 0),
                    actionButton("calc_red", "Calcular", class = "btn-success btn-block")
                ),
                box(title = "Resultado", width = 8, status = "success", solidHeader = TRUE,
                    valueBoxOutput("v_pensao_red", width = 12), verbatimTextOutput("v_detalhe_red"), uiOutput("v_alerta_red")
                )
              )
      ),
      # ===== ABA 5 - SUBSÍDIOS =====
      tabItem(tabName = "subsidios",
              h2("Subsídios - Art. 23 a 28"),
              fluidRow(
                box(title = "Escolhe o Subsídio", width = 4, status = "primary", solidHeader = TRUE,
                    selectInput("tipo_sub", "Tipo de Subsídio:", c("Doença - Art. 23" = "doenca", "Internamento - Art. 26" = "internamento", "Maternidade - Art. 27" = "maternidade")),
                    numericInput("total_R_sub", "Total R - Soma dos salários (MT):", 120000, min = 0),
                    numericInput("meses_contrib_sub", "Meses de contribuição no período de garantia:", 6, min = 0),
                    checkboxInput("acidente_sub", "Foi por acidente? (Doença - dispensa garantia)", FALSE),
                    numericInput("dias_sub", "Dias de baixa / internamento / licença:", 30, min = 1),
                    selectInput("tipo_doenca_sub", "Tipo de doença (só p/ Doença):", c("Normal" = "normal", "Tuberculose / Lepra / Cancro" = "grave")),
                    actionButton("calc_sub", "Calcular Subsídio", class = "btn-primary btn-block")
                ),
                box(title = "Resultado", width = 8, status = "success", solidHeader = TRUE,
                    valueBoxOutput("v_sub", width = 12), verbatimTextOutput("v_detalhe_sub"), uiOutput("v_alerta_sub")
                )
              ),
              fluidRow(
                box(title = "Como funciona", width = 12, status = "info", solidHeader = TRUE,
                    p("Doença: SD = R / 180 | R = 6 meses nos 12 meses antes | Máx 365 dias, 730 se grave | Garantia: 3 meses em 12 meses"),
                    p("Internamento: SI = R / 90 | R = 3 meses nos 6 meses antes | Garantia: 3 meses em 6 meses"),
                    p("Maternidade: SM = R / 180 | R = 6 meses nos 12 meses antes | 100% x 60 dias | Garantia: 12 meses em 18 meses")
                )
              )
      ),
      # ===== ABA 6 - PRESTAÇÕES POR MORTE =====
      tabItem(tabName = "morte",
              h2("Prestações por Morte - Art. 40 a 47"),
              fluidRow(
                box(title = "Dados do falecido", width = 4, status = "danger", solidHeader = TRUE,
                    selectInput("tipo_falecido", "Falecido era:", c("Beneficiário activo" = "beneficiario", "Pensionista Velhice / Invalidez / Reduzida" = "pensionista")),
                    numericInput("rmm_morte", "RMM ou Pensão do mês do falecimento (MT):", 20000, min = 0),
                    numericInput("meses_contrib_morte", "Meses nos 12 meses antes da morte:", 6, min = 0),
                    numericInput("valor_funeral", "Valor Subsídio Funeral - Diploma Ministerial (MT):", 15000, min = 0),
                    checkboxInput("tem_conjuge", "Tem cônjuge / unido de facto?", TRUE),
                    checkboxInput("tem_filhos", "Tem filhos com direito?", TRUE),
                    numericInput("n_filhos_morte", "Nº de filhos com direito:", 2, min = 0),
                    actionButton("calc_morte", "Calcular", class = "btn-danger btn-block")
                ),
                box(title = "Resultado", width = 8, status = "danger", solidHeader = TRUE,
                    valueBoxOutput("v_morte", width = 12), verbatimTextOutput("v_detalhe_morte"), uiOutput("v_alerta_morte")
                )
              )
      ),
      tabItem(tabName = "sobre",
              h2("Sobre"),
              p("Simulador informativo baseado no Decreto que regula a Segurança Social em Moçambique."),
              p("Mínima = 90% salário mínimo mais baixo. Aplica-se a Velhice, Invalidez, Sobrevivência. NÃO se aplica à Reduzida."),
              p("Funeral: valor fixado por Diploma Ministerial - Art. 47. Atualizar sempre que mudar."),
              p("Projeto Principal - Simulador INSS Moçambique - 6 Módulos")
      )
    ),
    # ===== RODAPÉ - MEQUE DA BARCA =====
    div(class = "footer-custom",
        HTML("<b>Desenvolvido por Meque da Barca</b> | Actuário<br/>"),
        HTML("© 2026 Meque da Barca. All Rights Reserved. Todos os direitos reservados.<br/>"),
        div(class = "disclaimer",
            HTML("<b>NOTA IMPORTANTE - ISENÇÃO DE RESPONSABILIDADE:</b> Este aplicativo apresenta apenas <b>simulações baseadas no Decreto</b> que regula a Segurança Social em Moçambique e tem fins meramente informativos e educativos. Os valores aqui calculados <b>não substituem as práticas, cálculos oficiais e decisões do INSS</b> (Instituto Nacional de Segurança Social), que é a única entidade competente para a atribuição e fixação das pensões, subsídios e prestações. O desenvolvedor não assume qualquer responsabilidade por decisões tomadas com base nos resultados desta simulação, por erros de introdução de dados pelo utilizador ou por alterações legislativas posteriores. Para um cálculo oficial, dirija-se ao INSS.")
        )
    )
  )
)

server <- function(input, output, session) {
  # --- VELHICE ---
  res_v <- eventReactive(input$calc_v, {
    meses_total <- if (input$tipo_tempo_v == "anos") input$tempo_v * 12 else input$tempo_v
    meses_calc <- min(meses_total, 420); idade_reforma <- ifelse(input$sexo_v == "Homem", 60, 55)
    pensao_minima <- 0.9 * input$sal_min_v; pensao_bruta <- input$rmm_v * meses_calc / 420
    if (meses_total >= 240) { tipo <- "Pensão Completa"; pensao <- pensao_bruta; aplicou_minima <- FALSE; if (pensao < pensao_minima) { pensao <- pensao_minima; aplicou_minima <- TRUE }; elegivel <- input$idade_v >= idade_reforma }
    else if (meses_total >= 120) { tipo <- "Pensão Reduzida - 50%"; pensao <- pensao_bruta * 0.5; aplicou_minima <- FALSE; elegivel <- input$idade_v >= idade_reforma }
    else { tipo <- "Sem direito ainda"; pensao <- 0; aplicou_minima <- FALSE; elegivel <- FALSE }
    list(meses_total = meses_total, tipo = tipo, pensao = pensao, pensao_minima = pensao_minima, aplicou_minima = aplicou_minima, idade_reforma = idade_reforma, elegivel = elegivel, taxa = ifelse(input$rmm_v > 0, pensao / input$rmm_v * 100, 0))
  })
  output$v_pensao <- renderValueBox({ r <- res_v(); valueBox(paste0(format(round(r$pensao, 0), big.mark = " "), " MT"), paste0(r$tipo, " | Taxa: ", round(r$taxa, 1), "%"), icon = icon("money-bill-wave"), color = "green") })
  output$v_detalhe <- renderPrint({ r <- res_v(); cat("Meses:", r$meses_total, " | Idade reforma:", r$idade_reforma, "\n"); cat("Já tens idade?", ifelse(r$elegivel, "SIM", "NÃO"), "\n"); cat("Mínima:", format(round(r$pensao_minima, 0), big.mark = " "), " MT\n") })
  output$v_alerta <- renderUI({ r <- res_v(); if (isTRUE(r$aplicou_minima)) div(class = "alert alert-warning", "⚠️ Ajustada para Mínima.") else if (r$meses_total >= 120 & r$meses_total < 240) div(class = "alert alert-info", "ℹ️ Reduzida: 50%. Mínima NÃO se aplica.") })
  res_art32 <- eventReactive(input$calc_art32, { meses_total <- if (input$tipo_tempo_v == "anos") input$tempo_v * 12 else input$tempo_v; idade_reforma <- ifelse(input$sexo_v == "Homem", 60, 55); Nf <- 240 - meses_total; Dc <- input$rmm_v * (1 + input$i_art32) * input$tc_art32 * max(0, Nf); list(Nf = Nf, Dc = Dc, meses_total = meses_total, tem_idade = input$idade_v >= idade_reforma, pode_pagar = meses_total >= 180 & meses_total < 240) })
  output$v_art32 <- renderPrint({ r <- res_art32(); cat("Meses que tens:", r$meses_total, "\n"); cat("Falta (Nf):", max(0, r$Nf), "\n"); cat("Diferença (Dc):", format(round(r$Dc, 0), big.mark = " "), " MT\n") })
  output$v_alerta_art32 <- renderUI({ r <- res_art32(); if (!r$tem_idade) div(class = "alert alert-info", "ℹ️ Ainda não tens idade.") else if (!r$pode_pagar) div(class = "alert alert-danger", "❌ Precisas 180 a 239 meses p/ Art. 32.") else div(class = "alert alert-success", "✔️ Podes pagar a diferença.") })
  # --- INVALIDEZ ---
  res_inv <- eventReactive(input$calc_inv, { meses_total <- if (input$tipo_tempo_inv == "anos") input$tempo_inv * 12 else input$tempo_inv; meses_calc <- min(meses_total, 420); I <- ifelse(input$sexo_inv == "Homem", 60, 55); i <- input$i_inv; elegivel <- i < I & input$meses_5anos_inv >= 30; pi_bruta <- meses_calc / 420 * input$rmm_inv * (i / I); pensao_minima <- 0.9 * input$sal_min_inv; pi_final <- pi_bruta; aplicou_minima <- FALSE; if (elegivel & pi_bruta < pensao_minima) { pi_final <- pensao_minima; aplicou_minima <- TRUE }; list(meses = meses_total, elegivel = elegivel, pi = pi_final, pi_bruta = pi_bruta, pensao_minima = pensao_minima, aplicou_minima = aplicou_minima, I = I, i = i) })
  output$v_pensao_inv <- renderValueBox({ r <- res_inv(); valueBox(paste0(format(round(r$pi, 0), big.mark = " "), " MT"), ifelse(r$elegivel, "Pensão por Invalidez", "Sem direito"), icon = icon("wheelchair"), color = "yellow") })
  output$v_detalhe_inv <- renderPrint({ r <- res_inv(); cat("N:", r$meses, " | i:", r$i, " | I:", r$I, " | i/I:", round(r$i / r$I, 3), "\n"); cat("Bruta:", format(round(r$pi_bruta, 0), big.mark = " "), " MT | Mínima:", format(round(r$pensao_minima, 0), big.mark = " "), " MT\n") })
  output$v_alerta_inv <- renderUI({ r <- res_inv(); if (!r$elegivel) div(class = "alert alert-danger", "❌ Precisa 30 meses nos últimos 5 anos E antes da idade reforma.") else if (isTRUE(r$aplicou_minima)) div(class = "alert alert-warning", "⚠️ Ajustada p/ Mínima.") else div(class = "alert alert-info", "ℹ️ Reavaliação 6 em 6 meses.") })
  # --- SOBREVIVÊNCIA ---
  res_sob <- eventReactive(input$calc_sob, { meses_total <- if (input$tipo_tempo_sob == "anos") input$tempo_sob * 12 else input$tempo_sob; meses_calc <- min(meses_total, 420); pv <- input$rmm_sob * meses_calc / 420; if (input$tipo_sob == "vitalicia") { parte_conjuge <- 0.40 * pv; tipo_nome <- "Vitalícia" } else { parte_conjuge <- 0.30 * pv; tipo_nome <- "Temporária" }; parte_orfaos <- 0.20 * pv * input$d_sob; ps_bruta <- parte_conjuge + parte_orfaos; ps_limitada <- min(ps_bruta, pv); limitou <- ps_bruta > pv; pensao_minima <- 0.9 * input$sal_min_sob; ps_final <- ps_limitada; aplicou_minima <- FALSE; if (ps_final < pensao_minima) { ps_final <- pensao_minima; aplicou_minima <- TRUE }; list(pv = pv, ps_bruta = ps_bruta, ps_final = ps_final, parte_conjuge = parte_conjuge, parte_orfaos = parte_orfaos, limitou = limitou, pensao_minima = pensao_minima, aplicou_minima = aplicou_minima, tipo_nome = tipo_nome) })
  output$v_pensao_sob <- renderValueBox({ r <- res_sob(); valueBox(paste0(format(round(r$ps_final, 0), big.mark = " "), " MT"), paste0("Sobrevivência ", r$tipo_nome), icon = icon("users"), color = "aqua") })
  output$v_detalhe_sob <- renderPrint({ r <- res_sob(); cat("PV falecido:", format(round(r$pv, 0), big.mark = " "), " MT\n"); cat("Cônjuge:", format(round(r$parte_conjuge, 0), big.mark = " "), " | Órfãos:", format(round(r$parte_orfaos, 0), big.mark = " "), "\n"); cat("PS bruta:", format(round(r$ps_bruta, 0), big.mark = " "), " | Mínima:", format(round(r$pensao_minima, 0), big.mark = " "), "\n") })
  output$v_alerta_sob <- renderUI({ r <- res_sob(); if (isTRUE(r$limitou)) div(class = "alert alert-warning", "⚠️ Limitada a 100% da PV.") else if (isTRUE(r$aplicou_minima)) div(class = "alert alert-warning", "⚠️ Ajustada p/ Mínima.") else div(class = "alert alert-info", "ℹ️ Cônjuge + 20% por órfão.") })
  # --- REDUZIDA ---
  res_red <- eventReactive(input$calc_red, { meses_total <- if (input$tipo_tempo_red == "anos") input$tempo_red * 12 else input$tempo_red; meses_calc <- min(meses_total, 420); idade_reforma <- ifelse(input$sexo_red == "Homem", 60, 55); pensao_minima <- 0.9 * input$sal_min_red; tem_idade <- input$idade_red >= idade_reforma; pv <- input$rmm_red * meses_calc / 420; if (tem_idade & meses_total >= 120 & meses_total < 240) { status <- "REDUZIDA"; reduzida <- pv * 0.5; perda <- pv - reduzida } else if (tem_idade & meses_total >= 240) { status <- "COMPLETA"; reduzida <- pv; perda <- 0 } else { status <- "SEM_DIREITO"; reduzida <- 0; perda <- 0 }; list(meses = meses_total, pv = pv, reduzida = reduzida, perda = perda, status = status, tem_idade = tem_idade, idade_reforma = idade_reforma, pensao_minima = pensao_minima) })
  output$v_pensao_red <- renderValueBox({ r <- res_red(); valueBox(paste0(format(round(r$reduzida, 0), big.mark = " "), " MT"), ifelse(r$status == "REDUZIDA", "Reduzida - 50% PV", ifelse(r$status == "COMPLETA", "É Completa", "Sem direito")), icon = icon("percent"), color = "green") })
  output$v_detalhe_red <- renderPrint({ r <- res_red(); cat("Meses:", r$meses, " | Tens idade?", ifelse(r$tem_idade, "SIM", "NÃO"), "\n"); cat("PV completa:", format(round(r$pv, 0), big.mark = " "), " MT\n"); cat("Reduzida (50%):", format(round(r$reduzida, 0), big.mark = " "), " MT | Perda:", format(round(r$perda, 0), big.mark = " "), " MT\n"); cat("Mínima (NÃO se aplica):", format(round(r$pensao_minima, 0), big.mark = " "), " MT\n") })
  output$v_alerta_red <- renderUI({ r <- res_red(); if (r$status == "REDUZIDA") div(class = "alert alert-warning", "⚠️ Mínima NÃO se aplica à Reduzida.") else if (r$status == "COMPLETA") div(class = "alert alert-success", "✔️ Tens 240+ meses, é Completa.") else div(class = "alert alert-danger", "❌ Precisas idade + 120 a 239 meses.") })
  # --- SUBSÍDIOS ---
  res_sub <- eventReactive(input$calc_sub, {
    if (input$tipo_sub == "doenca") { divisor <- 180; garantia_needed <- 3; garantia_ok <- input$meses_contrib_sub >= garantia_needed | isTRUE(input$acidente_sub); diario <- input$total_R_sub / divisor; max_dias <- ifelse(input$tipo_doenca_sub == "grave", 730, 365); nome <- "Subsídio por Doença" }
    else if (input$tipo_sub == "internamento") { divisor <- 90; garantia_needed <- 3; garantia_ok <- input$meses_contrib_sub >= garantia_needed; diario <- input$total_R_sub / divisor; max_dias <- 9999; nome <- "Subsídio por Internamento" }
    else { divisor <- 180; garantia_needed <- 12; garantia_ok <- input$meses_contrib_sub >= garantia_needed; diario <- input$total_R_sub / divisor; max_dias <- 60; nome <- "Subsídio por Maternidade - 60 dias" }
    total <- diario * input$dias_sub
    list(diario = diario, total = total, garantia_ok = garantia_ok, garantia_needed = garantia_needed, max_dias = max_dias, nome = nome, dias = input$dias_sub)
  })
  output$v_sub <- renderValueBox({ r <- res_sub(); valueBox(paste0(format(round(r$total, 0), big.mark = " "), " MT"), paste0(r$nome, " | Total"), icon = icon("medkit"), color = "blue") })
  output$v_detalhe_sub <- renderPrint({ r <- res_sub(); cat("Valor diário:", format(round(r$diario, 2), big.mark = " "), " MT / dia\n"); cat("Dias:", r$dias, " | Máximo:", ifelse(r$max_dias == 9999, "Conforme internamento", r$max_dias), " dias\n"); cat("Total:", format(round(r$total, 0), big.mark = " "), " MT\n"); cat("Garantia exigida:", r$garantia_needed, " meses | Tens garantia?", ifelse(r$garantia_ok, "SIM", "NÃO"), "\n") })
  output$v_alerta_sub <- renderUI({ r <- res_sub(); if (!r$garantia_ok) div(class = "alert alert-danger", "❌ Sem direito: Falta prazo de garantia de ", r$garantia_needed, " meses.") else if (r$dias > r$max_dias) div(class = "alert alert-warning", "⚠️ Ultrapassaste o máximo de ", r$max_dias, " dias.") else div(class = "alert alert-success", "✔️ Tens direito. Pagamento mensal até último dia do mês.") })
  # --- MORTE ---
  res_morte <- eventReactive(input$calc_morte, {
    tem_direito <- ifelse(input$tipo_falecido == "pensionista", TRUE, input$meses_contrib_morte >= 3)
    sub_morte <- 6 * input$rmm_morte
    if (input$tem_conjuge & input$tem_filhos) { parte_conjuge <- sub_morte * 0.5; parte_filhos_total <- sub_morte * 0.5; regra <- "50% cônjuge + 50% filhos" }
    else if (!input$tem_conjuge & input$tem_filhos) { parte_conjuge <- 0; parte_filhos_total <- sub_morte; regra <- "100% filhos" }
    else if (input$tem_conjuge & !input$tem_filhos) { parte_conjuge <- sub_morte; parte_filhos_total <- 0; regra <- "100% cônjuge" }
    else { parte_conjuge <- 0; parte_filhos_total <- 0; regra <- "Sem cônjuge/filhos: vai p/ ascendentes 1º grau em partes iguais" }
    por_filho <- ifelse(input$n_filhos_morte > 0 & input$tem_filhos, parte_filhos_total / max(1, input$n_filhos_morte), 0)
    list(sub_morte = sub_morte, funeral = input$valor_funeral, total = sub_morte + input$valor_funeral, parte_conjuge = parte_conjuge, parte_filhos_total = parte_filhos_total, por_filho = por_filho, regra = regra, tem_direito = tem_direito)
  })
  output$v_morte <- renderValueBox({ r <- res_morte(); valueBox(paste0(format(round(r$total, 0), big.mark = " "), " MT"), "Morte (6x) + Funeral", icon = icon("cross"), color = "red") })
  output$v_detalhe_morte <- renderPrint({ r <- res_morte(); cat("Subsídio por Morte = 6 x ", format(round(input$rmm_morte, 0), big.mark = " "), " = ", format(round(r$sub_morte, 0), big.mark = " "), " MT\n"); cat("Funeral (Diploma):", format(round(r$funeral, 0), big.mark = " "), " MT\n"); cat("TOTAL:", format(round(r$total, 0), big.mark = " "), " MT\n"); cat("Repartição:", r$regra, "\n"); cat("Cônjuge:", format(round(r$parte_conjuge, 0), big.mark = " "), " MT | Filhos total:", format(round(r$parte_filhos_total, 0), big.mark = " "), " MT | Por filho:", format(round(r$por_filho, 0), big.mark = " "), " MT\n") })
  output$v_alerta_morte <- renderUI({ r <- res_morte(); if (!r$tem_direito) div(class = "alert alert-danger", "❌ Sem direito: Beneficiário precisava 3 meses nos 12 meses antes da morte.") else div(class = "alert alert-info", "ℹ️ Funeral pago a quem comprovar despesas. Morte paga em prestação única.") })
}

shinyApp(ui, server)

