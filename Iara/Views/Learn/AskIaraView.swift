import SwiftUI

struct AskIaraView: View {

    @Environment(\.dismiss) private var dismiss
    @State private var inputText = ""
    @State private var messages: [ChatMessage] = []
    @State private var isTyping = false
    @FocusState private var isInputFocused: Bool

    struct ChatMessage: Identifiable {
        let id = UUID()
        let text: String
        let isUser: Bool
        let timestamp = Date()
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {

                // Disclaimer banner
                HStack(spacing: IaraSpacing.sm) {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(Color(red: 0.42, green: 0.72, blue: 0.96))
                    Text("A Iara oferece informações educacionais. Não substitui consulta médica.")
                        .font(IaraFont.caption(12))
                        .foregroundColor(.secondary)
                }
                .padding(IaraSpacing.sm)
                .background(Color(red: 0.42, green: 0.72, blue: 0.96).opacity(0.1))

                // Messages
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: IaraSpacing.md) {

                            // Welcome message
                            if messages.isEmpty {
                                WelcomeMessageBubble()
                                    .padding(.top, IaraSpacing.lg)
                            }

                            ForEach(messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }

                            if isTyping {
                                TypingIndicator()
                            }
                        }
                        .padding(IaraSpacing.md)
                    }
                    .onChange(of: messages.count) { _, _ in
                        if let last = messages.last {
                            withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                        }
                    }
                }

                // Input
                HStack(spacing: IaraSpacing.sm) {
                    TextField("Pergunte sobre saúde reprodutiva...", text: $inputText, axis: .vertical)
                        .font(IaraFont.body())
                        .lineLimit(1...4)
                        .padding(.horizontal, IaraSpacing.md)
                        .padding(.vertical, IaraSpacing.sm)
                        .background(Color.gray.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: IaraRadius.xl))
                        .focused($isInputFocused)

                    Button {
                        sendMessage()
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 36))
                            .foregroundStyle(inputText.isEmpty ? Color.gray.opacity(0.3) : LinearGradient.iaraGradient)
                    }
                    .disabled(inputText.isEmpty)
                }
                .padding(IaraSpacing.md)
                .background(Color.white)
            }
            .background(Color(red: 0.98, green: 0.97, blue: 0.99))
            .navigationTitle("Pergunte à Iara 🌸")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fechar") { dismiss() }
                }
            }
        }
    }

    private func sendMessage() {
        guard !inputText.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let userMessage = ChatMessage(text: inputText, isUser: true)
        messages.append(userMessage)
        let question = inputText
        inputText = ""
        IaraHaptic.light()

        // Simulate response
        isTyping = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            isTyping = false
            let response = generateResponse(for: question)
            messages.append(ChatMessage(text: response, isUser: false))
        }
    }

    private func generateResponse(for question: String) -> String {
        let q = question.lowercased()

        if q.contains("sop") || q.contains("ovários policísticos") {
            return "A SOP (Síndrome dos Ovários Policísticos) é uma condição hormonal muito comum no Brasil, afetando 10-20% das mulheres em idade reprodutiva. Os principais sintomas incluem ciclos irregulares, acne, crescimento de pelos e dificuldade para engravidar. O diagnóstico é feito com ultrassom e exames hormonais. Se você suspeita de SOP, converse com seu ginecologista ou endocrinologista — muitos exames são cobertos pelo SUS! 💙"
        } else if q.contains("ovulação") || q.contains("fértil") {
            return "A ovulação geralmente ocorre cerca de 14 dias antes da sua próxima menstruação — não necessariamente no dia 14 do ciclo! Os melhores sinais de fertilidade são: muco cervical tipo 'clara de ovo', aumento leve da temperatura basal (pós-ovulação), e teste de LH positivo. A janela fértil tem cerca de 6 dias: 5 dias antes da ovulação + o dia dela. 🥚"
        } else if q.contains("temperatura") || q.contains("tbc") || q.contains("basal") {
            return "A Temperatura Basal Corporal (TBC) deve ser medida antes de se levantar, após pelo menos 3h de sono contínuo, sempre no mesmo horário. Use um termômetro com 2 casas decimais. Após a ovulação, a temperatura sobe 0,2-0,5°C e permanece elevada até a próxima menstruação. Três dias consecutivos acima da linha de cobertura confirmam que você ovulou. 🌡️"
        } else if q.contains("menstruação") || q.contains("período") || q.contains("ciclo") {
            return "Um ciclo menstrual normal dura entre 21 e 35 dias, e a menstruação entre 2 e 7 dias. O que importa é a regularidade *para você* — variações de até 7 dias são normais. Se seus ciclos variam mais de 9 dias ou você fica mais de 3 meses sem menstruar, vale conversar com um ginecologista. 💗"
        } else if q.contains("engravidar") || q.contains("ttc") || q.contains("gravidez") {
            return "Para aumentar as chances de engravidar: registre seu ciclo diariamente, identifique sua janela fértil (5 dias antes + dia da ovulação), faça relação nesses dias, tome ácido fólico 400mcg/dia desde já, e cuide da saúde geral. Se você tem menos de 35 anos, tente por 12 meses antes de buscar especialista. Com 35+ anos, o prazo é 6 meses. 🌟"
        } else if q.contains("endometriose") {
            return "A endometriose é uma condição em que tecido similar ao endométrio cresce fora do útero, causando dor intensa, cólicas severas, dor na relação sexual e dificuldade para engravidar. O diagnóstico definitivo é por laparoscopia. Peça encaminhamento ao ginecologista pelo SUS se seus sintomas forem intensos — você merece ser ouvida! 💙"
        } else if q.contains("sus") || q.contains("ubs") || q.contains("exame") {
            return "No SUS, você tem direito a consultas ginecológicas, exames hormonais, ultrassom transvaginal, pré-natal completo e muito mais! Acesse a aba 'Como Pedir pelo SUS' na seção Aprenda para um guia completo de como solicitar cada exame na sua UBS. Seu direito à saúde é garantido pela Constituição! 🏥"
        } else {
            return "Boa pergunta! 🌸 Sou a Iara, sua companheira de saúde reprodutiva. Posso te ajudar com dúvidas sobre ciclo menstrual, ovulação, fertilidade, SOP, endometriose, gravidez e exames pelo SUS. Reformule sua pergunta ou explore os artigos na aba Aprenda para informações mais detalhadas. Lembre-se: sempre consulte seu médico para orientação personalizada! 💗"
        }
    }
}

