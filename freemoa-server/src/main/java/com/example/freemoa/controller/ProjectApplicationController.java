package com.example.freemoa.controller;

import com.example.freemoa.dto.AppliedProjectResponse;
import com.example.freemoa.dto.ProjectApplicationDetailResponse;
import com.example.freemoa.dto.ProjectApplicationRequest;
import com.example.freemoa.service.ProjectApplicationService;
import jakarta.servlet.http.HttpSession;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api")
public class ProjectApplicationController {

    private final ProjectApplicationService projectApplicationService;

    public ProjectApplicationController(ProjectApplicationService projectApplicationService) {
        this.projectApplicationService = projectApplicationService;
    }

    @PostMapping("/projects/{projectId}/applications")
    public ProjectApplicationDetailResponse applyToProject(@PathVariable Long projectId,
                                                           @RequestBody ProjectApplicationRequest request,
                                                           HttpSession session) {
        return projectApplicationService.apply(projectId, request, session);
    }

    @GetMapping("/developer/applications")
    public List<AppliedProjectResponse> getMyApplications(HttpSession session) {
        return projectApplicationService.getMyApplications(session);
    }

    @GetMapping("/developer/applications/{applicationId}")
    public ProjectApplicationDetailResponse getMyApplicationDetail(@PathVariable Long applicationId,
                                                                   HttpSession session) {
        return projectApplicationService.getMyApplicationDetail(applicationId, session);
    }
}