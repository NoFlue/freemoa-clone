package com.example.freemoa.dto;

import com.example.freemoa.domain.OnsiteApplicationDetail;
import com.example.freemoa.domain.OutsourcingApplicationDetail;
import com.example.freemoa.domain.Project;
import com.example.freemoa.domain.ProjectApplication;

import java.time.LocalDateTime;

public record ProjectApplicationDetailResponse(
        Long applicationId,
        Long projectId,
        String projectTitle,
        String employmentType,
        String applicationContent,
        LocalDateTime appliedAt,

        Integer workDurationDays,
        Integer proposedAmount,

        String skillType,
        String careerLevel,
        Integer headcount,
        Integer wagePerPerson
) {
    public static ProjectApplicationDetailResponse from(ProjectApplication application) {
        Project project = application.getProject();

        OnsiteApplicationDetail onsiteDetail = application.getOnsiteDetail();
        OutsourcingApplicationDetail outsourcingDetail = application.getOutsourcingDetail();

        return new ProjectApplicationDetailResponse(
                application.getId(),
                project.getId(),
                project.getTitle(),
                project.getEmploymentType().name(),
                application.getApplicationContent(),
                application.getAppliedAt(),

                onsiteDetail != null ? onsiteDetail.getWorkDurationDays() : null,
                onsiteDetail != null ? onsiteDetail.getProposedAmount() : null,

                outsourcingDetail != null ? outsourcingDetail.getSkillType() : null,
                outsourcingDetail != null ? outsourcingDetail.getCareerLevel() : null,
                outsourcingDetail != null ? outsourcingDetail.getHeadcount() : null,
                outsourcingDetail != null ? outsourcingDetail.getWagePerPerson() : null
        );
    }
}