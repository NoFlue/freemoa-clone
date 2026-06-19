package com.example.freemoa.controller;

import com.example.freemoa.dto.ClientApplicationDetailResponse;
import com.example.freemoa.dto.ClientApplicationPageResponse;
import com.example.freemoa.dto.ClientProjectCreateRequest;
import com.example.freemoa.dto.ClientProjectResponse;
import com.example.freemoa.service.ClientProjectService;
import jakarta.servlet.http.HttpSession;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/client/projects")
public class ClientProjectController {

    private final ClientProjectService clientProjectService;

    public ClientProjectController(ClientProjectService clientProjectService) {
        this.clientProjectService = clientProjectService;
    }

    @PostMapping
    public ClientProjectResponse createProject(@RequestBody ClientProjectCreateRequest request,
                                               HttpSession session) {
        return clientProjectService.createProject(request, session);
    }

    @GetMapping
    public List<ClientProjectResponse> getMyProjects(HttpSession session) {
        return clientProjectService.getMyProjects(session);
    }

    @GetMapping("/{projectId}")
    public ClientProjectResponse getMyProjectDetail(@PathVariable Long projectId,
                                                    HttpSession session) {
        return clientProjectService.getMyProjectDetail(projectId, session);
    }

    @GetMapping("/{projectId}/applications")
    public ClientApplicationPageResponse getProjectApplications(@PathVariable Long projectId,
                                                                @RequestParam(defaultValue = "0") int page,
                                                                HttpSession session) {
        return clientProjectService.getProjectApplications(projectId, page, session);
    }

    @GetMapping("/applications/{applicationId}")
    public ClientApplicationDetailResponse getApplicationDetail(@PathVariable Long applicationId,
                                                                HttpSession session) {
        return clientProjectService.getApplicationDetail(applicationId, session);
    }
}