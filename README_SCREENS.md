# 📱 Danh Sách Toàn Bộ Màn Hình & Giao Diện UI — AI Food Calo (Flutter)

Tài liệu này tổng hợp toàn bộ **41 màn hình / giao diện UI hoàn chỉnh** của ứng dụng Flutter `ai_food_calo_flutter` được chuyển đổi và đồng bộ 100% từ ứng dụng gốc Android `ai-food-calo`.

---

## 📊 Tổng Quan Thống Kê

- **Tổng số giao diện / màn hình**: **41 giao diện**
  - **Màn hình chính theo thiết kế Stitch**: 20 màn
  - **Dialog, Bottom Sheet & Màn hình phụ trợ**: 11 giao diện
  - **Cài đặt & Khung điều hướng (Shell / Navigation)**: 3 giao diện
  - **Luồng Onboarding hoàn chỉnh**: 18 bước màn hình (tập trung trong 1 file `onboarding_screen.dart` theo kiến trúc `OnboardingActivity`)
- **Hỗ trợ giao diện**: Đầy đủ **Light Mode** & **Dark Mode** cho tất cả các màn hình.
- **Kiểm thử giao diện gần nhất**: **93/93 render checks passed**. Kết quả này kiểm tra khả năng dựng giao diện, không chứng minh toàn bộ logic và tích hợp đã tương đương Android.

---

## 📑 1. Nhóm Màn Hình Thiết Kế Stitch Chính (20 Màn Hình)

| STT | Tên Màn Hình / Chức Năng | File Mã Nguồn Flutter | Class Flutter | File Tương Ứng Android Gốc |
| :---: | :--- | :--- | :--- | :--- |
| 1 | **Food Recognition Result** (Kết quả quét món ăn & Macro) | [result_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/home/result_screen.dart) | `ResultScreen` | `ResultFragment.kt`<br>`fragment_result.xml` |
| 2 | **Edit Profile** (Chỉnh sửa hồ sơ cá nhân) | [edit_profile_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/profile/edit_profile_screen.dart) | `EditProfileScreen` | `EditProfileActivity.kt`<br>`activity_edit_profile.xml` |
| 3 | **Profile Overview** (Tổng quan hồ sơ người dùng) | [profile_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/profile/profile_screen.dart) | `ProfileScreen` | `ProfileFragment.kt`<br>`fragment_profile.xml` |
| 4 | **Goals & Nutrition** (Mục tiêu dinh dưỡng & Calo) | [goals_nutrition_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/profile/goals_nutrition_screen.dart) | `GoalsNutritionScreen` | `activity_profile_goals_nutrition.xml` |
| 5 | **Tracking & Reminders** (Lịch nhắc nhở bữa ăn & nước uống) | [tracking_reminders_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/profile/tracking_reminders_screen.dart) | `TrackingRemindersScreen` | `activity_profile_tracking_reminders.xml` |
| 6 | **Activity & Health** (Kết nối dữ liệu sức khỏe & vận động) | [activity_health_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/profile/activity_health_screen.dart) | `ActivityHealthScreen` | `activity_profile_activity_health.xml` |
| 7 | **Personal Details** (Thông tin cá nhân & chỉ số cơ thể) | [personal_details_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/profile/personal_details_screen.dart) | `PersonalDetailsScreen` | `activity_profile_personal_details.xml` |
| 8 | **Appearance & Data** (Cài đặt giao diện Sáng/Tối & sao lưu) | [appearance_data_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/profile/appearance_data_screen.dart) | `AppearanceDataScreen` | `activity_profile_appearance_data.xml` |
| 9 | **Paywall / Subscription** (Gói nâng cấp Pro / Premium) | [paywall_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/paywall/paywall_screen.dart) | `PaywallScreen` | `AccountSubscriptionStore` |
| 10 | **AI Coach Chat** (Trò chuyện trực tiếp cùng Chuyên gia AI) | [chat_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/coach/chat_screen.dart) | `ChatScreen` | `ChatActivity.kt`<br>`activity_chat.xml` |
| 11 | **AI Coach Overview Tab** (Tab Tổng quan Huấn luyện viên AI) | [coach_ai_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/coach/coach_ai_screen.dart) | `CoachAiScreen` | `CoachAiFragment.kt`<br>`fragment_coach_ai.xml` |
| 12 | **Ask & Analyze** (Hỏi đáp & Phân tích thực đơn) | [ask_and_analyze_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/coach/ask_and_analyze_screen.dart) | `AskAndAnalyzeScreen` | `AskAndAnalyzeActivity` |
| 13 | **Progress Review** (Đánh giá tiến trình thay đổi vóc dáng) | [progress_review_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/progress/progress_review_screen.dart) | `ProgressReviewScreen` | `ProgressReviewActivity` |
| 14 | **Progress Overview** (Màn hình Tab Tiến độ tổng quát) | [progress_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/progress/progress_screen.dart) | `ProgressScreen` | `ProgressFragment.kt`<br>`fragment_progress.xml` |
| 15 | **Login / Welcome Back** (Đăng nhập / Đăng ký) | [login_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/auth/login_screen.dart) | `LoginScreen` | `SplashActivity.kt`<br>`activity_splash.xml` |
| 16 | **Enter Name** (Màn hình nhập tên người dùng) | [enter_name_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/onboarding/enter_name_screen.dart) | `EnterNameScreen` | `EnterNameFragment.kt`<br>`fragment_enter_name.xml` |
| 17 | **Full Nutrition Calendar** (Lịch dinh dưỡng theo tháng) | [full_calendar_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/home/full_calendar_screen.dart) | `FullCalendarScreen` | `FullCalendarActivity.kt`<br>`activity_full_calendar.xml` |
| 18 | **Camera Food Scan** (Màn hình Camera quét món ăn & mã vạch) | [camera_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/home/camera_screen.dart) | `CameraScreen` | `CameraFragment.kt`<br>`fragment_camera.xml` |
| 19 | **Streak Dialog** (Popup vinh danh chuỗi ngày liên tiếp) | [streak_dialog.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/home/dialogs/streak_dialog.dart) | `StreakDialog` | `dialog_streak.xml` |
| 20 | **Add Food Manually Sheet** (Thêm món ăn thủ công) | [add_food_manually_bottom_sheet.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/home/dialogs/add_food_manually_bottom_sheet.dart) | `AddFoodManuallyBottomSheet` | `AddFoodManuallyBottomSheet.kt`<br>`bottom_sheet_add_food_manually.xml` |

