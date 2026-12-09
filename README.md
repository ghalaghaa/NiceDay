<div dir="rtl">

# خطّتي

تطبيق iPhone لتنظيم يومك وأسبوعك: مهامك، خطواتها، أوقاتها وتذكيراتها في مكان واحد، بتصميم هادئ وبسيط يدعم العربية والإنجليزية.

## المميزات

- **أسبوعك بنظرة:** شريط أيام الأسبوع مع تاريخ الأسبوع، ونقاط ملوّنة تبيّن مهام كل يوم.
- **مهام بتصنيفات:** منزل، عمل، إلزامي، هواية، أو عادي، ولكل تصنيف لونه وأيقونته.
- **خطوات داخل المهمة:** قسّم المهمة لخطوات، ويتحدّث تقدّمها تلقائياً.
- **جدول اليوم بالساعات:** حدّد وقت ومدة لكل مهمة، وشوف يومك كجدول زمني مع خط يوضّح الوقت الحالي.
- **مهام متكررة:** يومياً، أيام الدوام (الأحد–الخميس)، أسبوعياً، أو شهرياً.
- **ترحيل تلقائي:** المهام اللي ما خلصت تنتقل لليوم مع ملاحظة "مؤجلة من …".
- **التذكيرات والعدّ التنازلي:** تنبيه في الوقت اللي تختاره، وعدّاد للوقت المتبقي.
- **المفضلة:** علّم المهام المهمة بنجمة ولاقها بسرعة.
- **إنجازك:** إحصائيات بسيطة للمهام المنجزة هذا الأسبوع، والأيام المتتالية، وأفضل سلسلة.
- **ويدجت:** مهام اليوم على الشاشة الرئيسية بحجمين (صغير ومتوسط) وعلى شاشة القفل.
- **الوضع الليلي:** تلقائي حسب الجوال، أو فاتح أو داكن من الإعدادات.
- **عربي وإنجليزي:** واجهة كاملة من اليمين لليسار بالعربي، واللغة تتغيّر من الإعدادات.
- **نسخ احتياطي على iCloud:** البيانات جاهزة للمزامنة بين أجهزتك.

## المتطلبات

- iOS 17 أو أحدث
- Xcode 16 أو أحدث للبناء

## التشغيل

1. افتح `NiceDay.xcodeproj` في Xcode.
2. اختر الهدف **NiceDay** وجهاز iPhone أو المحاكي.
3. اضغط ▶︎ Run.

قبل النشر على TestFlight أو App Store، غيّر معرّف الحزمة `com.example.niceday` ومجموعة التطبيق `group.com.example.niceday` إلى معرّفاتك، وفعّل إمكانيتي App Groups وiCloud (CloudKit) من حسابك في Apple Developer.

## بنية المشروع

| المجلد | المحتوى |
|---|---|
| `NiceDay/` | التطبيق: الشاشات، النماذج، التخطيط، التذكيرات، الترجمة |
| `NiceDayWidget/` | ويدجت مهام اليوم |
| `Shared/` | الكود المشترك بين التطبيق والويدجت |

مبني بـ SwiftUI وSwiftData وWidgetKit وSwift Charts.

</div>

---

# Khutati (خطّتي)

An iPhone planner for your day and week: tasks, steps, times and reminders in one calm, simple app, in Arabic and English.

## Features

- **Your week at a glance:** a week strip with the week's dates and colored dots for each day's tasks.
- **Flagged tasks:** Home, Work, Mandatory, Hobby or Regular, each with its own color and icon.
- **Steps inside a task:** break a task into steps and watch its progress fill in.
- **Hourly day timeline:** give tasks a time and duration and see your day as a schedule, with a live "now" line.
- **Repeating tasks:** daily, weekdays (Sun–Thu), weekly or monthly.
- **Carry-over:** unfinished tasks move to today, marked "Moved from …".
- **Reminders and countdowns:** a notification when you choose, plus a countdown badge.
- **Favorites:** star the tasks that matter.
- **Progress:** tasks done this week, days in a row and best streak.
- **Widgets:** today's tasks on the Home Screen (small and medium) and the Lock Screen.
- **Dark Mode:** follows the system, or pick Light or Dark in Settings.
- **Arabic and English:** a full right-to-left Arabic interface; switch language in Settings.
- **iCloud backup:** data is ready to sync across your devices.

## Requirements

- iOS 17 or later
- Xcode 16 or later to build

## Build

Open `NiceDay.xcodeproj`, pick the **NiceDay** scheme and an iPhone or simulator, and press Run.

Before shipping to TestFlight or the App Store, replace the bundle id `com.example.niceday` and app group `group.com.example.niceday` with your own, and turn on the App Groups and iCloud (CloudKit) capabilities in your Apple Developer account.

Built with SwiftUI, SwiftData, WidgetKit and Swift Charts.
