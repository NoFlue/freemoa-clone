package com.example.freemoa.domain;

import jakarta.persistence.*;

@Entity
@Table(name = "project_fields")
public class ProjectField {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "PROJECT_FIELD_ID")
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "PROJECT_ID")
    private Project project;

    private String fieldName;

    private Integer sortOrder;

    protected ProjectField() {
    }

    public ProjectField(Project project, String fieldName, Integer sortOrder) {
        this.project = project;
        this.fieldName = fieldName;
        this.sortOrder = sortOrder;
    }

    public Long getId() {
        return id;
    }

    public Project getProject() {
        return project;
    }

    public String getFieldName() {
        return fieldName;
    }

    public Integer getSortOrder() {
        return sortOrder;
    }
}