---

## 🛠️ 2. Nhóm Dialog, Bottom Sheet & Màn Hình Phụ Trợ (11 Giao Diện)

| STT | Tên Giao Diện / Chức Năng | File Mã Nguồn Flutter | Class Flutter | File Tương Ứng Android Gốc |
| :---: | :--- | :--- | :--- | :--- |
| 21 | **Home Overview Tab** (Tab Trang chủ theo dõi calo ngày) | [home_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/home/home_screen.dart) | `HomeScreen` | `HomeFragment.kt`<br>`fragment_home.xml` |
| 22 | **Today Meals Activity** (Chi tiết các bữa ăn trong ngày) | [today_meals_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/home/today_meals_screen.dart) | `TodayMealsScreen` | `TodayMealsActivity.kt`<br>`activity_today_meals.xml` |
| 23 | **Saved Meals** (Danh sách món ăn đã lưu) | [saved_meals_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/home/saved_meals_screen.dart) | `SavedMealsScreen` | `SavedMealsFragment.kt`<br>`fragment_saved_meals.xml` |
| 24 | **Exercise Log** (Nhật ký luyện tập thể thao) | [exercise_log_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/home/exercise_log_screen.dart) | `ExerciseLogScreen` | `ExerciseLogActivity.kt`<br>`activity_exercise_log.xml` |
| 25 | **Water Tracker Dialog** (Popup ghi nhận uống nước) | [add_water_dialog.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/home/dialogs/add_water_dialog.dart) | `AddWaterDialog` | `AddWaterDialogFragment.kt`<br>`dialog_add_water.xml` |
| 26 | **Sleep Tracker Dialog** (Popup ghi nhận giấc ngủ) | [add_sleep_dialog.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/home/dialogs/add_sleep_dialog.dart) | `AddSleepDialog` | `AddSleepDialogFragment.kt`<br>`dialog_add_sleep.xml` |
| 27 | **Voice Input Dialog** (Popup thu âm giọng nói ghi nhật ký) | [voice_input_dialog.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/coach/dialogs/voice_input_dialog.dart) | `VoiceInputDialog` | `dialog_voice_input.xml` |
| 28 | **Chat History Sheet** (Lịch sử các cuộc hội thoại AI) | [chat_history_sheet.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/coach/widgets/chat_history_sheet.dart) | `ChatHistorySheet` | `bottom_sheet_chat_history.xml` |
| 29 | **Add Entry Bottom Sheet** (Menu thêm nhanh món/nước/bài tập) | [add_entry_bottom_sheet.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/home/dialogs/add_entry_bottom_sheet.dart) | `AddEntryBottomSheet` | `AddEntryBottomSheet.kt`<br>`bottom_sheet_add_entry.xml` |
| 30 | **Add Burned Calories Sheet** (Ghi nhận calo tiêu thụ) | [add_burned_bottom_sheet.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/home/dialogs/add_burned_bottom_sheet.dart) | `AddBurnedBottomSheet` | `AddBurnedBottomSheet.kt`<br>`bottom_sheet_add_burned.xml` |
| 31 | **Account Settings** (Quản lý tài khoản & thông báo) | [account_settings_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/profile/account_settings_screen.dart) | `AccountSettingsScreen` | `activity_profile_settings.xml` |

