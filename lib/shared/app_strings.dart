// ไฟล์นี้เก็บ string ทุกอย่างที่ต้องแปลภาษา
// เพิ่ม key ใหม่ได้เลย แล้วเรียกผ่าน AppStrings.of(context).key

import 'package:flutter/material.dart';

class AppStrings {
  final String notificationEdit;
  final String notificationSelectAll;
  final String notificationDeselectAll;
  final String notificationSelectedCount;
  final String notificationRead;
  final String notificationReadAll;
  final String notificationDelete;
  final String notificationDeleteAll;
  final String notificationDeleteTitle;
  final String notificationDeleteMessage;
  final String notificationReadFailed;
  final String notificationDeleteFailed;
  final String notificationDisabled;
  final String notificationEmpty;

  final String categoryAll;
  final String calendarSearchHint;
  final String calendarRefresh;
  final String calendarLoadFailed;
  final String calendarRetry;
  final String trainingConnectionError;
  final String trainingWebsiteLoadFailed;
  final String calendarNoEvents;
  final String calendarTrainingCategory;
  final String calendarTestingCategory;
  final String calendarCompetitionCategory;

  // Technician search
  final String technicianSearchTitle;
  final String technicianHomeTitle;
  final String technicianHomeSubtitle;
  final String technicianFirstNameHint;
  final String technicianLastNameHint;
  final String technicianSearching;
  final String technicianRequiredNames;
  final String technicianResultCount;
  final String technicianLoadMore;
  final String technicianSearchFailed;
  final String technicianSearchErrorHint;
  final String technicianNotFound;
  final String technicianNotFoundHint;
  final String technicianUnnamed;
  final String technicianCertified;
  final String technicianCertifyingDepartment;
  final String technicianNotCertified;

  final String languagePageTitle;
  final String selectLanguage;
  final String languageChangeNote;
  final String languageThai;
  final String languageEnglish;

  // ── เพิ่ม string อื่นๆ ที่ต้องการแปลได้เลย ──
  final String profile;
  final String changePassword;
  final String trainingHistory;
  final String notificationSettings;
  final String aboutUs;
  // หน้า  profile
  final String titlerofile;
  final String titleaccount;
  final String useraccount;
  final String workhistory;
  final String activities;
  final String trainingapplication;
  final String interest;
  final String settings;
  final String setupnoti;
  final String changelanguage;
  final String deleteaccount;
  final String logout;
  final String confirmDeleteAccountTitle;
  final String confirmDeleteAccountDescription;
  final String cancel;
  final String confirm;
  // หน้า  menu
  final String home;
  final String calendar;
  final String notification;
  //หน้า Home
  final String logged;
  final String tologin;
  final String verified;
  final String certified;
  final String general;
  final String search;
  final String service;
  final String seeall;
  final String standtest;
  final String skillTestSchedule;
  final String trainingapp;
  final String trainingCourses;
  final String cert;
  final String knowledge;
  final String ecert;
  final String privilege;
  final String privilegeComingSoon;
  final String privilegeComingSoonTitle;
  final String privilegeComingSoonDescription;
  final String privilegeNoMatches;
  final String recommended;
  final String noRecommendedCourses;
  final String recommendedGuest;
  final String pressrelease;
  // หน้าcalendar
  final String list;
  final String activity;
  final String thedetails;
  final String dateposting;

  // edit profile
  final String personal;
  final String prefix;
  final String name;
  final String lastname;
  final String phone;
  final String phoneNumber;
  final String email;
  final String idcard;
  final String please;
  final String save;
  final String photo;
  final String camera;
  final String updateSuccess;
  final String updateFailed;

  // Work history
  final String trainingresults;
  final String skillresult;
  final String evaluationresults;
  final String cardholdernumber;
  final String dateIssue;
  final String licenseStatus;
  final String licenseExpiryDate;
  final String licenseUntitledCourse;
  final String licenseUnknownType;
  final String licensePdfUnavailable;
  final String licensePdfUnavailableDescription;

  // changpassword
  final String skipchangePassword;
  final String skipchangePassword1;
  final String skipchangePassword2;
  final String skipchangePassword3;
  final String skipchangePassword4;
  final String skipchangePassword5;
  final String currentPassword;
  final String newPassword;
  final String confirmNewpassword;
  final String confirmpassword;
  final String strength;
  final String labelstrength1;
  final String labelstrength2;
  final String labelstrength3;
  final String password;
  final String successfully;
  final String failed;
  final String passwordsnotmatch;
  //historyTraning
  final String allcourse;
  final String totalhours;
  final String trainingList;
  final String batchNo;
  final String hours;
  final String noData;
  final String statusPendingReview;
  final String statusPendingApproval;
  final String statusApprovedPendingSelection;
  final String statusRejectedQualification;
  final String statusCancelledInsufficientApplicants;
  final String statusApplicantContacted;
  final String statusUnableToContactApplicant;
  final String statusUnknown;
  final String trainingDetails;
  final String organization;
  final String allOrganizations;
  final String trainingDate;
  final String duration;
  final String viewCertificate;
  final String certificateNotAvailable;

  //settingNoti
  final String generalNoti;
  final String enablenoti;
  final String skipenablenoti;
  final String notificationsound;
  final String skipnotisound;
  final String vibration;
  final String skipvibration;
  final String typenoti;
  final String training;
  final String skiptraining;
  final String news;
  final String skipnews;
  //about us
  final String loaddata;
  final String aboutapp;
  final String privacypolicy;
  final String contactUs;
  final String address;
  final String contactinfo;
  final String onlineplatforms;
  final String navigate;
  //interest
  final String selectinterests;
  final String interestSkip;
  final String recommendations;
  final String skip;
  final String next;

  //knowledge
  final String read;
  final String author;
  final String publisher;
  final String category;
  final String bookType;
  final String numberOfPages;
  final String size;
  final String publishDate;

