package com.codepath.content.application;

import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class LearningPathService {

    private final JdbcTemplate jdbcTemplate;

    public List<PathView> list() {
        return jdbcTemplate.query(
                "SELECT id, name, target_role, prepare_weeks, description FROM learning_path ORDER BY id",
                (rs, i) -> PathView.builder()
                        .id(rs.getLong("id"))
                        .name(rs.getString("name"))
                        .targetRole(rs.getString("target_role"))
                        .prepareWeeks(rs.getInt("prepare_weeks"))
                        .description(rs.getString("description"))
                        .build());
    }

    @Data
    @Builder
    public static class PathView {
        private Long id;
        private String name;
        private String targetRole;
        private Integer prepareWeeks;
        private String description;
    }
}
