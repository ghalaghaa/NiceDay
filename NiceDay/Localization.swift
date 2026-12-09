import SwiftUI

/// App language, chosen on first launch and stored in UserDefaults ("appLanguage": "en" / "ar").
enum L10n {
    static let languageKey = "appLanguage"
    static let nameKey = "userName"

    static var isArabic: Bool { UserDefaults.standard.string(forKey: languageKey) == "ar" }

    static var dateLocale: Locale {
        isArabic ? Locale(identifier: "ar@numbers=latn") : Locale(identifier: "en_US_POSIX")
    }

    static let arabic: [String: String] = [
        "Week Days": "أيام الأسبوع",
        "Favorites": "المفضلة",
        "Today Task": "مهام اليوم",
        "No favorites yet — tap ☆ on a task": "لا توجد مهام مفضلة بعد — اضغط ☆ في المهمة",
        "No tasks for this day": "لا توجد مهام لهذا اليوم",
        "Flag:": "التصنيف:",
        "Steps:": "الخطوات:",
        "Add": "إضافة",
        "Edit": "تعديل",
        "Steps": "الخطوات",
        "Date": "التاريخ",
        "Done": "تم",
        "Task name": "اسم المهمة",
        "Reminder": "تذكير",
        "Time has passed": "انتهى الوقت",
        "well Done!": "أحسنت!",
        "Time for your task ⏰": "حان وقت مهمتك ⏰",
        "Home": "منزل",
        "Work": "عمل",
        "Regular": "عادي",
        "Mandatory": "إلزامي",
        "Hobby": "هواية",
        "Repeat": "التكرار",
        "Never": "لا يتكرر",
        "Daily": "يومياً",
        "Weekdays (Sun–Thu)": "أيام الأسبوع (أحد–خميس)",
        "Weekly": "أسبوعياً",
        "Monthly": "شهرياً",
        "Moved from": "مؤجلة من",
        "Settings": "الإعدادات",
        "Name": "الاسم",
        "Your name": "اسمك",
        "Language": "اللغة",
        "Move unfinished tasks to today": "نقل المهام غير المنجزة لليوم",
        "Tasks you didn't finish move to today automatically.": "المهام اللي ما خلصت تنتقل لليوم تلقائياً.",
        "Save": "حفظ",
        "SUN": "أحد", "MON": "إثنين", "TUE": "ثلاثاء", "WED": "أربعاء",
        "THUR": "خميس", "FRI": "جمعة", "SAT": "سبت",
    ]
}

/// Translate an English UI string into the chosen language.
func tr(_ english: String) -> String {
    L10n.isArabic ? (L10n.arabic[english] ?? english) : english
}

enum Greeting {
    static func text(name: String) -> String {
        let n = name.trimmingCharacters(in: .whitespaces)
        if L10n.isArabic { return n.isEmpty ? "يومك سعيد!" : "يومك سعيد، \(n)!" }
        return n.isEmpty ? "Have a nice day!" : "Have a nice day, \(n)!"
    }
}
