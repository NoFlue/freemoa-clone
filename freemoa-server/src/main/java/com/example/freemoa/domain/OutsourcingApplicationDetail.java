package com.example.freemoa.domain;

import jakarta.persistence.*;

@Entity
@Table(name = "outsourcing_application_details")
public class OutsourcingApplicationDetail {

    @Id
    @Column(name = "APPLICATION_ID")
    private Long id;

    @OneToOne(fetch = FetchType.LAZY)
    @MapsId
    @JoinColumn(name = "APPLICATION_ID")
    private ProjectApplication application;

    private String skillType;

    private String careerLevel;

    private Integer headcount;

    private Integer wagePerPerson;

    protected OutsourcingApplicationDetail() {
    }

    public OutsourcingApplicationDetail(ProjectApplication application,
                                        String skillType,
                                        String careerLevel,
                                        Integer headcount,
                                        Integer wagePerPerson) {
        this.application = application;
        this.skillType = skillType;
        this.careerLevel = careerLevel;
        this.headcount = headcount;
        this.wagePerPerson = wagePerPerson;
    }

    public Long getId() {
        return id;
    }

    public ProjectApplication getApplication() {
        return application;
    }

    public String getSkillType() {
        return skillType;
    }

    public String getCareerLevel() {
        return careerLevel;
    }

    public Integer getHeadcount() {
        return headcount;
    }

    public Integer getWagePerPerson() {
        return wagePerPerson;
    }
}