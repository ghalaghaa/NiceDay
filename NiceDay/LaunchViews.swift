import SwiftUI

/// Root: calendar loader every launch, then the first-run setup once, then Home.
struct RootView: View {
    @AppStorage(L10n.languageKey) private var language = ""
    @AppStorage(L10n.nameKey) private var name = ""
    @State private var loading = true
    @AppStorage(Appearance.key) private var appearance = Appearance.system.rawValue

    var body: some View {
        ZStack {
            if loading {
                CalendarLoader {
                    withAnimation(.easeInOut(duration: 0.45)) { loading = false }
                }
                .transition(.opacity)
            } else if language.isEmpty || name.isEmpty {
                OnboardingView()
                    .transition(.opacity)
            } else {
                HomeView()
                    .id(language)
                    .environment(\.layoutDirection, language == "ar" ? .rightToLeft : .leftToRight)
                    .environment(\.locale, language == "ar" ? Locale(identifier: "ar@numbers=latn") : Locale(identifier: "en"))
                    .transition(.opacity)
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .preferredColorScheme((Appearance(rawValue: appearance) ?? .system).scheme)
    }
}

// MARK: - Calendar loader

/// A little calendar whose day squares fill in one by one.
struct CalendarLoader: View {
    let onFinish: () -> Void

    private let columns = 7
    private let rows = 5
    private let cell: CGFloat = 16
    private let gap: CGFloat = 6
    private let palette = Flag.allCases.map(\.color) + [Theme.beige]

    @State private var filled = 0
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 26) {
            calendar
                .scaleEffect(appeared ? 1 : 0.85)
                .opacity(appeared ? 1 : 0)

            HStack(spacing: 5) {
                ForEach(0..<3) { i in
                    Circle()
                        .fill(Theme.brown)
                        .frame(width: 6, height: 6)
                        .opacity(filled % 3 == i ? 1 : 0.25)
                }
            }
            .opacity(appeared ? 1 : 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.bg)
        .environment(\.layoutDirection, .leftToRight)
        .task {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) { appeared = true }
            try? await Task.sleep(for: .milliseconds(250))
            for i in 1...(columns * rows) {
                try? await Task.sleep(for: .milliseconds(38))
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { filled = i }
            }
            try? await Task.sleep(for: .milliseconds(450))
            onFinish()
        }
    }

    private var width: CGFloat { CGFloat(columns) * cell + CGFloat(columns - 1) * gap + 28 }

    private var calendar: some View {
        VStack(spacing: 0) {
            // Header bar with binder rings.
            ZStack {
                UnevenRoundedRectangle(topLeadingRadius: 18, topTrailingRadius: 18, style: .continuous)
                    .fill(Theme.brown)
                    .frame(height: 34)
                HStack(spacing: 6) {
                    ForEach(Flag.allCases) { f in
                        Circle().fill(f.color).frame(width: 5, height: 5)
                    }
                }
            }
            .overlay(alignment: .top) {
                HStack {
                    ring
                    Spacer()
                    ring
                }
                .padding(.horizontal, 30)
                .offset(y: -9)
            }

            VStack(spacing: gap) {
                ForEach(0..<rows, id: \.self) { r in
                    HStack(spacing: gap) {
                        ForEach(0..<columns, id: \.self) { c in
                            let index = r * columns + c
                            let on = index < filled
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(on ? palette[index % palette.count] : Theme.card)
                                .frame(width: cell, height: cell)
                                .scaleEffect(on ? 1 : 0.55)
                        }
                    }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity)
            .background(Theme.bg)
            .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 18, bottomTrailingRadius: 18, style: .continuous))
        }
        .frame(width: width)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Theme.bg)
                .shadow(color: Theme.shadow.opacity(0.10), radius: 14, x: 0, y: 6)
        )
    }

    private var ring: some View {
        Capsule()
            .fill(Theme.beige)
            .frame(width: 8, height: 20)
            .overlay(Capsule().stroke(Theme.brown.opacity(0.6), lineWidth: 1.5))
    }
}

// MARK: - First run: language and name

struct OnboardingView: View {
    @AppStorage(L10n.languageKey) private var savedLanguage = ""
    @AppStorage(L10n.nameKey) private var savedName = ""

    @State private var language: String?
    @State private var name = ""
    @FocusState private var nameFocused: Bool

    private var arabic: Bool { language == "ar" }
    private var canContinue: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if language == nil {
                languageStep
                    .transition(.asymmetric(insertion: .opacity, removal: .move(edge: .leading).combined(with: .opacity)))
            } else {
                nameStep
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .padding(.horizontal, 26)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.bg)
        .environment(\.layoutDirection, arabic ? .rightToLeft : .leftToRight)
    }

    private var languageStep: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Choose your language")
                .font(.system(size: 24, weight: .medium))
                .padding(.top, 110)
            Text("اختر لغتك")
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(Theme.subtle)
                .padding(.top, 6)

            VStack(spacing: 16) {
                languageButton("English", code: "en")
                languageButton("العربية", code: "ar")
            }
            .padding(.top, 50)
            Spacer()
        }
    }

    private func languageButton(_ title: String, code: String) -> some View {
        Button {
            withAnimation(.snappy) { language = code }
            Task {
                try? await Task.sleep(for: .milliseconds(450))
                nameFocused = true
            }
        } label: {
            Text(title)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Theme.ink.opacity(0.85))
                .frame(maxWidth: .infinity)
                .frame(height: 58)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var nameStep: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                nameFocused = false
                withAnimation(.snappy) { language = nil }
            } label: {
                Image(systemName: "chevron.backward")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(Theme.ink.opacity(0.6))
                    .frame(width: 34, height: 34, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, 60)

            Text(arabic ? "ما اسمك؟" : "What's your name?")
                .font(.system(size: 24, weight: .medium))
                .padding(.top, 16)
            Text(arabic ? "عشان نرحب فيك كل يوم" : "So we can greet you every day")
                .font(.system(size: 14))
                .foregroundStyle(Theme.subtle)
                .padding(.top, 6)

            TextField(arabic ? "اسمك" : "Your name", text: $name)
                .font(.system(size: 16))
                .focused($nameFocused)
                .textInputAutocapitalization(.words)
                .submitLabel(.done)
                .onSubmit(finish)
                .padding(.horizontal, 14)
                .frame(height: 52)
                .background(Theme.field)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .padding(.top, 36)

            HStack {
                Spacer()
                Button(action: finish) {
                    Text(arabic ? "متابعة" : "Continue")
                        .font(.system(size: 19))
                        .foregroundStyle(Theme.ink.opacity(0.85))
                        .frame(width: 229, height: 45)
                        .background(Theme.beige)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
                .opacity(canContinue ? 1 : 0.5)
                .disabled(!canContinue)
                Spacer()
            }
            .padding(.top, 40)
            Spacer()
        }
    }

    private func finish() {
        guard canContinue, let language else { return }
        nameFocused = false
        withAnimation(.easeInOut(duration: 0.4)) {
            savedLanguage = language
            savedName = name.trimmingCharacters(in: .whitespaces)
        }
    }
}
