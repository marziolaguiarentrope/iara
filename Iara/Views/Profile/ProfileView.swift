import SwiftUI
import SwiftData

struct ProfileView: View {

    @EnvironmentObject var appViewModel: AppViewModel
    @Query private var profiles: [UserProfile]
    @Environment(\.modelContext) private var context
    @State private var showEditProfile = false
    @State private var showNotificationSettings = false

    private var profile: UserProfile? { profiles.first }

    var body: some View {
        NavigationStack {
            List {
                // Profile header section
                Section {
                    ProfileHeaderCell(profile: profile) {
                        showEditProfile = true
                    }
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)

                // Subscription
                Section("Assinatura") {
                    if appViewModel.subscriptionService.isPremium {
                        PremiumStatusRow()
                    } else {
                        Button {
                            appViewModel.showPaywall = true
                        } label: {
                            UpgradeToPremiumRow()
                        }
                        .buttonStyle(.plain)
                    }
                }

                // Health settings
                Section("Configurações do Ciclo") {
                    NavigationLink {
                        CycleSettingsView(profile: profile)
                    } label: {
                        SettingsRow(icon: "calendar.circle.fill", title: "Dados do Ciclo", color: Color(red: 0.91, green: 0.33, blue: 0.48))
                    }

                    NavigationLink {
                        HealthConditionsView(profile: profile)
                    } label: {
                        SettingsRow(icon: "cross.circle.fill", title: "Condições de Saúde", color: Color(red: 0.61, green: 0.44, blue: 0.83))
                    }
                }

                // Notifications
                Section("Notificações") {
                    Button {
                        showNotificationSettings = true
                    } label: {
                        SettingsRow(icon: "bell.fill", title: "Lembretes", color: Color(red: 0.96, green: 0.72, blue: 0.20))
                    }
                    .buttonStyle(.plain)
                }

                // Privacy
                Section("Privacidade e Dados") {
                    NavigationLink {
                        PrivacyView()
                    } label: {
                        SettingsRow(icon: "lock.shield.fill", title: "Privacidade", color: Color(red: 0.32, green: 0.79, blue: 0.55))
                    }

                    Button(role: .destructive) {
                        exportData()
                    } label: {
                        SettingsRow(icon: "square.and.arrow.up", title: "Exportar Dados", color: Color(red: 0.42, green: 0.72, blue: 0.96))
                    }
                    .buttonStyle(.plain)
                }

                // App info
                Section("Sobre") {
                    HStack {
                        Text("Versão")
                            .font(IaraFont.body())
                        Spacer()
                        Text("1.0.0")
                            .font(IaraFont.body())
                            .foregroundColor(.secondary)
                    }

                    Link(destination: URL(string: "https://iara.app/termos")!) {
                        SettingsRow(icon: "doc.text", title: "Termos de Uso", color: .secondary)
                    }

                    Link(destination: URL(string: "https://iara.app/privacidade")!) {
                        SettingsRow(icon: "hand.raised.fill", title: "Política de Privacidade", color: .secondary)
                    }
                }

                // Danger zone
                Section {
                    Button(role: .destructive) {
                        resetOnboarding()
                    } label: {
                        SettingsRow(icon: "arrow.counterclockwise", title: "Redefinir onboarding", color: .red)
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationTitle("Perfil")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showEditProfile) {
            EditProfileView(profile: profile)
        }
        .sheet(isPresented: $showNotificationSettings) {
            NotificationSettingsView()
        }
    }

    private func exportData() {
        // Data export implementation
    }

    private func resetOnboarding() {
        appViewModel.resetOnboarding()
    }
}

// MARK: - Profile Header

struct ProfileHeaderCell: View {
    let profile: UserProfile?
    let onEdit: () -> Void

    var body: some View {
        VStack(spacing: IaraSpacing.md) {
            ZStack {
                Circle()
                    .fill(LinearGradient.iaraGradient)
                    .frame(width: 80, height: 80)
                    .shadow(color: Color(red: 0.91, green: 0.33, blue: 0.48).opacity(0.4), radius: 16)

                Text(profile?.name.prefix(1).uppercased() ?? "I")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }

            VStack(spacing: 4) {
                Text(profile?.name ?? "Usuária Iara")
                    .font(IaraFont.title())
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                if let age = profile?.age {
                    Text("\(age) anos")
                        .font(IaraFont.body())
                        .foregroundColor(.secondary)
                }

                Button(action: onEdit) {
                    Text("Editar perfil")
                        .font(IaraFont.caption(13))
                        .fontWeight(.medium)
                        .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                        .padding(.horizontal, IaraSpacing.md)
                        .padding(.vertical, IaraSpacing.xs)
                        .background(Color(red: 0.97, green: 0.77, blue: 0.83).opacity(0.3))
                        .clipShape(Capsule())
                }
                .padding(.top, IaraSpacing.xs)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(IaraSpacing.xl)
        .background(Color(red: 0.98, green: 0.97, blue: 0.99))
    }
}

// MARK: - Premium Status Row

struct PremiumStatusRow: View {
    var body: some View {
        HStack {
            Image(systemName: "crown.fill")
                .foregroundColor(Color(red: 0.96, green: 0.72, blue: 0.20))

            VStack(alignment: .leading, spacing: 2) {
                Text("Iara Pro ✨")
                    .font(IaraFont.headline())
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                Text("Assinante ativa")
                    .font(IaraFont.caption(12))
                    .foregroundColor(Color(red: 0.32, green: 0.79, blue: 0.55))
            }

            Spacer()

            Image(systemName: "checkmark.seal.fill")
                .foregroundColor(Color(red: 0.32, green: 0.79, blue: 0.55))
        }
    }
}

struct UpgradeToPremiumRow: View {
    var body: some View {
        HStack {
            Image(systemName: "crown.fill")
                .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))

            VStack(alignment: .leading, spacing: 2) {
                Text("Upgrade para Pro")
                    .font(IaraFont.headline())
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                Text("A partir de R$ 17,90/mês")
                    .font(IaraFont.caption(12))
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Settings Row

struct SettingsRow: View {
    let icon: String
    let title: String
    let color: Color

    var body: some View {
        HStack(spacing: IaraSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(color)
                .frame(width: 24)

            Text(title)
                .font(IaraFont.body())
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
        }
    }
}

// MARK: - Edit Profile

struct EditProfileView: View {

    let profile: UserProfile?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var name: String = ""
    @State private var birthDate: Date = Date()
    @State private var hasBirthDate = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Dados pessoais") {
                    TextField("Nome", text: $name)

                    Toggle("Incluir data de nascimento", isOn: $hasBirthDate)

                    if hasBirthDate {
                        DatePicker("Data de nascimento", selection: $birthDate, displayedComponents: .date)
                            .environment(\.locale, Locale(identifier: "pt_BR"))
                    }
                }
            }
            .navigationTitle("Editar Perfil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Salvar") {
                        saveProfile()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .onAppear {
            name = profile?.name ?? ""
            if let bd = profile?.birthDate {
                hasBirthDate = true
                birthDate = bd
            }
        }
    }

    private func saveProfile() {
        if let profile {
            profile.name = name
            profile.birthDate = hasBirthDate ? birthDate : nil
            try? context.save()
        }
        dismiss()
    }
}

// MARK: - Cycle Settings

struct CycleSettingsView: View {

    let profile: UserProfile?
    @Environment(\.modelContext) private var context
    @State private var cycleLength: Int = 28
    @State private var periodDuration: Int = 5
    @State private var lastPeriodDate: Date = Date()

    var body: some View {
        Form {
            Section("Dados do ciclo") {
                Stepper("Ciclo médio: \(cycleLength) dias", value: $cycleLength, in: 14...90)
                Stepper("Duração do período: \(periodDuration) dias", value: $periodDuration, in: 1...10)
            }

            Section("Última menstruação") {
                DatePicker("Data de início", selection: $lastPeriodDate, displayedComponents: .date)
                    .environment(\.locale, Locale(identifier: "pt_BR"))
            }

            Section {
                Button("Salvar alterações") { saveSettings() }
                    .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
            }
        }
        .navigationTitle("Dados do Ciclo")
        .onAppear {
            cycleLength = profile?.averageCycleLength ?? 28
            periodDuration = profile?.averagePeriodDuration ?? 5
            lastPeriodDate = profile?.lastPeriodStartDate ?? Date()
        }
    }

    private func saveSettings() {
        profile?.averageCycleLength = cycleLength
        profile?.averagePeriodDuration = periodDuration
        profile?.lastPeriodStartDate = lastPeriodDate
        try? context.save()
    }
}

// MARK: - Health Conditions

struct HealthConditionsView: View {
    let profile: UserProfile?
    @Environment(\.modelContext) private var context
    @State private var selectedConditions: Set<HealthCondition> = []

    var body: some View {
        Form {
            Section("Condições de saúde") {
                ForEach(HealthCondition.allCases, id: \.self) { condition in
                    Button {
                        if selectedConditions.contains(condition) {
                            selectedConditions.remove(condition)
                        } else {
                            selectedConditions.insert(condition)
                        }
                        saveConditions()
                    } label: {
                        HStack {
                            Text(condition.displayName)
                                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                            Spacer()
                            if selectedConditions.contains(condition) {
                                Image(systemName: "checkmark")
                                    .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Condições de Saúde")
        .onAppear {
            selectedConditions = Set((profile?.healthConditions ?? []).compactMap { HealthCondition(rawValue: $0) })
        }
    }

    private func saveConditions() {
        profile?.healthConditions = selectedConditions.map { $0.rawValue }
        try? context.save()
    }
}

// MARK: - Notification Settings

struct NotificationSettingsView: View {

    @Environment(\.dismiss) private var dismiss
    @State private var periodReminder = true
    @State private var fertileWindowReminder = true
    @State private var ovulationReminder = true
    @State private var dailyLogReminder = true
    @State private var bbtReminder = false
    @State private var dailyLogHour: Int = 20

    var body: some View {
        NavigationStack {
            Form {
                Section("Lembretes de Ciclo") {
                    Toggle("Menstruação se aproximando", isOn: $periodReminder)
                    Toggle("Início da janela fértil", isOn: $fertileWindowReminder)
                    Toggle("Dia da ovulação", isOn: $ovulationReminder)
                }

                Section("Registro Diário") {
                    Toggle("Lembrete diário", isOn: $dailyLogReminder)
                    if dailyLogReminder {
                        Stepper("Horário: \(dailyLogHour)h", value: $dailyLogHour, in: 6...23)
                    }
                }

                Section("TTC") {
                    Toggle("Lembrete de temperatura basal (6h30)", isOn: $bbtReminder)
                }

                Section {
                    Button("Salvar preferências") { saveAndDismiss() }
                        .foregroundColor(Color(red: 0.91, green: 0.33, blue: 0.48))
                }
            }
            .navigationTitle("Notificações")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fechar") { dismiss() }
                }
            }
        }
    }

    private func saveAndDismiss() {
        NotificationService.shared.cancelAllNotifications()
        if dailyLogReminder { NotificationService.shared.scheduleDailyLogReminder(hour: dailyLogHour) }
        if bbtReminder { NotificationService.shared.scheduleBBTReminder() }
        dismiss()
    }
}

// MARK: - Privacy

struct PrivacyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IaraSpacing.lg) {
                Text("Seus dados são seus")
                    .font(IaraFont.title())
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))

                VStack(alignment: .leading, spacing: IaraSpacing.sm) {
                    PrivacyItem(icon: "iphone", title: "Armazenamento local", description: "Todos os seus dados de ciclo, humor e sintomas são armazenados apenas no seu dispositivo. Nunca saem do seu iPhone.")
                    PrivacyItem(icon: "eye.slash.fill", title: "Sem rastreamento", description: "A Iara não vende seus dados de saúde a terceiros nem para fins publicitários.")
                    PrivacyItem(icon: "lock.fill", title: "Criptografia", description: "Os dados são protegidos pelo sistema de segurança do seu iPhone (Secure Enclave).")
                    PrivacyItem(icon: "trash.fill", title: "Direito ao esquecimento", description: "Você pode excluir todos os seus dados a qualquer momento nas configurações.")
                }
            }
            .padding(IaraSpacing.md)
        }
        .background(Color.white)
        .navigationTitle("Privacidade")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct PrivacyItem: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: IaraSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(Color(red: 0.32, green: 0.79, blue: 0.55))
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(IaraFont.headline(15))
                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.18))
                Text(description)
                    .font(IaraFont.body(14))
                    .foregroundColor(.secondary)
            }
        }
        .padding(IaraSpacing.md)
        .background(Color(red: 0.98, green: 0.99, blue: 0.98))
        .clipShape(RoundedRectangle(cornerRadius: IaraRadius.md))
    }
}
