package com.example.freemoa.dto;

import org.springframework.data.domain.Page;

import java.util.List;

public record ClientApplicationPageResponse(
        List<ClientApplicationSummaryResponse> content,
        int page,
        int size,
        int totalPages,
        long totalElements,
        boolean hasNext
) {
    public static ClientApplicationPageResponse from(Page<ClientApplicationSummaryResponse> page) {
        return new ClientApplicationPageResponse(
                page.getContent(),
                page.getNumber(),
                page.getSize(),
                page.getTotalPages(),
                page.getTotalElements(),
                page.hasNext()
        );
    }
}