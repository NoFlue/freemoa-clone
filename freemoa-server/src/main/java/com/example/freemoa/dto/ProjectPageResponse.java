package com.example.freemoa.dto;

import org.springframework.data.domain.Page;

import java.util.List;

public record ProjectPageResponse(
        List<ProjectSummaryResponse> content,
        int page,
        int size,
        int totalPages,
        long totalElements
) {
    public static ProjectPageResponse from(Page<ProjectSummaryResponse> page) {
        return new ProjectPageResponse(
                page.getContent(),
                page.getNumber(),
                page.getSize(),
                page.getTotalPages(),
                page.getTotalElements()
        );
    }
}