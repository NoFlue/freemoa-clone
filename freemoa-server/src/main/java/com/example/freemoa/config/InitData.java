package com.example.freemoa.config;

import com.example.freemoa.domain.EmploymentType;
import com.example.freemoa.domain.Project;
import com.example.freemoa.domain.Role;
import com.example.freemoa.domain.User;
import com.example.freemoa.repository.ProjectRepository;
import com.example.freemoa.repository.RoleRepository;
import com.example.freemoa.repository.UserRepository;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;

@Component
public class InitData {

    private final ProjectRepository projectRepository;
    private final RoleRepository roleRepository;
    private final UserRepository userRepository;

    public InitData(ProjectRepository projectRepository,
                    RoleRepository roleRepository,
                    UserRepository userRepository) {
        this.projectRepository = projectRepository;
        this.roleRepository = roleRepository;
        this.userRepository = userRepository;
    }

    @EventListener(ApplicationReadyEvent.class)
    @Transactional
    public void init() {
        System.out.println("========== 더미 데이터 입력 시작 ==========");

        Role developerRole = roleRepository.findByRoleCode("DEVELOPER")
                .orElseGet(() -> roleRepository.save(new Role("DEVELOPER", "개발자")));

        Role clientRole = roleRepository.findByRoleCode("CLIENT")
                .orElseGet(() -> roleRepository.save(new Role("CLIENT", "의뢰인")));

        if (userRepository.findByEmail("developer@test.com").isEmpty()) {
            userRepository.save(new User(
                    "developer1@test.com",
                    "1234",
                    "김스프링",
                    developerRole
            ));

            userRepository.save(new User(
                    "developer2@test.com",
                    "1234",
                    "이부트",
                    developerRole
            ));

            userRepository.save(new User(
                    "developer3@test.com",
                    "1234",
                    "김프리",
                    developerRole
            ));
        }

        if (userRepository.findByEmail("client@test.com").isEmpty()) {
            userRepository.save(new User(
                    "client@test.com",
                    "1234",
                    "이클라이언트",
                    clientRole
            ));
        }

        if (projectRepository.count() > 0) {
            System.out.println("========== 프로젝트 데이터가 이미 있어서 입력 생략 ==========");
            return;
        }

        saveProject("AI 기반 쇼핑몰 플랫폼 개발", EmploymentType.OUTSOURCING, 8000000, 60, 12,
                LocalDate.of(2026, 7, 15), "AI 추천 기능이 포함된 쇼핑몰 플랫폼 개발입니다.",
                "Spring", "Flutter", "MariaDB");

        saveProject("React 관리자 페이지 리뉴얼", EmploymentType.ONSITE, 7000000, 90, 5,
                LocalDate.of(2026, 7, 20), "관리자 페이지를 최신 UI로 개선하는 프로젝트입니다.",
                "React", "Spring Boot", "JPA");

        saveProject("숙박 예약 서비스 앱 개발", EmploymentType.OUTSOURCING, 15000000, 120, 18,
                LocalDate.of(2026, 7, 22), "숙박 예약과 결제 기능을 포함한 앱 개발 프로젝트입니다.",
                "Flutter", "Spring", "MySQL");

        saveProject("병원 예약 시스템 구축", EmploymentType.OUTSOURCING, 10000000, 80, 9,
                LocalDate.of(2026, 7, 25), "환자 예약, 의사 일정, 관리자 기능을 포함한 시스템입니다.",
                "Spring Boot", "JPA", "MariaDB");

        saveProject("기업 내부 메신저 개발", EmploymentType.ONSITE, 6500000, 100, 4,
                LocalDate.of(2026, 8, 1), "사내 채팅과 공지사항 기능을 제공하는 메신저 개발입니다.",
                "Java", "WebSocket", "Spring");

        saveProject("온라인 강의 플랫폼 개발", EmploymentType.OUTSOURCING, 20000000, 150, 22,
                LocalDate.of(2026, 8, 5), "강의 업로드, 수강 신청, 결제 기능이 포함된 플랫폼입니다.",
                "Spring", "React", "MariaDB");

        saveProject("ERP 유지보수 개발자 모집", EmploymentType.ONSITE, 6000000, 180, 3,
                LocalDate.of(2026, 8, 8), "기존 ERP 시스템 유지보수와 기능 개선 업무입니다.",
                "Java", "Oracle", "Spring");

        saveProject("중고거래 앱 백엔드 개발", EmploymentType.OUTSOURCING, 12000000, 100, 15,
                LocalDate.of(2026, 8, 12), "회원, 상품, 채팅, 거래 기능을 포함한 백엔드 개발입니다.",
                "Spring Boot", "JPA", "Redis");

        saveProject("공공기관 홈페이지 개편", EmploymentType.OUTSOURCING, 9000000, 70, 7,
                LocalDate.of(2026, 8, 15), "공공기관 홈페이지를 반응형 웹으로 개편하는 프로젝트입니다.",
                "Vue", "Spring", "MariaDB");

        saveProject("핀테크 대시보드 개발", EmploymentType.ONSITE, 8000000, 120, 11,
                LocalDate.of(2026, 8, 20), "금융 데이터를 시각화하는 관리자 대시보드 개발입니다.",
                "Flutter", "Spring Boot", "Chart");

        System.out.println("========== 더미 데이터 입력 완료 ==========");
    }

    private void saveProject(String title,
                             EmploymentType employmentType,
                             Integer budget,
                             Integer expectedDays,
                             Integer applicantCount,
                             LocalDate deadline,
                             String description,
                             String... skills) {

        Project project = new Project(
                title,
                employmentType,
                budget,
                expectedDays,
                applicantCount,
                deadline,
                description
        );

        for (String skill : skills) {
            project.addSkill(skill);
        }

        projectRepository.save(project);
    }
}