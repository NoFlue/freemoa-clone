package com.example.freemoa.service;

import com.example.freemoa.domain.EmploymentType;
import com.example.freemoa.domain.Project;
import com.example.freemoa.domain.ProjectApplication;
import com.example.freemoa.domain.User;
import com.example.freemoa.dto.ClientApplicationDetailResponse;
import com.example.freemoa.dto.ClientApplicationPageResponse;
import com.example.freemoa.dto.ClientApplicationSummaryResponse;
import com.example.freemoa.dto.ClientProjectCreateRequest;
import com.example.freemoa.dto.ClientProjectResponse;
import com.example.freemoa.repository.ProjectApplicationRepository;
import com.example.freemoa.repository.ProjectRepository;
import com.example.freemoa.repository.UserRepository;
import jakarta.servlet.http.HttpSession;
import org.springframework.data.domain.*;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@Service
@Transactional
public class ClientProjectService {

    private final ProjectRepository projectRepository;
    private final ProjectApplicationRepository projectApplicationRepository;
    private final UserRepository userRepository;

    public ClientProjectService(ProjectRepository projectRepository,
                                ProjectApplicationRepository projectApplicationRepository,
                                UserRepository userRepository) {
        this.projectRepository = projectRepository;
        this.projectApplicationRepository = projectApplicationRepository;
        this.userRepository = userRepository;
    }

    public ClientProjectResponse createProject(ClientProjectCreateRequest request,
                                               HttpSession session) {
        User client = getLoginClient(session);

        validateRequest(request);

        EmploymentType employmentType = parseEmploymentType(request.employmentType());

        Project project = new Project(
                client,
                request.title(),
                employmentType,
                request.budget(),
                request.expectedDays(),
                request.recruitDeadline(),
                request.planningStatus(),
                request.meetingRegionText(),
                request.workDescription()
        );

        List<String> fields = cleanList(request.projectFields());
        int fieldSortOrder = 1;

        for (String field : fields) {
            project.addField(field, fieldSortOrder);
            fieldSortOrder++;
        }

        List<String> skills = cleanList(request.skills());

        for (String skill : skills) {
            project.addSkill(skill);
        }

        Project savedProject = projectRepository.save(project);

        return ClientProjectResponse.from(savedProject);
    }

    @Transactional(readOnly = true)
    public List<ClientProjectResponse> getMyProjects(HttpSession session) {
        User client = getLoginClient(session);

        return projectRepository.findByClientIdOrderByCreatedAtDesc(client.getId())
                .stream()
                .map(ClientProjectResponse::from)
                .toList();
    }

    @Transactional(readOnly = true)
    public ClientProjectResponse getMyProjectDetail(Long projectId,
                                                    HttpSession session) {
        User client = getLoginClient(session);

        Project project = projectRepository.findByIdAndClientId(projectId, client.getId())
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "의뢰한 프로젝트를 찾을 수 없습니다."
                ));

        return ClientProjectResponse.from(project);
    }

    @Transactional(readOnly = true)
    public ClientApplicationPageResponse getProjectApplications(Long projectId,
                                                                int page,
                                                                HttpSession session) {
        User client = getLoginClient(session);

        Project project = projectRepository.findByIdAndClientId(projectId, client.getId())
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "의뢰한 프로젝트를 찾을 수 없습니다."
                ));

        Pageable pageable = PageRequest.of(
                page,
                2,
                Sort.by(Sort.Direction.DESC, "appliedAt")
        );

        Page<ProjectApplication> applications =
                projectApplicationRepository.findByProjectId(project.getId(), pageable);

        Page<ClientApplicationSummaryResponse> responsePage =
                applications.map(ClientApplicationSummaryResponse::from);

        return ClientApplicationPageResponse.from(responsePage);
    }

    @Transactional(readOnly = true)
    public ClientApplicationDetailResponse getApplicationDetail(Long applicationId,
                                                                HttpSession session) {
        User client = getLoginClient(session);

        ProjectApplication application = projectApplicationRepository.findById(applicationId)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "지원서를 찾을 수 없습니다."
                ));

        Project project = application.getProject();

        if (project.getClient() == null || !project.getClient().getId().equals(client.getId())) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "해당 지원서를 볼 권한이 없습니다."
            );
        }

        return ClientApplicationDetailResponse.from(application);
    }

    private User getLoginClient(HttpSession session) {
        Object loginUserId = session.getAttribute("LOGIN_USER_ID");

        if (loginUserId == null) {
            throw new ResponseStatusException(
                    HttpStatus.UNAUTHORIZED,
                    "로그인이 필요합니다."
            );
        }

        Long userId = (Long) loginUserId;

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.UNAUTHORIZED,
                        "로그인 사용자를 찾을 수 없습니다."
                ));

        if (!"CLIENT".equals(user.getRole().getRoleCode())) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "의뢰인만 접근할 수 있습니다."
            );
        }

        return user;
    }

    private void validateRequest(ClientProjectCreateRequest request) {
        if (request.title() == null || request.title().isBlank()) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "프로젝트명을 입력해야 합니다."
            );
        }

        if (request.recruitDeadline() == null) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "모집마감일을 입력해야 합니다."
            );
        }

        if (request.employmentType() == null || request.employmentType().isBlank()) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "고용형태를 입력해야 합니다."
            );
        }

        if (request.budget() == null || request.budget() <= 0) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "예산을 올바르게 입력해야 합니다."
            );
        }

        if (request.expectedDays() == null || request.expectedDays() <= 0) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "예상기간을 올바르게 입력해야 합니다."
            );
        }

        if (request.planningStatus() == null || request.planningStatus().isBlank()) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "기획상태를 입력해야 합니다."
            );
        }

        if (request.meetingRegionText() == null || request.meetingRegionText().isBlank()) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "미팅 희망 지역을 입력해야 합니다."
            );
        }

        if (request.workDescription() == null || request.workDescription().isBlank()) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "업무내용을 입력해야 합니다."
            );
        }
    }

    private EmploymentType parseEmploymentType(String employmentTypeText) {
        try {
            return EmploymentType.valueOf(employmentTypeText.toUpperCase());
        } catch (IllegalArgumentException e) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "고용형태는 OUTSOURCING 또는 ONSITE만 가능합니다."
            );
        }
    }

    private List<String> cleanList(List<String> values) {
        if (values == null) {
            return List.of();
        }

        return values.stream()
                .filter(value -> value != null && !value.isBlank())
                .map(String::trim)
                .distinct()
                .toList();
    }
}