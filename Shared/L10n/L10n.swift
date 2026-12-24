//
//  L10n.swift
//  VedadTeamApp
//
//  String-haye do-zabaneh (Farsi + English).
//  Har kodo dar view-ha az L10n.* estefade konid.
//

import SwiftUI

enum AppLanguage: String, CaseIterable, Identifiable, Codable {
    case english = "en"
    case persian = "fa"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: return "English"
        case .persian: return "فارسی"
        }
    }

    var locale: Locale { Locale(identifier: rawValue) }

    var layoutDirection: LayoutDirection {
        self == .persian ? .rightToLeft : .leftToRight
    }
}

struct L10n {
    private static let languageKey = "selected_app_language"

    static var language: AppLanguage {
        if let saved = UserDefaults.standard.string(forKey: languageKey),
           let lang = AppLanguage(rawValue: saved) {
            return lang
        }
        return Locale.current.language.languageCode?.identifier == "fa" ? .persian : .english
    }

    // MARK: - Common
    static var cancel: String   { language == .persian ? "لغو"   : "Cancel" }
    static var ok: String       { language == .persian ? "تایید" : "OK" }
    static var save: String     { language == .persian ? "ذخیره" : "Save" }
    static var send: String     { language == .persian ? "ارسال" : "Send" }
    static var back: String     { language == .persian ? "بازگشت" : "Back" }

    // MARK: - Splash
    static var daxx: String     { "DAXX" }
    static var teamVedad: String{ language == .persian ? "تیم ویداد" : "Team Vedad" }

    // MARK: - Team Code Login
    static var enterTeamCode: String      { language == .persian ? "کد تیم را وارد کنید" : "Enter Team Code" }
    static var getInviteCodeFromOwner: String { language == .persian ? "کد دعوت را از مالک بگیرید" : "Get invite code from owner" }
    static var inviteCodePlaceholder: String  { language == .persian ? "مثال: VEDAD1" : "e.g. VEDAD1" }
    static var verifyCodeButton: String { language == .persian ? "تأیید کد" : "Verify Code" }
    static var invalidCode: String        { language == .persian ? "کد دعوت نادرست است." : "Invalid invite code." }

    // MARK: - Profile Setup
    static var profileSetup: String   { language == .persian ? "ایجاد پروفایل" : "Profile Setup" }
    static var setupDescription: String { language == .persian ? "نام و بیو را وارد کنید، سپس درخواست به ادمین ارسال می‌شود." : "Enter name and bio, then request will be sent to admin." }
    static var displayNamePlaceholder: String { language == .persian ? "نام نمایشی" : "Display Name" }
    static var usernamePlaceholder: String { language == .persian ? "یوزرنیم" : "Username" }
    static var bioPlaceholder: String { language == .persian ? "بیو" : "Bio" }
    static var submitRequestButton: String { language == .persian ? "ارسال درخواست" : "Submit Request" }

    // MARK: - Request Sent
    static var requestSent: String        { language == .persian ? "درخواست ارسال شد" : "Request Sent" }
    static var requestSentDescription: String { language == .persian ? "درخواست شما به مدیر تیم ارسال شد. منتظر تایید باشید." : "Your request has been sent to the team admin. Wait for approval." }
    static var goToLobby: String          { language == .persian ? "ورود به لابی" : "Go to Lobby" }

    // MARK: - Lobby
    static var lobby: String              { language == .persian ? "لاابی" : "Lobby" }
    static var telegramChannel: String    { language == .persian ? "کانال تلگرام" : "Telegram Channel" }
    static var telegramChannelLink: String{ "@vedadX" }
    static var daxLink: String            { language == .persian ? "لینک داکس" : "Dax Link" }
    static var daxLinkUrl: String         { "daddyzeta (doxbin.net)" }
    static var telegramAdmin: String      { language == .persian ? "مدیر تلگرام" : "Telegram Admin" }
    static var telegramAdminLink: String  { "@Tikce" }
    static var christmasMotion: String    { language == .persian ? "موشن کریسمس" : "Christmas Motion" }
    static var enterTeam: String          { language == .persian ? "ورود به محیط تیم" : "Enter Team" }
    static var membersCountLabel: String  { language == .persian ? "تعداد اعضا" : "Members" }

