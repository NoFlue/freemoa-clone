package com.example.freemoa.service;

import com.example.freemoa.domain.DeveloperProfile;
import com.example.freemoa.domain.User;
import com.example.freemoa.dto.DeveloperProfileResponse;
import com.example.freemoa.dto.DeveloperProfileUpdateRequest;
import com.example.freemoa.repository.DeveloperProfileRepository;
import com.example.freemoa.repository.UserRepository;
import jakarta.servlet.http.HttpSession;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;
import java.util.UUID;
import java.io.InputStream;
import java.nio.file.StandardCopyOption;

@Service
@Transactional
public class DeveloperProfileService {

    private final DeveloperProfileRepository developerProfileRepository;
    private final UserRepository userRepository;

    public DeveloperProfileService(DeveloperProfileRepository developerProfileRepository,
                                   UserRepository userRepository) {
        this.developerProfileRepository = developerProfileRepository;
        this.userRepository = userRepository;
    }

    public DeveloperProfileResponse getMyProfile(HttpSession session) {
        User user = getLoginDeveloper(session);
        DeveloperProfile profile = getOrCreateProfile(user);

        return DeveloperProfileResponse.from(profile);
    }

    public DeveloperProfileResponse updateMyProfile(HttpSession session,
                                                    DeveloperProfileUpdateRequest request) {
        User user = getLoginDeveloper(session);
        DeveloperProfile profile = getOrCreateProfile(user);

        if (request.name() != null && !request.name().isBlank()) {
            user.updateName(request.name());
        }

        List<String> cleanedTags = cleanTags(request.searchTags());

        if (cleanedTags.size() > 5) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "검색태그는 최대 5개까지만 등록할 수 있습니다."
            );
        }

        profile.updateProfile(
                request.isAvailable(),
                request.isResidentAvailable(),
                request.businessType(),
                request.businessYear(),
                request.introduction()
        );

        profile.replaceSearchTags(cleanedTags);

        return DeveloperProfileResponse.from(profile);
    }

    public DeveloperProfileResponse uploadProfileImage(HttpSession session, MultipartFile imageFile) {
        User user = getLoginDeveloper(session);
        DeveloperProfile profile = getOrCreateProfile(user);

        if (imageFile == null || imageFile.isEmpty()) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "업로드할 이미지 파일이 없습니다."
            );
        }

        String originalFilename = imageFile.getOriginalFilename();

        if (originalFilename == null || originalFilename.isBlank()) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "파일명이 올바르지 않습니다."
            );
        }

        String extension = getExtension(originalFilename);

        if (!isImageExtension(extension)) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "이미지 파일만 업로드할 수 있습니다."
            );
        }

        try {
            Path uploadDir = Paths.get(
                            System.getProperty("user.dir"),
                            "uploads",
                            "profile-images"
                    )
                    .toAbsolutePath()
                    .normalize();

            Files.createDirectories(uploadDir);

            String savedFileName = UUID.randomUUID() + "." + extension;
            Path savedPath = uploadDir.resolve(savedFileName).normalize();

            try (InputStream inputStream = imageFile.getInputStream()) {
                Files.copy(inputStream, savedPath, StandardCopyOption.REPLACE_EXISTING);
            }

            String imageUrl = "/uploads/profile-images/" + savedFileName;

            profile.updateProfileImageUrl(imageUrl);

            System.out.println("========== 프로필 이미지 저장 성공 ==========");
            System.out.println("원본 파일명: " + originalFilename);
            System.out.println("저장 위치: " + savedPath);
            System.out.println("DB 저장 경로: " + imageUrl);

            return DeveloperProfileResponse.from(profile);

        } catch (Exception e) {
            System.out.println("========== 프로필 이미지 저장 실패 ==========");
            e.printStackTrace();

            throw new ResponseStatusException(
                    HttpStatus.INTERNAL_SERVER_ERROR,
                    "이미지 저장 중 오류가 발생했습니다: " + e.getMessage()
            );
        }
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

        String roleCode = user.getRole().getRoleCode();

        if (!"DEVELOPER".equals(roleCode)) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "개발자만 접근할 수 있습니다."
            );
        }

        return user;
    }

    private DeveloperProfile getOrCreateProfile(User user) {
        return developerProfileRepository.findById(user.getId())
                .orElseGet(() -> developerProfileRepository.save(new DeveloperProfile(user)));
    }

    private List<String> cleanTags(List<String> tags) {
        if (tags == null) {
            return List.of();
        }

        return tags.stream()
                .filter(tag -> tag != null && !tag.isBlank())
                .map(String::trim)
                .distinct()
                .toList();
    }

    private String getExtension(String filename) {
        int dotIndex = filename.lastIndexOf(".");

        if (dotIndex == -1) {
            return "";
        }

        return filename.substring(dotIndex + 1).toLowerCase();
    }

    private boolean isImageExtension(String extension) {
        return extension.equals("jpg")
                || extension.equals("jpeg")
                || extension.equals("png")
                || extension.equals("gif")
                || extension.equals("webp");
    }
}