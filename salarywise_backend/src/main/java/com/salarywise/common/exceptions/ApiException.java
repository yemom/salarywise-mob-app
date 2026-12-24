package com.salarywise.common.exceptions;

/**
 * Business/domain exception that maps to an HTTP error response via the global
 * exception handler.
 */
public class ApiException extends RuntimeException {

    private final String errorCode;
    private final int httpStatus;

    public ApiException(String message, String errorCode, int httpStatus) {
        super(message);
        this.errorCode = errorCode;
        this.httpStatus = httpStatus;
    }

    public ApiException(String message, String errorCode) {
        this(message, errorCode, 400);
    }

    public String getErrorCode() {
        return errorCode;
    }

    public int getHttpStatus() {
        return httpStatus;
    }
}
