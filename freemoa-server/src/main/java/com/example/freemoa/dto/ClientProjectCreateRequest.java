package com.example.freemoa.dto;

import java.time.LocalDate;
import java.util.List;

public record ClientProjectCreateRequest(
        String title,
        LocalDate recruitDeadline,
        String employmentType,
        Integer budget,
        Integer expectedDays,
        List<String> projectFields,
        String planningStatus,
        String meetingRegionText,
        String workDescription,
        List<String> skills
) {
}