package com.example.freemoa.dto;

import com.example.freemoa.domain.Project;

import java.time.LocalDate;
import java.util.List;

public record ProjectDetailResponse(
        Long id,
        String title,
        String employmentType,
        String status,
        Integer budget,
        Integer expectedDays,
        Integer applicantCount,
        LocalDate deadline,
        String description,
        List<String> skills
) {
    public static ProjectDetailResponse from(Project project) {
        List<String> skills = project.getSkills().stream()
                .map(skill -> skill.getSkillName())
                .toList();

        String status = project.getDeadline().isBefore(LocalDate.now()) ? "마감" : "모집중";

        return new ProjectDetailResponse(
                project.getId(),
                project.getTitle(),
                project.getEmploymentType().name(),
                status,
                project.getBudget(),
                project.getExpectedDays(),
                project.getApplicantCount(),
                project.getDeadline(),
                project.getDescription(),
                skills
        );
    }
}