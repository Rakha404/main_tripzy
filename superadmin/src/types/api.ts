export type UserRole = 'WISATAWAN' | 'BIRO' | 'ADMIN';
export type VerificationStatus = 'UNVERIFIED' | 'PENDING' | 'VERIFIED' | 'REJECTED';
export type TripStatus = 'DRAFT' | 'PUBLISHED' | 'CLOSED' | 'CANCELLED' | 'COMPLETED';
export type BookingStatus = 'PENDING_PAYMENT' | 'PAID' | 'EXPIRED' | 'CANCELLED';
export type RefundStatus = 'NONE' | 'PENDING' | 'REFUNDED';
export type PaymentStatus = 'PENDING' | 'SETTLEMENT' | 'EXPIRED' | 'FAILED' | 'REFUNDED';
export type DeliveryChannel = 'EMAIL' | 'PUSH';
export type DeliveryStatus = 'PENDING' | 'SENT' | 'FAILED' | 'SKIPPED';
export type DocumentType = 'NIB' | 'NPWP' | 'KTP_PJ' | 'SIUP' | 'LAINNYA';

export interface StandardResponse<T> {
  success: boolean;
  message: string;
  statusCode: number;
  data: T;
}

export interface FieldError {
  field: string;
  message: string;
}

export interface ErrorResponse {
  success: false;
  statusCode: number;
  errorCode: string;
  message: string;
  errors?: FieldError[];
  path: string;
  timestamp: string;
}

export interface PaginationMeta {
  page: number;
  limit: number;
  totalItems: number;
  totalPages: number;
}

export interface PaginatedResult<T> {
  items: T[];
  meta: PaginationMeta;
}

export interface AuthUser {
  id: string;
  name: string;
  email: string;
  phone: string;
  role: UserRole;
  city: string | null;
  province: string | null;
}

export interface LoginResponse {
  accessToken: string;
  refreshToken: string;
  tokenType: string;
  expiresIn: string;
  redirectTo: string;
  user: AuthUser;
  profileComplete: boolean;
  verificationStatus: VerificationStatus | null;
}

export interface RefreshResponse {
  accessToken: string;
  refreshToken: string;
  tokenType: string;
  expiresIn: string;
}

export interface MyPermissionsResponse {
  roles: string[];
  permissions: string[];
}

export interface AdminDashboardSummary {
  users: Record<UserRole, number>;
  bureaus: Record<VerificationStatus, number>;
  trips: Record<TripStatus, number>;
  bookings: Record<BookingStatus, number>;
  revenue: {
    paidBookingsAmount: number;
    paidParticipants: number;
  };
  refunds: {
    pendingCount: number;
    pendingAmount: number;
  };
  ratings: {
    total: number;
    average: number;
    hidden: number;
    lowScoreVisible: number;
    awaitingReply: number;
  };
  refundAutomation: {
    autoQueue: number;
    needsManual: number;
    refunded: number;
  };
  tripRequests: Record<'OPEN' | 'AWARDED' | 'EXPIRED' | 'CANCELLED', number>;
  tripOffers: Record<'SUBMITTED' | 'ACCEPTED' | 'REJECTED' | 'WITHDRAWN' | 'EXPIRED', number>;
  notificationDeliveries: Record<DeliveryStatus, number>;
  generatedAt: string;
}

export interface UserItem {
  id: string;
  name: string;
  email: string;
  phone: string;
  role: UserRole;
  city: string | null;
  province: string | null;
  avatarPath: string | null;
  isActive: boolean;
  bureau?: BureauSummary | null;
  createdAt: string;
  updatedAt: string;
}

export interface BureauSummary {
  id: string;
  userId: string;
  companyName: string;
  companyPhone: string;
  address: string | null;
  city: string | null;
  description: string | null;
  verificationStatus: VerificationStatus;
  verificationNote: string | null;
  verifiedBy: string | null;
  verifiedAt: string | null;
  createdAt: string;
  updatedAt: string;
}

export interface BureauDocumentView {
  id: string;
  docType: DocumentType;
  createdAt: string;
  updatedAt: string;
  downloadUrl: string;
}

export interface BureauItem extends BureauSummary {
  user?: UserItem;
  documents?: BureauDocumentView[];
}

export interface RoleItem {
  id: string;
  name: string;
  description: string | null;
  baseRole: UserRole;
  isSystem: boolean;
  isActive: boolean;
  permissionCount?: number;
  userCount?: number;
  createdAt: string;
}

export interface PermissionItem {
  code: string;
  action: string;
  subject: string;
  conditions: Record<string, unknown> | null;
  inverted: boolean;
  description: string | null;
}

export interface RoleDetail extends RoleItem {
  permissions: PermissionItem[];
}

export interface UserRolesResponse {
  userId: string;
  baseRole: UserRole;
  roles: { id: string; name: string; baseRole: UserRole; isActive: boolean }[];
  usingDefaultRole: boolean;
}

