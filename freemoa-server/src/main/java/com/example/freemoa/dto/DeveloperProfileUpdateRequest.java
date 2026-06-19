package com.example.freemoa.dto;

import java.util.List;

public record DeveloperProfileUpdateRequest(
        String name,
        Boolean isAvailable,
        Boolean isResidentAvailable,
        String businessType,
        Integer businessYear,
        String introduction,
        List<String> searchTags
) {
}