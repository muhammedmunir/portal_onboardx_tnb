import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryColor = Color(0xFF107966);
  static const Color secondaryColor = Color(0xFF34A853);
  static const Color accentColor = Color(0xFF4285F4);
  static const Color errorColor = Color(0xFFEA4335);
  static const Color warningColor = Color(0xFFFBBC05);
  static const Color infoColor = Color(0xFF4285F4);
  static const Color successColor = Color(0xFF34A853);
  
  // Neutral colors
  static const Color neutralBlack = Color(0xFF1F1F1F);
  static const Color neutralDarkGray = Color(0xFF5F6368);
  static const Color neutralGray = Color(0xFF9AA0A6);
  static const Color neutralLightGray = Color(0xFFDADCE0);
  static const Color neutralWhite = Color(0xFFFFFFFF);
  
  // Background colors
  static const Color backgroundPrimary = Color(0xFFFFFFFF);
  static const Color backgroundSecondary = Color(0xFFF8F9FA);
  static const Color backgroundTertiary = Color(0xFFE8F0FE);
  
  // Text colors
  static const Color textPrimary = Color(0xFF1F1F1F);
  static const Color textSecondary = Color(0xFF5F6368);
  static const Color textTertiary = Color(0xFF9AA0A6);
  static const Color textInverse = Color(0xFFFFFFFF);
  
  // Status colors
  static const Color statusOnline = Color(0xFF34A853);
  static const Color statusAway = Color(0xFFFBBC05);
  static const Color statusOffline = Color(0xFF9AA0A6);
  static const Color statusBusy = Color(0xFFEA4335);
}

class AppStrings {
  static const String appName = 'Support Portal';
  static const String appVersion = '1.0.0';
  
  // Role names
  static const String roleAdmin = 'Administrator';
  static const String roleManager = 'Manager';
  static const String roleSupport = 'Support Agent';
  
  // Department names
  static const String deptICT = 'ICT Central';
  static const String deptHR = 'HR Central';
  static const String deptFinance = 'Finance';
  static const String deptFacilities = 'Facilities';
  static const String deptHealthSafety = 'Health & Safety';
  static const String deptTraining = 'Training Department';
  
  // Common strings
  static const String loading = 'Loading...';
  static const String saving = 'Saving...';
  static const String updating = 'Updating...';
  static const String deleting = 'Deleting...';
  static const String search = 'Search...';
  static const String noData = 'No data available';
  static const String error = 'Error occurred';
  static const String success = 'Success';
  static const String warning = 'Warning';
  static const String info = 'Information';
  
  // Button texts
  static const String btnSave = 'Save';
  static const String btnCancel = 'Cancel';
  static const String btnDelete = 'Delete';
  static const String btnEdit = 'Edit';
  static const String btnAdd = 'Add';
  static const String btnUpdate = 'Update';
  static const String btnSubmit = 'Submit';
  static const String btnReview = 'Review';
  static const String btnApprove = 'Approve';
  static const String btnReject = 'Reject';
  
  // Status texts
  static const String statusActive = 'Active';
  static const String statusInactive = 'Inactive';
  static const String statusPending = 'Pending';
  static const String statusCompleted = 'Completed';
  static const String statusCancelled = 'Cancelled';
  static const String statusOnline = 'Online';
  static const String statusOffline = 'Offline';
}

class AppDimens {
  // Padding and margin
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;
  
  // Border radius
  static const double borderRadiusS = 4.0;
  static const double borderRadiusM = 8.0;
  static const double borderRadiusL = 12.0;
  static const double borderRadiusXL = 16.0;
  static const double borderRadiusXXL = 24.0;
  
  // Icon sizes
  static const double iconSizeXS = 12.0;
  static const double iconSizeS = 16.0;
  static const double iconSizeM = 24.0;
  static const double iconSizeL = 32.0;
  static const double iconSizeXL = 48.0;
  
  // Font sizes
  static const double fontSizeXS = 10.0;
  static const double fontSizeS = 12.0;
  static const double fontSizeM = 14.0;
  static const double fontSizeL = 16.0;
  static const double fontSizeXL = 18.0;
  static const double fontSizeXXL = 24.0;
  
  // Button sizes
  static const double buttonHeightS = 32.0;
  static const double buttonHeightM = 44.0;
  static const double buttonHeightL = 52.0;
  
  // App bar
  static const double appBarHeight = 64.0;
  
  // Bottom navigation
  static const double bottomNavHeight = 72.0;
}

class AppAssets {
  // Image paths
  static const String logo = 'assets/images/logo.png';
  static const String placeholder = 'assets/images/placeholder.png';
  static const String userDefault = 'assets/images/user_default.png';
  
  // Icon paths
  static const String ictIcon = 'assets/icons/ict.png';
  static const String hrIcon = 'assets/icons/hr.png';
  static const String financeIcon = 'assets/icons/finance.png';
  static const String facilitiesIcon = 'assets/icons/facilities.png';
  static const String healthSafetyIcon = 'assets/icons/health_safety.png';
  static const String trainingIcon = 'assets/icons/training.png';
}

class ApiEndpoints {
  static const String baseUrl = 'https://api.supportportal.com/v1';
  
  // Auth endpoints
  static const String login = '$baseUrl/auth/login';
  static const String logout = '$baseUrl/auth/logout';
  static const String refreshToken = '$baseUrl/auth/refresh';
  static const String changePassword = '$baseUrl/auth/change-password';
  
  // User endpoints
  static const String users = '$baseUrl/users';
  static const String userProfile = '$baseUrl/users/profile';
  static const String userRoles = '$baseUrl/users/roles';
  
  // Chat endpoints
  static const String chats = '$baseUrl/chats';
  static const String messages = '$baseUrl/messages';
  static const String departments = '$baseUrl/departments';
  
  // Task endpoints
  static const String tasks = '$baseUrl/tasks';
  static const String taskStatus = '$baseUrl/tasks/status';
  static const String taskChecklist = '$baseUrl/tasks/checklist';
  
  // Document endpoints
  static const String documents = '$baseUrl/documents';
  static const String documentReview = '$baseUrl/documents/review';
  static const String documentUpload = '$baseUrl/documents/upload';
  
  // Team endpoints
  static const String teams = '$baseUrl/teams';
  static const String teamMembers = '$baseUrl/teams/members';
  static const String teamPerformance = '$baseUrl/teams/performance';
  
  // Admin endpoints
  static const String adminUsers = '$baseUrl/admin/users';
  static const String adminTeams = '$baseUrl/admin/teams';
  static const String adminDepartments = '$baseUrl/admin/departments';
  static const String adminSettings = '$baseUrl/admin/settings';
}

class AppSettings {
  // Chat settings
  static const int maxMessageLength = 1000;
  static const int maxFileSizeMB = 10;
  static const List<String> allowedFileTypes = ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'];
  static const int autoSaveInterval = 30000; // 30 seconds
  
  // Pagination settings
  static const int itemsPerPage = 20;
  static const int chatMessagesPerPage = 50;
  static const int searchDebounceMs = 500;
  
  // Notification settings
  static const int notificationTimeout = 5000;
  static const bool enablePushNotifications = true;
  static const bool enableEmailNotifications = true;
  
  // Performance settings
  static const int cacheDuration = 300000; // 5 minutes
  static const bool enableOfflineMode = true;
}