    // MARK: - Team
    static var announcementsAdmin: String { language == .persian ? "اعلان‌های مدیر" : "Admin Announcements" }
    static var membersRanks: String       { language == .persian ? "رتبه‌های اعضا" : "Members Ranks" }
    static var membersList: String        { language == .persian ? "لیست اعضا" : "Members List" }
    static var noAnnouncements: String    { language == .persian ? "اعلان‌ای نیست" : "No Announcements" }
    static var noAnnouncementsDesc: String{ language == .persian ? "مدیر هنوز اعلانی ارسال نکرده." : "Admin hasn't posted any announcement yet." }
    static var noRanksSet: String         { language == .persian ? "رتبه‌ای تعریف نشده" : "No Ranks Set" }
    static var noRanksDesc: String        { language == .persian ? "مدیر رتبه‌ها را تعیین می‌کند." : "Admin sets the ranks." }
    static var bannedLabel: String        { language == .persian ? "بن شده" : "Banned" }
    static var banLabel: String           { language == .persian ? "بن کردن" : "Ban" }
    static var unbanLabel: String         { language == .persian ? "رفع بن" : "Unban" }
    static var setRank: String            { language == .persian ? "تنظیم رتبه" : "Set Rank" }
    static var setRankTitle: String       { language == .persian ? "عنوان رتبه" : "Rank Title" }
    static var setRankColor: String       { language == .persian ? "رنگ رتبه" : "Rank Color" }
    static var setRankButton: String      { language == .persian ? "ثبت رتبه" : "Set Rank" }
    static var deleteAnnouncement: String { language == .persian ? "حذف اعلان" : "Delete Announcement" }

    // MARK: - Chat
    static var teamChat: String           { language == .persian ? "چت تیم" : "Team Chat" }
    static var typeMessage: String        { language == .persian ? "پیام بنویسید..." : "Type a message..." }
    static var chatAdminOnly: String      { language == .persian ? "این چت فقط برای مدیران است." : "This chat is for admins only." }

    // MARK: - Profile
    static var myProfile: String          { language == .persian ? "پروفایل من" : "My Profile" }
    static var changeProfilePhoto: String { language == .persian ? "تغییر تصویر پروفایل" : "Change Profile Photo" }
    static var bioLabel: String           { language == .persian ? "بیو" : "Bio" }
    static var noBio: String              { language == .persian ? "بیو تعریف نشده است." : "No bio set." }
    static var setPassword: String        { language == .persian ? "تنظیم رمز عبور" : "Set Password" }
    static var newPasswordPlaceholder: String { language == .persian ? "رمز عبور جدید" : "New Password" }
    static var currentPasswordPlaceholder: String { language == .persian ? "رمز عبور فعلی" : "Current Password" }
    static var savePassword: String       { language == .persian ? "ذخیره رمز" : "Save Password" }

