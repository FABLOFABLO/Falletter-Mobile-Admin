import 'package:falletter_mobile_admin/config/app_env.dart';

class ApiEndpoints {
  /// BaseUrl
  static const baseUrl = AppEnv.baseUrl;

  /// Auth
  static const signUp = "/admin/auth/signup";
  static const signIn = "/admin/auth/signin";
  static const emailVerify = "/admin/auth/email/verify";
  static const emailMatch = "/admin/auth/email/match";
  static const logOut = "/admin/auth/logout";
  static const refreshToken = "/auth/refresh";
  static const withdraw = "/admin/auth/withdraw";

  /// Letter
  static const letterUnpassed = "/admin/letter/unpassed";

  static String letterUnpassedDetail(String letterId) =>
      "/admin/letter/unpassed/$letterId";

  /// Notice
  static const notice = "/admin/notice";

  static String noticeDetailDelete(String noticeId) =>
      "/admin/notice/$noticeId";

  /// Community
  static const communityPosts = "/admin/community/posts";

  static String communityPostDetail(String postId) =>
      "/community/posts/$postId";

  static String communityDelete(String communityId) =>
      "/admin/community/$communityId";

  /// User
  static const userAll = "/admin/user/all";

  static String userProfile(String userId) => "/admin/user/$userId";

  /// Suspend
  static String userWarn(String userId) => "/admin/warning/$userId";

  static String userBan(String userId) => "/admin/block/$userId";

  /// Report
  static const report = "/admin/report";

  static String reportStatus(String reportId) =>
      "/admin/report/$reportId/status";

  /// Question
  static const questionSuggestion = "/admin/question/suggestion";

  static String questionSuggestionApprove(String suggestionId) =>
      "/admin/question/suggestion/$suggestionId/approve";

  static String questionSuggestionReject(String suggestionId) =>
      "/admin/question/suggestion/$suggestionId/reject";
}
