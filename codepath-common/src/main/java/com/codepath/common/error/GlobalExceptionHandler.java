package com.codepath.common.error;

import com.codepath.common.api.ApiResponse;
import jakarta.servlet.http.HttpServletRequest;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.validation.BindException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;

@RestControllerAdvice
public class GlobalExceptionHandler {

    private static final Logger log = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    @ExceptionHandler(BizException.class)
    @ResponseStatus(HttpStatus.OK)
    public ApiResponse<Void> handleBiz(BizException ex, HttpServletRequest request) {
        return ApiResponse.fail(ex.getErrorCode().getCode(), ex.getMessage(), request.getHeader("X-Trace-Id"));
    }

    @ExceptionHandler({MethodArgumentNotValidException.class, BindException.class, IllegalArgumentException.class})
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public ApiResponse<Void> handleValidation(Exception ex, HttpServletRequest request) {
        return ApiResponse.fail(ErrorCode.BAD_REQUEST.getCode(), ErrorCode.BAD_REQUEST.getDefaultMessage(),
                request.getHeader("X-Trace-Id"));
    }

    /**
     * 请求体无法反序列化（JSON 语法错误、字段类型不匹配，例如期望数字却传了字符串）。
     *
     * <p>此前未单独处理，会落到兜底分支返回 500；这属于客户端参数问题，应返回 400。
     */
    @ExceptionHandler({HttpMessageNotReadableException.class, MethodArgumentTypeMismatchException.class})
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public ApiResponse<Void> handleUnreadableBody(Exception ex, HttpServletRequest request) {
        return ApiResponse.fail(ErrorCode.BAD_REQUEST.getCode(), "请求体格式无效",
                request.getHeader("X-Trace-Id"));
    }

    @ExceptionHandler(Exception.class)
    @ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR)
    public ApiResponse<Void> handleOther(Exception ex, HttpServletRequest request) {
        log.error("Unhandled error", ex);
        return ApiResponse.fail(ErrorCode.INTERNAL.getCode(), ErrorCode.INTERNAL.getDefaultMessage(),
                request.getHeader("X-Trace-Id"));
    }
}
