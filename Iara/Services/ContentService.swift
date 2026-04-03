import Foundation

// MARK: - Static content: articles, SUS guides, etc.

final class ContentService {

    static let shared = ContentService()
    private init() {}

    // MARK: - Articles

    func articles() -> [ArticleContent] {
        [
            ArticleContent(
                id: UUID(),
                title: "Entendendo as fases do seu ciclo menstrual",
                subtitle: "Como o estrogênio e a progesterona influenciam seu humor, energia e corpo ao longo do mês",
                category: .cycle,
                content: """
                Seu ciclo menstrual é muito mais do que apenas a menstruação. Ele é dividido em quatro fases, cada uma com uma orquestra hormonal diferente que influencia como você se sente, sua energia, libido e até como você pensa.

                **Fase Menstrual (dias 1–5 em média)**
                O estrogênio e a progesterona estão no ponto mais baixo. O revestimento uterino se desprende. É normal sentir cólicas, fadiga e querer mais recolhimento. Respeite esse momento.

                **Fase Folicular (dias 6–13)**
                O estrogênio começa a subir. Os folículos ovariam crescem. Você pode se sentir mais disposta, criativa e sociável. Ótimo momento para novos projetos!

                **Fase Ovulatória (dia 14 em média)**
                Pico de estrogênio e LH (hormônio luteinizante). O óvulo é liberado. Muitas mulheres se sentem mais confiantes, comunicativas e com libido aumentada.

                **Fase Lútea (dias 15–28)**
                A progesterona domina. O corpo se prepara para uma possível gravidez. Pode aparecer a TPM — inchaço, irritabilidade, desejo por doces. Isso é fisiológico, não fraqueza.
                """,
                readingTimeMinutes: 5,
                isPremium: false,
                imageName: "article_cycle_phases"
            ),
            ArticleContent(
                id: UUID(),
                title: "SOP: o que é, como afeta o ciclo e o que fazer",
                subtitle: "A Síndrome dos Ovários Policísticos afeta 1 em cada 10 mulheres. Entenda seus ciclos irregulares.",
                category: .pcos,
                content: """
                A Síndrome dos Ovários Policísticos (SOP) é uma das condições hormonais mais comuns em mulheres em idade reprodutiva — afetando entre 10% e 20% das brasileiras.

                **O que é SOP?**
                É uma condição em que os ovários produzem quantidades anormais de andrógenos (hormônios masculinos). Isso pode interferir no desenvolvimento e liberação dos óvulos, resultando em ciclos irregulares ou ausentes.

                **Sintomas mais comuns:**
                • Ciclos irregulares (muito longos, muito curtos ou ausentes)
                • Acne persistente, especialmente no queixo e mandíbula
                • Crescimento de pelos em áreas incomuns
                • Queda de cabelo
                • Dificuldade para engravidar
                • Resistência à insulina e ganho de peso

                **Como a Iara ajuda quem tem SOP:**
                O modo SOP da Iara usa um algoritmo adaptativo que não assume regularidade. Em vez de prever baseado em uma média fixa, ele aprende com seus padrões únicos e usa dados fisiológicos como temperatura basal e muco cervical para identificar quando — ou se — você ovulou.

                **Quando buscar ajuda médica:**
                Se seus ciclos variam mais de 9 dias de diferença entre si, ou se você passou mais de 3 meses sem menstruar, converse com um ginecologista. Peça exames hormonais e ultrassom transvaginal.
                """,
                readingTimeMinutes: 7,
                isPremium: false,
                imageName: "article_pcos"
            ),
            ArticleContent(
                id: UUID(),
                title: "Temperatura Basal Corporal: como medir corretamente",
                subtitle: "O termômetro pode te dizer quando você ovulou — mas há uma técnica certa.",
                category: .fertility,
                content: """
                A Temperatura Basal Corporal (TBC) é a temperatura do seu corpo em repouso completo. Durante a ovulação, a progesterona causa uma elevação de 0,2°C a 0,5°C que persiste até a próxima menstruação.

                **Por que funciona?**
                A progesterona, produzida após a ovulação, é termogênica — ela eleva a temperatura corporal. Ao rastrear essa variação, você pode confirmar que ovulou.

                **Como medir corretamente:**
                1. Use um termômetro digital com duas casas decimais (termômetro basal)
                2. Meça ANTES de se levantar, falar, comer ou beber — idealmente após 3h de sono contínuo
                3. Meça sempre no mesmo horário (variações de 1h podem alterar o resultado)
                4. Meça pelo mesmo método: oral, vaginal ou retal (vaginal e retal são mais precisos)
                5. Registre imediatamente na Iara

                **O que observar:**
                Após a ovulação, sua temperatura sobe e fica elevada por pelo menos 3 dias consecutivos. Esse padrão confirma a ovulação ocorrida.

                **Limitações:**
                • Álcool, febre, sono irregular e turno noturno afetam a leitura
                • Confirma a ovulação APÓS ela acontecer — não prevê com antecedência
                • Combine com muco cervical para maior precisão (Método Sintotérmico)
                """,
                readingTimeMinutes: 6,
                isPremium: true,
                imageName: "article_bbt"
            ),
            ArticleContent(
                id: UUID(),
                title: "Muco cervical: aprenda a ler os sinais do seu corpo",
                subtitle: "O método Billings pode te ajudar a identificar seus dias férteis sem nenhum equipamento.",
                category: .fertility,
                content: """
                O muco cervical é produzido pelo colo do útero e muda de consistência ao longo do ciclo em resposta ao estrogênio. Saber identificá-lo é uma das formas mais naturais de rastrear a fertilidade.

                **Os tipos de muco e o que significam:**

                🔴 Dias secos (logo após a menstruação): Pouco ou nenhum muco. Fertilidade muito baixa.

                🟡 Muco pegajoso/cremoso: Branco ou amarelado, não se estica muito. Fertilidade baixa a moderada.

                🟢 Muco aquoso: Mais líquido, pode ser transparente. Fertilidade crescendo.

                🌟 Clara de ovo (pico de fertilidade): Transparente, elástico, se estica entre os dedos sem quebrar. ESTE é o sinal de maior fertilidade — ovulação está próxima ou acontecendo agora.

                **Como observar:**
                • Observe antes de urinar, limpando da frente para trás
                • Registre cor, textura e capacidade de esticar
                • O pico fértil geralmente é o último dia de muco tipo clara de ovo

                **Eficácia:**
                Quando usado corretamente, o Método Billings tem eficácia de até 99,6% como método contraceptivo natural, segundo a OMS.
                """,
                readingTimeMinutes: 5,
                isPremium: true,
                imageName: "article_mucus"
            ),
            ArticleContent(
                id: UUID(),
                title: "Nutrição no ciclo menstrual: o que comer em cada fase",
                subtitle: "Sua alimentação pode aliviar cólicas, reduzir TPM e melhorar sua energia ao longo do mês.",
                category: .nutrition,
                content: """
                Cada fase do ciclo tem necessidades nutricionais diferentes. Adaptar sua alimentação pode fazer uma diferença enorme em como você se sente.

                **Fase Menstrual: reposição e conforto**
                • Ferro: feijão, lentilha, carne vermelha magra, vegetais verde-escuros
                • Vitamina C junto com o ferro (ajuda na absorção): laranja, limão, acerola
                • Magnésio para cólicas: chocolate amargo 70%+, sementes de abóbora, espinafre
                • Evite: excesso de cafeína, álcool e alimentos ultra-processados

                **Fase Folicular: energia crescente**
                • Proteínas de qualidade: ovos, frango, peixe, leguminosas
                • Zinco para saúde dos folículos: sementes de abóbora, grão-de-bico
                • Prebióticos: fibras, banana, aveia

                **Fase Ovulatória: anti-inflamatórios**
                • Ômega-3: sardinha, salmão, chia, linhaça
                • Antioxidantes: frutas vermelhas, cúrcuma, gengibre
                • Fibras: suporte ao fígado para metabolizar o excesso de estrogênio

                **Fase Lútea: combater a TPM**
                • Magnésio: reduz retenção de líquidos e irritabilidade
                • Vitamina B6: banana, frango, batata-doce
                • Cálcio: laticínios ou bebidas vegetais fortificadas
                • Reduza sal para diminuir inchaço
                """,
                readingTimeMinutes: 8,
                isPremium: false,
                imageName: "article_nutrition"
            ),
            ArticleContent(
                id: UUID(),
                title: "Ansiedade no ciclo: por que o final do mês é tão difícil",
                subtitle: "A relação entre progesterona, serotonina e sua saúde mental ao longo do ciclo.",
                category: .mentalHealth,
                content: """
                Se você se sente mais ansiosa, irritada ou deprimida nos dias antes da menstruação, não é fraqueza. É fisiologia.

                **O que acontece hormonalmente:**
                Na fase lútea (depois da ovulação), a progesterona sobe. Quando cai abruptamente antes da menstruação, ela leva junto a ALOPREGNALOONA — um metabólito que age como calmante natural no cérebro.

                Ao mesmo tempo, o estrogênio baixo antes da menstruação reduz a serotonina disponível, o neurotransmissor do bem-estar.

                **O resultado:** irritabilidade, ansiedade, choro fácil, sensação de estar "no limite" — isso é a TPM, ou em casos mais intensos, o TDPM (Transtorno Disfórico Pré-Menstrual).

                **O que ajuda:**
                • Exercício aeróbico regular (produz endorfinas e reduz inflamação)
                • Magnésio (200-400mg/dia na fase lútea)
                • Reduzir cafeína e álcool
                • Priorizar sono
                • Terapia cognitivo-comportamental

                **Quando buscar ajuda:**
                Se os sintomas afetam significativamente seu trabalho, relacionamentos ou qualidade de vida, converse com um médico. O TDPM tem tratamento eficaz — você não precisa sofrer todo mês.
                """,
                readingTimeMinutes: 6,
                isPremium: false,
                imageName: "article_mental_health"
            )
        ]
    }