  //certified
  final String certifiedTitle;
  final String userManual;
  final String scanAndroid;
  final String scanIos;
  final String or;
  final String requirementTitle;
  final String requirementDescription;
  final String appStore;
  final String googlePlay;
  final String thaId;
  // forgot
  final String forgot;
  final String skipforgot;
  final String invalidemail;
  final String confirmemail;
  // regidter
  final String signUp;
  final String userInformation;
  final String user;
  final String idcardNumber;
  final String titlePrefix;
  final String dateOfBirth;
  final String pleaseEnterInformation;
  final String pleaseEnterIdCardNumber;
  final String idCardNumberMustBe13Digits;
  final String phoneNumberMustBe10Digits;
  final String registerSuccess;
  final String accountReady;
  final String registerFailed;
  // login
  final String login;
  final String noAccount;
  final String backToPreviousPage;
  final String loginFailed;
  // technician e-card
  final String ecardTitle;
  final String ecardSubtitle;
  final String ecardDepartment;
  final String ecardCertifiedBadge;
  final String ecardVerifiedBadge;
  final String ecardTrainingStatus;
  final String ecardTestingStatus;
  final String ecardTrainingAndTestingStatus;
  final String ecardTrainingStat;
  final String ecardSkillStat;
  final String ecardCertStat;
  final String ecardHighlightsTitle;
  final String ecardVerifiedStatement;
  final String ecardThemeRoyal;
  final String ecardThemeCarbon;
  final String ecardThemeGold;
  final String ecardShowPhone;
  final String ecardShowEmail;
  final String ecardShareLineImage;
  final String ecardShareLineText;
  final String ecardShareOther;
  final String ecardShareHint;
  final String ecardShareFailed;
  final String ecardIssuedBy;
  final String ecardTiltHint;

  const AppStrings({
    required this.notificationEdit,
    required this.notificationSelectAll,
    required this.notificationDeselectAll,
    required this.notificationSelectedCount,
    required this.notificationRead,
    required this.notificationReadAll,
    required this.notificationDelete,
    required this.notificationDeleteAll,
    required this.notificationDeleteTitle,
    required this.notificationDeleteMessage,
    required this.notificationReadFailed,
    required this.notificationDeleteFailed,
    required this.notificationDisabled,
    required this.notificationEmpty,

    required this.categoryAll,
    required this.calendarSearchHint,
    required this.calendarRefresh,
    required this.calendarLoadFailed,
    required this.calendarRetry,
    required this.trainingConnectionError,
    required this.trainingWebsiteLoadFailed,
    required this.calendarNoEvents,
    required this.calendarTrainingCategory,
    required this.calendarTestingCategory,
    required this.calendarCompetitionCategory,

    required this.technicianSearchTitle,
    required this.technicianHomeTitle,
    required this.technicianHomeSubtitle,
    required this.technicianFirstNameHint,
    required this.technicianLastNameHint,
    required this.technicianSearching,
    required this.technicianRequiredNames,
    required this.technicianResultCount,
    required this.technicianLoadMore,
    required this.technicianSearchFailed,
    required this.technicianSearchErrorHint,
    required this.technicianNotFound,
    required this.technicianNotFoundHint,
    required this.technicianUnnamed,
    required this.technicianCertified,
    required this.technicianCertifyingDepartment,
    required this.technicianNotCertified,

    required this.languagePageTitle,
    required this.selectLanguage,
    required this.languageChangeNote,
    required this.languageThai,
    required this.languageEnglish,
    required this.profile,
    required this.changePassword,
    required this.trainingHistory,
    required this.notificationSettings,
    required this.aboutUs,
    // หน้า  profile
    required this.titlerofile,
    required this.titleaccount,
    required this.useraccount,
    required this.workhistory,
    required this.activities,
    required this.trainingapplication,
    required this.interest,
    required this.settings,
    required this.setupnoti,
    required this.changelanguage,
    required this.deleteaccount,
    required this.logout,
    required this.confirmDeleteAccountTitle,
    required this.confirmDeleteAccountDescription,
    required this.cancel,
    required this.confirm,
    // หน้า  menu
    required this.home,
    required this.calendar,
    required this.notification,
    //หน้า Home
    required this.logged,
    required this.tologin,
    required this.verified,
    required this.certified,
    required this.general,
    required this.search,
    required this.service,
    required this.seeall,
    required this.standtest,
    required this.skillTestSchedule,
    required this.trainingapp,
    required this.trainingCourses,
    required this.cert,
    required this.knowledge,
    required this.ecert,
    required this.privilege,
    required this.privilegeComingSoon,
    required this.privilegeComingSoonTitle,
    required this.privilegeComingSoonDescription,
    required this.privilegeNoMatches,
    required this.recommended,
    required this.noRecommendedCourses,
    required this.recommendedGuest,
    required this.pressrelease,

    // หน้าcalendar
    required this.list,
    required this.activity,
    required this.thedetails,
    required this.dateposting,

    // edit profile
    required this.personal,
    required this.prefix,
    required this.name,
    required this.lastname,
    required this.phone,
    required this.phoneNumber,
    required this.email,
    required this.idcard,
    required this.please,
    required this.save,
    required this.photo,
    required this.camera,
    required this.updateSuccess,
    required this.updateFailed,

    // Work history
    required this.trainingresults,
    required this.skillresult,
    required this.evaluationresults,
    required this.cardholdernumber,
    required this.dateIssue,
    required this.licenseStatus,
    required this.licenseExpiryDate,
    required this.licenseUntitledCourse,
    required this.licenseUnknownType,
    required this.licensePdfUnavailable,
    required this.licensePdfUnavailableDescription,
    // changpassword
    required this.skipchangePassword,
    required this.skipchangePassword1,
    required this.skipchangePassword2,
    required this.skipchangePassword3,
    required this.skipchangePassword4,
    required this.skipchangePassword5,
    required this.currentPassword,
    required this.newPassword,
    required this.confirmNewpassword,
    required this.confirmpassword,
    required this.strength,
    required this.labelstrength1,
    required this.labelstrength2,
    required this.labelstrength3,
    required this.password,
    required this.successfully,
    required this.failed,
    required this.passwordsnotmatch,
    //historyTraning
    required this.allcourse,
    required this.totalhours,
    required this.trainingList,
    required this.batchNo,
    required this.hours,
    required this.noData,
    required this.statusPendingReview,
    required this.statusPendingApproval,
    required this.statusApprovedPendingSelection,
    required this.statusRejectedQualification,
    required this.statusCancelledInsufficientApplicants,
    required this.statusApplicantContacted,
    required this.statusUnableToContactApplicant,
    required this.statusUnknown,
    required this.trainingDetails,
    required this.organization,
    required this.allOrganizations,
    required this.trainingDate,
    required this.duration,
    required this.viewCertificate,
    required this.certificateNotAvailable,

    // setingNoti
    required this.generalNoti,
    required this.enablenoti,
    required this.skipenablenoti,
    required this.notificationsound,
    required this.skipnotisound,
    required this.vibration,
    required this.skipvibration,
    required this.typenoti,
    required this.training,
    required this.skiptraining,
    required this.news,
    required this.skipnews,

    //about us
    required this.loaddata,
    required this.aboutapp,
    required this.privacypolicy,
    required this.contactUs,
    required this.address,
    required this.contactinfo,
    required this.onlineplatforms,
    required this.navigate,

    //interest
    required this.selectinterests,
    required this.recommendations,
    required this.skip,
    required this.next,
    required this.interestSkip,
    //knowledge
    required this.read,
    required this.author,
    required this.publisher,
    required this.category,
    required this.bookType,
    required this.numberOfPages,
    required this.size,
    required this.publishDate,

    //certified
    required this.certifiedTitle,
    required this.userManual,
    required this.scanAndroid,
    required this.scanIos,
    required this.or,
    required this.requirementTitle,
    required this.requirementDescription,
    required this.appStore,
    required this.googlePlay,
    required this.thaId,
    //forgot
    required this.forgot,
    required this.skipforgot,
    required this.invalidemail,
    required this.confirmemail,

    //signUp
    required this.signUp,
    required this.userInformation,
    required this.user,
    required this.idcardNumber,
    required this.titlePrefix,
    required this.dateOfBirth,
    required this.pleaseEnterInformation,
    required this.pleaseEnterIdCardNumber,
    required this.idCardNumberMustBe13Digits,
    required this.phoneNumberMustBe10Digits,
    required this.registerSuccess,
    required this.accountReady,
    required this.registerFailed,
    // login
    required this.login,
    required this.noAccount,
    required this.backToPreviousPage,
    required this.loginFailed,
    // technician e-card
    required this.ecardTitle,
    required this.ecardSubtitle,
    required this.ecardDepartment,
    required this.ecardCertifiedBadge,
    required this.ecardVerifiedBadge,
    required this.ecardTrainingStatus,
    required this.ecardTestingStatus,
    required this.ecardTrainingAndTestingStatus,
    required this.ecardTrainingStat,
    required this.ecardSkillStat,
    required this.ecardCertStat,
    required this.ecardHighlightsTitle,
    required this.ecardVerifiedStatement,
    required this.ecardThemeRoyal,
    required this.ecardThemeCarbon,
    required this.ecardThemeGold,
    required this.ecardShowPhone,
    required this.ecardShowEmail,
    required this.ecardShareLineImage,
    required this.ecardShareLineText,
    required this.ecardShareOther,
    required this.ecardShareHint,
    required this.ecardShareFailed,
    required this.ecardIssuedBy,
    required this.ecardTiltHint,
  });