// MARK: - Chat Bubbles

struct WelcomeMessageBubble: View {
    var body: some View {
        VStack(alignment: .leading, spacing: IaraSpacing.md) {
            HStack(spacing: IaraSpacing.sm) {
                ZStack {
                    Circle()
                        .fill(LinearGradient.iaraGradient)
                        .frame(width: 40, height: 40)
                    Text("🌸")
                        .font(.system(size: 20))
                }
                Text("Iara")
                    .font(IaraFont.headline(14))
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
            }

            Text("Olá! Sou a Iara, sua companheira de saúde reprodutiva. Pode me perguntar sobre:\n\n• Ciclo menstrual e ovulação\n• Fertilidade e TTC\n• Temperatura basal e muco cervical\n• SOP e endometriose\n• Como pedir exames pelo SUS\n• Gravidez e pré-natal\n\nO que você quer saber hoje? 💗")
                .font(IaraFont.body(14))
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                .padding(IaraSpacing.md)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: IaraRadius.lg, style: .continuous))
                .shadow(color: .black.opacity(0.06), radius: 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct MessageBubble: View {
    let message: AskIaraView.ChatMessage

    var body: some View {
        HStack {
            if message.isUser { Spacer() }

            Text(message.text)
                .font(IaraFont.body(15))
                .foregroundColor(message.isUser ? .white : Color(red: 0.10, green: 0.10, blue: 0.18))
                .padding(IaraSpacing.md)
                .background(
                    message.isUser
                        ? AnyView(LinearGradient.iaraGradient)
                        : AnyView(Color.white)
                )
                .clipShape(RoundedRectangle(
                    cornerRadius: IaraRadius.lg,
                    style: .continuous
                ))
                .shadow(color: .black.opacity(0.06), radius: 8)
                .frame(maxWidth: UIScreen.main.bounds.width * 0.75, alignment: message.isUser ? .trailing : .leading)

            if !message.isUser { Spacer() }
        }
    }
}

struct TypingIndicator: View {
    @State private var animate = false

    var body: some View {
        HStack {
            HStack(spacing: 4) {
                ForEach(0..<3) { i in
                    Circle()
                        .fill(Color.gray.opacity(0.5))
                        .frame(width: 8, height: 8)
                        .offset(y: animate ? -4 : 0)
                        .animation(
                            .easeInOut(duration: 0.5).repeatForever().delay(Double(i) * 0.15),
                            value: animate
                        )
                }
            }
            .padding(IaraSpacing.md)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: IaraRadius.lg))
            .shadow(color: .black.opacity(0.06), radius: 8)

            Spacer()
        }
        .onAppear { animate = true }
    }
}
