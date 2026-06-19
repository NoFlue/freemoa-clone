package com.example.freemoa.dto;

import com.example.freemoa.domain.DeveloperProfile;
import com.example.freemoa.domain.DeveloperSearchTag;

import java.util.Comparator;
import java.util.List;

public record DeveloperProfileResponse(
        Long userId,
        String email,
        String name,
        String profileImageUrl,
        Boolean isAvailable,
        Boolean isResidentAvailable,
        String businessType,
        Integer businessYear,
        String introduction,
        List<String> searchTags
) {
    public static DeveloperProfileResponse from(DeveloperProfile profile) {
        List<String> tags = profile.getSearchTags().stream()
                .sorted(Comparator.comparing(DeveloperSearchTag::getSortOrder))
                .map(DeveloperSearchTag::getTag)
                .toList();

        return new DeveloperProfileResponse(
                profile.getUser().getId(),
                profile.getUser().getEmail(),
                profile.getUser().getName(),
                profile.getProfileImageUrl(),
                profile.getAvailable(),
                profile.getResidentAvailable(),
                profile.getBusinessType(),
                profile.getBusinessYear(),
                profile.getIntroduction(),
                tags
        );
    }
}