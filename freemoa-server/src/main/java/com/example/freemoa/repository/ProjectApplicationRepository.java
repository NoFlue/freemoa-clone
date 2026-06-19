package com.example.freemoa.repository;

import com.example.freemoa.domain.ProjectApplication;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface ProjectApplicationRepository extends JpaRepository<ProjectApplication, Long> {

    boolean existsByProjectIdAndDeveloperId(Long projectId, Long developerId);

    List<ProjectApplication> findByDeveloperIdOrderByAppliedAtDesc(Long developerId);

    Optional<ProjectApplication> findByIdAndDeveloperId(Long applicationId, Long developerId);

    Page<ProjectApplication> findByProjectId(Long projectId, Pageable pageable);
}