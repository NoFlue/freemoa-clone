package com.example.freemoa.domain;

import jakarta.persistence.*;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "developer_profiles")
public class DeveloperProfile {

    @Id
    @Column(name = "USER_ID")
    private Long id;

    @OneToOne
    @MapsId
    @JoinColumn(name = "USER_ID")
    private User user;

    private String profileImageUrl;

    private Boolean isAvailable;

    private Boolean isResidentAvailable;

    private String businessType;

    private Integer businessYear;

    @Lob
    private String introduction;

    private LocalDateTime createdAt;

    private LocalDateTime updatedAt;

    @OneToMany(mappedBy = "developerProfile", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<DeveloperSearchTag> searchTags = new ArrayList<>();

    protected DeveloperProfile() {
    }

    public DeveloperProfile(User user) {
        this.user = user;
        this.profileImageUrl = null;
        this.isAvailable = true;
        this.isResidentAvailable = true;
        this.businessType = "INDIVIDUAL_FREELANCER";
        this.businessYear = 1;
        this.introduction = "안녕하세요. 성실하게 프로젝트를 수행하는 개발자입니다.";
        this.createdAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
    }

    public void updateProfile(Boolean isAvailable,
                              Boolean isResidentAvailable,
                              String businessType,
                              Integer businessYear,
                              String introduction) {
        this.isAvailable = isAvailable;
        this.isResidentAvailable = isResidentAvailable;
        this.businessType = businessType;
        this.businessYear = businessYear;
        this.introduction = introduction;
        this.updatedAt = LocalDateTime.now();
    }

    public void updateProfileImageUrl(String profileImageUrl) {
        this.profileImageUrl = profileImageUrl;
        this.updatedAt = LocalDateTime.now();
    }

    public void replaceSearchTags(List<String> tags) {
        this.searchTags.clear();

        int sortOrder = 1;

        for (String tag : tags) {
            DeveloperSearchTag searchTag = new DeveloperSearchTag(this, tag, sortOrder);
            this.searchTags.add(searchTag);
            sortOrder++;
        }

        this.updatedAt = LocalDateTime.now();
    }

    public Long getId() {
        return id;
    }

    public User getUser() {
        return user;
    }

    public String getProfileImageUrl() {
        return profileImageUrl;
    }

    public Boolean getAvailable() {
        return isAvailable;
    }

    public Boolean getResidentAvailable() {
        return isResidentAvailable;
    }

    public String getBusinessType() {
        return businessType;
    }

    public Integer getBusinessYear() {
        return businessYear;
    }

    public String getIntroduction() {
        return introduction;
    }

    public List<DeveloperSearchTag> getSearchTags() {
        return searchTags;
    }
}