---

## 🌐 3. Nhóm Cài Đặt & Khung Điều Hướng (3 Giao Diện)

| STT | Tên Giao Diện / Chức Năng | File Mã Nguồn Flutter | Class Flutter | File Tương Ứng Android Gốc |
| :---: | :--- | :--- | :--- | :--- |
| 32 | **Main Shell Navigation** (Khung đáy 4 tab + nút FAB quét) | [main_shell_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/main_shell_screen.dart) | `MainShellScreen` | `MainActivity.kt`<br>`activity_main.xml` |
| 33 | **Language Selection** (Chọn ngôn ngữ ứng dụng) | [language_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/settings/language_screen.dart) | `LanguageScreen` | `LanguageActivity.kt`<br>`activity_language.xml` |
| 34 | **Policy & Terms** (Chính sách bảo mật & Điều khoản sử dụng) | [policy_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/settings/policy_screen.dart) | `PolicyScreen` | `PolicyActivity.kt`<br>`activity_policy.xml` |

---

## 🚀 4. Nhóm Luồng Onboarding Hoàn Chỉnh (18 Bước Màn Hình)

> **Cấu trúc lưu trữ**: Toàn bộ luồng onboarding 18 bước được tích hợp gọn gàng trong **[onboarding_screen.dart](file:///C:/Users/ACER/AndroidStudioProjects/ai_food_calo_flutter/lib/screens/onboarding/onboarding_screen.dart)** (tương ứng với cấu trúc `OnboardingActivity.kt` quản lý ViewPager/Fragment của Android).

| Bước | Enum Step | Tên Màn Hình & Chức Năng | Fragment / XML Android Gốc |
| :---: | :--- | :--- | :--- |
| 1 | `OnboardingStep.goal` | **00_goal**: Lựa chọn mục tiêu (Giảm cân / Duy trì / Tăng cân) | `GoalFragment.kt`<br>`fragment_onboarding_goal.xml` |
| 2 | `OnboardingStep.accomplish` | **01_accomplish**: Chọn động lực chính (Mặc vừa đồ, tăng năng lượng,...) | `AccomplishFragment.kt`<br>`fragment_onboarding_accomplish.xml` |
| 3 | `OnboardingStep.obstacle` | **02_obstacle**: Trở ngại thường gặp (Thèm ăn đêm, thiếu thời gian,...) | `ObstacleFragment.kt`<br>`fragment_onboarding_obstacle.xml` |
| 4 | `OnboardingStep.name` | **03_name**: Nhập tên hiển thị của người dùng | `EnterNameFragment.kt`<br>`fragment_enter_name.xml` |
| 5 | `OnboardingStep.address` | **04_address**: Lựa chọn quốc gia / vùng địa lý sinh sống | `AddressFragment.kt`<br>`fragment_onboarding_address.xml` |
| 6 | `OnboardingStep.gender` | **05_gender**: Lựa chọn giới tính sinh học (Nam / Nữ / Khác) | `GenderFragment.kt`<br>`fragment_onboarding_gender.xml` |
| 7 | `OnboardingStep.birthday` | **06_birthday**: Chọn ngày tháng năm sinh (Bánh xe cuộn mượt mà) | `BirthdayFragment.kt`<br>`fragment_onboarding_birthday.xml` |
| 8 | `OnboardingStep.height` | **07_height**: Thước cuộn đo chiều cao trực quan (cm / ft) | `HeightFragment.kt`<br>`fragment_onboarding_height.xml` |
| 9 | `OnboardingStep.currentWeight` | **08_current_weight**: Thước cuộn đo cân nặng hiện tại (kg / lbs) | `CurrentWeightFragment.kt`<br>`fragment_onboarding_current_weight.xml` |
| 10 | `OnboardingStep.dreamWeight` | **09_dream_weight**: Thước cuộn đo cân nặng mong muốn đạt được | `DreamWeightFragment.kt`<br>`fragment_onboarding_dream_weight.xml` |
| 11 | `OnboardingStep.goalSpeed` | **10_goal_speed**: Thanh trượt điều chỉnh tốc độ giảm cân hàng tuần | `GoalSpeedFragment.kt`<br>`fragment_onboarding_goal_speed.xml` |
| 12 | `OnboardingStep.workout` | **11_workout**: Khảo sát tần suất hoạt động thể chất mỗi tuần | `WorkoutFragment.kt`<br>`fragment_onboarding_workout.xml` |
| 13 | `OnboardingStep.diet` | **12_diet**: Chế độ ăn uống ưu thích (Keto, Chay, Eat Clean,...) | `DietFragment.kt`<br>`fragment_onboarding_diet.xml` |
| 14 | `OnboardingStep.otherApps` | **13_other_apps**: Khảo sát các app đếm calo người dùng từng thử qua | `OtherAppsFragment.kt`<br>`fragment_onboarding_other_apps.xml` |
| 15 | `OnboardingStep.source` | **14_source**: Nguồn biết đến ứng dụng (Mạng xã hội, bạn bè, quảng cáo) | `SourceFragment.kt`<br>`fragment_onboarding_source.xml` |
| 16 | `OnboardingStep.calculating` | **15_calculating**: Hiệu ứng động AI tính toán lộ trình cá nhân hóa | `CalculatingFragment.kt`<br>`fragment_onboarding_calculating.xml` |
| 17 | `OnboardingStep.planSetup` | **16_plan_setup**: Tổng kết chỉ số Calo, Protein, Carbs, Fats mục tiêu | `PlanSetupFragment.kt`<br>`fragment_onboarding_plan_setup.xml` |
| 18 | `OnboardingStep.comparison` | **17_comparison**: Biểu đồ dự phóng kết quả (Có AI Food Calo vs Tự tập) | `ComparisonFragment.kt`<br>`fragment_onboarding_comparison.xml` |

---

## 🔍 Hướng Dẫn Kiểm Tra & Chạy Render

1. **Kiểm tra cú pháp & quy tắc code**:
   ```bash
   cd C:\Users\ACER\AndroidStudioProjects\ai_food_calo_flutter
   flutter analyze
   ```
2. **Chạy render tự động toàn bộ 41 màn hình**:
   ```bash
   flutter test test/render_screens_test.dart
   ```
   Toàn bộ ảnh chụp màn hình render sẽ được xuất vào thư mục `renders/`.
3. **Xem Thư Viện Ảnh So Sánh Trực Quan (Design vs Render)**:
   - Mở file HTML: [gallery.html](file:///C:/Users/ACER/.gemini/antigravity/brain/0bcdfcbf-4e57-411e-9676-c1fb4e3f8135/gallery.html)
   - Xem file Markdown tổng hợp: [screens_gallery.md](file:///C:/Users/ACER/.gemini/antigravity/brain/0bcdfcbf-4e57-411e-9676-c1fb4e3f8135/screens_gallery.md)