export interface AuditLogItem {
  id: string;
  action: string;
  targetType: string;
  targetId: string | null;
  detail: Record<string, unknown> | null;
  createdAt: string;
  actor: { id: string; name: string; email: string } | null;
}

export interface TripCardView {
  id: string;
  title: string;
  price: number;
  capacity: number;
  seatsLeft: number;
  departureDate: string;
  returnDate: string;
  departureTime: string | null;
  registrationOpenDate: string;
  registrationCloseDate: string;
  status: TripStatus;
  destination: {
    id: string;
    name: string;
    province: string;
    city: string | null;
    label: string;
  };
  bureau: {
    id: string;
    companyName: string;
    city: string | null;
  };
  categories: { id: string; name: string; slug: string }[];
  coverImageUrl: string | null;
  createdAt: string;
  moderation?: {
    isHidden: boolean;
    hiddenReason: string | null;
    hiddenAt: string | null;
  };
}

export interface TripDetailView extends TripCardView {
  description: string | null;
  accommodation: { name: string | null; detail: string | null };
  vehicle: {
    id: string;
    name: string;
    seatLayout: string | null;
    seatCount: number;
  } | null;
  benefits: string[];
  images: {
    gallery: { id: string; url: string; isPrimary: boolean; sortOrder: number }[];
    rundown: { id: string; url: string; isPrimary: boolean; sortOrder: number }[];
    vehicle: { id: string; url: string; isPrimary: boolean; sortOrder: number }[];
    accommodation: { id: string; url: string; isPrimary: boolean; sortOrder: number }[];
  };
  pickupPoints: {
    id: string;
    type: string;
    name: string;
    address: string | null;
    mapUrl: string | null;
    pickupTime: string | null;
  }[];
  bureauDescription: string | null;
  updatedAt: string;
}

export interface AdminBookingItem {
  id: string;
  bookingCode: string;
  status: BookingStatus;
  participantCount: number;
  totalAmount: number;
  refundStatus: RefundStatus;
  refundAmount: number | null;
  paidAt: string | null;
  expiresAt: string | null;
  createdAt: string;
  user: { id: string; name: string; email: string };
  trip: { id: string; title: string; departureDate: string };
}

export interface AdminBookingDetail {
  id: string;
  bookingCode: string;
  status: BookingStatus;
  participantCount: number;
  totalAmount: number;
  expiresAt: string | null;
  paidAt: string | null;
  notes: string | null;
  cancelledAt: string | null;
  cancelReason: string | null;
  refund: {
    status: RefundStatus;
    amount: number | null;
    account: Record<string, unknown> | string | null;
  };
  user: { id: string; name: string; email: string; phone: string };
  trip: { id: string; title: string; departureDate: string };
  pickupPoint: { id: string; name: string } | null;
  passengers: { id: string; fullName: string; phone: string | null; isCheckedIn: boolean }[];
  payments: {
    orderId: string;
    amount: number;
    status: PaymentStatus;
    paymentMethod: string | null;
    paidAt: string | null;
    createdAt: string;
  }[];
  history: {
    fromStatus: BookingStatus | null;
    toStatus: BookingStatus;
    note: string | null;
    createdAt: string;
  }[];
}

export interface BookingLogItem {
  id: string;
  bookingId: string;
  bookingCode: string | null;
  actorId: string | null;
  fromStatus: BookingStatus | null;
  toStatus: BookingStatus;
  note: string | null;
  createdAt: string;
}

export interface CategoryItem {
  id: string;
  name: string;
  slug: string;
  description: string | null;
  createdAt?: string;
}

export interface DestinationItem {
  id: string;
  name: string;
  province: string;
  city: string | null;
  latitude: number;
  longitude: number;
  elevation: number | null;
  weatherStationCity: string | null;
  isLensSupported: boolean;
  lensClassName: string | null;
  createdAt?: string;
}

export interface VehicleTypeItem {
  id: string;
  name: string;
  seatLayout: string | null;
  seatCount: number;
  createdAt?: string;
}

export interface AdminRatingItem {
  id: string;
  score: number;
  comment: string | null;
  isHidden: boolean;
  reviewer: { id: string; name: string };
  trip: { id: string; title: string };
  createdAt: string;
}

export type DeliverySummary = Record<DeliveryChannel, Record<DeliveryStatus, number>>;

export interface DeliveryItem {
  id: string;
  channel: DeliveryChannel;
  status: DeliveryStatus;
  attempts: number;
  lastError: string | null;
  nextAttemptAt: string | null;
  sentAt: string | null;
  createdAt: string;
  notification: { type: string; title: string };
  recipient: { id: string; name: string; email: string };
}

export interface LoginLogItem {
  id: string;
  userId: string | null;
  email: string;
  role: UserRole | null;
  success: boolean;
  reason: string | null;
  ipAddress: string | null;
  userAgent: string | null;
  createdAt: string;
}
