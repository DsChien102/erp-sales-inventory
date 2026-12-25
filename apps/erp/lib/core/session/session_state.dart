import '../iam/iam_ui_failure.dart';
import 'models/accessible_tenant.dart';
import 'models/tenant_context.dart';

enum AuthStatus { unknown, signedOut, signedIn }

enum TenantLoadStatus {
  initial,
  loading,
  ready,
  blocked,
  failure,
}

/// Các trạng thái rỗng / lỗi của giao diện tổ chức.
enum OrganizationEmptyStateType {
  noOrganizations,
  noAuthorizedOrganizations,
  inaccessible,
  noResults,
  loadError,
  unauthorized,
}

/// Vừa mất quyền ở tổ chức [lostTenantName] và app đã tự chuyển sang tổ chức khác.
final class TenantAccessLostNotice {
  const TenantAccessLostNotice({
    required this.lostTenantName,
    required this.currentTenantName,
    required this.suspended,
  });

  final String lostTenantName;
  final String currentTenantName;

  /// `true`: bị tạm ngừng; `false`: bị loại.
  final bool suspended;
}

final class SessionState {
  const SessionState({
    this.authStatus = AuthStatus.unknown,
    this.userId,
    this.identityRevoked = false,
    this.status = TenantLoadStatus.initial,
    this.current,
    this.tenants = const [],
    this.branchDisplayName,
    this.userDisplayName = '',
    this.contextFailure,
    this.selectorFailure,
    this.switchFailure,
    this.blockedErrorCode,
    this.emptyStateType,
    this.tenantsLoading = false,
    this.isSwitching = false,
    this.openSelectorRequested = false,
    this.accessLostNotice,
  });

  final AuthStatus authStatus;
  final String? userId;

  /// Tài khoản bị đăng xuất từ tín hiệu phiên. Dashboard nghe cạnh này.
  final bool identityRevoked;

  final TenantLoadStatus status;
  final TenantContext? current;
  final List<AccessibleTenant> tenants;
  final String? branchDisplayName;
  final String userDisplayName;
  final IamUiFailure? contextFailure;
  final IamUiFailure? selectorFailure;
  final IamUiFailure? switchFailure;
  final String? blockedErrorCode;
  final OrganizationEmptyStateType? emptyStateType;
  final bool tenantsLoading;
  final bool isSwitching;
  final bool openSelectorRequested;

  /// Chờ giao diện báo cho người dùng; báo xong thì xoá.
  final TenantAccessLostNotice? accessLostNotice;

  bool get isValid =>
      status == TenantLoadStatus.ready && current?.status == TenantContextStatus.valid;

  bool get isBlocked => status == TenantLoadStatus.blocked;

  /// Đã đăng nhập nhưng không còn tổ chức nào chọn được.
  bool get hasNoOrganization =>
      status == TenantLoadStatus.blocked &&
      emptyStateType == OrganizationEmptyStateType.noAuthorizedOrganizations;

  /// Bị tạm ngừng ở tổ chức đang dùng và không còn tổ chức nào khác.
  bool get isMembershipSuspended =>
      hasNoOrganization &&
      current?.invalidationReason == TenantContextInvalidationReason.membershipInactive;

  SessionState copyWith({
    AuthStatus? authStatus,
    String? userId,
    bool? identityRevoked,
    bool clearIdentityRevoked = false,
    TenantLoadStatus? status,
    TenantContext? current,
    List<AccessibleTenant>? tenants,
    String? branchDisplayName,
    String? userDisplayName,
    IamUiFailure? contextFailure,
    IamUiFailure? selectorFailure,
    IamUiFailure? switchFailure,
    String? blockedErrorCode,
    OrganizationEmptyStateType? emptyStateType,
    bool? tenantsLoading,
    bool? isSwitching,
    bool? openSelectorRequested,
    TenantAccessLostNotice? accessLostNotice,
    bool clearAccessLostNotice = false,
    bool clearContextFailure = false,
    bool clearSelectorFailure = false,
    bool clearSwitchFailure = false,
    bool clearCurrent = false,
    bool clearEmptyState = false,
    bool clearBranchDisplayName = false,
    bool clearBlockedErrorCode = false,
    bool clearUserId = false,
  }) {
    return SessionState(
      authStatus: authStatus ?? this.authStatus,
      userId: clearUserId ? null : (userId ?? this.userId),
      identityRevoked: clearIdentityRevoked ? false : (identityRevoked ?? this.identityRevoked),
      status: status ?? this.status,
      current: clearCurrent ? null : (current ?? this.current),
      tenants: tenants ?? this.tenants,
      branchDisplayName: clearBranchDisplayName
          ? null
          : (branchDisplayName ?? this.branchDisplayName),
      userDisplayName: userDisplayName ?? this.userDisplayName,
      contextFailure: clearContextFailure ? null : (contextFailure ?? this.contextFailure),
      selectorFailure: clearSelectorFailure ? null : (selectorFailure ?? this.selectorFailure),
      switchFailure: clearSwitchFailure ? null : (switchFailure ?? this.switchFailure),
      blockedErrorCode: clearBlockedErrorCode ? null : (blockedErrorCode ?? this.blockedErrorCode),
      emptyStateType: clearEmptyState ? null : (emptyStateType ?? this.emptyStateType),
      tenantsLoading: tenantsLoading ?? this.tenantsLoading,
      isSwitching: isSwitching ?? this.isSwitching,
      openSelectorRequested: openSelectorRequested ?? this.openSelectorRequested,
      accessLostNotice: clearAccessLostNotice ? null : (accessLostNotice ?? this.accessLostNotice),
    );
  }
}
