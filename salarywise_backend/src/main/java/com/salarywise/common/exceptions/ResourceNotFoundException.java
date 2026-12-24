package com.salarywise.common.exceptions;

/**
 * Thrown when a requested resource does not exist or is not accessible by the
 * current user.
 */
public class ResourceNotFoundException extends ApiException {

    public ResourceNotFoundException(String message) {
        super(message, ErrorCode.RESOURCE_NOT_FOUND, 404);
    }
}
