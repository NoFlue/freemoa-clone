package com.example.freemoa.domain;

import jakarta.persistence.*;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
public class Project {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "PROJECT_ID")
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "CLIENT_ID")
    private User client;

    private String title;

    @Enumerated(EnumType.STRING)
    private EmploymentType employmentType;

    private Integer budget;

    private Integer expectedDays;

    private Integer applicantCount;

    private LocalDate deadline;

    private LocalDateTime createdAt;

    private LocalDateTime updatedAt;

    @Lob
    private String description;

    private String planningStatus;

    private String meetingRegionText;

    @Lob
    private String workDescription;

    @OneToMany(mappedBy = "project", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<ProjectSkill> skills = new ArrayList<>();

    @OneToMany(mappedBy = "project", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<ProjectField> fields = new ArrayList<>();

    protected Project() {
    }

    public Project(String title,
                   EmploymentType employmentType,
                   Integer budget,
                   Integer expectedDays,
                   Integer applicantCount,
                   LocalDate deadline,
                   String description) {
        this.client = null;
        this.title = title;
        this.employmentType = employmentType;
        this.budget = budget;
        this.expectedDays = expectedDays;
        this.applicantCount = applicantCount;
        this.deadline = deadline;
        this.description = description;
        this.planningStatus = "기획상태 미정";
        this.meetingRegionText = "미정";
        this.workDescription = description;
        this.createdAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
    }

    public Project(User client,
                   String title,
                   EmploymentType employmentType,
                   Integer budget,
                   Integer expectedDays,
                   LocalDate deadline,
                   String planningStatus,
                   String meetingRegionText,
                   String workDescription) {
        this.client = client;
        this.title = title;
        this.employmentType = employmentType;
        this.budget = budget;
        this.expectedDays = expectedDays;
        this.applicantCount = 0;
        this.deadline = deadline;
        this.description = workDescription;
        this.planningStatus = planningStatus;
        this.meetingRegionText = meetingRegionText;
        this.workDescription = workDescription;
        this.createdAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
    }

    public void addSkill(String skillName) {
        ProjectSkill projectSkill = new ProjectSkill(this, skillName);
        skills.add(projectSkill);
    }

    public void addField(String fieldName, Integer sortOrder) {
        ProjectField projectField = new ProjectField(this, fieldName, sortOrder);
        fields.add(projectField);
    }

    public void increaseApplicantCount() {
        if (this.applicantCount == null) {
            this.applicantCount = 0;
        }

        this.applicantCount++;
    }

    public Long getId() {
        return id;
    }

    public User getClient() {
        return client;
    }

    public String getTitle() {
        return title;
    }

    public EmploymentType getEmploymentType() {
        return employmentType;
    }

    public Integer getBudget() {
        return budget;
    }

    public Integer getExpectedDays() {
        return expectedDays;
    }

    public Integer getApplicantCount() {
        return applicantCount;
    }

    public LocalDate getDeadline() {
        return deadline;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public LocalDateTime getUpdatedAt() {
        return updatedAt;
    }

    public String getDescription() {
        return description;
    }

    public String getPlanningStatus() {
        return planningStatus;
    }

    public String getMeetingRegionText() {
        return meetingRegionText;
    }

    public String getWorkDescription() {
        return workDescription;
    }

    public List<ProjectSkill> getSkills() {
        return skills;
    }

    public List<ProjectField> getFields() {
        return fields;
    }
}