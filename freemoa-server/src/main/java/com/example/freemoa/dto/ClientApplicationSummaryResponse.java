package com.example.freemoa.dto;

import com.example.freemoa.domain.OnsiteApplicationDetail;
import com.example.freemoa.domain.OutsourcingApplicationDetail;
import com.example.freemoa.domain.ProjectApplication;

import java.time.LocalDateTime;

public record ClientApplicationSummaryResponse(
        Long applicationId,
        Long developerId,
        String developerName,
        String employmentType,
        Integer suggestedAmount,
        LocalDateTime appliedAt
) {
    public static ClientApplicationSummaryResponse from(ProjectApplication application) {
        OnsiteApplicationDetail onsiteDetail = application.getOnsiteDetail();
        OutsourcingApplicationDetail outsourcingDetail = application.getOutsourcingDetail();

        Integer suggestedAmount = null;

        if (onsiteDetail != null) {
            suggestedAmount = onsiteDetail.getProposedAmount();
        }

        if (outsourcingDetail != null) {
            suggestedAmount = outsourcingDetail.getWagePerPerson();
        }

        return new ClientApplicationSummaryResponse(
                application.getId(),
                application.getDeveloper().getId(),
                application.getDeveloper().getName(),
                application.getProject().getEmploymentType().name(),
                suggestedAmount,
                application.getAppliedAt()
        );
    }
}