  static const AppStrings th = AppStrings(
    notificationEdit: 'แก้ไข',
    notificationSelectAll: 'เลือกทั้งหมด',
    notificationDeselectAll: 'ยกเลิกเลือกทั้งหมด',
    notificationSelectedCount: 'เลือก {count} รายการ',
    notificationRead: 'อ่านแล้ว',
    notificationReadAll: 'อ่านทั้งหมด',
    notificationDelete: 'ลบ',
    notificationDeleteAll: 'ลบทั้งหมด',
    notificationDeleteTitle: 'ลบการแจ้งเตือน',
    notificationDeleteMessage:
        'ต้องการลบ {count} รายการที่เลือกใช่หรือไม่? การลบนี้จะลบออกจากเครื่องนี้เท่านั้น',
    notificationReadFailed:
        'บันทึกสถานะอ่านไม่สำเร็จ {count} รายการ กรุณาลองอีกครั้ง',
    notificationDeleteFailed: 'ลบรายการไม่สำเร็จ กรุณาลองอีกครั้ง',
    notificationDisabled: 'ปิดการแสดงการแจ้งเตือนทุกประเภทแล้ว',
    notificationEmpty: 'ยังไม่มีการแจ้งเตือน',

    categoryAll: "ทั้งหมด",
    calendarSearchHint: "ค้นหากิจกรรม",
    calendarRefresh: "โหลดข้อมูลใหม่",
    calendarLoadFailed: "โหลดปฏิทินจากเว็บไซต์ไม่สำเร็จ",
    calendarRetry: "ลองใหม่",
    trainingConnectionError:
        "ไม่สามารถโหลดข้อมูลฝึกอบรมได้ในขณะนี้\nกรุณาลองใหม่อีกครั้ง",
    trainingWebsiteLoadFailed: "เปิดเว็บไซต์สมัครฝึกอบรมไม่ได้ในขณะนี้",
    calendarNoEvents: "ไม่พบกิจกรรม",
    calendarTrainingCategory: "ตารางฝึกอบรม",
    calendarTestingCategory: "ตารางทดสอบมาตรฐานฝีมือแรงงาน",
    calendarCompetitionCategory: "ตารางการแข่งขันฝีมือแรงงาน",

    technicianSearchTitle: "ค้นหาช่างที่ได้รับการรับรอง",
    technicianHomeTitle: "ตรวจสอบรายชื่อช่างที่ได้รับการรับรอง",
    technicianHomeSubtitle: "ค้นหาช่างใกล้คุณ พร้อมดูข้อมูลการรับรอง",
    technicianFirstNameHint: "กรอกชื่อ",
    technicianLastNameHint: "กรอกนามสกุล",
    technicianSearching: "กำลังค้นหา...",
    technicianResultCount: "แสดง {count} รายการ",
    technicianLoadMore: "ดูเพิ่มเติมอีก {count} รายการ",
    technicianRequiredNames: "กรุณากรอกทั้งชื่อและนามสกุลเพื่อค้นหา",
    technicianSearchFailed: "ค้นหาไม่สำเร็จ",
    technicianSearchErrorHint:
        "ไม่สามารถเชื่อมต่อข้อมูลได้ในขณะนี้\nกรุณากดค้นหาเพื่อลองอีกครั้ง",
    technicianNotFound: "ไม่พบช่างที่ตรงกับข้อมูลที่ระบุ",
    technicianNotFoundHint:
        "ตรวจสอบชื่อและนามสกุล แล้วลองค้นหาอีกครั้ง\nสามารถค้นหาด้วยชื่อหรือนามสกุลเพียงอย่างเดียวได้",
    technicianUnnamed: "ไม่ระบุชื่อ",
    technicianCertified: "ช่างที่ได้รับการรับรอง",
    technicianCertifyingDepartment: "กรมพัฒนาฝีมือแรงงาน",
    technicianNotCertified: "ไม่พบสถานะการรับรอง",

    languagePageTitle: 'ภาษา',
    selectLanguage: 'เลือกภาษา',
    languageChangeNote: 'การเปลี่ยนภาษาจะมีผลทันทีกับทุกหน้าในแอปพลิเคชัน',
    languageThai: 'ภาษาไทย',
    languageEnglish: 'English',
    profile: 'โปรไฟล์',
    changePassword: 'เปลี่ยนรหัสผ่าน',

    trainingHistory: 'ประวัติการอบรม',
    notificationSettings: 'ตั้งค่าการแจ้งเตือน',
    aboutUs: 'เกี่ยวกับเรา',
    // หน้า  profile
    titlerofile: "โปรไฟล์",
    titleaccount: "บัญชีของฉัน",
    useraccount: "บัญชีผู้ใช้งาน",
    workhistory: "ประวัติผลงาน",
    activities: "กิจกรรมของคุณ",
    trainingapplication: "ตรวจสอบผลการสมัครฝึกอบรม",
    interest: "ความสนใจของคุณ",
    settings: "การตั้งค่า",
    setupnoti: "ตั้งค่าการแจ้งเตือน ",
    changelanguage: "เปลี่ยนภาษา",
    deleteaccount: "ลบบัญชี",
    logout: "ออกจากระบบ",
    confirmDeleteAccountTitle: "คุณต้องการลบบัญชีหรือไม่?",
    confirmDeleteAccountDescription:
        "การลบบัญชีจะทำให้ข้อมูลของคุณหายไปทั้งหมด",
    cancel: "ยกเลิก",
    confirm: "ยืนยัน",
    // หน้า  menu
    home: "หน้าหลัก",
    calendar: "ปฏิทินกิจกรรม",
    notification: "แจ้งเตือน",
    //หน้า Home
    logged: "ท่านยังไม่ได้เข้าสู่ระบบ",
    tologin: "คลิกเพิ่อเข้าสู่ระบบ",
    verified: "ท่านยังไม่ได้ยืนยันตัวตน",
    certified: "ช่างที่ได้รับการรับรอง",
    general: "บุคคลทั่วไป",
    search: "ค้นหา",
    service: "บริการ",
    seeall: "ดูทั้งหมด",
    standtest: "สมัครทดสอบมาตรฐานฝีมือแรงงาน",
    skillTestSchedule: "กำหนดการทดสอบมาตรฐานฝีมือแรงงาน",
    trainingapp: "สมัครฝึกอบรม",
    trainingCourses: "หลักสูตรฝึกอบรม ",
    cert: "สมัครรับรองความรู้\nความสามารถ",
    knowledge: "คลังความรู้",
    ecert: "ใบรับรองอิเล็กทรอนิกส์",
    privilege: "สิทธิประโยชน์",
    privilegeComingSoon: "เร็ว ๆ นี้",
    privilegeComingSoonTitle: "สิทธิประโยชน์สำหรับคุณ",
    privilegeComingSoonDescription: "ติดตามสิทธิพิเศษและสวัสดิการได้ที่นี่",
    privilegeNoMatches: "ไม่พบสิทธิประโยชน์ที่ตรงกับการค้นหา",
    recommended: "คอร์สอบรมแนะนำสำหรับคุณ",
    noRecommendedCourses: "ยังไม่พบคอร์สที่ตรงกับความสนใจของคุณในขณะนี้",
    recommendedGuest: "คอร์สอบรมแนะนำ",
    pressrelease: "ข่าวประชาสัมพันธ์",
    // หน้าcalendar
    list: "รายการ",
    activity: "กิจกรรม",
    thedetails: "รายละเอียด มีดังนี้",
    dateposting: "วันที่ลง",
    // edit profile
    personal: "ข้อมูลส่วนตัว",
    prefix: "คำนำหน้า เช่น นาย / นาง / นางสาว",
    name: "ชื่อ",
    lastname: "นามสกุล",
    phone: "โทรศัพท์",
    phoneNumber: "เบอร์โทรศัพท์",
    email: " อีเมล",
    idcard: "เลขบัตรประชาชน\n(แก้ไขไม่ได้หลังจากบันทึก)",
    please: "กรุณากรอก",
    save: "บันทึกข้อมูล",
    photo: "อัลบั้มรูปภาพ",
    camera: "กล้องถ่ายรูป",
    updateSuccess: "ข้อมูลของคุณได้รับการอัปเดตเรียบร้อยแล้ว",
    updateFailed: "ไม่สามารถบันทึกข้อมูลได้ กรุณาลองใหม่อีกครั้ง",
    // Work history
    trainingresults: "ผลการฝึกอบรม",
    skillresult: "ผลการทดสอบมาตรฐานฝีมือแรงงาน",
    evaluationresults: "ผลการประเมิน",
    cardholdernumber: "เลขประจำตัวผู้ถือบัตร",
    dateIssue: "วันออกบัตร",
    licenseStatus: "สถานะใบอนุญาต",
    licenseExpiryDate: "วันหมดอายุ",
    licenseUntitledCourse: "ไม่ระบุชื่อหลักสูตร",
    licenseUnknownType: "ไม่ระบุประเภทใบรับรอง",
    licensePdfUnavailable: "ยังไม่มีไฟล์เอกสาร",
    licensePdfUnavailableDescription: "คุณยังดูข้อมูลใบรับรองที่มีได้ด้านล่าง",
    // changpassword
    skipchangePassword: "รหัสผ่านต้องมีอย่างน้อย 6 ตัว มีตัวเลขและตัวพิมพ์ใหญ่",
    skipchangePassword1: "ต้องมีตัวพิมพ์ใหญ่อย่างน้อย 1 ตัว'",
    skipchangePassword2: "ต้องมีตัวเลขอย่างน้อย 1 ตัว",
    skipchangePassword3: "รหัสผ่านของคุณได้รับการเปลี่ยนแปลงเรียบร้อยแล้ว",
    skipchangePassword4: "รหัสผ่านเดิมไม่ถูกต้อง\nกรุณาลองใหม่อีกครั้ง",
    skipchangePassword5:
        "ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้\nกรุณาลองใหม่อีกครั้ง",
    currentPassword: "รหัสผ่านปัจจุบัน",
    newPassword: "รหัสผ่านใหม่",
    confirmNewpassword: "ยืนยันรหัสผ่านใหม่",
    confirmpassword: "ยืนยันรหัสผ่าน",
    strength: "ความแข็งแกร่ง",
    labelstrength1: "อ่อนแอ",
    labelstrength2: "ปานกลาง",
    labelstrength3: "แข็งแกร่ง",
    password: "รหัสผ่าน",
    successfully: "สำเร็จ",
    failed: "ไม่สำเร็จ",
    passwordsnotmatch: "รหัสผ่านไม่ตรงกัน",
    //historyTraning
    allcourse: "หลักสูตรทั้งหมด",
    totalhours: "รวมชั่วโมง",
    trainingList: "รายการอบรม",
    batchNo: "รุ่นที่",
    hours: "ชั่วโมง",
    noData: "ยังไม่มีข้อมูล",
    statusPendingReview: "รอตรวจสอบ",
    statusPendingApproval: "รออนุมัติ",
    statusApprovedPendingSelection: "รอการคัดเลือก",
    statusRejectedQualification: "ไม่ผ่านคุณสมบัติ",
    statusCancelledInsufficientApplicants: "ยกเลิกรุ่น",
    statusApplicantContacted: "ติดต่อแล้ว",
    statusUnableToContactApplicant: "ติดต่อไม่ได้",
    statusUnknown: "ไม่ทราบสถานะ",
    trainingDetails: "รายละเอียดการอบรม",
    organization: "หน่วยงาน",
    allOrganizations: "ทุกหน่วยงาน",
    trainingDate: "วันที่อบรม",
    duration: "ระยะเวลา",
    viewCertificate: "ดูใบประกาศนียบัตร",
    certificateNotAvailable: "ยังไม่สามารถออกใบประกาศได้",
    // setting
    generalNoti: "การแจ้งเตือนทั่วไป",
    enablenoti: "รับการแจ้งเตือนทั้งหมด",
    skipenablenoti: "เปิด/ปิดการแจ้งเตือนทั้งหมด",
    notificationsound: "เสียงแจ้งเตือน",
    skipnotisound: "เล่นเสียงเมื่อมีการแจ้งเตือน",
    vibration: "การสั่น",
    skipvibration: "สั่นเมื่อมีการแจ้งเตือน",
    typenoti: "ประเภทการแจ้งเตือน",
    training: "การอบรม",
    skiptraining: "แจ้งเตือนหลักสูตรใหม่และกำหนดการ",
    news: "ข่าวสารและประกาศ",
    skipnews: "ข่าวสารจากหน่วยงาน",
    //about us
    loaddata: "โหลดข้อมูลไม่สำเร็จ",
    aboutapp: "เกี่ยวกับแอป",
    privacypolicy: "นโยบายความเป็นส่วนตัว",
    contactUs: "ติดต่อเรา",
    address: "ที่อยู่",
    contactinfo: "ข้อมูลการติดต่อ",
    onlineplatforms: "ช่องทางออนไลน์",
    navigate: "นำทาง",
    // interests
    selectinterests: "เลือกความสนใจของคุณ",
    recommendations: "การแนะนำที่ตรงกับความชอบ",
    skip: "ข้าม",
    next: "ถัดไป",
    interestSkip: "ข้อมูลความสนใจของคุณได้รับการบันทึกเรียบร้อยแล้ว",

    //knowledge
    read: "อ่าน",
    author: "ผู้แต่ง",
    publisher: "สำนักพิมพ์",
    category: "หมวดหมู่",
    bookType: "ประเภทหนังสือ",
    numberOfPages: "จำนวนหน้า",
    size: "ขนาด",
    publishDate: "วันที่เผยแพร่",
    //certified
    certifiedTitle: "สมัครรับรองความรู้ความสามารถ",
    userManual: "คู่มือการใช้งานสำหรับประชาชน",
    scanAndroid: "สแกนสำหรับ Android",
    scanIos: "สแกนสำหรับ iOS",
    or: "หรือ",
    requirementTitle: "ข้อกำหนดเบื้องต้นของการใช้งานระบบ",
    requirementDescription:
        "การเข้าใช้งานแพลตฟอร์มระบบ Mobile Application รับรองความรู้ความสามารถสำหรับประชาชน สามารถใช้งานผ่านโทรศัพท์มือถือเคลื่อนที่ (Smart Phone) หรือแท็บเล็ต บนระบบปฏิบัติการ iOS เวอร์ชั่น 13.0 ขึ้นไป และระบบปฏิบัติการ Android เวอร์ชั่น 8.0 ขึ้นไป โดยสามารถดาวโหลดได้จากแพลตฟอร์ม App Store และ Google Play และจำเป็นที่จะต้องมี Application ThaID เพื่อยืนยันตัวตนเข้าสู่ระบบสำหรับกลุ่มผู้ใช้งานประชาชน",
    appStore: "App Store",
    googlePlay: "Google Play",
    thaId: "ThaID",
    //forgot
    forgot: "ลืมรหัสผ่าน",
    skipforgot: "กรอกอีเมลที่คุณใช้สมัคร\nเราจะส่งลิงก์ตั้งรหัสผ่านใหม่ให้คุณ",
    invalidemail: "รูปแบบอีเมลไม่ถูกต้อง",
    confirmemail: "ยืนยันอีเมล",

    //signUp
    signUp: "สมัครสมาชิก",
    userInformation: "ข้อมูลผู้ใช้งาน",
    user: "ผู้ใช้งาน",
    idcardNumber: "เลขบัตรประชาชน",
    titlePrefix: "คำนำหน้า",
    dateOfBirth: "วันเกิด",
    pleaseEnterInformation: "กรุณากรอกข้อมูล",
    pleaseEnterIdCardNumber: "กรุณากรอกเลขบัตรประชาชน",
    idCardNumberMustBe13Digits: "เลขบัตรประชาชนต้องมี 13 หลัก",
    phoneNumberMustBe10Digits: "เบอร์โทรศัพท์ต้องมี 10 หลัก",
    registerSuccess: "สมัครสมาชิกสำเร็จ",
    accountReady: "บัญชีของคุณพร้อมใช้งานแล้ว",
    registerFailed: "ไม่สามารถสมัครสมาชิกได้ กรุณาลองใหม่อีกครั้ง",
    //login
    login: "เข้าสู่ระบบ",
    noAccount: "ยังไม่มีบัญชี ",
    backToPreviousPage: "กลับหน้าก่อนหน้า",
    loginFailed: "เข้าสู่ระบบไม่สำเร็จ",
    // technician e-card
    ecardTitle: "E-Card ช่างฝีมือ",
    ecardSubtitle: "DIGITAL TECHNICIAN E-CARD",
    ecardDepartment: "กรมพัฒนาฝีมือแรงงาน",
    ecardCertifiedBadge: "ช่างฝีมือรับรอง",
    ecardVerifiedBadge: "ยืนยันตัวตนแล้ว",
    ecardTrainingStatus: "ช่างผู้ผ่านการฝึกอบรม",
    ecardTestingStatus: "ช่างผู้ผ่านการทดสอบฝีมือ",
    ecardTrainingAndTestingStatus: "ช่างผู้ผ่านการฝึกอบรมและทดสอบฝีมือ",
    ecardTrainingStat: "ผ่านฝึกอบรม",
    ecardSkillStat: "มาตรฐานฝีมือฯ",
    ecardCertStat: "รับรองความรู้ฯ",
    ecardHighlightsTitle: "ความเชี่ยวชาญ / วุฒิบัตรล่าสุด",
    ecardVerifiedStatement:
        "สมาชิกที่ผ่านการยืนยันตัวตนในระบบ DSD E-Cer กรมพัฒนาฝีมือแรงงาน",
    ecardThemeRoyal: "ม่วง-ทอง",
    ecardThemeCarbon: "คาร์บอนโปร",
    ecardThemeGold: "ทองพรีเมียม",
    ecardShowPhone: "แสดงเบอร์โทร",
    ecardShowEmail: "แสดงอีเมล",
    ecardShareLineImage: "แชร์รูป E-Card ไปที่ LINE",
    ecardShareLineText: "ส่งข้อความเข้า LINE",
    ecardShareOther: "แชร์แอปอื่น",
    ecardShareHint: "แตะลากบนบัตรเพื่อดูมุมมอง 3 มิติ • แชร์เป็นรูปภาพคมชัด",
    ecardShareFailed: "ไม่สามารถแชร์ E-Card ได้ในขณะนี้ กรุณาลองอีกครั้ง",
    ecardIssuedBy: "ออกบัตรโดย DSD E-Cer",
    ecardTiltHint: "แตะลากบนบัตรเพื่อเอียงดูเอฟเฟกต์",
  );