    // MARK: - SUS Guides

    func susGuides() -> [SUSExamGuide] {
        [
            SUSExamGuide(
                id: UUID(),
                examName: "Ultrassom Transvaginal",
                condition: "Diagnóstico de SOP, cistos, miomas, endometriose",
                coveredBySUS: true,
                howToRequest: "Solicite na consulta ginecológica na UBS. O médico da UBS pode solicitar como exame de rotina ou investigação de irregularidades menstruais.",
                preparation: "Não é necessário preparo especial. Esvazie a bexiga antes do exame.",
                frequency: "Conforme necessidade clínica, geralmente anual em casos de SOP ou endometriose"
            ),
            SUSExamGuide(
                id: UUID(),
                examName: "Hormônios (FSH, LH, Estradiol, Progesterona)",
                condition: "Avaliação da fertilidade, irregularidades menstruais, SOP, menopausa",
                coveredBySUS: true,
                howToRequest: "Solicite na UBS com o médico de família ou ginecologista. Mencione ciclos irregulares há mais de 3 meses ou dificuldade para engravidar há mais de 1 ano.",
                preparation: "FSH e LH: colher no 2º ou 3º dia do ciclo. Progesterona: colher 7 dias após a ovulação prevista (dia 21 em ciclos de 28 dias). Jejum de 4-8h.",
                frequency: "Conforme avaliação médica"
            ),
            SUSExamGuide(
                id: UUID(),
                examName: "Dosagem de Andrógenos (Testosterona Total, DHEA-S)",
                condition: "Investigação de SOP, hirsutismo, acne hormonal",
                coveredBySUS: true,
                howToRequest: "Solicite ao médico da UBS ou ginecologista relatando sintomas como pelos excessivos, acne persistente e ciclos irregulares. Pode ser necessário encaminhamento à endocrinologia.",
                preparation: "Jejum de 8-12h. Colher pela manhã (pico de andrógenos).",
                frequency: "Diagnóstico inicial e acompanhamento semestral/anual"
            ),
            SUSExamGuide(
                id: UUID(),
                examName: "Espermograma do parceiro",
                condition: "Investigação de infertilidade conjugal",
                coveredBySUS: true,
                howToRequest: "O parceiro deve solicitar com médico urologista ou de família na UBS. Informe que estão tentando engravidar há mais de 1 ano (ou 6 meses se a mulher tiver mais de 35 anos).",
                preparation: "Abstinência sexual de 3-5 dias antes da coleta. Coleta por masturbação em recipiente estéril fornecido pelo laboratório.",
                frequency: "Diagnóstico inicial; repetir em 3 meses se alterado"
            ),
            SUSExamGuide(
                id: UUID(),
                examName: "Histerossalpingografia",
                condition: "Avaliação da permeabilidade das trompas (infertilidade, endometriose)",
                coveredBySUS: true,
                howToRequest: "Solicite com ginecologista. Pode ser necessário encaminhamento para ambulatório especializado de reprodução humana via SISREG.",
                preparation: "Realizado entre o 7º e 10º dia do ciclo. Tome analgésico (ibuprofeno) 1h antes. Leve acompanhante.",
                frequency: "Diagnóstico"
            ),
            SUSExamGuide(
                id: UUID(),
                examName: "Laparoscopia diagnóstica",
                condition: "Diagnóstico definitivo de endometriose",
                coveredBySUS: true,
                howToRequest: "Solicite encaminhamento com ginecologista especializado. Procedimento cirúrgico realizado em hospital. Pode ter fila de espera pelo SUS.",
                preparation: "Jejum de 8h. Internação de 1 dia geralmente. Suspender anticoagulantes e anti-inflamatórios.",
                frequency: "Diagnóstico. Pode ser tratamento simultâneo."
            ),
            SUSExamGuide(
                id: UUID(),
                examName: "Ácido Fólico (suplementação)",
                condition: "Prevenção de defeitos do tubo neural na gravidez",
                coveredBySUS: true,
                howToRequest: "Disponível gratuitamente em todas as UBS para gestantes. Solicite receita ao médico. Deve iniciar pelo menos 3 meses antes de tentar engravidar.",
                preparation: "Tomar 400mcg/dia para mulheres saudáveis. 4mg/dia para mulheres com histórico de gravidez com defeito de tubo neural.",
                frequency: "Diariamente, do pré-concepcional ao 1º trimestre"
            ),
            SUSExamGuide(
                id: UUID(),
                examName: "Pré-natal completo no SUS",
                condition: "Acompanhamento da gestação",
                coveredBySUS: true,
                howToRequest: "Procure a UBS mais próxima assim que suspeitar da gravidez. O pré-natal é garantido pelo SUS a todas as gestantes (Lei 9.263). Apresente exame de gravidez positivo.",
                preparation: "Leve documentos pessoais (RG, CPF, cartão SUS). O acompanhamento incluirá consultas, exames e vacinas.",
                frequency: "Mínimo de 6 consultas: até 28ª semana (mensais), 28-36ª semana (quinzenais), 36-40ª semana (semanais)"
            )
        ]
    }
}
