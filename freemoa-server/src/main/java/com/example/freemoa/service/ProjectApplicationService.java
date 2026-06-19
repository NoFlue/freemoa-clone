package com.example.freemoa.service;

import com.example.freemoa.domain.*;
import com.example.freemoa.dto.AppliedProjectResponse;
import com.example.freemoa.dto.ProjectApplicationDetailResponse;
import com.example.freemoa.dto.ProjectApplicationRequest;
import com.example.freemoa.repository.ProjectApplicationRepository;
import com.example.freemoa.repository.ProjectRepository;
import com.example.freemoa.repository.UserRepository;
import jakarta.servlet.http.HttpSession;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.regex.Pattern;

@Service
@Transactional
public class ProjectApplicationService {

    private final ProjectApplicationRepository projectApplicationRepository;
    private final ProjectRepository projectRepository;
    private final UserRepository userRepository;

    private static final Pattern EMAIL_PATTERN = Pattern.compile(
            "[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
    );

    private static final Pattern PHONE_PATTERN = Pattern.compile(
            "(01[016789]-?\\d{3,4}-?\\d{4})"
    );

    public ProjectApplicationService(ProjectApplicationRepository projectApplicationRepository,
                                     ProjectRepository projectRepository,
                                     UserRepository userRepository) {
        this.projectApplicationRepository = projectApplicationRepository;
        this.projectRepository = projectRepository;
        this.userRepository = userRepository;
    }

    public ProjectApplicationDetailResponse apply(Long projectId,
                                                  ProjectApplicationRequest request,
                                                  HttpSession session) {
        User developer = getLoginDeveloper(session);

        Project project = projectRepository.findById(projectId)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "프로젝트를 찾을 수 없습니다."
                ));

        if (projectApplicationRepository.existsByProjectIdAndDeveloperId(projectId, developer.getId())) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "이미 지원한 프로젝트입니다."
            );
        }

        validateApplicationContent(request.applicationContent());

        ProjectApplication application = new ProjectApplication(
                project,
                developer,
                request.applicationContent()
        );

        if (project.getEmploymentType() == EmploymentType.ONSITE) {
            validateOnsiteRequest(request);

            OnsiteApplicationDetail onsiteDetail = new OnsiteApplicationDetail(
                    application,
                    request.workDurationDays(),
                    request.proposedAmount()
            );

            application.setOnsiteDetail(onsiteDetail);
        }

        if (project.getEmploymentType() == EmploymentType.OUTSOURCING) {
            validateOutsourcingRequest(request);

            OutsourcingApplicationDetail outsourcingDetail = new OutsourcingApplicationDetail(
                    application,
                    request.skillType(),
                    request.careerLevel(),
                    request.headcount(),
                    request.wagePerPerson()
            );

            application.setOutsourcingDetail(outsourcingDetail);
        }

        project.increaseApplicantCount();

        ProjectApplication savedApplication = projectApplicationRepository.save(application);

        return ProjectApplicationDetailResponse.from(savedApplication);
    }

    @Transactional(readOnly = true)
    public List<AppliedProjectResponse> getMyApplications(HttpSession session) {
        User developer = getLoginDeveloper(session);

        return projectApplicationRepository.findByDeveloperIdOrderByAppliedAtDesc(developer.getId())
                .stream()
                .map(AppliedProjectResponse::from)
                .toList();
    }

    @Transactional(readOnly = true)
    public ProjectApplicationDetailResponse getMyApplicationDetail(Long applicationId,
                                                                   HttpSession session) {
        User developer = getLoginDeveloper(session);

        ProjectApplication application = projectApplicationRepository
                .findByIdAndDeveloperId(applicationId, developer.getId())
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "지원서를 찾을 수 없습니다."
                ));

        return ProjectApplicationDetailResponse.from(application);
    }

    private User getLoginDeveloper(HttpSession session) {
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

        if (!"DEVELOPER".equals(user.getRole().getRoleCode())) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "개발자만 접근할 수 있습니다."
            );
        }

        return user;
    }

    private void validateApplicationContent(String applicationContent) {
        if (applicationContent == null || applicationContent.isBlank()) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "지원 내용을 입력해야 합니다."
            );
        }

        if (EMAIL_PATTERN.matcher(applicationContent).find()) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "지원 내용에 이메일이 포함돼서는 안됩니다."
            );
        }

        if (PHONE_PATTERN.matcher(applicationContent).find()) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "지원 내용에 전화번호가 포함돼서는 안됩니다."
            );
        }
    }

    private void validateOnsiteRequest(ProjectApplicationRequest request) {
        if (request.workDurationDays() == null || request.workDurationDays() <= 0) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "작업기간을 올바르게 입력해야 합니다."
            );
        }

        if (request.proposedAmount() == null || request.proposedAmount() <= 0) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "지원 금액을 올바르게 입력해야 합니다."
            );
        }
    }

    private void validateOutsourcingRequest(ProjectApplicationRequest request) {
        if (request.skillType() == null || request.skillType().isBlank()) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "기술구분을 입력해야 합니다."
            );
        }

        if (request.careerLevel() == null || request.careerLevel().isBlank()) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "연차구분을 입력해야 합니다."
            );
        }

        if (request.headcount() == null || request.headcount() <= 0) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "인원수를 올바르게 입력해야 합니다."
            );
        }

        if (request.wagePerPerson() == null || request.wagePerPerson() <= 0) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "인금을 올바르게 입력해야 합니다."
            );
        }
    }
}