  static const AppStrings en = AppStrings(
    notificationEdit: 'Edit',
    notificationSelectAll: 'Select all',
    notificationDeselectAll: 'Deselect all',
    notificationSelectedCount: '{count} selected',
    notificationRead: 'Read',
    notificationReadAll: 'Read all',
    notificationDelete: 'Delete',
    notificationDeleteAll: 'Delete all',
    notificationDeleteTitle: 'Delete notifications',
    notificationDeleteMessage:
        'Delete {count} selected notification(s)? This only removes them from this device.',
    notificationReadFailed:
        'Could not mark {count} notification(s) as read. Please retry.',
    notificationDeleteFailed: 'Unable to delete notifications. Please retry.',
    notificationDisabled: 'All notification types are turned off',
    notificationEmpty: 'No notifications yet',

    categoryAll: "All",
    calendarSearchHint: "Search events",
    calendarRefresh: "Refresh",
    calendarLoadFailed: "Unable to load the website calendar",
    calendarRetry: "Retry",
    trainingConnectionError:
        "Unable to load training data right now.\nPlease try again.",
    trainingWebsiteLoadFailed:
        "The training registration page is unavailable right now.",
    calendarNoEvents: "No events found",
    calendarTrainingCategory: "Training schedule",
    calendarTestingCategory: "Skill standard tests",
    calendarCompetitionCategory: "Skills competitions",

    technicianSearchTitle: "Find certified technicians",
    technicianHomeTitle: "Check certified technicians",
    technicianHomeSubtitle: "Find nearby technicians and check certification",
    technicianFirstNameHint: "Enter first name",
    technicianLastNameHint: "Enter last name",
    technicianSearching: "Searching...",
    technicianResultCount: "Showing {count} results",
    technicianLoadMore: "Show {count} more results",
    technicianRequiredNames:
        "Please enter both first and last names to search.",
    technicianSearchFailed: "Search unsuccessful",
    technicianSearchErrorHint:
        "Unable to load results right now.\nPlease search again.",
    technicianNotFound: "No technicians match the details provided",
    technicianNotFoundHint:
        "Check the first and last name, then try again.\nYou can search with just a first or last name.",
    technicianUnnamed: "Name not provided",
    technicianCertified: "Certified",
    technicianCertifyingDepartment:
        "Certified by the Department of Skill Development",
    technicianNotCertified: "No certification found",

    languagePageTitle: 'Language',
    selectLanguage: 'Select Language',
    languageChangeNote:
        'Language change takes effect immediately across the app.',
    languageThai: 'ภาษาไทย',
    languageEnglish: 'English',
    profile: 'Profile',
    changePassword: 'Change Password',
    trainingHistory: 'Training History',
    notificationSettings: 'Notification Settings',
    aboutUs: 'About Us',
    // หน้า  profile
    titlerofile: "profile",
    titleaccount: "My account",
    useraccount: "User account",
    workhistory: "Performance History",
    activities: "Your activities",
    trainingapplication: "status of training application",
    interest: "interest",
    settings: "Settings",
    setupnoti: "Set up notifications",
    changelanguage: "Change language",
    deleteaccount: "Delete account",
    logout: "Log out",
    confirmDeleteAccountTitle: "Do you want to delete your account?",
    confirmDeleteAccountDescription:
        "Deleting your account will permanently remove all your data.",
    cancel: "Cancel",
    confirm: "Confirm",

    // หน้า  menu
    home: "Home",
    calendar: "Calendar",
    notification: "Notification",
    //หน้า Home
    logged: "You are not logged in.",
    tologin: "Click to log in.",
    verified: "You have not yet verified your identity.",
    certified: "Certified technician",
    general: "General public",
    search: "Search",
    service: "service",
    seeall: "See all",
    standtest: "Apply for a professional certification exam/seat",
    skillTestSchedule: "Skill Standard Test Schedule",
    trainingapp: "Apply for training",
    trainingCourses: "Training Courses",
    cert: "Apply for certification of knowledge and skills.",
    knowledge: "Knowledge",
    ecert: "E-Certificate",
    privilege: "Privilege",
    privilegeComingSoon: "Coming soon",
    privilegeComingSoonTitle: "Your benefits",
    privilegeComingSoonDescription:
        "Check back here for special offers and benefits.",
    privilegeNoMatches: "No benefits match your search",
    recommended: "Recommended Training Courses For You",
    noRecommendedCourses:
        "We couldn’t find any courses that match your interests at the moment.",
    recommendedGuest: "Recommended Training Courses",
    pressrelease: "Press Release",
    // หน้าcalendar
    list: "List",
    activity: "Activity",
    thedetails: "The details are as follows",
    dateposting: "Date of posting",
    // edit profile
    personal: "personal information",
    prefix: "Titles such as Mr. / Mrs. / Ms.",
    name: "Name",
    lastname: "LastName",
    phone: "Phone",
    phoneNumber: "Phone Number",
    email: " Email",
    idcard: "ID card number\n(Cannot be edited after saving)",
    please: "Please enter your ",
    save: "Save",
    photo: "photo album",
    camera: "Camera",
    updateSuccess: "Your information has been updated successfully",
    updateFailed: "Unable to save data. Please try again",
    // Work history
    trainingresults: "Training results",
    skillresult: "Skill Standard Test Result",
    evaluationresults: "Evaluation results",
    cardholdernumber: "Cardholder ID Number",
    dateIssue: "Date of Issue",
    licenseStatus: "License Status",
    licenseExpiryDate: "Expiration date",
    licenseUntitledCourse: "Course name unavailable",
    licenseUnknownType: "Certificate type unavailable",
    licensePdfUnavailable: "Certificate file unavailable",
    licensePdfUnavailableDescription:
        "You can still view the available certificate details below.",
    skipchangePassword:
        "The password must be at least 6 characters long and contain numbers and uppercase letters.",
    skipchangePassword1: "Must contain at least one uppercase letter.",
    skipchangePassword2: "Must contain at least one number.",
    skipchangePassword3: "Your password has been changed successfully.",
    skipchangePassword4: "The current password is incorrect. Please try again",
    skipchangePassword5: "Unable to connect to the server. Please try again",
    currentPassword: "Current Password",
    newPassword: "New Password",
    confirmNewpassword: "Confirm New Password",
    confirmpassword: "Confirm  Password",
    strength: "Strength",
    labelstrength1: "Weak",
    labelstrength2: "Medium",
    labelstrength3: "Strong",
    password: "Password",
    successfully: "successfully",
    failed: "Failed",
    passwordsnotmatch: "Passwords do not match.",
    //historyTraning
    allcourse: "All courses",
    totalhours: "Total hours",
    trainingList: "Training List",
    batchNo: "Batch No.",
    hours: "Hours",
    noData: "No data available",
    statusPendingReview: "Pending Review",
    statusPendingApproval: "Pending Approval",
    statusApprovedPendingSelection: "Pending Selection",
    statusRejectedQualification: "Qualifications Not Met",
    statusCancelledInsufficientApplicants: "Batch Cancelled",
    statusApplicantContacted: "Contacted",
    statusUnableToContactApplicant: "Unreachable",
    statusUnknown: "Unknown Status",
    trainingDetails: "Training Details",
    organization: "Organization",
    allOrganizations: "All organizations",
    trainingDate: "Training Date",
    duration: "Duration",
    viewCertificate: "View Certificate",
    certificateNotAvailable: "Certificate is not available yet",

    // settingnoti
    generalNoti: "General Notifications",
    enablenoti: "Enable all notifications",
    skipenablenoti: "Turn all notifications on/off",
    notificationsound: "Notification Sound",
    skipnotisound: "Play sound when receiving notifications",
    vibration: "Vibration",
    skipvibration: "Vibrate on notification",
    typenoti: "Types of Notifications",
    training: "Training",
    skiptraining: "Notifications for new courses and schedules",
    news: "News & Notices",
    skipnews: "Agency News",
    //about us
    loaddata: "Failed to load data",
    aboutapp: "About App",
    privacypolicy: "Privacy Policy",
    contactUs: "Contact Us",
    address: "Address",
    contactinfo: "Contact Information",
    onlineplatforms: "Online Platforms",
    navigate: "Navigate",
    //interests
    selectinterests: "Select your interests",
    recommendations: "Personalized Recommendations",
    skip: "Skip",
    next: "Next",
    interestSkip: "Your interests have been successfully recorded.",
    //knowledge
    read: "Read",
    author: "Author",
    publisher: "Publisher",
    category: "Category",
    bookType: "Book Type",
    numberOfPages: "Pages",
    size: "Size",
    publishDate: "Publish Date",

    //certified
    certifiedTitle: "Apply for Knowledge Certification",
    userManual: "User Manual for Citizens",
    scanAndroid: "Scan for Android",
    scanIos: "Scan for iOS",
    or: "OR",
    requirementTitle: "System Requirements",
    requirementDescription:
        "To access the Knowledge Certification Mobile Application platform for citizens, users can use a smartphone or tablet running iOS version 13.0 or later, or Android version 8.0 or later. The application can be downloaded from the App Store and Google Play. The ThaID application is also required for identity verification when signing into the system.",
    appStore: "App Store",
    googlePlay: "Google Play",
    thaId: "ThaID",
    //forgot
    forgot: "Forgot",
    skipforgot:
        "Enter the email you used to signUp.\nWe will send you a link to reset your password",
    invalidemail: "Invalid email format",
    confirmemail: "Confirm Email",
    //signUp
    signUp: "Sign Up",
    userInformation: "User Information",
    user: "Username",
    idcardNumber: "ID Card Number",
    titlePrefix: "Prefix",
    dateOfBirth: "Date of Birth",
    pleaseEnterInformation: "Please enter information",
    pleaseEnterIdCardNumber: "Please enter ID card number",
    idCardNumberMustBe13Digits: "ID card number must contain 13 digits",
    phoneNumberMustBe10Digits: "Phone number must contain 10 digits",
    registerSuccess: "Registration Successful",
    accountReady: "Your account is now ready to use",
    registerFailed: "Unable to register. Please try again later ",
    //login
    login: "Login",
    noAccount: "Don't have an account ? ",
    backToPreviousPage: "Back to Previous Page",
    loginFailed: "Login failed",
    // technician e-card
    ecardTitle: "Technician E-Card",
    ecardSubtitle: "DIGITAL TECHNICIAN E-CARD",
    ecardDepartment: "Department of Skill Development",
    ecardCertifiedBadge: "CERTIFIED",
    ecardVerifiedBadge: "VERIFIED",
    ecardTrainingStatus: "Technician with completed training",
    ecardTestingStatus: "Technician who passed a skill test",
    ecardTrainingAndTestingStatus:
        "Technician with training and skill test records",
    ecardTrainingStat: "Training",
    ecardSkillStat: "Skill Test",
    ecardCertStat: "Certified",
    ecardHighlightsTitle: "Latest Credentials & Skills",
    ecardVerifiedStatement:
        "Verified DSD E-Cer member — Department of Skill Development",
    ecardThemeRoyal: "Royal DSD",
    ecardThemeCarbon: "Carbon Pro",
    ecardThemeGold: "Gold Prestige",
    ecardShowPhone: "Show Phone",
    ecardShowEmail: "Show Email",
    ecardShareLineImage: "Share E-Card to LINE",
    ecardShareLineText: "Send LINE Text",
    ecardShareOther: "More Apps",
    ecardShareHint: "Drag card for 3D sheen • Exports crisp HD image",
    ecardShareFailed: "Unable to share E-Card right now. Please try again.",
    ecardIssuedBy: "Issued via DSD E-Cer",
    ecardTiltHint: "Drag card to tilt",
  );

  /// เรียกใช้: AppStrings.of(context).profile
  static AppStrings of(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return locale.languageCode == 'en' ? en : th;
  }
}
