package com.example.freemoa.repository;

import com.example.freemoa.domain.EmploymentType;
import com.example.freemoa.domain.Project;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface ProjectRepository extends JpaRepository<Project, Long> {

    Page<Project> findByEmploymentType(EmploymentType employmentType, Pageable pageable);

    List<Project> findByClientIdOrderByCreatedAtDesc(Long clientId);

    Optional<Project> findByIdAndClientId(Long projectId, Long clientId);
}