    // MARK: - Settings
    static var settings: String           { language == .persian ? "تنظیمات" : "Settings" }
    static var notifications: String      { language == .persian ? "اعلان‌ها" : "Notifications" }
    static var sendNotifications: String  { language == .persian ? "ارسال اعلان" : "Send Notifications" }
    static var adminAnnouncements: String { language == .persian ? "اعلان‌های مدیر" : "Admin Announcements" }
    static var profileAppearance: String  { language == .persian ? "ظاهر پروفایل" : "Profile Appearance" }
    static var profileColor: String       { language == .persian ? "رنگ پروفایل / رتبه" : "Profile / Rank Color" }
    static var appearanceMode: String     { language == .persian ? "حالت نمایش" : "Appearance Mode" }
    static var lightMode: String          { language == .persian ? "روشن" : "Light" }
    static var darkMode: String           { language == .persian ? "تاریک" : "Dark" }
    static var verifiedTick: String       { language == .persian ? "تیک تایید (Verified)" : "Verified Tick" }
    static var verifiedTickAdminDesc: String { language == .persian ? "برای شما به عنوان مدیر به صورت خودکار فعال است." : "For you as admin, it is automatically active." }
    static var requestVerifiedTick: String { language == .persian ? "درخواست تیک تایید" : "Request Verified Tick" }
    static var verifiedTickActive: String { language == .persian ? "تایید شده" : "Verified" }
    static var premium: String            { language == .persian ? "پریمیوم" : "Premium" }
    static var premiumReward: String      { language == .persian ? "پریمیوم (جایزه‌ی کاربری)" : "Premium (User Reward)" }
    static var premiumStatus: String      { language == .persian ? "وضعیت پریمیوم" : "Premium Status" }
    static var premiumActive: String      { language == .persian ? "فعال" : "Active" }
    static var premiumInactive: String    { language == .persian ? "غیرفعال" : "Inactive" }
    static var togglePremiumMembers: String { language == .persian ? "فعال / غیرفعال کردن پریمیوم برای اعضا" : "Activate / Deactivate Premium for Members" }
    static var premiumEnable: String { language == .persian ? "فعال کردن پریمیوم" : "Enable Premium" }
    static var premiumDisable: String { language == .persian ? "غیرفعال کردن پریمیوم" : "Disable Premium" }
    static var adminManagement: String    { language == .persian ? "مدیریت مدیران" : "Admin Management" }
    static var adminManagementOwner: String { language == .persian ? "فقط برای مالک اصلی" : "For Main Owner Only" }
    static var makeNewAdmin: String       { language == .persian ? "افزودن مدیر جدید" : "Add New Admin" }
    static var makeAdmin: String          { language == .persian ? "تعین به عنوان مدیر" : "Make Admin" }
    static var deAdmin: String            { language == .persian ? "عزل مدیر" : "De-admin" }
    static var appLanguage: String        { language == .persian ? "زبان" : "Language" }
    static var chooseLanguage: String     { language == .persian ? "انتخاب زبان" : "Choose Language" }

    // MARK: - Errors
    static var errorInvalidURL: String    { language == .persian ? "آدرس نامعتبر" : "Invalid URL" }
    static var errorInvalidResponse: String { language == .persian ? "پاسخ نامعتبر" : "Invalid response" }
    static var errorUnauthorized: String  { language == .persian ? "دسترسی مجاز نیست" : "Unauthorized" }
    static var errorForbidden: String     { language == .persian ? "دسترسی ممنوع است" : "Forbidden" }
    static var errorNotFound: String      { language == .persian ? "یافت نشد" : "Not found" }
    static var errorServerError: String   { language == .persian ? "خطای سرور" : "Server error" }
    static var errorUnknown: String       { language == .persian ? "خطای ناشناخته" : "Unknown error" }
    static var errorNetwork: String       { language == .persian ? "خطا در اتصال به شبکه" : "Network error" }

    // MARK: - Validation
    static var validationEmptyTeamCode: String { language == .persian ? "کد تیم را وارد کنید" : "Please enter team code" }
    static var validationEmptyDisplayName: String { language == .persian ? "نام نمایشی را وارد کنید" : "Please enter display name" }
    static var validationEmptyUsername: String { language == .persian ? "یوزرنیم را وارد کنید" : "Please enter username" }
    static var validationPasswordTooShort: String { language == .persian ? "رمز عبور بسیار کوتاه است" : "Password is too short" }

    // MARK: - Success
    static var successRequestSent: String { language == .persian ? "درخواست با موفقیت ارسال شد" : "Request sent successfully" }
}
