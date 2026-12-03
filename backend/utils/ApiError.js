// A single error type the whole app throws. The central error handler reads
// .status and .message off it, so services never touch res/req.

class ApiError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
    this.isApiError = true;
  }
  static badRequest(msg) { return new ApiError(400, msg); }
  static unauthorized(msg = 'Unauthorized') { return new ApiError(401, msg); }
  static forbidden(msg = 'Forbidden') { return new ApiError(403, msg); }
  static notFound(msg = 'Not found') { return new ApiError(404, msg); }
  static conflict(msg) { return new ApiError(409, msg); }
}

module.exports = ApiError;
