package com.codepath.common.error;

import lombok.Getter;
import lombok.RequiredArgsConstructor;

@Getter
@RequiredArgsConstructor
public enum ErrorCode {
    BAD_REQUEST(40000, "请求参数无效"),
    UNAUTHORIZED(40100, "未登录或令牌无效"),
    FORBIDDEN(40300, "无权访问该资源"),
    NOT_FOUND(40400, "资源不存在"),
    CONFLICT(40900, "资源冲突"),
    TOO_MANY_REQUESTS(42900, "请求过于频繁，请稍后再试"),
    CONTENT_UNPUBLISHABLE(42210, "内容缺少来源、授权或审核信息，无法发布"),
    JUDGE_SYSTEM_ERROR(50010, "判题系统错误"),
    AI_UNAVAILABLE(50310, "AI 服务暂不可用，请稍后重试"),
    AI_SCHEMA_INVALID(50311, "AI 输出结构校验失败"),
    INTERNAL(50000, "服务器内部错误");

    private final int code;
    private final String defaultMessage;
}
