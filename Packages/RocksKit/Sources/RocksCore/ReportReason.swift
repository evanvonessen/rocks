/// Fixed categories let a listener flag an account without exposing private messages.
public enum ReportReason: String, Codable, Sendable {
  case spam
  case harassment
  case impersonation
  case handle
}
