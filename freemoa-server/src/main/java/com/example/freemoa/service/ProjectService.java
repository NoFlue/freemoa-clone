package com.example.freemoa.service;

import com.example.freemoa.domain.EmploymentType;
import com.example.freemoa.domain.Project;
import com.example.freemoa.dto.ProjectDetailResponse;
import com.example.freemoa.dto.ProjectPageResponse;
import com.example.freemoa.dto.ProjectSummaryResponse;
import com.example.freemoa.repository.ProjectRepository;
import org.springframework.data.domain.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class ProjectService {

    private final ProjectRepository projectRepository;

    public ProjectService(ProjectRepository projectRepository) {
        this.projectRepository = projectRepository;
    }

    public ProjectPageResponse searchProjects(String type, String sort, int page, int size) {
        Pageable pageable = PageRequest.of(page, size, getSort(sort));

        Page<Project> projects;

        if (type == null || type.isBlank()) {
            projects = projectRepository.findAll(pageable);
        } else {
            EmploymentType employmentType = EmploymentType.valueOf(type.toUpperCase());
            projects = projectRepository.findByEmploymentType(employmentType, pageable);
        }

        Page<ProjectSummaryResponse> responsePage = projects.map(ProjectSummaryResponse::from);

        return ProjectPageResponse.from(responsePage);
    }

    public ProjectDetailResponse getProjectDetail(Long projectId) {
        Project project = projectRepository.findById(projectId)
                .orElseThrow(() -> new IllegalArgumentException("프로젝트를 찾을 수 없습니다. id=" + projectId));

        return ProjectDetailResponse.from(project);
    }

    private Sort getSort(String sort) {
        if (sort == null || sort.isBlank()) {
            return Sort.by(Sort.Direction.DESC, "createdAt");
        }

        return switch (sort) {
            case "deadline" -> Sort.by(Sort.Direction.ASC, "deadline");
            case "budgetlow" -> Sort.by(Sort.Direction.ASC, "budget");
            case "budgethigh" -> Sort.by(Sort.Direction.DESC, "budget");
            default -> Sort.by(Sort.Direction.DESC, "createdAt");
        };
    }
}