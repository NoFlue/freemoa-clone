package com.example.freemoa.dto;

import com.example.freemoa.domain.Project;
import com.example.freemoa.domain.ProjectApplication;

import java.time.LocalDate;
import java.time.LocalDateTime;

public record AppliedProjectResponse(
        Long applicationId,
        Long projectId,
        String projectTitle,
        String employmentType,
        Integer budget,
        Integer expectedDays,
        Integer applicantCount,
        LocalDate deadline,
        LocalDateTime appliedAt
) {
    public static AppliedProjectResponse from(ProjectApplication application) {
        Project project = application.getProject();

        return new AppliedProjectResponse(
                application.getId(),
                project.getId(),
                project.getTitle(),
                project.getEmploymentType().name(),
                project.getBudget(),
                project.getExpectedDays(),
                project.getApplicantCount(),
                project.getDeadline(),
                application.getAppliedAt()
        );
    }
}