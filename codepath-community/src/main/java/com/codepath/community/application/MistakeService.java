package com.codepath.community.application;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import com.codepath.community.domain.Mistake;
import com.codepath.community.infrastructure.MistakeMapper;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class MistakeService {

    private final MistakeMapper mistakeMapper;
    private final JdbcTemplate jdbcTemplate;

    @Transactional
    public void addOrUpdate(Long userId, Long problemId, Long submissionId, String codeHash) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        Mistake existing = mistakeMapper.selectOne(new LambdaQueryWrapper<Mistake>()
                .eq(Mistake::getUserId, userId)
                .eq(Mistake::getProblemId, problemId));
        LocalDateTime now = LocalDateTime.now();
        if (existing == null) {
            Mistake m = new Mistake();
            m.setUserId(userId);
            m.setProblemId(problemId);
            m.setLastSubmissionId(submissionId);
            m.setLastCodeHash(codeHash);
            m.setCreatedAt(now);
            m.setUpdatedAt(now);
            mistakeMapper.insert(m);
        } else {
            existing.setLastSubmissionId(submissionId);
            existing.setLastCodeHash(codeHash);
            existing.setUpdatedAt(now);
            mistakeMapper.updateById(existing);
        }
    }

    @Transactional
    public void remove(Long userId, Long mistakeId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        Mistake m = mistakeMapper.selectById(mistakeId);
        if (m == null || !userId.equals(m.getUserId())) {
            throw new BizException(ErrorCode.NOT_FOUND, "错题不存在");
        }
        mistakeMapper.deleteById(mistakeId);
    }

    public List<MistakeView> list(Long userId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        List<MistakeView> rows = jdbcTemplate.query(
                """
                SELECT m.id, m.problem_id, p.slug, p.title, m.last_submission_id, m.last_code_hash, m.updated_at,
                       s.language AS last_language, s.source_code AS last_code
                FROM mistake m
                JOIN problem p ON p.id = m.problem_id
                LEFT JOIN submission s ON s.id = m.last_submission_id
                WHERE m.user_id = ?
                ORDER BY m.updated_at DESC
                """,
                (rs, i) -> MistakeView.builder()
                        .id(rs.getLong("id"))
                        .problemId(rs.getLong("problem_id"))
                        .problemSlug(rs.getString("slug"))
                        .problemTitle(rs.getString("title"))
                        .lastSubmissionId(rs.getObject("last_submission_id") == null ? null : rs.getLong("last_submission_id"))
                        .lastCodeHash(rs.getString("last_code_hash"))
                        .lastLanguage(rs.getString("last_language"))
                        .lastCode(rs.getString("last_code"))
                        .knowledgePoints(new ArrayList<>())
                        .updatedAt(rs.getTimestamp("updated_at").toLocalDateTime())
                        .build(),
                userId);
        attachKnowledge(rows);
        return rows;
    }

    private void attachKnowledge(List<MistakeView> rows) {
        if (rows == null || rows.isEmpty()) {
            return;
        }
        List<Long> problemIds = rows.stream().map(MistakeView::getProblemId).distinct().toList();
        String placeholders = problemIds.stream().map(id -> "?").collect(Collectors.joining(","));
        List<Object> args = new ArrayList<>(problemIds);
        Map<Long, List<KnowledgeBrief>> byProblem = new HashMap<>();
        jdbcTemplate.query(
                """
                SELECT pk.problem_id, kp.code, kp.name
                FROM problem_knowledge pk
                JOIN knowledge_point kp ON kp.id = pk.knowledge_point_id
                WHERE pk.problem_id IN (%s)
                ORDER BY kp.code
                """.formatted(placeholders),
                (rs) -> {
                    long pid = rs.getLong("problem_id");
                    byProblem.computeIfAbsent(pid, k -> new ArrayList<>()).add(
                            KnowledgeBrief.builder()
                                    .code(rs.getString("code"))
                                    .name(rs.getString("name"))
                                    .build());
                },
                args.toArray());
        for (MistakeView row : rows) {
            List<KnowledgeBrief> kps = byProblem.getOrDefault(row.getProblemId(), List.of());
            row.setKnowledgePoints(kps);
            row.setKnowledgeNames(kps.isEmpty()
                    ? null
                    : kps.stream().map(KnowledgeBrief::getName).collect(Collectors.joining(",")));
        }
    }

    @Data
    @Builder
    public static class KnowledgeBrief {
        private String code;
        private String name;
    }

    @Data
    @Builder
    public static class MistakeView {
        private Long id;
        private Long problemId;
        private String problemSlug;
        private String problemTitle;
        private Long lastSubmissionId;
        private String lastCodeHash;
        private String lastLanguage;
        private String lastCode;
        /** 兼容旧前端：逗号拼接名称 */
        private String knowledgeNames;
        private List<KnowledgeBrief> knowledgePoints;
        private LocalDateTime updatedAt;
    }
}
