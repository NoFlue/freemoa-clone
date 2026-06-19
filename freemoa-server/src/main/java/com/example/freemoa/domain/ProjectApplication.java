package com.example.freemoa.domain;

import jakarta.persistence.*;

import java.time.LocalDateTime;

@Entity
@Table(
        name = "project_applications",
        uniqueConstraints = {
                @UniqueConstraint(columnNames = {"PROJECT_ID", "DEVELOPER_ID"})
        }
)
public class ProjectApplication {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "APPLICATION_ID")
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "PROJECT_ID")
    private Project project;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "DEVELOPER_ID")
    private User developer;

    @Lob
    private String applicationContent;

    private LocalDateTime appliedAt;

    private LocalDateTime updatedAt;

    @OneToOne(mappedBy = "application", cascade = CascadeType.ALL, orphanRemoval = true)
    private OnsiteApplicationDetail onsiteDetail;

    @OneToOne(mappedBy = "application", cascade = CascadeType.ALL, orphanRemoval = true)
    private OutsourcingApplicationDetail outsourcingDetail;

    protected ProjectApplication() {
    }

    public ProjectApplication(Project project, User developer, String applicationContent) {
        this.project = project;
        this.developer = developer;
        this.applicationContent = applicationContent;
        this.appliedAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
    }

    public void setOnsiteDetail(OnsiteApplicationDetail onsiteDetail) {
        this.onsiteDetail = onsiteDetail;
    }

    public void setOutsourcingDetail(OutsourcingApplicationDetail outsourcingDetail) {
        this.outsourcingDetail = outsourcingDetail;
    }

    public Long getId() {
        return id;
    }

    public Project getProject() {
        return project;
    }

    public User getDeveloper() {
        return developer;
    }

    public String getApplicationContent() {
        return applicationContent;
    }

    public LocalDateTime getAppliedAt() {
        return appliedAt;
    }

    public LocalDateTime getUpdatedAt() {
        return updatedAt;
    }

    public OnsiteApplicationDetail getOnsiteDetail() {
        return onsiteDetail;
    }

    public OutsourcingApplicationDetail getOutsourcingDetail() {
        return outsourcingDetail;
    }
}