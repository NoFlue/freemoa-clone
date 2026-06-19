package com.example.freemoa.dto;

import com.example.freemoa.domain.Project;
import com.example.freemoa.domain.ProjectField;
import com.example.freemoa.domain.ProjectSkill;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.Comparator;
import java.util.List;

public record ClientProjectResponse(
        Long id,
        String title,
        String employmentType,
        Integer budget,
        Integer expectedDays,
        Integer applicantCount,
        LocalDate recruitDeadline,
        Long dDay,
        String planningStatus,
        String meetingRegionText,
        String workDescription,
        List<String> projectFields,
        List<String> skills
) {
    public static ClientProjectResponse from(Project project) {
        List<String> projectFields = project.getFields().stream()
                .sorted(Comparator.comparing(ProjectField::getSortOrder))
                .map(ProjectField::getFieldName)
                .toList();

        List<String> skills = project.getSkills().stream()
                .map(ProjectSkill::getSkillName)
                .toList();

        Long dDay = ChronoUnit.DAYS.between(LocalDate.now(), project.getDeadline());

        return new ClientProjectResponse(
                project.getId(),
                project.getTitle(),
                project.getEmploymentType().name(),
                project.getBudget(),
                project.getExpectedDays(),
                project.getApplicantCount(),
                project.getDeadline(),
                dDay,
                project.getPlanningStatus(),
                project.getMeetingRegionText(),
                project.getWorkDescription(),
                projectFields,
                skills
        );
    }
}