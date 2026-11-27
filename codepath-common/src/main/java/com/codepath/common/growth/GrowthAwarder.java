package com.codepath.common.growth;

/**
 * 成长值发放钩子；无实现时判题/学习流程仍可用。
 */
public interface GrowthAwarder {

    void award(Long userId, String actionCode, String refType, String refId);
}
