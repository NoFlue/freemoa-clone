package com.example.freemoa.controller;

import com.example.freemoa.dto.ProjectDetailResponse;
import com.example.freemoa.dto.ProjectPageResponse;
import com.example.freemoa.service.ProjectService;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/projects")
public class ProjectController {

    private final ProjectService projectService;

    public ProjectController(ProjectService projectService) {
        this.projectService = projectService;
    }

    @GetMapping
    public ProjectPageResponse searchProjects(
            @RequestParam(required = false) String type,
            @RequestParam(required = false) String sort,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "4") int size
    ) {
        return projectService.searchProjects(type, sort, page, size);
    }

    @GetMapping("/{projectId}")
    public ProjectDetailResponse getProjectDetail(@PathVariable Long projectId) {
        return projectService.getProjectDetail(projectId);
    }
}