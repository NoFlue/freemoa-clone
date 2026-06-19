package com.example.freemoa.controller;

import com.example.freemoa.dto.DeveloperProfileResponse;
import com.example.freemoa.dto.DeveloperProfileUpdateRequest;
import com.example.freemoa.service.DeveloperProfileService;
import jakarta.servlet.http.HttpSession;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/developer/profile")
public class DeveloperProfileController {

    private final DeveloperProfileService developerProfileService;

    public DeveloperProfileController(DeveloperProfileService developerProfileService) {
        this.developerProfileService = developerProfileService;
    }

    @GetMapping
    public DeveloperProfileResponse getMyProfile(HttpSession session) {
        return developerProfileService.getMyProfile(session);
    }

    @PutMapping
    public DeveloperProfileResponse updateMyProfile(@RequestBody DeveloperProfileUpdateRequest request,
                                                    HttpSession session) {
        return developerProfileService.updateMyProfile(session, request);
    }

    @PostMapping(value = "/image", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public DeveloperProfileResponse uploadProfileImage(@RequestPart("image") MultipartFile image,
                                                       HttpSession session) {
        return developerProfileService.uploadProfileImage(session, image);
    }
}