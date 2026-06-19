package com.example.freemoa.domain;

import jakarta.persistence.*;

@Entity
@Table(name = "developer_search_tags")
public class DeveloperSearchTag {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "DEVELOPER_SEARCH_TAG_ID")
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "DEVELOPER_ID")
    private DeveloperProfile developerProfile;

    private String tag;

    private Integer sortOrder;

    protected DeveloperSearchTag() {
    }

    public DeveloperSearchTag(DeveloperProfile developerProfile, String tag, Integer sortOrder) {
        this.developerProfile = developerProfile;
        this.tag = tag;
        this.sortOrder = sortOrder;
    }

    public Long getId() {
        return id;
    }

    public DeveloperProfile getDeveloperProfile() {
        return developerProfile;
    }

    public String getTag() {
        return tag;
    }

    public Integer getSortOrder() {
        return sortOrder;
    }
}