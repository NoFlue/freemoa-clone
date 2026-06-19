package com.example.freemoa.domain;

import jakarta.persistence.*;

@Entity
@Table(name = "onsite_application_details")
public class OnsiteApplicationDetail {

    @Id
    @Column(name = "APPLICATION_ID")
    private Long id;

    @OneToOne(fetch = FetchType.LAZY)
    @MapsId
    @JoinColumn(name = "APPLICATION_ID")
    private ProjectApplication application;

    private Integer workDurationDays;

    private Integer proposedAmount;

    protected OnsiteApplicationDetail() {
    }

    public OnsiteApplicationDetail(ProjectApplication application,
                                   Integer workDurationDays,
                                   Integer proposedAmount) {
        this.application = application;
        this.workDurationDays = workDurationDays;
        this.proposedAmount = proposedAmount;
    }

    public Long getId() {
        return id;
    }

    public ProjectApplication getApplication() {
        return application;
    }

    public Integer getWorkDurationDays() {
        return workDurationDays;
    }

    public Integer getProposedAmount() {
        return proposedAmount;
    }
}