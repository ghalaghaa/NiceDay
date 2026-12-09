import SwiftUI

struct SettingsSheet: View {
    @AppStorage(L10n.nameKey) private var savedName = ""
    @AppStorage(L10n.languageKey) private var savedLanguage = "en"
    @AppStorage(Planner.carryOverKey) private var savedCarryOver = true
    @AppStorage(Appearance.key) private var appearance = Appearance.system.rawValue
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var language = "en"
    @State private var carryOver = true

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(tr("Settings"))
                    .font(.system(size: 17, weight: .semibold))
                Spacer()
                CloseButton(size: 28) { dismiss() }
            }
            .padding(.top, 22)

            label("Name").padding(.top, 30)
            TextField(tr("Your name"), text: $name)
                .font(.system(size: 14))
                .textInputAutocapitalization(.words)
                .padding(.horizontal, 12)
                .frame(height: 46)
                .background(Theme.field)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                .padding(.top, 12)

            label("Language").padding(.top, 28)
            HStack(spacing: 10) {
                languageChip("English", code: "en")
                languageChip("العربية", code: "ar")
            }
            .padding(.top, 12)

            label("Appearance").padding(.top, 28)
            HStack(spacing: 10) {
                ForEach(Appearance.allCases) { option in
                    Button { withAnimation(.snappy) { appearance = option.rawValue } } label: {
                        Text(option.title)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Theme.ink.opacity(0.85))
                            .frame(maxWidth: .infinity)
                            .frame(height: 42)
                            .background(appearance == option.rawValue ? Theme.beige : Theme.field)
                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 12)

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(tr("Move unfinished tasks to today"))
                        .font(.system(size: 15, weight: .medium))
                    Text(tr("Tasks you didn't finish move to today automatically."))
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.subtle)
                }
                Spacer()
                Toggle("", isOn: $carryOver)
                    .labelsHidden()
                    .tint(Theme.brown)
            }
            .padding(.top, 30)

            Spacer()

            HStack {
                Spacer()
                Button(action: save) {
                    Text(tr("Save"))
                        .font(.system(size: 19))
                        .foregroundStyle(Theme.ink.opacity(0.85))
                        .frame(width: 229, height: 45)
                        .background(Theme.beige)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
                .opacity(canSave ? 1 : 0.5)
                .disabled(!canSave)
                Spacer()
            }
            .padding(.bottom, 30)
        }
        .padding(.horizontal, 22)
        .background(Theme.bg)
        .presentationDetents([.large])
        .environment(\.layoutDirection, L10n.isArabic ? .rightToLeft : .leftToRight)
        .environment(\.locale, L10n.isArabic ? Locale(identifier: "ar@numbers=latn") : Locale(identifier: "en"))
        .presentationDragIndicator(.visible)
        .onAppear {
            name = savedName
            language = savedLanguage.isEmpty ? "en" : savedLanguage
            carryOver = savedCarryOver
        }
    }

    private var canSave: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    private func label(_ key: String) -> some View {
        Text(tr(key)).font(.system(size: 15, weight: .medium))
    }

    private func languageChip(_ title: String, code: String) -> some View {
        Button { withAnimation(.snappy) { language = code } } label: {
            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Theme.ink.opacity(0.85))
                .frame(maxWidth: .infinity)
                .frame(height: 46)
                .background(language == code ? Theme.beige : Theme.field)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func save() {
        savedName = name.trimmingCharacters(in: .whitespaces)
        savedCarryOver = carryOver
        let changedLanguage = language != savedLanguage
        dismiss()
        if changedLanguage {
            // Let the sheet close before the whole screen redraws in the new language.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { savedLanguage = language }
        }
    }
}
