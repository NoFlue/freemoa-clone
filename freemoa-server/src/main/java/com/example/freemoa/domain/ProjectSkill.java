package com.example.freemoa.domain;

import jakarta.persistence.*;

@Entity
public class ProjectSkill {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "PROJECT_SKILL_ID")
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "PROJECT_ID")
    private Project project;

    private String skillName;

    protected ProjectSkill() {
    }

    public ProjectSkill(Project project, String skillName) {
        this.project = project;
        this.skillName = skillName;
    }

    public Long getId() {
        return id;
    }

    public Project getProject() {
        return project;
    }

    public String getSkillName() {
        return skillName;
    }
}